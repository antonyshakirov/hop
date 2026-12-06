import Foundation
import Security
import Darwin
import HopToolKit
import HopPluginProcess

/// Resumes a reply continuation exactly once, whichever side gets there first.
private final class ToolReplyOnce: @unchecked Sendable {
    private let lock = NSLock()
    private var continuation: CheckedContinuation<ToolRuntimeReply, Error>?
    init(_ continuation: CheckedContinuation<ToolRuntimeReply, Error>) { self.continuation = continuation }
    func resolve(_ result: Result<ToolRuntimeReply, Error>) {
        lock.lock(); let pending = continuation; continuation = nil; lock.unlock()
        pending?.resume(with: result)
    }
}

/// The app-side half of the tool sidecar: one XPC connection, one sidecar process.
///
/// The sidecar runs the Swift `ToolProvider` implementations. The client is the
/// only thing that talks to it: it validates the code signature of the service
/// before trusting it, watches the process so a crash is reported instead of
/// silently hanging, and gives every request three seconds to answer.
@MainActor
public final class ToolRuntimeClient: ToolRuntimeTransport {
    /// The bundle identifiers the sidecar service may be installed under.
    public static let allowedBundleIdentifiers: Set<String> = [
        "com.antonshakirov.minimo",
        "com.antonshakirov.minimo.dev",
    ]

    /// How long a single request may take before it is given up on.
    public static let requestTimeout: TimeInterval = 3
    /// How long the sidecar may take to exit after a graceful shutdown.
    public static let shutdownGrace: TimeInterval = 3

    public var didStop: ((ToolError) -> Void)?

    private var connection: NSXPCConnection?
    private var peer: pid_t = 0
    private var watchToken: UUID?
    private var exitReason: ToolError?
    private var codeSentOnConnection = false
    private var stopping: Task<Bool, Never>?
    private var connected = false

    private let serviceName: String
    private let requestTimeout: TimeInterval
    private let shutdownGrace: TimeInterval

    public init(serviceName: String? = nil, requestTimeout: TimeInterval = ToolRuntimeClient.requestTimeout,
                shutdownGrace: TimeInterval = ToolRuntimeClient.shutdownGrace) {
        self.serviceName = serviceName ?? "\(Bundle.main.bundleIdentifier ?? "com.antonshakirov.minimo").tool-runtime"
        self.requestTimeout = requestTimeout
        self.shutdownGrace = shutdownGrace
    }

    /// The pid of the sidecar process, while it is running.
    public var processIdentifier: pid_t? { peer > 0 ? peer : nil }

    public func activate(manifest: ToolManifest) async throws {
        try manifest.validate()
        let reply = try await send(ToolRuntimeRequest(operation: .activate, toolID: manifest.id, manifest: manifest))
        try check(reply)
    }

    public func deactivate(toolID: String) async throws {
        guard !toolID.isEmpty else { throw ToolError.unknownTool(toolID) }
        let reply = try await send(ToolRuntimeRequest(operation: .deactivate, toolID: toolID))
        try check(reply)
    }

    public func invoke(toolID: String, verb: String, args: Data) async throws -> Data {
        guard !toolID.isEmpty else { throw ToolError.unknownTool(toolID) }
        guard !verb.isEmpty else { throw ToolError.invalidVerb("name") }
        let reply = try await send(ToolRuntimeRequest(operation: .invoke, toolID: toolID, verb: verb, args: args))
        try check(reply)
        return reply.result ?? Data()
    }

    public func stop() {
        guard let value = connection else { return }
        connection = nil
        watchToken = nil
        let oldPeer = peer
        peer = 0
        if oldPeer > 0, kill(oldPeer, 0) == -1, errno == ESRCH {
            value.invalidate()
            stopping = nil
            return
        }
        stopping = Task { [self] in
            let request = ToolRuntimeRequest(operation: .shutdown)
            _ = try? await send(request, over: value)
            let observedPeer = oldPeer > 0 ? oldPeer : value.processIdentifier
            value.invalidate()
            guard observedPeer > 0 else { return false }
            let end = Date().addingTimeInterval(shutdownGrace)
            while Date() < end {
                if kill(observedPeer, 0) == -1, errno == ESRCH { return true }
                try? await Task.sleep(nanoseconds: 20_000_000)
            }
            // The sidecar ignored the graceful shutdown: kill it so it cannot
            // outlive the app.
            kill(observedPeer, SIGKILL)
            return false
        }
    }

    // MARK: - Connection

