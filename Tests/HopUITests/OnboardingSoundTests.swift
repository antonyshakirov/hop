import XCTest
import HopCore
@testable import Hop

@MainActor
final class OnboardingSoundTests: XCTestCase {
    func testLegacyStepsKeepTheirMeaningWhenSoundGetsItsOwnScreen() {
        let expected: [OnboardStep] = [.welcome, .setup, .privacy,
            .modules(0), .modules(1), .modules(2), .modules(3), .modules(4),
            .modules(6), .modules(7), .layout, .permissions, .done]
        for index in expected.indices {
            let migrated = OnboardStep.migratedIndex(index, from: 0)
            XCTAssertEqual(OnboardStep.stored(migrated), expected[index], "legacy step \(index)")
        }
        XCTAssertEqual(OnboardStep.migratedIndex(-1, from: 0), 0)
        XCTAssertEqual(OnboardStep.migratedIndex(99, from: 0), 0)
        for index in OnboardStep.ordered.indices {
            XCTAssertEqual(OnboardStep.migratedIndex(index, from: OnboardStep.sequenceVersion), index)
        }
    }

    func testStepsBeforeThePrompterScreenKeepTheirMeaning() {
        let expected: [OnboardStep] = [.welcome, .setup, .privacy,
            .modules(0), .modules(1), .modules(2), .modules(3), .modules(4), .modules(5),
            .modules(6), .modules(7), .layout, .permissions, .done]
        for index in expected.indices {
            let migrated = OnboardStep.migratedIndex(index, from: 1)
            XCTAssertEqual(OnboardStep.stored(migrated), expected[index], "step \(index) before the prompter")
        }
        XCTAssertEqual(OnboardStep.migratedIndex(14, from: 1), 0)
    }

    func testStoredNetworkProgressMigratesOnlyOnceAcrossRelaunch() {
        let suite = "HopTests.OnboardingMigration." + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(8, forKey: SettingsKey.onboardingStep)
        OnboardStep.migrateStoredProgress(in: defaults)
        XCTAssertEqual(defaults.integer(forKey: SettingsKey.onboardingStep), 9)
        XCTAssertEqual(defaults.integer(forKey: "onboardingSequenceVersion"), OnboardStep.sequenceVersion)
        OnboardStep.migrateStoredProgress(in: defaults)
        XCTAssertEqual(defaults.integer(forKey: SettingsKey.onboardingStep), 9)
    }

    func testProgressStoredBeforeThePrompterScreenMovesPastIt() {
        let suite = "HopTests.OnboardingPrompter." + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(1, forKey: "onboardingSequenceVersion")
        defaults.set(9, forKey: SettingsKey.onboardingStep)
        OnboardStep.migrateStoredProgress(in: defaults)
        XCTAssertEqual(OnboardStep.stored(defaults.integer(forKey: SettingsKey.onboardingStep)),
                       .modules(ModuleGroup.all.firstIndex { $0.titleKey == .onbGroupNetwork }!))
    }

    func testStepsOfVersionTwoMoveBackPastTheMergedScreen() {
        let network = OnboardStep.index(of: .modules(ModuleGroup.all.firstIndex { $0.titleKey == .onbGroupNetwork }!))
        let merged = OnboardStep.index(of: .modules(ModuleGroup.all.firstIndex { $0.titleKey == .onbGroupSoundCamera }!))
        XCTAssertEqual(OnboardStep.migratedIndex(8, from: 2), merged)
        XCTAssertEqual(OnboardStep.migratedIndex(9, from: 2), merged)
        XCTAssertEqual(OnboardStep.migratedIndex(10, from: 2), network)
        XCTAssertEqual(OnboardStep.migratedIndex(14, from: 2), OnboardStep.ordered.count - 1)
        XCTAssertEqual(OnboardStep.migratedIndex(7, from: 2), 7)
        XCTAssertEqual(OnboardStep.migratedIndex(15, from: 2), 0)
        XCTAssertEqual(OnboardStep.migratedIndex(-1, from: 2), 0)
        let suite = "HopTests.OnboardingMerged." + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(2, forKey: "onboardingSequenceVersion")
        defaults.set(10, forKey: SettingsKey.onboardingStep)
        OnboardStep.migrateStoredProgress(in: defaults)
        XCTAssertEqual(defaults.integer(forKey: SettingsKey.onboardingStep), network)
    }

