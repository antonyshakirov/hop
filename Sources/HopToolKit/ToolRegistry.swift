import Foundation
import HopCore

/// Whether one tool is doing work that must defer an app update relaunch.
public struct ToolSafety: Codable, Equatable, Sendable {
    public var blocksUpdate: Bool
    public var reason: String?

    public init(blocksUpdate: Bool = false, reason: String? = nil) {
        self.blocksUpdate = blocksUpdate
        self.reason = reason
    }
}

/// The concurrency boundary that owns tool registration, enablement, safety, and lifecycle state.
public actor ToolRegistry {
    private var providers: [String: any ToolProvider] = [:]
    private var activeTools: Set<String> = []
    private var activatingTools: Set<String> = []
    private var deactivatingTools: Set<String> = []
    private var safetyByTool: [String: ToolSafety] = [:]

    public private(set) var enabledSet: Set<String> = []

    public init() {}

    public func register(_ provider: any ToolProvider) throws {
        try provider.manifest.validate()
        let id = provider.manifest.id
        guard providers[id] == nil else { throw ToolError.duplicateTool(id) }
        providers[id] = provider
    }

    public func providerIDs() -> [String] {
        providers.keys.sorted()
    }

    public var activeToolIDs: [String] {
        activeTools.sorted()
    }

    public var hasActiveUpdateWork: Bool {
        safetyByTool.values.contains { $0.blocksUpdate }
    }

    public func setEnabled(_ id: String, _ enabled: Bool) async throws {
        guard providers[id] != nil else { throw ToolError.unknownTool(id) }
        if enabled {
            enabledSet.insert(id)
        } else {
            try await deactivate(id)
            enabledSet.remove(id)
        }
    }

    public func activate(_ id: String) async throws {
        guard let provider = providers[id] else { throw ToolError.unknownTool(id) }
        guard enabledSet.contains(id) else { throw ToolError.inactiveTool(id) }
        guard !activeTools.contains(id), !activatingTools.contains(id) else { return }
        activatingTools.insert(id)
        do {
            try await provider.activate()
            activatingTools.remove(id)
            activeTools.insert(id)
        } catch {
            activatingTools.remove(id)
            throw error
        }
    }

    public func deactivate(_ id: String) async throws {
        guard let provider = providers[id] else { throw ToolError.unknownTool(id) }
        guard activeTools.contains(id), !deactivatingTools.contains(id) else { return }
        deactivatingTools.insert(id)
        do {
            try await provider.deactivate()
            deactivatingTools.remove(id)
            activeTools.remove(id)
            safetyByTool.removeValue(forKey: id)
        } catch {
            deactivatingTools.remove(id)
            throw error
        }
    }

    public func panelDescription(for id: String) throws -> ToolPanelDescription? {
        guard let provider = providers[id] else { throw ToolError.unknownTool(id) }
        let description = provider.panelDescription()
        try description?.validate()
        return description
    }

    public func settingsDescription(for id: String) throws -> ToolSettingsDescription? {
        guard let provider = providers[id] else { throw ToolError.unknownTool(id) }
        let description = provider.settingsDescription()
        try description?.validate()
        return description
    }

    public func permissions(for id: String) throws -> Set<ModulePermission> {
        guard let provider = providers[id] else { throw ToolError.unknownTool(id) }
        return provider.permissionsNeeded()
    }

    public func permissionsForEnabled() -> [ModulePermission] {
        var union = Set<ModulePermission>()
        for id in enabledSet {
            if let provider = providers[id] { union.formUnion(provider.permissionsNeeded()) }
        }
        return ModulePermission.allCases.filter { union.contains($0) }
    }

    public func safety(for id: String) throws -> ToolSafety {
        guard providers[id] != nil else { throw ToolError.unknownTool(id) }
        return safetyByTool[id] ?? ToolSafety()
    }

    public func updateSafety(for id: String, blocksUpdate: Bool, reason: String? = nil) throws {
        guard providers[id] != nil else { throw ToolError.unknownTool(id) }
        safetyByTool[id] = ToolSafety(blocksUpdate: blocksUpdate, reason: blocksUpdate ? reason : nil)
    }

    public func handleAgentVerb(_ id: String, verb: AgentVerb, args: AgentArguments) async throws -> AgentResult {
        guard let provider = providers[id] else { throw ToolError.unknownTool(id) }
        guard activeTools.contains(id) else { throw ToolError.inactiveTool(id) }
        try verb.validateInput(args)
        return try await provider.handleAgentVerb(verb, args: args)
    }
}
