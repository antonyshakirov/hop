import XCTest
@testable import HopCore

/// The module list used to live in four places at once — the panel's own
/// `allModules`, the hotkey actions, the help tabs and the settings sections —
/// and they had already drifted apart. These tests pin the single list down.
final class ModuleCatalogTests: XCTestCase {

    func testNoOnboardingScreenHasASingleModule() {
        for group in ModuleCatalog.onboardingGroups {
            XCTAssertGreaterThanOrEqual(group.modules.count, 2, group.titleID)
        }
        let all = ModuleCatalog.onboardingGroups.flatMap(\.modules)
        XCTAssertEqual(Set(all).count, all.count)
    }

    func testIdentifiersAreUniqueAndMatchThePanelDefaults() {
        let ids = ModuleCatalog.modules.map(\.id)
        XCTAssertEqual(Set(ids).count, ids.count)
        XCTAssertEqual(ids.count, 21)
        XCTAssertTrue(ids.contains("timer"))
        XCTAssertTrue(ids.contains("todos"))
        XCTAssertTrue(ids.contains("uninstall"))
    }

    /// A key is only worth having where pressing it shows something without the
    /// panel: a window of its own, or a change on screen. The other modules are
    /// read IN the panel, which already has a key of its own. The window manager
    /// is the exception with no "open" at all — its eighteen zones ARE its keys.
    func testOnlyModulesAKeyCanShowCarryAnAction() {
        let withActions = ModuleCatalog.modules.filter { !$0.actions.isEmpty }.map(\.id)
        XCTAssertEqual(
            Set(withActions),
            ["timer", "awake", "color", "ocr", "keyboard", "convert", "archive", "uninstall", "windows",
             "shot", "annotate", "sound", "clipboard", "prompter"]
        )
        for module in ModuleCatalog.modules where !module.actions.isEmpty && module.id != "windows" {
            XCTAssertEqual(module.actions.filter { $0.id == "open" }.count, 1, "module \(module.id)")
        }
        XCTAssertNil(ModuleCatalog.open("windows"))
    }

    func testEveryWindowZoneIsItsOwnRebindableAction() {
        let zones = ModuleCatalog.zoneActions
        XCTAssertEqual(zones.count, 18)
        XCTAssertTrue(zones.allSatisfy(\.isWindowZone))
        XCTAssertTrue(zones.allSatisfy { $0.defaultCombo != nil }, "a zone ships with a key")
        XCTAssertEqual(ModuleCatalog.module("windows")?.actions, zones)
        XCTAssertEqual(zones.first?.zoneName, "leftHalf")
        XCTAssertEqual(zones.first?.storageKey, "hotkey_zone_leftHalf")
        XCTAssertNil(ModuleCatalog.panelAction.zoneName)
    }

    /// Every other action ships without a combination and claims nothing on
    /// anybody's behalf. The drawing layer's mode key is the one non-opening
    /// action with a default: it is pressed while the layer is up, and a key
    /// that has to be assigned first would be found too late.
    func testOnlyTheOpeningActionsCarryADefaultCombo() {
        let withDefaults = ModuleCatalog.modules
            .flatMap(\.actions)
            .filter { $0.defaultCombo != nil && !$0.isWindowZone }
            .map(\.storageKey)
        XCTAssertEqual(
            Set(withDefaults),
            ["hotkey_timer", "hotkey_awake", "hotkey_color", "hotkey_ocr", "hotkey_keyboardLock",
             "hotkey_shot", "hotkey_annotate", "hotkey_annotate_pass", "hotkey_convert",
             "hotkey_archive", "hotkey_uninstall", "hotkey_prompter", "hotkey_prompter_play",
             "hotkey_prompter_faster", "hotkey_prompter_slower"]
        )
        XCTAssertNotNil(ModuleCatalog.panelAction.defaultCombo)
    }

    /// Two actions shipping the SAME combination is a defect the user meets as
    /// "shortcut is taken" on a fresh install, with one of the two silently
    /// dead. A clash is settled by moving the ZONE: the letter belongs to
    /// whatever names itself with it. SPEC: docs/spec.md — hotkeys.
    func testNoTwoActionsShipTheSameCombination() {
        let combos = (ModuleCatalog.allActions).compactMap(\.defaultCombo)
        var seen: [ModuleCombo: String] = [:]
        for action in ModuleCatalog.allActions {
            guard let combo = action.defaultCombo else { continue }
            XCTAssertNil(seen[combo], "\(action.id) ships the combination of \(seen[combo] ?? "")")
            seen[combo] = action.id
        }
        XCTAssertEqual(Set(combos).count, combos.count)
    }