    private func connect() async throws -> NSXPCConnection {
        if let stopping {
            guard await stopping.value else { throw ToolError.runtimeStopped }
            self.stopping = nil
        }
        if let connection { return connection }
        guard let team = Self.team() else { throw ToolError.runtimeUnavailable }
        let name = serviceName
        let value = NSXPCConnection(serviceName: name)
        value.setCodeSigningRequirement("identifier \"\(name)\" and anchor apple generic and certificate leaf[subject.OU] = \"\(team)\"")
        value.remoteObjectInterface = NSXPCInterface(with: ToolRuntimeXPC.self)
        let stopped: () -> Void = { [weak self, weak value] in
            Task { @MainActor in
                guard let self, let value, self.connection === value else { return }
                let reason: ToolError = self.codeSentOnConnection ? .runtimeStopped : .runtimeUnavailable
                self.connection = nil
                self.peer = 0
                self.didStop?(reason)
            }
        }
        value.invalidationHandler = stopped
        value.interruptionHandler = stopped
        value.resume()
        connection = value
        let hello = ToolRuntimeRequest(operation: .hello)
        do { _ = try await send(hello, over: value) }
        catch {
            value.invalidate()
            if connection === value { connection = nil }
            throw ToolError.runtimeUnavailable
        }
        peer = value.processIdentifier
        guard peer > 0, peer != getpid() else { value.invalidate(); connection = nil; throw ToolError.runtimeStopped }
        let descriptor = hop_plugin_watch_start(peer)
        guard descriptor >= 0 else { stop(); throw ToolError.runtimeStopped }
        let token = UUID()
        exitReason = nil
        codeSentOnConnection = false
        watchToken = token
        DispatchQueue.global(qos: .utility).async { [weak self] in
            let status = hop_plugin_watch_exit(descriptor)
            let exitCode = status >= 0 && status & 127 == 0 ? (status >> 8) & 255 : -1
            let reason: ToolError = exitCode == 125 ? .memoryLimit : exitCode == 124 ? .runtimeTimeout : .runtimeStopped
            Task { @MainActor in
                guard let self, self.watchToken == token else { return }
                self.watchToken = nil
                self.connection = nil
                self.peer = 0
                self.exitReason = reason
                self.didStop?(reason)
            }
        }
        return value
    }

    // MARK: - Requests

    private func send(_ request: ToolRuntimeRequest) async throws -> ToolRuntimeReply {
        let connection: NSXPCConnection
        if request.operation == .shutdown {
            guard let existing = self.connection else { throw ToolError.runtimeUnavailable }
            connection = existing
        } else {
            do { connection = try await connect() }
            catch { throw ToolError.runtimeUnavailable }
        }
        if request.operation != .shutdown { codeSentOnConnection = true }
        do {
            return try await send(request, over: connection)
        } catch {
            if error as? ToolError == .runtimeStopped {
                for _ in 0..<10 where watchToken != nil { try? await Task.sleep(nanoseconds: 20_000_000) }
                throw exitReason ?? ToolError.runtimeStopped
            }
            throw error
        }
    }

    private func send(_ request: ToolRuntimeRequest, over connection: NSXPCConnection) async throws -> ToolRuntimeReply {
        let data = try JSONEncoder().encode(request)
        return try await withCheckedThrowingContinuation { continuation in
            let once = ToolReplyOnce(continuation)
            let proxy = connection.remoteObjectProxyWithErrorHandler { error in
                once.resolve(.failure(error))
            } as? ToolRuntimeXPC
            guard let proxy else { once.resolve(.failure(ToolError.runtimeStopped)); return }
            proxy.request(data) { bytes in
                guard bytes.count <= 524_288 else { once.resolve(.failure(ToolError.runtimeStopped)); return }
                do { once.resolve(.success(try JSONDecoder().decode(ToolRuntimeReply.self, from: bytes))) }
                catch { once.resolve(.failure(ToolError.runtimeStopped)) }
            }
            DispatchQueue.global().asyncAfter(deadline: .now() + requestTimeout) {
                once.resolve(.failure(ToolError.runtimeTimeout))
            }
        }
    }

    private func check(_ reply: ToolRuntimeReply) throws {
        guard reply.error == nil else { throw ToolError.runtimeStopped }
    }

    private static func team() -> String? {
        var code: SecCode?, staticCode: SecStaticCode?, info: CFDictionary?
        guard SecCodeCopySelf([], &code) == errSecSuccess, let code,
              SecCodeCopyStaticCode(code, [], &staticCode) == errSecSuccess, let staticCode,
              SecCodeCopySigningInformation(staticCode, SecCSFlags(rawValue: kSecCSSigningInformation), &info) == errSecSuccess else { return nil }
        return (info as? [String: Any])?[kSecCodeInfoTeamIdentifier as String] as? String
    }
}
