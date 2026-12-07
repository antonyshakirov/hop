import Foundation
import HopToolKit

/// Builds the Swift `ToolProvider` for a manifest, in the sidecar process.
///
/// The sidecar cannot load arbitrary code: the providers it can run are the
/// ones linked into it. The catalog is the explicit, auditable list of those
/// providers, keyed by the manifest `entry` field. Unit 4 adds the file
/// converter here; the JSC plugin runtime keeps its own, separate path.
public enum ToolProviderCatalog {
    /// The result of looking a provider up: either the provider, or why not.
    public enum Resolution: Sendable {
        case provider(any ToolProvider)
        case unknownEntry(String)
        case unsupportedKind(ToolManifest.Kind)
    }

    /// A factory for one provider, identified by the manifest `entry` field.
    public struct Entry: Sendable {
        public let entry: String
        private let make: @Sendable (ToolManifest) throws -> any ToolProvider
        public init(entry: String, make: @escaping @Sendable (ToolManifest) throws -> any ToolProvider) {
            self.entry = entry
            self.make = make
        }
        public func build(_ manifest: ToolManifest) throws -> any ToolProvider { try make(manifest) }
    }

    /// Every provider the sidecar knows how to build.
    public static let entries: [Entry] = [
        Entry(entry: "image-converter", make: { _ in ToolImageConverter() }),
    ]

    /// Resolves one manifest to a provider, or explains why it cannot be run.
    public static func resolve(_ manifest: ToolManifest) -> Resolution {
        guard manifest.kind == .swift else { return .unsupportedKind(manifest.kind) }
        guard let entry = entries.first(where: { $0.entry == manifest.entry }) else {
            return .unknownEntry(manifest.entry)
        }
        do { return .provider(try entry.build(manifest)) }
        catch { return .unknownEntry(manifest.entry) }
    }
}