    func testHotKeyIdentifiersAreUnique() {
        var ids = ModuleCatalog.modules.flatMap(\.actions).map(\.hotKeyID)
        ids.append(ModuleCatalog.panelAction.hotKeyID)
        XCTAssertEqual(Set(ids).count, ids.count)
    }

    func testStorageKeysOfTheLegacySixAreUnchanged() {
        XCTAssertEqual(ModuleCatalog.panelAction.storageKey, "hotkey_panel")
        XCTAssertEqual(ModuleCatalog.module("timer")?.actions.first?.storageKey, "hotkey_timer")
        XCTAssertEqual(ModuleCatalog.module("awake")?.actions.first?.storageKey, "hotkey_awake")
        XCTAssertEqual(ModuleCatalog.module("color")?.actions.first?.storageKey, "hotkey_color")
        XCTAssertEqual(ModuleCatalog.module("ocr")?.actions.first?.storageKey, "hotkey_ocr")
        XCTAssertEqual(ModuleCatalog.module("keyboard")?.actions.first?.storageKey, "hotkey_keyboardLock")
    }

    func testModulesThatShipHiddenAreTheOptInOnes() {
        let hidden = ModuleCatalog.modules.filter(\.hiddenOnFirstRun).map(\.id)
        XCTAssertEqual(Set(hidden), ["color", "ocr", "vpn"])
    }

    func testStorageKeysAreUniqueSoTwoActionsCannotShareASavedCombo() {
        var keys = ModuleCatalog.modules.flatMap(\.actions).map(\.storageKey)
        keys.append(ModuleCatalog.panelAction.storageKey)
        XCTAssertEqual(Set(keys).count, keys.count)
    }

    func testAnActionIsItsOwnIdentityInASet() throws {
        let all = ModuleCatalog.modules.flatMap(\.actions)  // 8 open actions
        let actions = Set(all)
        XCTAssertEqual(actions.count, all.count)
        XCTAssertTrue(actions.contains(try XCTUnwrap(ModuleCatalog.open("timer"))))
        XCTAssertFalse(actions.contains(ModuleCatalog.panelAction))
    }

    /// The letters are a contract with the website: reassigning one would make
    /// old links show a different module than the person picked.
    /// SPEC: hop-website/docs/guide-code.md
    func testGuideLettersMatchThePublishedTable() {
        let letters = Dictionary(uniqueKeysWithValues: ModuleCatalog.modules.map { ($0.id, $0.guideLetter) })
        XCTAssertEqual(letters["timer"], "t")
        XCTAssertEqual(letters["tracker"], "r")
        XCTAssertEqual(letters["awake"], "a")
        XCTAssertEqual(letters["system"], "m")
        XCTAssertEqual(letters["clipboard"], "c")
        XCTAssertEqual(letters["convert"], "f")
        XCTAssertEqual(letters["windows"], "w")
        XCTAssertEqual(letters["archive"], "z")
        XCTAssertEqual(letters["ocr"], "o")
        XCTAssertEqual(letters["keyboard"], "k")
        XCTAssertEqual(letters["speedtest"], "s")
        XCTAssertEqual(letters["vpn"], "n")
        XCTAssertEqual(letters["uninstall"], "u")
        XCTAssertEqual(letters["torrent"], "d")
        XCTAssertEqual(letters["color"], "p")
        XCTAssertEqual(letters["todos"], "l", "free letter; the site skips one it does not know")
        XCTAssertEqual(letters["network"], "x", "the site's apps grids hold \"e\"")
        XCTAssertEqual(letters["prompter"], "q")
        XCTAssertFalse(letters.values.contains("e"))
        XCTAssertEqual(Set(letters.values).count, letters.count)
    }

    func testGuideCodeCarriesOnlyWhatTheUserStillSees() {
        XCTAssertEqual(ModuleCatalog.guideCode(shown: ["timer", "clipboard", "convert"]), "tcf")
        XCTAssertEqual(ModuleCatalog.guideCode(shown: []), "")
        XCTAssertEqual(ModuleCatalog.guideCode(shown: ["nothing-of-the-sort"]), "")
    }

    func testTheOpenActionIsReachableByModuleIdentifier() {
        XCTAssertEqual(ModuleCatalog.open("timer"), ModuleCatalog.module("timer")?.openAction)
        XCTAssertEqual(ModuleCatalog.open("timer")?.storageKey, "hotkey_timer")
        XCTAssertNil(ModuleCatalog.open("nothing-of-the-sort"))
        XCTAssertNotNil(ModuleCatalog.open("clipboard"), "the quick picker has its own window")
    }

