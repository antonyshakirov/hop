import Foundation
import HopCore

// hopctl mcp — the same binary serving MCP over stdio. One argument parser,
// one validation path: every tool maps onto the exact verb surface the CLI
// exposes, so a tool call is a thin adapter onto HopCore rather than a
// second implementation. The process is owned by the MCP client, which is
// what makes per-session approval possible: one process is one session,
// and the random session id below never outlives it.
// SPEC: docs/spec.md — "Secrets" and "Agent bridge".

/// One MCP server process is one approval session. The id is random per
/// launch by design: a grant dies with the client that earned it.
let mcpSessionID = UUID().uuidString.lowercased()

struct MCPTool {
    let name: String
    let description: String
    let schema: [String: Any]
    /// Tool arguments to hopctl positional arguments. Nil means the call
    /// is invalid; the error comes back as the tool result, not a crash.
    let map: ([String: Any]) -> [String]?
}

private func str(_ args: [String: Any], _ key: String) -> String? { args[key] as? String }
private func num(_ args: [String: Any], _ key: String) -> Int? {
    if let n = args[key] as? Int { return n }
    if let n = args[key] as? Double { return Int(n) }
    return nil
}

func mcpTools() -> [MCPTool] {
    func object(_ properties: [String: Any], _ required: [String] = []) -> [String: Any] {
        ["type": "object", "properties": properties, "required": required]
    }
    func stringProp(_ description: String) -> [String: Any] { ["type": "string", "description": description] }
    func intProp(_ description: String) -> [String: Any] { ["type": "integer", "description": description] }

    return [
        MCPTool(name: "hop_timer_start", description: "Start a countdown timer in Hop",
                schema: object(["seconds": intProp("Duration in seconds, 1-86400")], ["seconds"]),
                map: { args in num(args, "seconds").map { ["timer", "start", String($0)] } }),
        MCPTool(name: "hop_timer_pause", description: "Pause the running timer", schema: object([:]),
                map: { _ in ["timer", "pause"] }),
        MCPTool(name: "hop_timer_reset", description: "Reset the timer", schema: object([:]),
                map: { _ in ["timer", "reset"] }),
        MCPTool(name: "hop_todo_add", description: "Add a task to Hop's todo list",
                schema: object(["text": stringProp("Task text"), "note": stringProp("Optional note")], ["text"]),
                map: { args in str(args, "text").map { ["todo", "add", $0] } }),
        MCPTool(name: "hop_todo_complete", description: "Mark a todo done by UUID",
                schema: object(["id": stringProp("Todo UUID")], ["id"]),
                map: { args in str(args, "id").map { ["todo", "complete", $0] } }),
        MCPTool(name: "hop_tracker_start", description: "Start tracking time on a task",
                schema: object(["task": stringProp("Task name")], ["task"]),
                map: { args in str(args, "task").map { ["tracker", "start", $0] } }),
        MCPTool(name: "hop_tracker_stop", description: "Stop the running tracking session", schema: object([:]),
                map: { _ in ["tracker", "stop"] }),
        MCPTool(name: "hop_convert_image", description: "Convert image files through Hop's converter",
                schema: object(["paths": ["type": "array", "items": ["type": "string"], "description": "Image paths"],
                                "format": stringProp("png|jpeg|tiff (default png)")], ["paths"]),
                map: { args in
                    guard let paths = args["paths"] as? [String], !paths.isEmpty else { return nil }
                    var out = ["convert", "image"] + paths
                    if let format = str(args, "format") { out += ["--format", format] }
                    return out
                }),
        MCPTool(name: "hop_secret_set", description: "Store a secret in the login keychain through Hop",
                schema: object(["name": stringProp("Key name"), "value": stringProp("Secret value"),
                                "lifetimeHours": ["type": "number", "description": "Optional expiry in hours"]],
                               ["name", "value"]),
                map: { args in
                    guard let name = str(args, "name"), let value = str(args, "value") else { return nil }
                    var out = ["secret", "set", name, "--value", value]
                    if let hours = args["lifetimeHours"] as? Double { out += ["--lifetime", String(hours)] }
                    return out
                }),
        MCPTool(name: "hop_secret_list", description: "List stored secret names — never values",
                schema: object([:]), map: { _ in ["secret", "list"] }),
        MCPTool(name: "hop_secret_delete", description: "Delete a secret by name",
                schema: object(["name": stringProp("Key name")], ["name"]),
                map: { args in str(args, "name").map { ["secret", "delete", $0] } }),
        MCPTool(name: "hop_secret_get", description: "Fetch a secret value. First use per session prompts the user in Hop; denial and timeout are sticky for the session.",
                schema: object(["name": stringProp("Key name")], ["name"]),
                map: { args in str(args, "name").map { ["secret", "get", $0, "--session", mcpSessionID] } }),
    ]
}

