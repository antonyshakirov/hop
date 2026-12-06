import Foundation
import HopCore

/// One platform-neutral node in a tool description tree.
public struct ToolNode: Codable, Equatable, Sendable {
    public enum Kind: String, Codable, Equatable, Hashable, Sendable, CaseIterable {
        case text
        case button
        case module
        case row
        case column
        case divider
        case spacer
    }

    public let type: Kind
    public let text: String?
    public let style: String?
    public let title: String?
    public let action: String?
    public let module: String?
    public let children: [ToolNode]

    public init(type: Kind, text: String? = nil, style: String? = nil, title: String? = nil,
                action: String? = nil, module: String? = nil, children: [ToolNode] = []) {
        self.type = type
        self.text = text
        self.style = style
        self.title = title
        self.action = action
        self.module = module
        self.children = children
    }

    public static func text(_ value: String, style: String? = nil) -> ToolNode {
        ToolNode(type: .text, text: value, style: style)
    }

    public static func button(_ title: String, action: String) -> ToolNode {
        ToolNode(type: .button, title: title, action: action)
    }

    public static func module(_ id: String) -> ToolNode {
        ToolNode(type: .module, module: id)
    }

    public static func column(_ children: [ToolNode]) -> ToolNode {
        ToolNode(type: .column, children: children)
    }
}

/// The declarative panel content a tool asks the app layer to render.
public struct ToolPanelDescription: Codable, Equatable, Sendable {
    public static let maximumDepth = 8
    public static let maximumNodes = 256

    public let nodes: [ToolNode]

    public init(nodes: [ToolNode]) {
        self.nodes = nodes
    }

    public func validate() throws {
        try ToolDescriptionValidation.validate(nodes, maximumDepth: Self.maximumDepth, maximumNodes: Self.maximumNodes)
    }
}

/// The declarative settings content a tool asks the app layer to render.
public struct ToolSettingsDescription: Codable, Equatable, Sendable {
    public static let maximumDepth = 8
    public static let maximumNodes = 256

    public let nodes: [ToolNode]

    public init(nodes: [ToolNode]) {
        self.nodes = nodes
    }

    public func validate() throws {
        try ToolDescriptionValidation.validate(nodes, maximumDepth: Self.maximumDepth, maximumNodes: Self.maximumNodes)
    }
}

private enum ToolDescriptionValidation {
    static func validate(_ nodes: [ToolNode], maximumDepth: Int, maximumNodes: Int) throws {
        var count = 0
        var modules = Set<String>()
        try validate(nodes, depth: 0, maximumDepth: maximumDepth, maximumNodes: maximumNodes, count: &count, modules: &modules)
    }

    private static func validate(_ nodes: [ToolNode], depth: Int, maximumDepth: Int, maximumNodes: Int,
                                 count: inout Int, modules: inout Set<String>) throws {
        guard depth <= maximumDepth else { throw ToolError.invalidDescription("maximum depth exceeded") }
        for node in nodes {
            count += 1
            guard count <= maximumNodes else { throw ToolError.invalidDescription("maximum node count exceeded") }
            switch node.type {
            case .text:
                guard let text = node.text, text.count <= 4096, [nil, "title", "body", "caption"].contains(node.style) else {
                    throw ToolError.invalidDescription("invalid text node")
                }
            case .button:
                guard let title = node.title, !title.isEmpty, title.count <= 128, let action = node.action,
                      action.range(of: "^[A-Za-z0-9._-]{1,128}$", options: .regularExpression) != nil else {
                    throw ToolError.invalidDescription("invalid button node")
                }
            case .module:
                guard let id = node.module,
                      id.range(of: "^[a-z0-9]+([._-][a-z0-9]+)*$", options: .regularExpression) != nil,
                      modules.insert(id).inserted else {
                    throw ToolError.invalidDescription("invalid or duplicate module node")
                }
            case .row, .column:
                try validate(node.children, depth: depth + 1, maximumDepth: maximumDepth, maximumNodes: maximumNodes,
                             count: &count, modules: &modules)
            case .divider, .spacer:
                break
            }
            guard node.type == .row || node.type == .column || node.children.isEmpty else {
                throw ToolError.invalidDescription("children on a leaf node")
            }
        }
    }
}

/// The interface every built-in or plugin-backed tool exposes to the host.
public protocol ToolProvider: Sendable {
    var manifest: ToolManifest { get }

    func panelDescription() -> ToolPanelDescription?
    func settingsDescription() -> ToolSettingsDescription?
    func activate() async throws
    func deactivate() async throws
    func handleAgentVerb(_ verb: AgentVerb, args: AgentArguments) async throws -> AgentResult
    func permissionsNeeded() -> Set<ModulePermission>
}
