import Foundation

/// The main-actor object an app model owns to drive registration and lifecycle transitions.
@MainActor
public final class ToolHost: Sendable {
    public let registry: ToolRegistry

    public init(registry: ToolRegistry = ToolRegistry()) {
        self.registry = registry
    }

    public func register(_ provider: any ToolProvider) async throws {
        try await registry.register(provider)
    }

    public func enableTool(_ id: String) async throws {
        try await registry.setEnabled(id, true)
        try await registry.activate(id)
    }

    public func disableTool(_ id: String) async throws {
        try await registry.setEnabled(id, false)
    }

    public func activateEnabledTools() async throws {
        for id in await registry.enabledSet.sorted() {
            try await registry.activate(id)
        }
    }

    public func deactivateAllTools() async throws {
        var firstError: Error?
        for id in await registry.activeToolIDs {
            do {
                try await registry.deactivate(id)
            } catch {
                if firstError == nil { firstError = error }
            }
        }
        if let firstError { throw firstError }
    }

    public func panelDescription(for id: String) async throws -> ToolPanelDescription? {
        try await registry.panelDescription(for: id)
    }

    public func settingsDescription(for id: String) async throws -> ToolSettingsDescription? {
        try await registry.settingsDescription(for: id)
    }

    public func handleAgentVerb(_ id: String, verb: AgentVerb, args: AgentArguments) async throws -> AgentResult {
        try await registry.handleAgentVerb(id, verb: verb, args: args)
    }
}
