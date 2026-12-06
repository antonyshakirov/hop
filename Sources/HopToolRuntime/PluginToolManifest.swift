import Foundation
import HopPluginAPI
import HopToolKit

/// Converts a plugin package manifest into the shared tool manifest shape.
public enum PluginToolManifest {
    public static func make(from manifest: PluginManifest, entry: String = "embedded") throws -> ToolManifest {
        let capabilities = manifest.capabilities.map(ToolCapability.init(rawValue:))
        guard capabilities.allSatisfy({ $0 != nil }) else { throw ToolError.invalidManifest("unknown plugin capability") }
        let tool = ToolManifest(
            id: manifest.id,
            version: manifest.version,
            apiVersion: manifest.apiVersion,
            capabilities: capabilities.compactMap { $0 },
            entry: entry,
            kind: .js
        )
        try tool.validate()
        return tool
    }
}