    func testClipboardHasConfigurableHistoryShortcutDisabledByDefault() {
        let action = ModuleCatalog.open("clipboard")
        XCTAssertEqual(action?.storageKey, "hotkey_clipboard")
        XCTAssertNil(action?.defaultCombo)
        XCTAssertFalse(HotkeyActivation.registrable(inactiveModules: ["clipboard"]).contains {
            $0.storageKey == "hotkey_clipboard"
        })
    }

    /// Onboarding walks these groups. A module missing from them would never be
    /// offered on a fresh install, and one listed twice would be asked about
    /// twice.
    func testTheOnboardingGroupsCoverEveryModuleExactlyOnce() {
        let listed = ModuleCatalog.onboardingGroups.flatMap(\.modules)
        XCTAssertEqual(Set(listed).count, listed.count, "a module is listed twice")
        // "apps" is not a module until a grid exists; everything else is.
        XCTAssertEqual(Set(listed).subtracting(["apps"]), Set(ModuleCatalog.allIDs))
        XCTAssertTrue(listed.contains("apps"))
        XCTAssertTrue(ModuleCatalog.onboardingGroups.allSatisfy { !$0.modules.isEmpty })
    }

    /// The module page reads this to decide whether a rule belongs under the
    /// on/off switch. A name that no module answers to would draw the rule over
    /// nothing — the very thing the list exists to prevent.
    func testEveryModuleWithSettingsIsAModuleThatExists() {
        let ids = Set(ModuleCatalog.allIDs)
        for id in ModuleCatalog.modulesWithSettings {
            XCTAssertTrue(ids.contains(id), "no module answers to \(id)")
        }
        XCTAssertTrue(ModuleCatalog.hasSettings("timer"))
        XCTAssertTrue(ModuleCatalog.hasSettings("ocr"), "the window after a reading is a setting")
        XCTAssertTrue(ModuleCatalog.hasSettings("prompter"), "the look of the panel is a setting")
        for bare in ["speedtest", "keyboard", "uninstall"] {
            XCTAssertFalse(ModuleCatalog.hasSettings(bare), "\(bare) carries the switch alone")
        }
        XCTAssertFalse(ModuleCatalog.hasSettings("nothing-of-the-sort"))
    }

    /// A guide letter is an address printed on the site.
    func testTheMarkupModulesCarryTheirOwnGuideLetters() {
        XCTAssertEqual(ModuleCatalog.module("shot")?.guideLetter, "g")
        XCTAssertEqual(ModuleCatalog.module("annotate")?.guideLetter, "i")

        let letters = ModuleCatalog.modules.map(\.guideLetter)
        XCTAssertEqual(Set(letters).count, letters.count, "a guide letter is used twice")
    }

    func testEveryHotkeyIdentifierIsUsedOnce() {
        let ids = ModuleCatalog.allActions.map(\.hotKeyID)
        XCTAssertEqual(Set(ids).count, ids.count, "two actions claim one hotkey id")
    }

    func testTheShotModuleOffersFourWaysToCapture() {
        XCTAssertEqual(ModuleCatalog.module("shot")?.actions.map(\.id).sorted(),
                       ["open", "repeat", "screen", "window"])
    }

    /// The rest stay free so they collide with nothing. The drawing layer's
    /// mode key is the exception: it is asked for while the layer is on screen,
    /// where a combination to look up in the settings is no use.
    func testOnlyTheOpenActionsAndTheModeKeyClaimACombination() {
        let claimed = ["shot", "annotate"].compactMap { ModuleCatalog.module($0) }
            .flatMap(\.actions).filter { $0.defaultCombo != nil }.map(\.id)
        XCTAssertEqual(claimed.sorted(), ["open", "open", "pass"])
    }

    /// SPEC: docs/spec.md — "Draw over the screen".
    func testTheDrawingLayerHasAKeyForItsMode() {
        let annotate = ModuleCatalog.module("annotate")
        XCTAssertEqual(annotate?.actions.map(\.id), ["open", "pass"])
        XCTAssertEqual(ModuleCatalog.annotatePassAction.defaultCombo,
                       ModuleCombo(keyCode: 35, modifiers: ModuleCombo.control | ModuleCombo.option),
                       "⌃⌥P: P for the way past the layer")
    }

    /// A combination spoken for twice is dead on a clean install.
    /// SPEC: docs/spec.md — "Prompter": the text is driven only while it is open in full.
    func testThePrompterHasKeysForTheTextItself() {
        XCTAssertEqual(ModuleCatalog.module("prompter")?.actions.map(\.id), ["open", "play", "faster", "slower"])
        let controlOption = ModuleCombo.control | ModuleCombo.option
        XCTAssertEqual(ModuleCatalog.prompterPlayAction.defaultCombo, ModuleCombo(keyCode: 49, modifiers: controlOption))
        XCTAssertEqual(ModuleCatalog.prompterFasterAction.defaultCombo, ModuleCombo(keyCode: 24, modifiers: controlOption))
        XCTAssertEqual(ModuleCatalog.prompterSlowerAction.defaultCombo, ModuleCombo(keyCode: 27, modifiers: controlOption))
    }

