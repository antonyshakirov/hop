import Foundation

/// Seeding of the hotkey storage keys. The mnemonic combinations are the
/// factory suggestion, not a claim: an install that started fresh is written
/// an explicit empty value for every action, so no key is taken from the
/// system or from other apps until the user records one themselves. An upgrade
/// keeps whatever the fallback already gave it, so nothing changes hands
/// underneath somebody who has been using Hop. The install's class is captured
/// once — `wizardPending` is only true on the very first launch — and the
/// seeding itself runs on EVERY launch for keys that are still absent, so a
/// module added by a later update inherits the install's class instead of
/// silently claiming its factory combination. Keys the user already touched
/// (set or cleared) are never rewritten.
/// SPEC: docs/spec.md — "Which combination may be claimed".
public enum HotkeyDefaultSeed {
    /// Whether the install's first launch was the wizard's: the class is
    /// frozen here, because the wizard question is only askable once.
    public static let installClassKey = "hotkeysFreshInstall"
    /// The class is captured once; absent means this launch is the first one
    /// the seeding has ever seen.
    public static let markerKey = "hotkeyDefaultsMigrated"

    /// The number of keys written this launch. Zero on an upgrade once every
    /// action is frozen, nonzero again if a later update adds a module.
    @discardableResult
    public static func run(defaults: UserDefaults, freshInstall: Bool, actions: [ModuleAction]) -> Int {
        if !defaults.bool(forKey: markerKey) {
            defaults.set(freshInstall, forKey: installClassKey)
            defaults.set(true, forKey: markerKey)
        }
        let fresh = defaults.bool(forKey: installClassKey)
        var written = 0
        for action in actions {
            guard let combo = action.defaultCombo,
                  defaults.string(forKey: action.storageKey) == nil
            else { continue }
            // Fresh installs get the explicit empty of the opt-in; upgrades are
            // frozen the combination they effectively already had, so a later
            // change of heart about the factory default never moves a key a
            // user was counting on.
            defaults.set(fresh ? "" : "\(combo.modifiers):\(combo.keyCode)", forKey: action.storageKey)
            written += 1
        }
        return written
    }
}
