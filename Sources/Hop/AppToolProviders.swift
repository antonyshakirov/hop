import Foundation
import HopCore
import HopToolKit

/// The tool id a module's tool carries: `hop.tool.<module>`.
/// One name for the whole registry, so the registry, the agent bridge and
/// the module catalog speak about a tool the same way.
enum ToolID {
    static func forModule(_ module: String) -> String { "hop.tool.\(module)" }
}

/// The modules the app drives through the tool registry, in the order the
/// catalog lists them. The registry is additive: every module here still
/// belongs to the app model, and the tool wraps it rather than replacing it.
enum AppToolModules {
    /// The modules with an agent verb surface of their own.
    static let agentControllable = ["timer", "todos", "tracker", "prompter", "convert"]
    /// The modules that only show themselves: a panel row and a settings row.
    static let passive = [
        "awake", "clipboard", "color", "ocr", "shot", "annotate",
        "archive", "keyboard", "vpn", "network", "uninstall",
        "system", "speedtest", "torrent", "sound", "windows",
    ]
    /// Every module the app registers a tool for.
    static var all: [String] { agentControllable + passive }
}

/// A module with no verb surface of its own: it shows a panel and nothing
/// else. The tool exists so the registry knows the module is there and can
/// be switched on and off with it.
@MainActor
final class PassiveToolProvider: ToolProvider, @unchecked Sendable {
    let manifest: ToolManifest

    init(moduleID: String) {
        self.manifest = ToolManifest(
            id: ToolID.forModule(moduleID),
            version: "1.0.0",
            apiVersion: 1,
            capabilities: [.uiPanel],
            entry: moduleID,
            kind: .swift
        )
    }

    func panelDescription() -> ToolPanelDescription? {
        ToolPanelDescription(nodes: [
            ToolNode(type: .text, text: manifest.entry, style: "title")
        ])
    }

    func settingsDescription() -> ToolSettingsDescription? { nil }
    func activate() async throws { }
    func deactivate() async throws { }

    func handleAgentVerb(_ verb: AgentVerb, args: AgentArguments) async throws -> AgentResult {
        throw ToolError.unknownVerb(verb.name)
    }

    func permissionsNeeded() -> Set<ModulePermission> {
        ModuleCatalogMeta.permissions(for: manifest.entry)
    }
}

/// The timer as a tool: the countdown and the stopwatch behind one manifest.
@MainActor
final class TimerToolProvider: ToolProvider, @unchecked Sendable {
    let manifest: ToolManifest
    private let engine: TimerEngine

    init(engine: TimerEngine) {
        self.engine = engine
        self.manifest = ToolManifest(
            id: ToolID.forModule("timer"),
            version: "1.0.0",
            apiVersion: 1,
            capabilities: [.timerControl, .timerRead, .uiPanel],
            entry: "timer",
            kind: .swift
        )
    }

    func panelDescription() -> ToolPanelDescription? {
        ToolPanelDescription(nodes: [
            ToolNode(type: .text, text: "Timer", style: "title"),
            ToolNode(type: .text, text: "Countdown timer with stopwatch mode", style: "body")
        ])
    }

    func settingsDescription() -> ToolSettingsDescription? {
        ToolSettingsDescription(nodes: [
            ToolNode(type: .text, text: "Timer Settings", style: "title"),
            ToolNode(type: .text, text: "Configure timer behavior and notifications", style: "body")
        ])
    }

    /// The engine is always running — it is an ObservableObject the panel
    /// watches — so there is nothing to switch on here.
    func activate() async throws { }

    /// Leaving the timer behind puts it back to zero, the way the panel's
    /// own reset does.
    func deactivate() async throws {
        engine.reset()
    }

    func handleAgentVerb(_ verb: AgentVerb, args: AgentArguments) async throws -> AgentResult {
        // The agent bridge still drives the timer by itself; the tool carries
        // the module's identity, not a second set of timer commands.
        throw ToolError.unknownVerb(verb.name)
    }

    func permissionsNeeded() -> Set<ModulePermission> { [] }
}

/// The to-do list as a tool.
@MainActor
final class TodosToolProvider: ToolProvider, @unchecked Sendable {
    let manifest: ToolManifest
    private let controller: TodosController

    init(controller: TodosController) {
        self.controller = controller
        self.manifest = ToolManifest(
            id: ToolID.forModule("todos"),
            version: "1.0.0",
            apiVersion: 1,
            capabilities: [.uiPanel, .fileRead, .fileWrite],
            entry: "todos",
            kind: .swift
        )
    }

    func panelDescription() -> ToolPanelDescription? {
        ToolPanelDescription(nodes: [
            ToolNode(type: .text, text: "Todos", style: "title"),
            ToolNode(type: .text, text: "To-do list with notes and reminders", style: "body")
        ])
    }

    func settingsDescription() -> ToolSettingsDescription? {
        ToolSettingsDescription(nodes: [
            ToolNode(type: .text, text: "Todos Settings", style: "title"),
            ToolNode(type: .text, text: "How many rows the list shows", style: "body")
        ])
    }

    func activate() async throws { }
    func deactivate() async throws { }

    func handleAgentVerb(_ verb: AgentVerb, args: AgentArguments) async throws -> AgentResult {
        throw ToolError.unknownVerb(verb.name)
    }

    func permissionsNeeded() -> Set<ModulePermission> { [] }
}

