import Foundation

/// Model Context Protocol server logic for `hopctl mcp`: JSON-RPC 2.0, one
/// message per line. Pure apart from the injected bridge, so every reply is
/// testable; the executable only moves lines between stdio and `handle`.
public final class MCPServer {
    public static let fallbackProtocolVersion = "2025-06-18"
    public static let supportedProtocolVersions = ["2025-06-18", "2025-03-26", "2024-11-05"]

    private let bridge: AgentBridgeClient
    private let serverVersion: String

    public init(bridge: AgentBridgeClient, serverVersion: String = "dev") {
        self.bridge = bridge
        self.serverVersion = serverVersion
    }

    /// Reply line for one input line, or nil when the message needs no reply
    /// (a notification).
    public func handle(line: String) -> String? {
        guard let data = line.data(using: .utf8), let parsed = try? JSONSerialization.jsonObject(with: data) else {
            return Self.encode(Self.error(id: NSNull(), code: -32700, message: "Parse error"))
        }
        guard let message = parsed as? [String: Any], let method = message["method"] as? String else {
            return Self.encode(Self.error(id: Self.requestID(parsed), code: -32600, message: "Invalid Request"))
        }
        guard let id = message["id"], !(id is NSNull) else { return nil }
        guard Self.isRequestID(id) else {
            return Self.encode(Self.error(id: NSNull(), code: -32600, message: "Invalid Request"))
        }
        let params = message["params"]
        if let params, !(params is [String: Any]) {
            return Self.encode(Self.error(id: id, code: -32602, message: "params must be an object"))
        }
        let object = params as? [String: Any] ?? [:]

        switch method {
        case "initialize":
            let requested = object["protocolVersion"] as? String ?? ""
            let version = Self.supportedProtocolVersions.contains(requested) ? requested : Self.fallbackProtocolVersion
            return Self.encode(Self.result(id: id, [
                "protocolVersion": version,
                "capabilities": ["tools": ["listChanged": false]],
                "serverInfo": ["name": "hop", "version": serverVersion],
            ]))
        case "ping":
            return Self.encode(Self.result(id: id, [:]))
        case "tools/list":
            return Self.encode(Self.result(id: id, ["tools": MCPTool.all.map { $0.listing }]))
        case "tools/call":
            return Self.encode(call(id: id, params: object))
        default:
            return Self.encode(Self.error(id: id, code: -32601, message: "Method not found: \(method)"))
        }
    }

    private func call(id: Any, params: [String: Any]) -> [String: Any] {
        guard let name = params["name"] as? String, let tool = MCPTool.all.first(where: { $0.name == name }) else {
            return Self.error(id: id, code: -32602, message: "Unknown tool: \(params["name"] as? String ?? "(missing name)")")
        }
        if let raw = params["arguments"], !(raw is [String: Any]) {
            return Self.error(id: id, code: -32602, message: "arguments must be an object")
        }
        let arguments = params["arguments"] as? [String: Any] ?? [:]
        let outcome: [String: Any]
        do {
            switch try tool.plan(arguments) {
            case .state: outcome = bridge.state()
            case .capabilities: outcome = bridge.capabilities()
            case .command(let command, let validateOnly): outcome = bridge.perform(command: command, validateOnly: validateOnly)
            }
        } catch let failure as MCPArgumentError {
            return Self.error(id: id, code: -32602, message: "\(tool.name): \(failure.message)")
        } catch {
            return Self.error(id: id, code: -32603, message: "\(error)")
        }
        let text = Self.pretty(outcome)
        return Self.result(id: id, [
            "content": [["type": "text", "text": text]],
            "isError": (outcome["ok"] as? Bool) != true,
        ])
    }

    static func result(id: Any, _ result: [String: Any]) -> [String: Any] {
        ["jsonrpc": "2.0", "id": id, "result": result]
    }

    static func error(id: Any, code: Int, message: String) -> [String: Any] {
        ["jsonrpc": "2.0", "id": id, "error": ["code": code, "message": message]]
    }

    /// JSON-RPC ids are strings or numbers; JSONSerialization hands `true`
    /// back as an NSNumber, so booleans are ruled out by type.
    private static func isRequestID(_ value: Any) -> Bool {
        value is String || (value is NSNumber && !MCPTool.isBoolean(value))
    }

    private static func requestID(_ value: Any) -> Any {
        if let object = value as? [String: Any], let id = object["id"], isRequestID(id) { return id }
        return NSNull()
    }

    static func encode(_ object: [String: Any]) -> String {
        let data = (try? JSONSerialization.data(withJSONObject: object, options: [.sortedKeys, .withoutEscapingSlashes])) ?? Data()
        return String(decoding: data, as: UTF8.self)
    }

    static func pretty(_ object: [String: Any]) -> String {
        let data = (try? JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes])) ?? Data()
        return String(decoding: data, as: UTF8.self)
    }
}