    func testStepsOfVersionThreeMovePastTheHotkeysScreen() {
        let order = OnboardStep.ordered
        let layout = order.firstIndex(of: .layout)!
        XCTAssertEqual(order[layout + 1], .hotkeys)
        XCTAssertEqual(OnboardStep.migratedIndex(layout, from: 3), layout)
        XCTAssertEqual(OnboardStep.migratedIndex(layout + 1, from: 3), order.firstIndex(of: .permissions))
        XCTAssertEqual(OnboardStep.migratedIndex(layout + 2, from: 3), order.count - 1)
        XCTAssertEqual(OnboardStep.migratedIndex(layout + 3, from: 3), 0)
        XCTAssertEqual(OnboardStep.migratedIndex(-1, from: 3), 0)
        XCTAssertEqual(OnboardStep.migratedIndex(3, from: 3), 3)
    }

    func testSoundAndThePrompterShareOneScreen() {
        let groups = ModuleGroup.all
        let sound = groups.firstIndex { $0.modules == ["sound", "prompter"] }!
        XCTAssertEqual(groups[sound].titleKey, .onbGroupSoundCamera)
        XCTAssertEqual(groups[sound - 1].titleKey, .onbGroupMac)
        XCTAssertEqual(groups.flatMap(\.modules).filter { $0 == "prompter" }.count, 1)
        let screen = groups.first { $0.titleKey == .onbGroupScreen }!
        XCTAssertFalse(screen.modules.contains("prompter"))
    }

    func testTranslationsStayWithTheirLanguageDespiteTableOrdering() {
        let titles: [AppLanguage: String] = [.sr: "аудио миксер", .ar: "مازج الصوت",
            .he: "מיקסר שמע", .fa: "میکسر صدا", .ur: "آڈیو مکسر"]
        for (language, title) in titles {
            XCTAssertEqual(L10n.t(.onbSoundTitle, language).replacingOccurrences(of: "\u{00A0}", with: " "), title)
        }
    }

    private final class Session: SoundMixingSession {
        var stops = 0
        func outputs(_ channels: [SoundMixerChannel]) {}
        func configure(_ channel: SoundMixerChannel) {}
        func stop() { stops += 1 }
    }

    func testNewsModuleSwitchClearsTheResumeChoiceBeforeReactivation() {
        let suite = "HopTests.SoundNews." + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let session = Session()
        var starts = 0
        let mixer = SoundMixerController(defaults: defaults, makeSession: { _ in
            starts += 1
            return session
        }, discover: { [] }, outputs: { [] })
        let model = AppModel(preview: true, mixerController: mixer, soundEnabled: { true })
        mixer.start()
        XCTAssertTrue(mixer.requested)
        model.stopSoundMixers()
        XCTAssertFalse(mixer.requested)
        XCTAssertFalse(mixer.running)
        mixer.resumeIfEnabled()
        XCTAssertEqual(starts, 1)
        XCTAssertEqual(session.stops, 1)
    }

    func testMacPicturesStayTogetherAndSoundIsOnTheNextScreen() {
        let groups = ModuleGroup.all
        let mac = groups.firstIndex { $0.titleKey == .onbGroupMac }!
        XCTAssertEqual(groups[mac].modules, ["system", "awake", "keyboard"])
        XCTAssertEqual(groups[mac + 1].modules, ["sound", "prompter"])
        XCTAssertEqual(groups.flatMap(\.modules).filter { $0 == "sound" }.count, 1)
    }

    func testSoundOnboardingUsesOneShortDescriptionInEveryLanguage() {
        for lang in AppLanguage.allCases {
            let body = L10n.t(.onbSoundBody, lang)
            XCTAssertFalse(body.isEmpty)
            XCTAssertFalse(body.contains("\n"))
            XCTAssertLessThan(body.count, 180, lang.rawValue)
        }
    }
}
