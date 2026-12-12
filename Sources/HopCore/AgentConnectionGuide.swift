import Foundation

/// The programs an AI agent runs in, and the exact text that connects each of
/// them to `hopctl mcp` over stdio. Hop connects to the program, not to a
/// model: the model is picked inside the program.
/// SPEC: docs/spec.md — "Agent bridge" (the automation settings page).
public enum AgentClient: String, CaseIterable, Identifiable, Sendable {
    case amp, antigravityCLI, claudeCode, claudeDesktop, cline, codex, copilotCLI
    case cursor, geminiCLI, goose, jetBrains, kiro, lmStudio, openCode, qwenCode
    case rooCode, vsCode, warp, windsurf, zed
    case other

    public var id: String { rawValue }

    public var displayName: String? {
        switch self {
        case .amp: return "Amp"
        case .antigravityCLI: return "Antigravity CLI"
        case .claudeCode: return "Claude Code"
        case .claudeDesktop: return "Claude Desktop"
        case .cline: return "Cline"
        case .codex: return "Codex"
        case .copilotCLI: return "GitHub Copilot CLI"
        case .cursor: return "Cursor"
        case .geminiCLI: return "Gemini CLI"
        case .goose: return "Goose"
        case .jetBrains: return "JetBrains AI Assistant"
        case .kiro: return "Kiro"
        case .lmStudio: return "LM Studio"
        case .openCode: return "OpenCode"
        case .qwenCode: return "Qwen Code"
        case .rooCode: return "Roo Code"
        case .vsCode: return "VS Code"
        case .warp: return "Warp"
        case .windsurf: return "Windsurf"
        case .zed: return "Zed"
        case .other: return nil
        }
    }
}

public struct AgentConnection: Equatable, Sendable {
    public enum Placement: Equatable, Sendable {
        case terminal
        case file(String)
        case menu(String)
        case generic
    }

    public let placement: Placement
    public let text: String
    /// A terminal command that lists the connected servers, where the
    /// program's own documentation names one.
    public let verifyCommand: String?
}

public enum AgentConnectionGuide {
    public static func connection(for client: AgentClient, hopctlPath: String) -> AgentConnection {
        let path = shellQuote(hopctlPath)
        func command(_ line: String, verify: String? = nil) -> AgentConnection {
            AgentConnection(placement: .terminal, text: line, verifyCommand: verify)
        }
        func block(_ topKey: String, extra: [String: Any] = [:], placement: AgentConnection.Placement) -> AgentConnection {
            var server: [String: Any] = ["command": hopctlPath, "args": ["mcp"]]
            for (key, value) in extra { server[key] = value }
            return AgentConnection(placement: placement, text: json([topKey: ["hop": server]]), verifyCommand: nil)
        }

        switch client {
        case .claudeCode:
            return command("claude mcp add --scope user hop -- \(path) mcp", verify: "claude mcp list")
        case .codex:
            return command("codex mcp add hop -- \(path) mcp", verify: "codex mcp list")
        case .geminiCLI:
            return command("gemini mcp add --scope user hop \(path) mcp", verify: "gemini mcp list")
        case .antigravityCLI:
            return command("agy mcp add hop -- \(path) mcp", verify: "agy mcp list")
        case .qwenCode:
            return command("qwen mcp add hop \(path) mcp", verify: "qwen mcp list")
        case .copilotCLI:
            return command("copilot mcp add hop -- \(path) mcp", verify: "copilot mcp list")
        case .amp:
            return command("amp mcp add hop -- \(path) mcp")
        case .openCode:
            return command("opencode mcp add hop --global -- \(path) mcp", verify: "opencode mcp list")
        case .goose:
            return AgentConnection(placement: .file("~/.config/goose/config.yaml"),
                                   text: gooseBlock(hopctlPath: hopctlPath), verifyCommand: nil)
        case .cursor:
            return block("mcpServers", placement: .file("~/.cursor/mcp.json"))
        case .claudeDesktop:
            return block("mcpServers", placement: .file("~/Library/Application Support/Claude/claude_desktop_config.json"))
        case .kiro:
            return block("mcpServers", placement: .file("~/.kiro/settings/mcp.json"))
        case .windsurf:
            return block("mcpServers", placement: .menu("Cascade \u{2192} MCP \u{2192} Open MCP config file"))
        case .vsCode:
            return block("servers", extra: ["type": "stdio"],
                         placement: .menu("Command Palette \u{2192} MCP: Open User Configuration"))
        case .zed:
            return block("context_servers", extra: ["env": [String: String]()],
                         placement: .menu("Command Palette \u{2192} zed: open settings"))
        case .lmStudio:
            return block("mcpServers", placement: .menu("Program \u{2192} Install \u{2192} Edit mcp.json"))
        case .cline:
            return block("mcpServers", placement: .menu("MCP Servers \u{2192} Configure \u{2192} Configure MCP Servers"))
        case .rooCode:
            return block("mcpServers", placement: .menu("MCP \u{2192} Edit Global MCP"))
        case .warp:
            return block("mcpServers", placement: .menu("Settings \u{2192} Agents \u{2192} MCP servers \u{2192} Add"))
        case .jetBrains:
            return block("mcpServers", placement: .menu(
                "Settings \u{2192} Tools \u{2192} AI Assistant \u{2192} Model Context Protocol (MCP) \u{2192} Add \u{2192} STDIO"))
        case .other:
            return block("mcpServers", placement: .generic)
        }
    }

    /// Single-quoted for a POSIX shell; an embedded quote closes, escapes and
    /// reopens the quoting.
    public static func shellQuote(_ value: String) -> String {
        "'" + value.replacingOccurrences(of: "'", with: "'\\''") + "'"
    }

    public static func linkCommand(hopctlPath: String) -> String {
        "mkdir -p ~/.local/bin && ln -sf \(shellQuote(hopctlPath)) ~/.local/bin/hopctl"
    }

    public static let pathCommand = #"echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc"#

    private static func json(_ object: Any) -> String {
        let options: JSONSerialization.WritingOptions = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        guard let data = try? JSONSerialization.data(withJSONObject: object, options: options) else { return "" }
        return String(decoding: data, as: UTF8.self)
    }

    /// Goose's config is YAML, which accepts JSON's double-quoted scalars, so
    /// the path is escaped by the same serializer as everywhere else.
    private static func gooseBlock(hopctlPath: String) -> String {
        let options: JSONSerialization.WritingOptions = [.fragmentsAllowed, .withoutEscapingSlashes]
        let quoted = (try? JSONSerialization.data(withJSONObject: hopctlPath, options: options))
            .map { String(decoding: $0, as: UTF8.self) } ?? "\"\""
        return """
        extensions:
          hop:
            name: hop
            type: stdio
            cmd: \(quoted)
            args: ["mcp"]
            enabled: true
            timeout: 300
        """
    }
}