/// The tracker as a tool: the tasks and the stretches of time they take.
@MainActor
final class TrackerToolProvider: ToolProvider, @unchecked Sendable {
    let manifest: ToolManifest
    private let controller: TrackerController

    init(controller: TrackerController) {
        self.controller = controller
        self.manifest = ToolManifest(
            id: ToolID.forModule("tracker"),
            version: "1.0.0",
            apiVersion: 1,
            capabilities: [.uiPanel, .fileRead, .fileWrite],
            entry: "tracker",
            kind: .swift
        )
    }

    func panelDescription() -> ToolPanelDescription? {
        ToolPanelDescription(nodes: [
            ToolNode(type: .text, text: "Tracker", style: "title"),
            ToolNode(type: .text, text: "Time tracker for the work you do", style: "body")
        ])
    }

    func settingsDescription() -> ToolSettingsDescription? {
        ToolSettingsDescription(nodes: [
            ToolNode(type: .text, text: "Tracker Settings", style: "title"),
            ToolNode(type: .text, text: "How many rows the list shows", style: "body")
        ])
    }

    func activate() async throws { }
    func deactivate() async throws { }

    func handleAgentVerb(_ verb: AgentVerb, args: AgentArguments) async throws -> AgentResult {
        throw ToolError.unknownVerb(verb.name)
    }

    func permissionsNeeded() -> Set<ModulePermission> { [] }
}

/// The prompter as a tool: the scripts and the panel that reads them.
@MainActor
final class PrompterToolProvider: ToolProvider, @unchecked Sendable {
    let manifest: ToolManifest
    private let controller: PrompterController

    init(controller: PrompterController) {
        self.controller = controller
        self.manifest = ToolManifest(
            id: ToolID.forModule(PrompterController.moduleID),
            version: "1.0.0",
            apiVersion: 1,
            capabilities: [.uiPanel, .fileRead, .fileWrite],
            entry: PrompterController.moduleID,
            kind: .swift
        )
    }

    func panelDescription() -> ToolPanelDescription? {
        ToolPanelDescription(nodes: [
            ToolNode(type: .text, text: "Prompter", style: "title"),
            ToolNode(type: .text, text: "Teleprompter with your own scripts", style: "body")
        ])
    }

    func settingsDescription() -> ToolSettingsDescription? {
        ToolSettingsDescription(nodes: [
            ToolNode(type: .text, text: "Prompter Settings", style: "title"),
            ToolNode(type: .text, text: "Appearance, speed and the script library", style: "body")
        ])
    }

    func activate() async throws { }
    func deactivate() async throws { }

    func handleAgentVerb(_ verb: AgentVerb, args: AgentArguments) async throws -> AgentResult {
        throw ToolError.unknownVerb(verb.name)
    }

    func permissionsNeeded() -> Set<ModulePermission> { [] }
}

/// The converter as a tool: the same pipeline the window drives, under the
/// module's own name.
@MainActor
final class ConvertToolProvider: ToolProvider, @unchecked Sendable {
    let manifest: ToolManifest
    private let converter: FileConverter

    init(converter: FileConverter) {
        self.converter = converter
        self.manifest = ToolManifest(
            id: ToolID.forModule("convert"),
            version: "1.0.0",
            apiVersion: 1,
            capabilities: [.uiPanel, .imageConvert, .fileRead, .fileWrite],
            entry: "convert",
            kind: .swift
        )
    }

    func panelDescription() -> ToolPanelDescription? {
        ToolPanelDescription(nodes: [
            ToolNode(type: .text, text: "Convert", style: "title"),
            ToolNode(type: .text, text: "Converts images and documents between formats", style: "body")
        ])
    }

    func settingsDescription() -> ToolSettingsDescription? {
        ToolSettingsDescription(nodes: [
            ToolNode(type: .text, text: "Convert Settings", style: "title"),
            ToolNode(type: .text, text: "Default format, scale and quality", style: "body")
        ])
    }

    /// The converter's own work is driven by the window; the tool only says
    /// the module is there.
    func activate() async throws { }
    func deactivate() async throws { }

    func handleAgentVerb(_ verb: AgentVerb, args: AgentArguments) async throws -> AgentResult {
        throw ToolError.unknownVerb(verb.name)
    }

    func permissionsNeeded() -> Set<ModulePermission> { [] }
}

/// The secret store as a tool: the names an agent can set, read and forget.
@MainActor
final class SecretToolProvider: ToolProvider, @unchecked Sendable {
    let manifest: ToolManifest
    private let store: SecretStore

    init(store: SecretStore = SecretStore()) {
        self.store = store
        self.manifest = ToolManifest(
            id: "hop.tool.secret",
            version: "1.0.0",
            apiVersion: 1,
            capabilities: [.fileRead, .fileWrite],
            entry: "secret",
            kind: .swift
        )
    }

    func panelDescription() -> ToolPanelDescription? {
        ToolPanelDescription(nodes: [
            ToolNode(type: .text, text: "Secrets", style: "title"),
            ToolNode(type: .text, text: "Named values an agent can fill in", style: "body")
        ])
    }

    func settingsDescription() -> ToolSettingsDescription? { nil }
    func activate() async throws { }
    func deactivate() async throws { }

    func handleAgentVerb(_ verb: AgentVerb, args: AgentArguments) async throws -> AgentResult {
        throw ToolError.unknownVerb(verb.name)
    }

    func permissionsNeeded() -> Set<ModulePermission> { [] }
}
