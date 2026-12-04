import Foundation

/// One-time seeding of the hotkey storage keys. The mnemonic combinations are
/// the factory suggestion, not a claim: a fresh install is written an explicit
/// empty value for every action, so no key is taken from the system or from
/// other apps until the user records one themselves. An upgrade is written the
/// combination it effectively already had, so nothing changes hands underneath
/// somebody who has been using Hop. Runs once, marked by `markerKey`; keys the
/// user already touched (set or cleared) are never rewritten.
/// SPEC: docs/spec.md — "Which combination may be claimed".
public enum HotkeyDefaultSeed {
    public static let markerKey = "hotkeyDefaultsMigrated"

    /// True when the seeding ran, false when the marks said it already had.
    @discardableResult
    public static func run(defaults: UserDefaults, freshInstall: Bool, actions: [ModuleAction]) -> Bool {
        guard !defaults.bool(forKey: markerKey) else { return false }
        for action in actions {
            guard let combo = action.defaultCombo,
                  defaults.string(forKey: action.storageKey) == nil
            else { continue }
            defaults.set(freshInstall ? "" : "\(combo.modifiers):\(combo.keyCode)", forKey: action.storageKey)
        }
        defaults.set(true, forKey: markerKey)
        return true
    }
}
