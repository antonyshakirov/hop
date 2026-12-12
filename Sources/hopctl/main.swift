import Foundation
import HopCore

// hopctl — the command-line client of Hop's agent protocol. Speaks protocol 2
// the way the capabilities file expects a customer-approved desktop client to:
// one request file per command, attestation confirmation, then a watched wait
// for the result the app publishes. No network, no IPC beyond the files the
// protocol is built on.
// SPEC: docs/spec.md — "Agent bridge" and docs/plans — stage 5.

struct CLI {
    var dev = false
    var wait = true
    var timeout: TimeInterval = 10
    var directoryOverride: String?
    var validateOnly = false
    var positional: [String] = []

    static func parse(_ arguments: [String]) throws -> CLI {
        var cli = CLI()
        var index = 0
        while index < arguments.count {
            let arg = arguments[index]
            switch arg {
            case "--dev": cli.dev = true
            case "--wait": cli.wait = true
            case "--no-wait": cli.wait = false
            case "--timeout":
                index += 1
                guard index < arguments.count, let seconds = TimeInterval(arguments[index]), seconds > 0
                else { throw HopctlCommand.ParseError.badArguments("--timeout wants seconds") }
                cli.timeout = seconds
            case "--dir":
                index += 1
                guard index < arguments.count else { throw HopctlCommand.ParseError.badArguments("--dir wants a path") }
                cli.directoryOverride = arguments[index]
            default:
                // Flags the top level does not know belong to the verb — the
                // prompter's --file, the converter's --format and friends —
                // so they pass through in order rather than dying here.
                cli.positional.append(arg)
            }
            index += 1
        }
        return cli
    }

    var dataDirectory: URL {
        if let override = directoryOverride { return URL(fileURLWithPath: (override as NSString).expandingTildeInPath) }
        return FileAgentBridge.dataDirectory(dev: dev || hostIsDevBuild)
    }
}

func emit(_ object: [String: Any], code: Int32 = 0) -> Never {
    if let data = try? JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys]),
       let text = String(data: data, encoding: .utf8) {
        print(text)
    }
    exit(code)
}

func fail(_ code: String, _ detail: String) -> Never {
    emit(["ok": false, "error": ["code": code, "detail": detail]], code: 1)
}

let arguments = Array(CommandLine.arguments.dropFirst())
let cli: CLI
do { cli = try CLI.parse(arguments) }
catch let error as HopctlCommand.ParseError { fail("invalid_invocation", error.description) }
catch { fail("invalid_invocation", "\(error)") }

guard !cli.positional.isEmpty else { fail("invalid_invocation", HopctlCommand.ParseError.noVerb.description) }

let directory = cli.dataDirectory

if cli.positional.first == "mcp" {
    guard cli.positional.count == 1 else { fail("invalid_invocation", "mcp takes no arguments besides --dev, --dir and --timeout") }
    runMCPServer(bridge: FileAgentBridge(directory: directory, timeout: cli.timeout))
}
var positional = cli.positional
var validateOnly = false
if positional.first == "validate" {
    validateOnly = true
    positional = Array(positional.dropFirst())
    guard !positional.isEmpty else { fail("invalid_invocation", "validate wants the command to check, e.g. hopctl validate timer start 300") }
}

if positional.first == "capabilities" {
    guard let data = try? Data(contentsOf: directory.appendingPathComponent("agent-capabilities.json")),
          let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
    else { fail("capabilities_unavailable", "no agent-capabilities.json in \(directory.path) — is Hop running with the agent bridge?") }
    emit(["ok": true, "capabilities": object])
}

if positional.first == "state" {
    guard let state = FileAgentBridge.readJSON("agent-state.json", in: directory)
    else { fail("state_unavailable", "no agent-state.json in \(directory.path) — is Hop running with the agent bridge?") }
    emit(["ok": true, "state": state])
}

let command: [String: Any]?
do { command = try HopctlCommand.command(arguments: positional) }
catch let error as HopctlCommand.ParseError { fail("invalid_invocation", error.description) }
catch { fail("invalid_invocation", "\(error)") }

guard let command else { fail("invalid_invocation", "read-only verb in command position") }

let id = UUID()
let data: Data
do { data = try AgentRequestBuilder.build(command: command, id: id) }
catch let error as AgentProtocolError {
    fail("validation_failed", "the app would reject this command: \(error.code)")
}
catch { fail("validation_failed", "\(error)") }

if validateOnly {
    emit(["ok": true, "valid": true, "command": command, "note": "passes the same parse the app applies; nothing was written"])
}

do { try FileAgentBridge.writeRequest(data, id: id, directory: directory) }
catch { fail("write_failed", "could not write the request into \(directory.path): \(error.localizedDescription)") }

if !cli.wait {
    emit(["ok": true, "requestId": id.uuidString.lowercased(), "status": "written",
          "note": "not waiting: watch agent-results/\(id.uuidString.lowercased()).json for the outcome"])
}

guard let result = FileAgentBridge.awaitResult(id: id, directory: directory, timeout: cli.timeout) else {
    emit(["ok": false, "requestId": id.uuidString.lowercased(), "status": "unanswered",
          "error": ["code": "result_timeout", "detail": "no result after \(Int(cli.timeout))s — is Hop running? the request stays valid for its lifetime"]], code: 2)
}

var output: [String: Any] = ["ok": (result["status"] as? String) == "applied" || (result["status"] as? String) == "no_change",
                             "requestId": id.uuidString.lowercased(), "result": result]
// Verification re-read: the state file is the app's own snapshot of what is
// running, published seconds after every change. Only the slice the verb
// speaks to comes back — the audio section alone is tens of kilobytes of
// device inventory nobody confirming a timer needs, and the full file stays
// one `hopctl state` away.
if let state = FileAgentBridge.readJSON("agent-state.json", in: directory) {
    let verb = command["do"] as? String ?? ""
    let keys: [String]
    switch verb {
    case let v where v.hasPrefix("timer.") || v.hasPrefix("stopwatch."): keys = ["timer"]
    case let v where v.hasPrefix("todo."): keys = ["todos"]
    case let v where v.hasPrefix("tracker."): keys = ["trackingSessions"]
    case let v where v.hasPrefix("audio."): keys = ["audio"]
    default: keys = Array(state.keys).filter { $0 != "audio" }
    }
    var slice: [String: Any] = [:]
    for key in keys { if let value = state[key] { slice[key] = value } }
    output["verification"] = ["state": slice, "source": "agent-state.json re-read after the result"]
}
emit(output, code: (output["ok"] as? Bool) == true ? 0 : 3)
