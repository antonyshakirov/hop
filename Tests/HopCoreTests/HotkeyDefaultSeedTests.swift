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
        XCTAssertEqual(HotkeyDefaultSeed.run(defaults: defaults, freshInstall: true, actions: actions), 2)
        XCTAssertEqual(defaults.string(forKey: "hotkey_timer"), "")
        XCTAssertEqual(defaults.string(forKey: "hotkey_awake"), "")
        XCTAssertNil(defaults.string(forKey: "hotkey_mute"), "an action with no factory combo needs no seed")
    }

    func testAnUpgradeFreezesTheCombosItEffectivelyHad() {
        let defaults = makeDefaults()
        XCTAssertEqual(HotkeyDefaultSeed.run(defaults: defaults, freshInstall: false, actions: actions), 2)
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

    func testTheInstallClassIsCapturedOnlyOnce() {
        // The wizard question is askable on the first launch alone; a later
        // launch (wizard long done) must still seed by the original class.
        let defaults = makeDefaults()
        HotkeyDefaultSeed.run(defaults: defaults, freshInstall: true, actions: actions)
        defaults.removeObject(forKey: "hotkey_timer")
        XCTAssertEqual(HotkeyDefaultSeed.run(defaults: defaults, freshInstall: false, actions: actions), 1)
        XCTAssertEqual(defaults.string(forKey: "hotkey_timer"), "",
                       "a fresh install keeps the opt-in class even once the wizard is behind it")
    }

    func testAModuleAddedByALaterUpdateInheritsTheClass() {
        let defaults = makeDefaults()
        HotkeyDefaultSeed.run(defaults: defaults, freshInstall: true, actions: actions)
        let added = ModuleAction(id: "open", storageKey: "hotkey_newmodule", hotKeyID: 50,
                                 defaultCombo: ModuleCombo(keyCode: 5, modifiers: ModuleCombo.control | ModuleCombo.option))
        XCTAssertEqual(HotkeyDefaultSeed.run(defaults: defaults, freshInstall: false, actions: actions + [added]), 1)
        XCTAssertEqual(defaults.string(forKey: "hotkey_newmodule"), "",
                       "a fresh install is never claimed for, not even by modules that did not exist yet")
    }

    func testAModuleAddedByALaterUpdateFreezesForAnUpgrade() {
        let defaults = makeDefaults()
        HotkeyDefaultSeed.run(defaults: defaults, freshInstall: false, actions: actions)
        let added = ModuleAction(id: "open", storageKey: "hotkey_newmodule", hotKeyID: 50,
                                 defaultCombo: ModuleCombo(keyCode: 5, modifiers: ModuleCombo.control | ModuleCombo.option))
        HotkeyDefaultSeed.run(defaults: defaults, freshInstall: false, actions: actions + [added])
        let expected = "\(ModuleCombo.control | ModuleCombo.option):5"
        XCTAssertEqual(defaults.string(forKey: "hotkey_newmodule"), expected)
    }

    func testSeedingIsSteadyOnceEverythingIsWritten() {
        let defaults = makeDefaults()
        HotkeyDefaultSeed.run(defaults: defaults, freshInstall: true, actions: actions)
        XCTAssertEqual(HotkeyDefaultSeed.run(defaults: defaults, freshInstall: true, actions: actions), 0)
    }
}
