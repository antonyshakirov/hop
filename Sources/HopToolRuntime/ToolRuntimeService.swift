import Foundation
import HopToolKit

/// The sidecar's request dispatcher. This is the half that lives in the
/// service process: it owns the activated providers, enforces the memory
/// watchdog, and translates XPC requests into provider calls.
public final class ToolRuntimeService: NSObject, ToolRuntimeXPC {
    /// The memory the sidecar may use before it gives up on itself.
    public static let memoryLimitBytes = 128 * 1_048_576
    /// How long a single request may take before the sidecar exits.
    public static let requestTimeout: DispatchTimeInterval = .milliseconds(3_000)
    /// How long an activation may take before the sidecar exits.
    public static let activationTimeout: DispatchTimeInterval = .milliseconds(500)

    public let work = DispatchQueue(label: "hop.tool.runtime", autoreleaseFrequency: .workItem)
    public let watchdog = DispatchQueue(label: "hop.tool.watchdog", qos: .userInteractive)
    public var providers: [String: any ToolProvider] = [:]
    private var memoryWatchdog: DispatchSourceTimer?

    public override init() {}

    // MARK: - Memory watchdog

    private func watchMemory() {
        guard memoryWatchdog == nil else { return }
        let timer = DispatchSource.makeTimerSource(queue: watchdog)
        timer.schedule(deadline: .now() + .milliseconds(100), repeating: .milliseconds(100))
        timer.setEventHandler {
            var usage = rusage()
            if getrusage(RUSAGE_SELF, &usage) == 0, usage.ru_maxrss > ToolRuntimeService.memoryLimitBytes { _exit(125) }
        }
        timer.resume()
        memoryWatchdog = timer
    }

    private func stopMemoryIfIdle() {
        if providers.isEmpty { memoryWatchdog?.cancel(); memoryWatchdog = nil }
    }

    // MARK: - XPC

    public func request(_ data: Data, reply: @escaping (Data) -> Void) {
        guard data.count <= 2_097_152, let envelope = try? JSONDecoder().decode(ToolRuntimeRequest.self, from: data) else { return }
        work.async { [self] in
            switch envelope.operation {
            case .hello:
                reply(encode(ToolRuntimeReply(envelope)))
                return
            case .shutdown:
                reply(encode(ToolRuntimeReply(envelope)))
                watchdog.asyncAfter(deadline: .now() + .milliseconds(50)) { _exit(0) }
                return
            default:
                break
            }
            let deadline = DispatchSource.makeTimerSource(queue: watchdog)
            deadline.schedule(deadline: .now() + (envelope.operation == .activate ? ToolRuntimeService.activationTimeout : ToolRuntimeService.requestTimeout))
            deadline.setEventHandler { _exit(124) }
            deadline.resume()
            defer { deadline.cancel() }
            if envelope.operation == .activate { watchMemory() }
            do {
                let output = try execute(envelope)
                reply(encode(ToolRuntimeReply(envelope, result: output)))
            } catch {
                providers.removeValue(forKey: envelope.toolID)
                stopMemoryIfIdle()
                reply(encode(ToolRuntimeReply(envelope, error: describe(error))))
            }
        }
    }

    // MARK: - Operations

    public func execute(_ request: ToolRuntimeRequest) throws -> Data {
        switch request.operation {
        case .activate:
            guard let manifest = request.manifest else { throw ToolError.invalidManifest("missing manifest") }
            try manifest.validate()
            guard providers[manifest.id] == nil else { throw ToolError.duplicateTool(manifest.id) }
            switch ToolProviderCatalog.resolve(manifest) {
            case .provider(let provider):
                providers[manifest.id] = provider
            case .unknownEntry(let entry):
                throw ToolError.invalidManifest("unknown provider entry: \(entry)")
            case .unsupportedKind(let kind):
                throw ToolError.invalidManifest("unsupported tool kind: \(kind.rawValue)")
            }
            return Data()
        case .deactivate:
            guard let provider = providers[request.toolID] else { throw ToolError.unknownTool(request.toolID) }
            let semaphore = DispatchSemaphore(value: 0)
            var outcome: Result<Void, Error>?
            Task {
                do { try await provider.deactivate(); outcome = .success(()) }
                catch { outcome = .failure(error) }
                semaphore.signal()
            }
            _ = semaphore.wait(timeout: .now() + ToolRuntimeService.activationTimeout)
            switch outcome {
            case .success: break
            case .failure(let error): throw error
            case .none: throw ToolError.runtimeTimeout
            }
            providers.removeValue(forKey: request.toolID)
            stopMemoryIfIdle()
            return Data()
        case .invoke:
            guard let provider = providers[request.toolID] else { throw ToolError.unknownTool(request.toolID) }
            let verb = AgentVerb(name: request.verb, inputSchema: .objectSchema(), consentTier: .read, effect: "tool verb")
            let arguments = decodeArguments(request.args)
            let semaphore = DispatchSemaphore(value: 0)
            var outcome: Result<AgentResult, Error>?
            Task {
                do { outcome = .success(try await provider.handleAgentVerb(verb, args: arguments)) }
                catch { outcome = .failure(error) }
                semaphore.signal()
            }
            _ = semaphore.wait(timeout: .now() + ToolRuntimeService.requestTimeout)
            switch outcome {
            case .success(let result): return try JSONEncoder().encode(result)
            case .failure(let error): throw error
            case .none: throw ToolError.runtimeTimeout
            }
        case .hello, .shutdown:
            return Data()
        }
    }

    private func decodeArguments(_ data: Data) -> AgentArguments {
        guard !data.isEmpty, let value = try? JSONDecoder().decode(AgentValue.self, from: data),
              case .object(let object) = value else { return [:] }
        return object
    }

    private func encode(_ reply: ToolRuntimeReply) -> Data {
        (try? JSONEncoder().encode(reply)) ?? Data()
    }

    private func describe(_ error: Error) -> String {
        if let toolError = error as? ToolError { return toolError.errorDescription ?? "tool error" }
        return (error as NSError).localizedDescription
    }
}