struct MCPArgumentError: Error { let message: String }

enum MCPPlan {
    case state
    case capabilities
    case command([String: Any], validateOnly: Bool)
}

/// One MCP tool: the schema the agent reads and the mapping from its arguments
/// to a protocol-2 command. Verbs are exactly the ones `AgentRequestV2.parse`
/// accepts; the app's parser stays the authority on field values.
struct MCPTool {
    let name: String
    let description: String
    let properties: [String: [String: Any]]
    let required: [String]
    let readOnly: Bool
    let plan: ([String: Any]) throws -> MCPPlan

    var listing: [String: Any] {
        ["name": name, "description": description,
         "inputSchema": ["type": "object", "properties": properties, "required": required, "additionalProperties": false] as [String: Any],
         "annotations": ["readOnlyHint": readOnly]]
    }

    private static func strict(_ args: [String: Any], allowed: Set<String>) throws {
        if let extra = Set(args.keys).subtracting(allowed).sorted().first {
            throw MCPArgumentError(message: "unexpected argument \(extra)")
        }
    }

    private static func text(_ args: [String: Any], _ key: String, required: Bool = true) throws -> String? {
        guard let value = args[key] else {
            if required { throw MCPArgumentError(message: "\(key) is required") }
            return nil
        }
        guard let string = value as? String else { throw MCPArgumentError(message: "\(key) must be a string") }
        return string
    }

    static func isBoolean(_ value: Any) -> Bool {
        guard let number = value as? NSNumber else { return false }
        return CFGetTypeID(number) == CFBooleanGetTypeID()
    }

    private static func number(_ args: [String: Any], _ key: String) throws -> Double? {
        guard let value = args[key] else { return nil }
        guard let number = value as? NSNumber, !isBoolean(value), number.doubleValue.isFinite
        else { throw MCPArgumentError(message: "\(key) must be a number") }
        return number.doubleValue
    }

    private static func wholeNumber(_ args: [String: Any], _ key: String) throws -> Int? {
        guard let value = try number(args, key) else { return nil }
        guard value.rounded() == value, value >= 0, value <= 1_000_000 else {
            throw MCPArgumentError(message: "\(key) must be a whole number between 0 and 1000000")
        }
        return Int(value)
    }

    private static func fixed(_ verb: String, description: String, readOnly: Bool = false) -> MCPTool {
        MCPTool(name: "hop_" + verb.replacingOccurrences(of: ".", with: "_"), description: description,
                properties: [:], required: [], readOnly: readOnly) { args in
            try strict(args, allowed: [])
            return .command(["do": verb], validateOnly: false)
        }
    }

    private static let verbProperties: [String: [String: Any]] = [
        "verb": ["type": "string", "description": "Protocol verb such as audio.master.volume or prompter.play. hop_capabilities lists every verb the running app accepts."],
        "arguments": ["type": "object", "description": "Verb fields as a JSON object, for example {\"direction\":\"output\",\"value\":0.5}. Do not repeat the verb here."],
    ]

    private static func genericCommand(_ args: [String: Any]) throws -> [String: Any] {
        try strict(args, allowed: ["verb", "arguments"])
        guard let verb = try text(args, "verb"), verb.contains(".") else {
            throw MCPArgumentError(message: "verb must look like timer.start")
        }
        var command: [String: Any] = [:]
        if let raw = args["arguments"] {
            guard let fields = raw as? [String: Any] else { throw MCPArgumentError(message: "arguments must be an object") }
            if fields["do"] != nil { throw MCPArgumentError(message: "arguments must not contain do; pass the verb separately") }
            command = fields
        }
        command["do"] = verb
        return command
    }

