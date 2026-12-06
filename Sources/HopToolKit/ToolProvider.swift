import Foundation
import HopCore

/// A platform-neutral view node produced by a tool for the host to render.
public struct ToolView: Codable, Equatable, Sendable {
    public enum Kind: String, Codable, Equatable, Hashable, Sendable, CaseIterable {
        case text
        case button
        case row
        case column
        case divider
        case spacer
        case module
    }

    public let kind: Kind
    public let text: String?
    public let style: String?
    public let title: String?
    public let action: String?
    public let module: String?
    public let children: [ToolView]

    public init(kind: Kind, text: String? = nil, style: String? = nil, title: String? = nil,
                action: String? = nil, module: String? = nil, children: [ToolView] = []) {
        self.kind = kind
        self.text = text
        self.style = style
        self.title = title
        self.action = action
        self.module = module
        self.children = children
    }

    public static func text(_ value: String, style: String? = nil) -> ToolView {
        ToolView(kind: .text, text: value, style: style)
    }

    public static func button(_ title: String, action: String) -> ToolView {
        ToolView(kind: .button, title: title, action: action)
    }
}

/// The interface every built-in or plugin-backed tool exposes to the host.
public protocol ToolProvider: Sendable {
    var manifest: ToolManifest { get }

    @MainActor func makePanelView(in space: UUID) -> ToolView?
    @MainActor func makeSettingsView() -> ToolView?
    @MainActor func activate() async throws
    @MainActor func deactivate() async throws
    func handleAgentVerb(_ invocation: AgentVerbInvocation) async throws -> AgentVerbResult
    func permissionsNeeded() -> Set<ModulePermission>
}
