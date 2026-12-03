import Foundation
import HopCore
import HopHardwareKit
import NetworkExtension
import ServiceManagement
import SystemExtensions

/// SPEC: docs/spec.md — "Parallel dev build", removing Hop Dev. Run by scripts/remove-dev.sh.
@MainActor
enum DevRemoval {
    static func runIfRequested() {
        guard CommandLine.arguments.contains("--remove-dev") else { return }
        guard Bundle.main.bundleIdentifier == DevBuildFootprint.identifier,
              Bundle.main.bundleURL.lastPathComponent == DevBuildFootprint.bundleName,
              Set(CommandLine.arguments.dropFirst()).isSubset(of: ["--remove-dev", "--no-password"]) else {
            report("refused", "only Hop Dev.app removes itself")
            exit(1)
        }
        // macOS asks for the administrator password synchronously on the main thread, so the limit lives off it.
        DispatchQueue.global().asyncAfter(deadline: .now() + 300) {
            print("remove-dev: done: failed, no answer from macOS in 300 s")
            fflush(stdout)
            exit(1)
        }
        let password = !CommandLine.arguments.contains("--no-password")
        Task { @MainActor in exit(await run(password: password) ? 0 : 1) }
        RunLoop.main.run()
    }

    /// The idle cleanup counts from the later of this and the last time it saw Hop Dev running.
    static func noteLaunch() {
        guard Bundle.main.bundleIdentifier == DevBuildFootprint.identifier, !Snapshot.active else { return }
        let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(DevBuildFootprint.identifier, isDirectory: true)
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try? Data().write(to: directory.appendingPathComponent("last-launch"))
    }

    private static func run(password: Bool) async -> Bool {
        var system = true
        var filterKept = false
        system = await step("hardware service") { try await removeHardwareService() } && system
        system = await step("filter configuration") { try await removeFilterConfiguration() } && system
        system = await step("filter extension") {
            guard try DevBuildFootprint.filterActive(in: systemExtensions()) else { return "not installed" }
            guard password else { filterKept = true; return "kept, its removal needs the administrator password" }
            return try await removeFilterExtension()
        } && system
        system = await step("login item") { try await removeLoginItem() } && system
        // A failed system step keeps the app: only it can retry the removal.
        guard system else { report("done", "failed"); return false }
        var files = true
        let library = FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask)[0]
        UserDefaults.standard.removePersistentDomain(forName: DevBuildFootprint.identifier)
        for url in DevBuildFootprint.leftovers(library: library) {
            files = await step(url.path) { try FileManager.default.removeItem(at: url) } && files
        }
        // Only the app can deactivate its extension, so it stays until that has happened.
        if !filterKept {
            files = await step(Bundle.main.bundleURL.path) { try FileManager.default.removeItem(at: Bundle.main.bundleURL) } && files
        }
        report("done", !files ? "failed" : filterKept ? "filter kept" : "ok")
        return files
    }

    private static func step(_ name: String, _ body: () async throws -> String?) async -> Bool {
        do {
            report(name, try await body() ?? "ok")
            return true
        } catch {
            let error = error as NSError
            report(name, "failed \(error.domain) \(error.code) \(error.localizedDescription)")
            return false
        }
    }

    private static func step(_ name: String, _ body: () async throws -> Void) async -> Bool {
        await step(name) { () async throws -> String? in try await body(); return nil }
    }

    private static func report(_ name: String, _ result: String) {
        print("remove-dev: \(name): \(result)")
        fflush(stdout)
    }

    private static func removeHardwareService() async throws -> String? {
        let service = SystemCoolingService()
        switch await service.readState() {
        case .missing: return journalNote("not registered")
        case .enabled:
            // Hop Dev has its own journal: only a read, then its own maintenance marker is cleared,
            // because nobody could clear it after the removal.
            // A service that cannot be reached is still unregistered; stopping it restores what it changed.
            guard let status = try? await service.request(.init(.status)) else { break }
            guard !status.active, !status.restorationPending else { throw HardwareReason.busy }
            if let transaction = status.maintenanceID {
                let reply = try await service.request(.init(.finishUpdate, transaction: transaction))
                guard !reply.maintenance else { throw HardwareReason.busy }
            }
        case .approval, .unavailable: break
        }
        if await service.readState() != .missing { try await service.unregister() }
        // Nothing unprivileged can delete the root-owned journal directory, so say so instead of failing.
        return journalNote(nil)
    }

    private static func journalNote(_ result: String?) -> String? {
        let journal = DevBuildFootprint.hardwareJournal
        guard FileManager.default.fileExists(atPath: journal) else { return result }
        return "\(result ?? "unregistered"); root-owned \(journal) is left, delete it with sudo rm -r"
    }

    private static func removeFilterExtension() async throws -> String? {
        var result = try await FilterRequest(activate: false).run()
        // A bundle replaced since activation is unknown to the running extension: take it over first.
        if result == "not installed" {
            _ = try await FilterRequest(activate: true).run()
            result = try await FilterRequest(activate: false).run()
        }
        guard try !DevBuildFootprint.filterActive(in: systemExtensions()) else { throw failure("the filter extension is still active") }
        return result
    }

    nonisolated static func failure(_ text: String) -> NSError {
        NSError(domain: "HopDevRemoval", code: 1, userInfo: [NSLocalizedDescriptionKey: text])
    }

    private static func systemExtensions() throws -> String {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/systemextensionsctl")
        process.arguments = ["list"]
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = FileHandle.nullDevice
        try process.run()
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        guard process.terminationStatus == 0 else { throw failure("systemextensionsctl list failed") }
        return String(decoding: data, as: UTF8.self)
    }

    private static func removeFilterConfiguration() async throws -> String? {
        let manager = NEFilterManager.shared()
        try await manager.loadFromPreferences()
        guard manager.providerConfiguration != nil else { return "none" }
        try await manager.removeFromPreferences()
        return nil
    }

    private static func removeLoginItem() async throws -> String? {
        guard SMAppService.mainApp.status == .enabled else { return "none" }
        try await SMAppService.mainApp.unregister()
        return nil
    }
}