    static let all: [MCPTool] = [
        MCPTool(name: "hop_state", description: "Read Hop's current state: timer, stopwatch, to-dos, time tracker, keep-awake, audio and permission status. Call this first to learn to-do ids and to confirm an effect.",
                properties: [:], required: [], readOnly: true) { args in
            try strict(args, allowed: [])
            return .state
        },
        MCPTool(name: "hop_capabilities", description: "Read what the running Hop app accepts: protocol version, every verb and its fields. Use it before hop_do.",
                properties: [:], required: [], readOnly: true) { args in
            try strict(args, allowed: [])
            return .capabilities
        },
        MCPTool(name: "hop_timer_start",
                description: "Start a countdown timer. Give minutes, seconds or both; the total must be 1 second to 24 hours.",
                properties: ["minutes": ["type": "integer", "minimum": 0, "description": "Whole minutes."],
                             "seconds": ["type": "integer", "minimum": 0, "description": "Whole seconds, added to minutes."]],
                required: [], readOnly: false) { args in
            try strict(args, allowed: ["minutes", "seconds"])
            let minutes = try wholeNumber(args, "minutes"), seconds = try wholeNumber(args, "seconds")
            guard minutes != nil || seconds != nil else { throw MCPArgumentError(message: "give minutes or seconds") }
            return .command(["do": "timer.start", "seconds": (minutes ?? 0) * 60 + (seconds ?? 0)], validateOnly: false)
        },
        fixed("timer.pause", description: "Pause the running countdown timer."),
        fixed("timer.reset", description: "Reset the countdown timer to its idle state."),
        fixed("stopwatch.start", description: "Start the stopwatch."),
        fixed("stopwatch.stop", description: "Stop the stopwatch."),
        MCPTool(name: "hop_todo_add", description: "Add a to-do to Hop's task list.",
                properties: ["text": ["type": "string", "description": "Task text, up to 500 characters."],
                             "note": ["type": "string", "description": "Optional longer note."],
                             "important": ["type": "boolean", "description": "Mark the task as important."]],
                required: ["text"], readOnly: false) { args in
            try strict(args, allowed: ["text", "note", "important"])
            var command: [String: Any] = ["do": "todo.add", "text": try text(args, "text") as Any]
            if let note = try text(args, "note", required: false) { command["note"] = note }
            if let important = args["important"] {
                guard isBoolean(important) else { throw MCPArgumentError(message: "important must be a boolean") }
                command["important"] = important
            }
            return .command(command, validateOnly: false)
        },
        idTool("hop_todo_complete", verb: "todo.complete", description: "Mark a to-do as done. The id comes from hop_state."),
        idTool("hop_todo_delete", verb: "todo.delete", description: "Delete a to-do. The id comes from hop_state."),
        MCPTool(name: "hop_tracker_start", description: "Start time tracking on a task.",
                properties: ["task": ["type": "string", "description": "Name of the task to track."]],
                required: ["task"], readOnly: false) { args in
            try strict(args, allowed: ["task"])
            return .command(["do": "tracker.start", "task": try text(args, "task") as Any], validateOnly: false)
        },
        fixed("tracker.stop", description: "Stop the running time-tracking session."),
        MCPTool(name: "hop_convert_image",
                description: "Convert image files with Hop's converter. Output files are written next to each source unless out is given. Relative paths resolve against this server's working directory.",
                properties: ["paths": ["type": "array", "items": ["type": "string"], "minItems": 1, "maxItems": 20, "description": "Image file paths to convert."],
                             "format": ["type": "string", "enum": ["png", "jpeg", "heic"], "description": "Target format, default png."],
                             "scale": ["type": "number", "minimum": 0.05, "maximum": 1.0, "description": "Size factor, default 1.0."],
                             "quality": ["type": "number", "minimum": 0.1, "maximum": 1.0, "description": "Encoder quality for jpeg and heic, default 0.85."],
                             "out": ["type": "string", "description": "Directory for the converted files."]],
                required: ["paths"], readOnly: false) { args in
            try strict(args, allowed: ["paths", "format", "scale", "quality", "out"])
            guard let raw = args["paths"] as? [Any], raw.allSatisfy({ $0 is String }), !raw.isEmpty
            else { throw MCPArgumentError(message: "paths must be a non-empty array of strings") }
            var command: [String: Any] = ["do": "convert.image", "paths": raw.map { HopctlCommand.absolutePath($0 as! String) }]
            if let format = try text(args, "format", required: false) { command["format"] = format }
            if let scale = try number(args, "scale") { command["scale"] = scale }
            if let quality = try number(args, "quality") { command["quality"] = quality }
            if let out = try text(args, "out", required: false) { command["out"] = HopctlCommand.absolutePath(out) }
            return .command(command, validateOnly: false)
        },
        MCPTool(name: "hop_do",
                description: "Run any protocol verb that has no dedicated tool, such as audio volume, mute, device and mixer changes or prompter actions. Check hop_capabilities for the verbs and fields, and use hop_validate first when unsure.",
                properties: verbProperties, required: ["verb"], readOnly: false) { args in
            .command(try genericCommand(args), validateOnly: false)
        },
        MCPTool(name: "hop_validate",
                description: "Dry run: check a command with the app's own parser and write nothing. Same arguments as hop_do.",
                properties: verbProperties, required: ["verb"], readOnly: true) { args in
            .command(try genericCommand(args), validateOnly: true)
        },
    ]

    private static func idTool(_ name: String, verb: String, description: String) -> MCPTool {
        MCPTool(name: name, description: description,
                properties: ["id": ["type": "string", "description": "To-do UUID, lowercase, from hop_state."]],
                required: ["id"], readOnly: false) { args in
            try strict(args, allowed: ["id"])
            guard let id = try text(args, "id"), UUID(uuidString: id) != nil else { throw MCPArgumentError(message: "id must be a UUID") }
            return .command(["do": verb, "id": id.lowercased()], validateOnly: false)
        }
    }
}