    func testTheNewCombinationsAreFreeOfTheOnesAlreadyThere() {
        let combos = ModuleCatalog.allActions.compactMap(\.defaultCombo)
        XCTAssertEqual(Set(combos).count, combos.count, "two actions claim one combination")
    }

    /// A function names its own key: screenshot on S, draw on screen on D.
    /// SPEC: docs/spec.md — hotkeys.
    func testEveryDefaultIsTheFirstLetterOfWhatItDoes() {
        let wanted: [String: UInt32] = [
            "hotkey_panel": 4,          // Hop
            "hotkey_shot": 1,           // screenshot
            "hotkey_annotate": 2,       // draw on screen
            "hotkey_timer": 17,         // timer
            "hotkey_awake": 0,          // awake
            "hotkey_convert": 8,        // convert and compress
            "hotkey_color": 31,         // cOlour picker: C is the converter's
            "hotkey_archive": 3,        // file archives
            "hotkey_uninstall": 32,     // uninstall apps
            "hotkey_keyboardLock": 40,  // keyboard lock
            "hotkey_ocr": 15,           // text Recognition: T is the timer's
            "hotkey_prompter": 12,      // Cue: P is the drawing layer's
        ]
        for (key, code) in wanted {
            let action = ModuleCatalog.allActions.first { $0.storageKey == key }
            XCTAssertEqual(action?.defaultCombo?.keyCode, code, "\(key) lost its letter")
            XCTAssertEqual(action?.defaultCombo?.modifiers,
                           ModuleCombo.control | ModuleCombo.option, "\(key) changed modifiers")
        }
    }

    /// SPEC: docs/spec.md — "Modules": the two markup modules sit at the foot of
    /// the first space, with only the window zones below them.
    func testTheMarkupModulesSitAtTheFootOfTheFirstSpace() {
        let managed = Set(PanelTabsModel.reportingModules
                          + PanelTabsModel.timeModules
                          + PanelTabsModel.toolModules)
        let firstSpace = ModuleCatalog.defaultModuleOrder
            .split(separator: ",").map(String.init)
            .filter { !managed.contains($0) }
        XCTAssertEqual(firstSpace.suffix(3), ["shot", "annotate", "windows"])
    }

    /// Every module the order names is a module, and none is named twice.
    func testTheDefaultOrderIsMadeOfRealModules() {
        let order = ModuleCatalog.defaultModuleOrder.split(separator: ",").map(String.init)
        XCTAssertEqual(Set(order).count, order.count, "a module is listed twice")
        for id in order {
            XCTAssertNotNil(ModuleCatalog.module(id), "\(id) is in the order and not in the catalog")
        }
    }

    /// SPEC: docs/spec.md — "Screen recording is asked for before a module that reads the screen opens".
    func testOnlyModulesThatReadTheScreenNeedScreenRecording() {
        XCTAssertEqual(ModuleCatalog.needsScreenRecording, ["ocr", "shot", "annotate"])
        XCTAssertFalse(ModuleCatalog.needsScreenRecording.contains("color"),
                       "the eyedropper samples through the system and records nothing")
        for id in ModuleCatalog.needsScreenRecording {
            XCTAssertNotNil(ModuleCatalog.module(id), "\(id) is not a module")
        }
    }

    func testBothMarkupModulesOwnSettings() {
        XCTAssertTrue(ModuleCatalog.hasSettings("shot"))
        XCTAssertTrue(ModuleCatalog.hasSettings("annotate"))
    }

    /// A group whose title is missing is a screen the wizard drops on the floor:
    /// the two lists used to be paired by position, and the pairing slipped.
    func testEveryOnboardingGroupNamesItsTitle() {
        let ids = ModuleCatalog.onboardingGroups.map(\.titleID)
        XCTAssertEqual(Set(ids).count, ids.count, "two groups share a title")
        for id in ids {
            XCTAssertFalse(id.isEmpty, "a group with no title is a screen with no heading")
        }
        XCTAssertEqual(ModuleCatalog.onboardingGroups.first { $0.modules.contains("shot") }?.titleID,
                       "onbGroupMarkup", "the markup pair has a screen of its own")
    }

    /// A module left out of the groups is one nobody learns exists.
    func testTheWizardShowsEveryModule() {
        let shown = Set(ModuleCatalog.onboardingGroups.flatMap(\.modules))
        for module in ModuleCatalog.modules {
            XCTAssertTrue(shown.contains(module.id), "\(module.id) is in no onboarding group")
        }
    }
}
