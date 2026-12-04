import Foundation

/// What a dropped path is and where it may live, as pure rules: the shelf
/// accepts anything Finder hands over, but how a thing is opened and whether
/// it may stay where it is depends on what and where it is.
/// SPEC: docs/spec.md — "App shelves", files.
public enum ShelfDropRules {
    public enum Kind: Equatable, Sendable {
        /// An .app bundle: launched as an application, healed by bundle id.
        case app
        /// A directory that is not a bundle: opened in Finder.
        case folder
        /// Everything else: opened by its default application.
        case file
    }

    /// Classification by the path itself — no disk access, so the rules stay
    /// testable: a directory check would make the answer depend on the machine.
    /// The controller refines with the file system where it matters (a bundle
    /// that is not really one still opens as a file, harmlessly).
    public static func kind(path: String) -> Kind {
        if path.hasSuffix(".app") { return .app }
        if (path as NSString).pathExtension.isEmpty { return .folder }
        return .file
    }

    /// Whether the path lives somewhere the system cleans up: the temp folder
    /// most of all, where browser downloads-in-progress, mail attachments and
    /// AirDrop land before they land anywhere. A shelf that referenced such a
    /// file would hold a dead icon within days, so the drop copies it instead —
    /// the vortex lesson. Paths inside the user's Caches are the same story.
    public static func isVolatile(path: String, temporaryDirectory: String = NSTemporaryDirectory(),
                                  cachesDirectory: String? = NSSearchPathForDirectoriesInDomains(.cachesDirectory, .userDomainMask, true).first) -> Bool {
        let normalized = (path as NSString).standardizingPath
        func inside(_ root: String) -> Bool {
            let root = (root as NSString).standardizingPath
            return normalized == root || normalized.hasPrefix(root.hasSuffix("/") ? root : root + "/")
        }
        if inside(temporaryDirectory) { return true }
        if let cachesDirectory, inside(cachesDirectory) { return true }
        // /private/var/folders is where the system temp really lives; a path
        // that arrived already resolved must not slip past the literal prefix.
        if normalized.hasPrefix("/private/var/folders/") || normalized.hasPrefix("/var/folders/") { return true }
        return false
    }

    /// The name a volatile file is copied under: a uuid prefix keeps two drops
    /// of equally named files apart, and the original name stays readable.
    public static func copyName(for path: String, id: UUID) -> String {
        "\(id.uuidString.lowercased())-\((path as NSString).lastPathComponent)"
    }
}
