import Foundation

/// The static identity, entry point, and declared capability ceiling of a tool.
public struct ToolManifest: Codable, Equatable, Hashable, Sendable {
    public enum Kind: String, Codable, Equatable, Hashable, Sendable, CaseIterable {
        case swift
        case js
        case manifest
    }

    public let id: String
    public let version: String
    public let apiVersion: Int
    public let capabilities: [ToolCapability]
    public let entry: String
    public let kind: Kind

    public init(id: String, version: String, apiVersion: Int, capabilities: [ToolCapability], entry: String, kind: Kind) {
        self.id = id
        self.version = version
        self.apiVersion = apiVersion
        self.capabilities = capabilities
        self.entry = entry
        self.kind = kind
    }

    public static func validID(_ value: String) -> Bool {
        value.utf8.count <= 128 && value.range(of: "^[a-z0-9]+([.-][a-z0-9]+)*$", options: .regularExpression) != nil
    }

    public func validate() throws {
        guard Self.validID(id) else { throw ToolError.invalidManifest("id") }
        guard version.range(of: "^(0|[1-9][0-9]*)\\.(0|[1-9][0-9]*)\\.(0|[1-9][0-9]*)(-[0-9A-Za-z.-]+)?$", options: .regularExpression) != nil else {
            throw ToolError.invalidManifest("version")
        }
        guard apiVersion > 0 else { throw ToolError.invalidManifest("apiVersion") }
        guard !entry.isEmpty, entry.utf8.count <= 1024 else { throw ToolError.invalidManifest("entry") }
        guard capabilities.count <= 32, Set(capabilities).count == capabilities.count else { throw ToolError.invalidManifest("capabilities") }
    }
}
