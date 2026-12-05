import Foundation

/// Builds protocol-2 request files the way a client agent is expected to write
/// them: one command, a fresh UUID, a lifetime inside the 600-second ceiling,
/// and the `client_agent_attestation` confirmation the trust model asks of a
/// customer-approved desktop client — which is exactly what `hopctl` is. The
/// builder is the CLI's only correctness surface: what it emits must round-trip
/// through `AgentRequestV2.parse` unchanged, and the tests pin that.
public enum AgentRequestBuilder {
    public enum BuildError: Error, Equatable {
        case unknownVerb(String)
        case missingField(String)
        case invalidField(String)
    }

    /// Builds the request data for a command object already shaped like the
    /// schema's `command` value: `["do": verb, ...]`. The verb's own fields are
    /// validated by round-tripping through the authoritative parser, so a
    /// client-side mistake is reported before anything is written.
    public static func build(command: [String: Any], id: UUID = UUID(), now: Date = Date(),
                             lifetime: TimeInterval = 60) throws -> Data {
        guard command["do"] is String else { throw BuildError.missingField("do") }
        let iso = ISO8601DateFormatter()
        let root: [String: Any] = [
            "schemaVersion": 2,
            "id": id.uuidString.lowercased(),
            "createdAt": iso.string(from: now),
            "expiresAt": iso.string(from: now.addingTimeInterval(lifetime)),
            "confirmation": ["method": "client_agent_attestation", "confirmedAt": iso.string(from: now)],
            "command": command,
        ]
        let data = try JSONSerialization.data(withJSONObject: root, options: [.sortedKeys])
        // The parse is the proof: a request the app would reject never leaves
        // the client, and the error code is the app's own.
        _ = try AgentRequestV2.parse(data, now: now.addingTimeInterval(0.5))
        return data
    }
}

/// One CLI invocation reduced to the command it wants the app to perform, with
/// the sugar verbs expanded to the same command shape the generic `do` verb
/// takes. Pure and fully testable; the executable only wires it to the file
/// system. Values of the generic form are typed the way JSON expects: `true`
/// and `false` are booleans, numerals are numbers, everything else is a string.
public enum HopctlCommand {
    public enum ParseError: Error, Equatable, CustomStringConvertible {
        case noVerb
        case unknownVerb(String)
        case badArguments(String)

        public var description: String {
            switch self {
            case .noVerb: return "no verb: hopctl <timer|stopwatch|todo|tracker|do|state|capabilities|validate> …"
            case .unknownVerb(let verb): return "unknown verb: \(verb)"
            case .badArguments(let why): return why
            }
        }
    }

