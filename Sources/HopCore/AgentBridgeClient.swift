import Foundation

/// What a protocol-2 client needs from the bridge folder. The file-backed
/// implementation is the only production one; tests substitute a recorder.
public protocol AgentBridgeClient {
    /// Builds, validates and (unless `validateOnly`) writes one command, then
    /// waits for the app's result. The returned object always carries `ok`.
    func perform(command: [String: Any], validateOnly: Bool) -> [String: Any]
    func state() -> [String: Any]
    func capabilities() -> [String: Any]
}

/// The bridge folder as the CLI uses it: request files in, result and state
/// files out. Reads and writes nothing outside `directory`.
public struct FileAgentBridge: AgentBridgeClient {
    public let directory: URL
    public let timeout: TimeInterval

    public init(directory: URL, timeout: TimeInterval = 10) {
        self.directory = directory
        self.timeout = timeout
    }

    public static func dataDirectory(dev: Bool) -> URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return base.appendingPathComponent(dev ? "com.antonshakirov.minimo.dev" : "com.antonshakirov.minimo", isDirectory: true)
    }

    /// Owner-only, single-link regular file: anything looser and the app
    /// refuses to read the request.
    public static func writeRequest(_ data: Data, id: UUID, directory: URL) throws {
        let requests = directory.appendingPathComponent("agent-requests", isDirectory: true)
        try FileManager.default.createDirectory(at: requests, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
        let temp = requests.appendingPathComponent(".\(UUID().uuidString)")
        FileManager.default.createFile(atPath: temp.path, contents: data)
        try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: temp.path)
        try FileManager.default.moveItem(at: temp, to: requests.appendingPathComponent("\(id.uuidString.lowercased()).json"))
    }

    /// Nil after the timeout means "no answer", which callers report as its
    /// own state and never as a rejection.
    public static func awaitResult(id: UUID, directory: URL, timeout: TimeInterval) -> [String: Any]? {
        let resultURL = directory.appendingPathComponent("agent-results/\(id.uuidString.lowercased()).json")
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if let data = try? Data(contentsOf: resultURL),
               let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                return object
            }
            Thread.sleep(forTimeInterval: 0.15)
        }
        return nil
    }

    public static func readJSON(_ name: String, in directory: URL) -> [String: Any]? {
        guard let data = try? Data(contentsOf: directory.appendingPathComponent(name)),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        return object
    }

    public func state() -> [String: Any] {
        guard let state = Self.readJSON("agent-state.json", in: directory) else {
            return Self.failure("state_unavailable", "no agent-state.json in \(directory.path) — is Hop running with the agent bridge?")
        }
        return ["ok": true, "state": state]
    }

    public func capabilities() -> [String: Any] {
        guard let object = Self.readJSON("agent-capabilities.json", in: directory) else {
            return Self.failure("capabilities_unavailable", "no agent-capabilities.json in \(directory.path) — is Hop running with the agent bridge?")
        }
        return ["ok": true, "capabilities": object]
    }

    public func perform(command: [String: Any], validateOnly: Bool) -> [String: Any] {
        let id = UUID()
        let data: Data
        do { data = try AgentRequestBuilder.build(command: command, id: id) }
        catch let error as AgentProtocolError {
            return Self.failure("validation_failed", "the app would reject this command: \(error.code)")
        } catch { return Self.failure("validation_failed", "\(error)") }

        if validateOnly {
            return ["ok": true, "valid": true, "command": command,
                    "note": "passes the same parse the app applies; nothing was written"]
        }
        do { try Self.writeRequest(data, id: id, directory: directory) }
        catch { return Self.failure("write_failed", "could not write the request into \(directory.path): \(error.localizedDescription)") }

        guard let result = Self.awaitResult(id: id, directory: directory, timeout: timeout) else {
            return ["ok": false, "requestId": id.uuidString.lowercased(), "status": "unanswered",
                    "error": ["code": "result_timeout",
                              "detail": "no result after \(Int(timeout))s — is Hop running? the request stays valid for its lifetime and may still run once Hop starts; check hop_state before sending it again"]]
        }
        let status = result["status"] as? String
        var output: [String: Any] = ["ok": status == "applied" || status == "no_change",
                                     "requestId": id.uuidString.lowercased(), "result": result]
        if let state = Self.readJSON("agent-state.json", in: directory) {
            var slice: [String: Any] = [:]
            for key in Self.verificationKeys(verb: command["do"] as? String ?? "", state: state) {
                if let value = state[key] { slice[key] = value }
            }
            output["verification"] = ["state": slice, "source": "agent-state.json re-read after the result"]
        }
        return output
    }

    /// The audio section alone is tens of kilobytes of device inventory, so a
    /// verification carries only the slice the verb speaks to.
    static func verificationKeys(verb: String, state: [String: Any]) -> [String] {
        switch verb {
        case let v where v.hasPrefix("timer.") || v.hasPrefix("stopwatch."): return ["timer"]
        case let v where v.hasPrefix("todo."): return ["todos"]
        case let v where v.hasPrefix("tracker."): return ["trackingSessions"]
        case let v where v.hasPrefix("audio."): return ["audio"]
        default: return Array(state.keys).filter { $0 != "audio" }
        }
    }

    static func failure(_ code: String, _ detail: String) -> [String: Any] {
        ["ok": false, "error": ["code": code, "detail": detail]]
    }
}
