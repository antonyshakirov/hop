import XCTest
@testable import HopCore

/// SPEC: docs/spec.md — "Which combination may be claimed".
final class HotkeyDefaultSeedTests: XCTestCase {
    private func makeDefaults() -> UserDefaults {
        let suite = "HotkeyDefaultSeedTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        return defaults
    }

    private let controlOption = ModuleCombo.control | ModuleCombo.option

    private var actions: [ModuleAction] {
        [
            ModuleAction(id: "open", storageKey: "hotkey_timer", hotKeyID: 2,
                         defaultCombo: ModuleCombo(keyCode: 17, modifiers: controlOption)),
            ModuleAction(id: "open", storageKey: "hotkey_awake", hotKeyID: 3,
                         defaultCombo: ModuleCombo(keyCode: 0, modifiers: controlOption)),
            ModuleAction(id: "muteMic", storageKey: "hotkey_mute", hotKeyID: 9),
        ]
    }

    func testAFreshInstallIsLeftAloneSoEverythingStaysOn() {
        let defaults = makeDefaults()
        XCTAssertEqual(HotkeyDefaultSeed.run(defaults: defaults, freshInstall: true, actions: actions), 0)
        XCTAssertNil(defaults.string(forKey: "hotkey_timer"))
        XCTAssertNil(defaults.string(forKey: "hotkey_awake"))
    }

    func testAnUpdateFreezesTheCombosItEffectivelyHad() {
        let defaults = makeDefaults()
        XCTAssertEqual(HotkeyDefaultSeed.run(defaults: defaults, freshInstall: false, actions: actions), 2)
        XCTAssertEqual(defaults.string(forKey: "hotkey_timer"), "\(controlOption):17")
        XCTAssertNil(defaults.string(forKey: "hotkey_mute"), "an action with no factory combo needs no freeze")
    }

    func testAKeyTheUserAlreadyTouchedIsNeverRewritten() {
        let defaults = makeDefaults()
        defaults.set("custom", forKey: "hotkey_timer")
        defaults.set("", forKey: "hotkey_awake")
        HotkeyDefaultSeed.run(defaults: defaults, freshInstall: false, actions: actions)
        XCTAssertEqual(defaults.string(forKey: "hotkey_timer"), "custom")
        XCTAssertEqual(defaults.string(forKey: "hotkey_awake"), "")
    }

    func testTheInstallClassIsCapturedOnlyOnce() {
        let defaults = makeDefaults()
        HotkeyDefaultSeed.run(defaults: defaults, freshInstall: true, actions: actions)
        XCTAssertEqual(HotkeyDefaultSeed.run(defaults: defaults, freshInstall: false, actions: actions), 0)
        XCTAssertNil(defaults.string(forKey: "hotkey_timer"),
                     "a fresh install stays fresh once the wizard is behind it")
    }

    func testAModuleAddedByALaterUpdateFreezesForAnUpdatedInstall() {
        let defaults = makeDefaults()
        HotkeyDefaultSeed.run(defaults: defaults, freshInstall: false, actions: actions)
        let added = ModuleAction(id: "open", storageKey: "hotkey_newmodule", hotKeyID: 50,
                                 defaultCombo: ModuleCombo(keyCode: 5, modifiers: controlOption))
        XCTAssertEqual(HotkeyDefaultSeed.run(defaults: defaults, freshInstall: false, actions: actions + [added]), 1)
        XCTAssertEqual(defaults.string(forKey: "hotkey_newmodule"), "\(controlOption):5")
    }

    func testFreezingIsSteadyOnceEverythingIsWritten() {
        let defaults = makeDefaults()
        HotkeyDefaultSeed.run(defaults: defaults, freshInstall: false, actions: actions)
        XCTAssertEqual(HotkeyDefaultSeed.run(defaults: defaults, freshInstall: false, actions: actions), 0)
    }
}