    /// The command object for the schema's `command` key, or nil for the
    /// read-only verbs (state, capabilities) that write no request at all.
    public static func command(arguments: [String]) throws -> [String: Any]? {
        guard let head = arguments.first else { throw ParseError.noVerb }
        let rest = Array(arguments.dropFirst())
        switch head {
        case "state", "capabilities":
            return nil
        case "timer":
            guard let sub = rest.first else { throw ParseError.badArguments("timer wants start <seconds>|pause|reset") }
            switch sub {
            case "start":
                guard let seconds = rest.dropFirst().first.flatMap(Int.init), seconds >= 1, seconds <= 86_400
                else { throw ParseError.badArguments("timer start wants seconds in 1...86400") }
                return ["do": "timer.start", "seconds": seconds]
            case "pause": return ["do": "timer.pause"]
            case "reset": return ["do": "timer.reset"]
            default: throw ParseError.badArguments("timer wants start <seconds>|pause|reset")
            }
        case "stopwatch":
            guard let sub = rest.first, ["start", "stop"].contains(sub) else { throw ParseError.badArguments("stopwatch wants start|stop") }
            return ["do": "stopwatch.\(sub)"]
        case "todo":
            guard let sub = rest.first else { throw ParseError.badArguments("todo wants add <text>|complete <id>|delete <id>") }
            switch sub {
            case "add":
                var text: String?
                var note: String?
                var important = false
                var index = 1
                while index < rest.count {
                    let arg = rest[index]
                    if arg == "--important" { important = true }
                    else if arg == "--note", index + 1 < rest.count { note = rest[index + 1]; index += 1 }
                    else if !arg.hasPrefix("--"), text == nil { text = arg }
                    else { throw ParseError.badArguments("todo add: unexpected \(arg)") }
                    index += 1
                }
                guard let text else { throw ParseError.badArguments("todo add wants the text") }
                var command: [String: Any] = ["do": "todo.add", "text": text]
                if let note { command["note"] = note }
                if important { command["important"] = true }
                return command
            case "complete", "delete":
                guard let id = rest.dropFirst().first, UUID(uuidString: id) != nil
                else { throw ParseError.badArguments("todo \(sub) wants the task UUID from hopctl state") }
                return ["do": "todo.\(sub)", "id": id.lowercased()]
            default: throw ParseError.badArguments("todo wants add <text>|complete <id>|delete <id>")
            }
        case "tracker":
            guard let sub = rest.first else { throw ParseError.badArguments("tracker wants start <task>|stop") }
            if sub == "stop" { return ["do": "tracker.stop"] }
            guard sub == "start", let task = rest.dropFirst().first, !task.isEmpty
            else { throw ParseError.badArguments("tracker start wants the task") }
            return ["do": "tracker.start", "task": task]
        case "prompter":
            guard let sub = rest.first else { throw ParseError.badArguments("prompter wants upsert|delete|show|play") }
            switch sub {
            case "play": return ["do": "prompter.play"]
            case "upsert":
                var title: String?
                var text = ""
                var file: String?
                var index = 1
                while index < rest.count {
                    let arg = rest[index]
                    if arg == "--file", index + 1 < rest.count { file = rest[index + 1]; index += 1 }
                    else if !arg.hasPrefix("--"), title == nil { title = arg }
                    else if !arg.hasPrefix("--"), text.isEmpty { text = arg }
                    else { throw ParseError.badArguments("prompter upsert: unexpected \(arg)") }
                    index += 1
                }
                guard let title else { throw ParseError.badArguments("prompter upsert wants a title") }
                if let file {
                    guard let contents = try? String(contentsOfFile: (file as NSString).expandingTildeInPath, encoding: .utf8)
                    else { throw ParseError.badArguments("prompter upsert: cannot read \(file)") }
                    text = contents
                }
                return ["do": "prompter.script.upsert", "title": title, "text": text]
            case "delete", "show":
                guard let title = rest.dropFirst().first, !title.isEmpty
                else { throw ParseError.badArguments("prompter \(sub) wants the title") }
                return ["do": "prompter.script.\(sub)", "title": title]
            default: throw ParseError.badArguments("prompter wants upsert|delete|show|play")
            }
        case "convert":
            // hopctl convert image <path…> [--format png] [--scale 1.0] [--quality 0.85] [--out dir]
            guard rest.first == "image" else { throw ParseError.badArguments("convert wants image <path…> — the one kind the agent surface covers") }
            var paths: [String] = []
            var format: String?
            var scale: String?
            var quality: String?
            var out: String?
            let tail = Array(rest.dropFirst())
            var cursor = 0
            while cursor < tail.count {
                let arg = tail[cursor]
                switch arg {
                case "--format" where cursor + 1 < tail.count: format = tail[cursor + 1]; cursor += 1
                case "--scale" where cursor + 1 < tail.count: scale = tail[cursor + 1]; cursor += 1
                case "--quality" where cursor + 1 < tail.count: quality = tail[cursor + 1]; cursor += 1
                case "--out" where cursor + 1 < tail.count: out = tail[cursor + 1]; cursor += 1
                case let flag where flag.hasPrefix("--"):
                    throw ParseError.badArguments("convert image: unknown flag \(flag)")
                default: paths.append((arg as NSString).expandingTildeInPath)
                }
                cursor += 1
            }
            guard !paths.isEmpty else { throw ParseError.badArguments("convert image wants at least one path") }
            var command: [String: Any] = ["do": "convert.image", "paths": paths]
            if let format { command["format"] = format }
            if let scale {
                guard let value = Double(scale) else { throw ParseError.badArguments("--scale wants a number") }
                command["scale"] = value
            }
            if let quality {
                guard let value = Double(quality) else { throw ParseError.badArguments("--quality wants a number") }
                command["quality"] = value
            }
            if let out { command["out"] = (out as NSString).expandingTildeInPath }
            return command
        case "qa":
            guard let sub = rest.first else { throw ParseError.badArguments("qa wants state|open|press <control>|drag <module> <tab> <index>|capture <path>") }
            switch sub {
            case "state": return ["do": "qa.state"]
            case "open": return ["do": "qa.open"]
            case "press":
                guard let control = rest.dropFirst().first, !control.isEmpty
                else { throw ParseError.badArguments("qa press wants the control id") }
                return ["do": "qa.press", "control": control]
            case "drag":
                let tail = Array(rest.dropFirst())
                guard tail.count == 3, let tab = Int(tail[1]), let index = Int(tail[2])
                else { throw ParseError.badArguments("qa drag wants <module> <tab> <index>") }
                return ["do": "qa.drag", "module": tail[0], "tab": tab, "index": index]
            case "capture":
                guard let path = rest.dropFirst().first, !path.isEmpty
                else { throw ParseError.badArguments("qa capture wants the output path") }
                return ["do": "qa.capture", "path": (path as NSString).expandingTildeInPath]
            default: throw ParseError.badArguments("qa wants state|open|press|drag|capture")
            }
        case "secret":
            guard let sub = rest.first else { throw ParseError.badArguments("secret wants set|get|list|delete") }
            switch sub {
            case "set":
                // hopctl secret set <name> [--lifetime hours] [--value v]
                // The value should come on stdin rather than argv — anything
                // in argv is visible to every process on the machine.
                var name: String?
                var lifetime: String?
                var value: String?
                var index = 1
                while index < rest.count {
                    let arg = rest[index]
                    if arg == "--lifetime", index + 1 < rest.count { lifetime = rest[index + 1]; index += 1 }
                    else if arg == "--value", index + 1 < rest.count { value = rest[index + 1]; index += 1 }
                    else if !arg.hasPrefix("--"), name == nil { name = arg }
                    else { throw ParseError.badArguments("secret set: unexpected \(arg)") }
                    index += 1
                }
                guard let name else { throw ParseError.badArguments("secret set wants a name") }
                var secretValue = value
                if secretValue == nil, let data = try? Data(contentsOf: URL(fileURLWithPath: "/dev/stdin")),
                   let text = String(data: data, encoding: .utf8) {
                    secretValue = text.trimmingCharacters(in: .newlines)
                }
                guard let secretValue, !secretValue.isEmpty
                else { throw ParseError.badArguments("secret set wants the value on stdin or --value") }
                var command: [String: Any] = ["do": "secret.set", "name": name, "value": secretValue]
                if let lifetime {
                    guard let hours = Double(lifetime) else { throw ParseError.badArguments("--lifetime wants hours") }
                    command["lifetimeHours"] = hours
                }
                return command
            case "list":
                return ["do": "secret.list"]
            case "delete":
                guard let name = rest.dropFirst().first, !name.isEmpty
                else { throw ParseError.badArguments("secret delete wants the name") }
                return ["do": "secret.delete", "name": name]
            case "get":
                var name: String?
                var session: String?
                var index = 1
                while index < rest.count {
                    let arg = rest[index]
                    if arg == "--session", index + 1 < rest.count { session = rest[index + 1]; index += 1 }
                    else if !arg.hasPrefix("--"), name == nil { name = arg }
                    else { throw ParseError.badArguments("secret get: unexpected \(arg)") }
                    index += 1
                }
                guard let name else { throw ParseError.badArguments("secret get wants a name") }
                var command: [String: Any] = ["do": "secret.get", "name": name]
                command["session"] = session ?? "cli"
                return command
            default: throw ParseError.badArguments("secret wants set|get|list|delete")
            }
        case "do":
            guard let verb = rest.first, verb.contains(".") else { throw ParseError.badArguments("do wants <verb> [key=value …]") }
            var command: [String: Any] = ["do": verb]
            for pair in rest.dropFirst() {
                guard let equal = pair.firstIndex(of: "=") else { throw ParseError.badArguments("do wants key=value pairs, got \(pair)") }
                let key = String(pair.prefix(upTo: equal))
                command[key] = typedValue(String(pair.suffix(from: pair.index(after: equal))))
            }
            return command
        default:
            throw ParseError.unknownVerb(head)
        }
    }

    /// JSON typing for the generic form: booleans and integers and doubles as
    /// numbers, anything else a string. Quoting in the shell decides nothing —
    /// a numeric string for a numeric schema field is rejected by validation,
    /// which is what `validate` is for.
    public static func typedValue(_ raw: String) -> Any {
        if raw == "true" { return true }
        if raw == "false" { return false }
        if let integer = Int(raw), String(integer) == raw { return integer }
        if let double = Double(raw), raw.contains("."), double.isFinite { return double }
        return raw
    }
}