@MainActor
private final class FilterRequest: NSObject, OSSystemExtensionRequestDelegate {
    private let activate: Bool
    private var continuation: CheckedContinuation<String?, Error>?

    init(activate: Bool) { self.activate = activate }

    func run() async throws -> String? {
        try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation
            let identifier = DevBuildFootprint.filterIdentifier
            let request = activate
                ? OSSystemExtensionRequest.activationRequest(forExtensionWithIdentifier: identifier, queue: .main)
                : OSSystemExtensionRequest.deactivationRequest(forExtensionWithIdentifier: identifier, queue: .main)
            request.delegate = self
            OSSystemExtensionManager.shared.submitRequest(request)
        }
    }

    private func finish(_ result: Result<String?, Error>) {
        continuation?.resume(with: result)
        continuation = nil
    }

    nonisolated func request(_ request: OSSystemExtensionRequest,
                             actionForReplacingExtension existing: OSSystemExtensionProperties,
                             withExtension ext: OSSystemExtensionProperties) -> OSSystemExtensionRequest.ReplacementAction {
        .replace
    }

    nonisolated func requestNeedsUserApproval(_ request: OSSystemExtensionRequest) {
        print("remove-dev: filter extension: waiting for approval")
        fflush(stdout)
    }

    nonisolated func request(_ request: OSSystemExtensionRequest,
                             didFinishWithResult result: OSSystemExtensionRequest.Result) {
        let text = result == .willCompleteAfterReboot ? "removed after the next restart" : nil
        MainActor.assumeIsolated { finish(.success(text)) }
    }

    nonisolated func request(_ request: OSSystemExtensionRequest, didFailWithError error: Error) {
        let notFound = (error as NSError).domain == OSSystemExtensionErrorDomain
            && (error as NSError).code == OSSystemExtensionError.extensionNotFound.rawValue
        MainActor.assumeIsolated { finish(notFound && !activate ? .success("not installed") : .failure(error)) }
    }
}
