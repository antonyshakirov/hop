import Foundation

/// Freezes an updater's effective combinations; a fresh install is left alone.
/// The class is captured once because the wizard question is only askable on
/// the first launch.
/// SPEC: docs/spec.md — "Which combination may be claimed".
public enum HotkeyDefaultSeed {
    public static let installClassKey = "hotkeysFreshInstall"
    public static let markerKey = "hotkeyDefaultsMigrated"

    @discardableResult
    public static func run(defaults: UserDefaults, freshInstall: Bool, actions: [ModuleAction]) -> Int {
        if !defaults.bool(forKey: markerKey) {
            defaults.set(freshInstall, forKey: installClassKey)
            defaults.set(true, forKey: markerKey)
        }
        guard !defaults.bool(forKey: installClassKey) else { return 0 }
        var written = 0
        for action in actions {
            guard let combo = action.defaultCombo,
                  defaults.string(forKey: action.storageKey) == nil
            else { continue }
            defaults.set("\(combo.modifiers):\(combo.keyCode)", forKey: action.storageKey)
            written += 1
        }
        return written
    }
}
