import Foundation

/// SPEC: docs/spec.md — "Parallel dev build", removing Hop Dev.
public enum DevBuildFootprint {
    public static let identifier = "com.antonshakirov.minimo.dev"
    public static let bundleName = "Hop Dev.app"
    public static let filterIdentifier = identifier + ".netfilter"
    public static let hardwarePlist = identifier + ".hardware.plist"
    /// Root-owned, so the app cannot delete it; it holds only an empty lock once the service is stopped.
    public static let hardwareJournal = "/var/db/com.antonshakirov.hop-hardware.dev"

    static let listedFolders = ["Application Support", "Caches", "HTTPStorages", "Logs",
                                "Preferences", "Saved Application State", "WebKit"]
    // ~/Library/Containers is left to remove-dev.sh: macOS refuses it to the app.
    static let pluginRuntime = identifier + ".plugin-runtime"

    /// Only names that belong to the dev bundle id; the production `com.antonshakirov.minimo*` never matches.
    public static func owns(_ name: String) -> Bool {
        name == identifier || name.hasPrefix(identifier + ".")
    }

    /// `listing` is the output of `systemextensionsctl list`; versions waiting for a restart no longer run.
    public static func filterActive(in listing: String) -> Bool {
        listing.split(separator: "\n").contains {
            $0.contains("\t" + filterIdentifier + " (") && !$0.contains("[terminated waiting to uninstall")
        }
    }

    public static func leftovers(library: URL, fileManager: FileManager = .default) -> [URL] {
        let listed = listedFolders.flatMap { folder -> [URL] in
            let directory = library.appendingPathComponent(folder, isDirectory: true)
            let names = (try? fileManager.contentsOfDirectory(atPath: directory.path)) ?? []
            return names.filter(owns).sorted().map { directory.appendingPathComponent($0) }
        }
        let scripts = library.appendingPathComponent("Application Scripts").appendingPathComponent(pluginRuntime)
        return listed + (fileManager.fileExists(atPath: scripts.path) ? [scripts] : [])
    }
}