/// Runs one verb through the protocol exactly as the CLI would, and returns
/// the result object. secret.get retries through the approval window: the
/// first answer is approval_required while the user reads the prompt, and
/// the grant — or the denial — is visible within the timeout either way.
func mcpPerform(_ positional: [String], directory: URL) -> [String: Any] {
    guard let command = try? HopctlCommand.command(arguments: positional) ?? nil else {
        return ["error": ["code": "invalid_invocation", "detail": "tool arguments did not map to a valid hopctl verb"]]
    }
    func attempt() -> (id: UUID, result: [String: Any]?) {
        let id = UUID()
        guard let data = try? AgentRequestBuilder.build(command: command, id: id),
              let _ = try? writeRequest(data, id: id, directory: directory) else { return (id, nil) }
        return (id, awaitResult(id: id, directory: directory, timeout: 15))
    }
    var (id, result) = attempt()
    if (command["do"] as? String) == "secret.get",
       (result?["code"] as? String) == "approval_required" {
        // The user has 60 seconds; poll politely until the answer changes.
        let deadline = Date().addingTimeInterval(70)
        while Date() < deadline {
            Thread.sleep(forTimeInterval: 2)
            (id, result) = attempt()
            if (result?["code"] as? String) != "approval_required" { break }
        }
    }
    var outcome: [String: Any] = result ?? ["status": "unanswered", "code": "result_timeout"]
    outcome["requestId"] = id.uuidString.lowercased()
    // secret.get surfaces its value as the single entityID — lift it into a
    // named field so the tool result reads cleanly, then drop the raw list
    // so nothing downstream treats the value as an identifier.
    if (command["do"] as? String) == "secret.get",
       let ids = outcome["entityIDs"] as? [String], let value = ids.first, !ids.isEmpty,
       (outcome["status"] as? String) == "applied" {
        outcome["value"] = value
        outcome["entityIDs"] = []
    }
    return outcome
}

func runMCPServer(directory: URL) -> Never {
    let tools = mcpTools()
    func reply(_ object: [String: Any]) {
        if let data = try? JSONSerialization.data(withJSONObject: object),
           let line = String(data: data, encoding: .utf8) {
            FileHandle.standardOutput.write(Data((line + "\n").utf8))
        }
    }
    func result(id: Any?, _ payload: [String: Any]) {
        reply(["jsonrpc": "2.0", "id": id ?? NSNull(), "result": payload])
    }
    func error(id: Any?, code: Int, message: String) {
        reply(["jsonrpc": "2.0", "id": id ?? NSNull(), "error": ["code": code, "message": message]])
    }

    while let line = readLine(strippingNewline: true) {
        guard !line.isEmpty,
              let data = line.data(using: .utf8),
              let message = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let method = message["method"] as? String else { continue }
        let id = message["id"]
        switch method {
        case "initialize":
            result(id: id, [
                "protocolVersion": "2024-11-05",
                "serverInfo": ["name": "hop", "version": "1"],
                "capabilities": ["tools": [:]],
            ])
        case "notifications/initialized", "initialized":
            break
        case "ping":
            result(id: id, [:])
        case "tools/list":
            let list: [[String: Any]] = tools.map {
                ["name": $0.name, "description": $0.description, "inputSchema": $0.schema]
            }
            result(id: id, ["tools": list])
        case "tools/call":
            guard let params = message["params"] as? [String: Any],
                  let name = params["name"] as? String,
                  let tool = tools.first(where: { $0.name == name }) else {
                error(id: id, code: -32602, message: "unknown tool")
                continue
            }
            let arguments = params["arguments"] as? [String: Any] ?? [:]
            guard let positional = tool.map(arguments) else {
                result(id: id, ["content": [["type": "text", "text": "invalid arguments for \(name)"]], "isError": true])
                continue
            }
            let outcome = mcpPerform(positional, directory: directory)
            let text: String
            if let data = try? JSONSerialization.data(withJSONObject: outcome, options: [.sortedKeys]),
               let encoded = String(data: data, encoding: .utf8) {
                text = encoded
            } else { text = "{\"error\":\"encoding\"}" }
            let failed = (outcome["status"] as? String).map { !["applied", "no_change"].contains($0) } ?? true
            result(id: id, ["content": [["type": "text", "text": text]], "isError": failed])
        default:
            if id != nil { error(id: id, code: -32601, message: "method not supported: \(method)") }
        }
    }
    exit(0)
}
