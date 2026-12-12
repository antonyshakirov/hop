import Foundation
import Darwin

/// Info.plist of the Hop.app this hopctl ships in. The real path is used so a
/// ~/.local/bin symlink still leads back to the bundle; a loose build has none.
func hostAppInfo() -> [String: Any]? {
    var size: UInt32 = 0
    _ = _NSGetExecutablePath(nil, &size)
    var buffer = [CChar](repeating: 0, count: Int(size))
    guard _NSGetExecutablePath(&buffer, &size) == 0 else { return nil }
    let executable = URL(fileURLWithPath: String(cString: buffer)).resolvingSymlinksInPath()
    let plist = executable.deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Info.plist")
    return NSDictionary(contentsOf: plist) as? [String: Any]
}

/// The copy inside Hop Dev drives Hop Dev without --dev, so the line the dev
/// build's settings page shows connects to the dev app.
var hostIsDevBuild: Bool {
    (hostAppInfo()?["CFBundleIdentifier"] as? String)?.hasSuffix(".dev") == true
}
