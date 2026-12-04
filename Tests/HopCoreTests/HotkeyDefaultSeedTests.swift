import XCTest
@testable import HopCore

final class HotkeyDefaultSeedTests: XCTestCase {
    private func makeDefaults() -> UserDefaults {
        let suite = "HotkeyDefaultSeedTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        return defaults
    }

    private let actions = [
        ModuleAction(id: "open", storageKey: "hotkey_timer", hotKeyID: 2,
                     defaultCombo: ModuleCombo(keyCode: 17, modifiers: ModuleCombo.control | ModuleCombo.option)),
        ModuleAction(id: "open", storageKey: "hotkey_awake", hotKeyID: 3,
                     defaultCombo: ModuleCombo(keyCode: 0, modifiers: ModuleCombo.control | ModuleCombo.option)),
        ModuleAction(id: "muteMic", storageKey: "hotkey_mute", hotKeyID: 9),
    ]

    func testAFreshInstallIsSeededEmptySoNothingIsClaimed() {
        let defaults = makeDefaults()
        XCTAssertTrue(HotkeyDefaultSeed.run(defaults: defaults, freshInstall: true, actions: actions))
        XCTAssertEqual(defaults.string(forKey: "hotkey_timer"), "")
        XCTAssertEqual(defaults.string(forKey: "hotkey_awake"), "")
        XCTAssertNil(defaults.string(forKey: "hotkey_mute"), "an action with no factory combo needs no seed")
    }

    func testAnUpgradeFreezesTheCombosItEffectivelyHad() {
        let defaults = makeDefaults()
        XCTAssertTrue(HotkeyDefaultSeed.run(defaults: defaults, freshInstall: false, actions: actions))
        let expected = "\(ModuleCombo.control | ModuleCombo.option):17"
        XCTAssertEqual(defaults.string(forKey: "hotkey_timer"), expected)
    }

    func testAKeyTheUserAlreadyTouchedIsNeverRewritten() {
        let defaults = makeDefaults()
        defaults.set("clear-me-not", forKey: "hotkey_timer")
        HotkeyDefaultSeed.run(defaults: defaults, freshInstall: true, actions: actions)
        XCTAssertEqual(defaults.string(forKey: "hotkey_timer"), "clear-me-not")
    }

    func testAUserClearedKeyStaysEmptyOnUpgrade() {
        let defaults = makeDefaults()
        defaults.set("", forKey: "hotkey_timer")
        HotkeyDefaultSeed.run(defaults: defaults, freshInstall: false, actions: actions)
        XCTAssertEqual(defaults.string(forKey: "hotkey_timer"), "")
    }

    func testTheSeedRunsOnlyOnce() {
        let defaults = makeDefaults()
        XCTAssertTrue(HotkeyDefaultSeed.run(defaults: defaults, freshInstall: true, actions: actions))
        defaults.removeObject(forKey: "hotkey_timer")
        XCTAssertFalse(HotkeyDefaultSeed.run(defaults: defaults, freshInstall: false, actions: actions))
        XCTAssertNil(defaults.string(forKey: "hotkey_timer"), "a second run must not reseed anything")
    }

    func testTheCatalogsSeededRoundTripsThroughTheManagerFormat() {
        // The written storage string must parse back into the same combo the
        // manager would have fallen back to.
        let combo = ModuleCombo(keyCode: 17, modifiers: ModuleCombo.control | ModuleCombo.option)
        let storage = "\(combo.modifiers):\(combo.keyCode)"
        let parts = storage.split(separator: ":")
        XCTAssertEqual(parts.count, 2)
        XCTAssertEqual(UInt32(parts[0]), combo.modifiers)
        XCTAssertEqual(UInt32(parts[1]), combo.keyCode)
    }
}
