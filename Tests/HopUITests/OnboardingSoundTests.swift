import XCTest
import HopCore
@testable import Hop

@MainActor
final class OnboardingSoundTests: XCTestCase {

    /// The compressed sequence: every legacy index, from any stored version,
    /// must land on the compressed step that carries the same content —
    /// a wizard left halfway before the update reopens where the person
    /// left, not at the start.
    func testLegacyIndicesLandOnTheMatchingCompressedStep() {
        // Version 2 laid out: 0 welcome, 1 setup, 2 privacy, 3...11 groups,
        // 12 layout, 13 permissions, 14 done.
        for index in 0...2 {
            XCTAssertEqual(OnboardStep.stored(OnboardStep.migratedIndex(index, from: 2)), .start,
                           "legacy \(index) should fold into start")
        }
        for index in 3...11 {
            XCTAssertEqual(OnboardStep.stored(OnboardStep.migratedIndex(index, from: 2)), .chooseTools,
                           "legacy group \(index) should fold into chooseTools")
        }
        // Layout folds into the merged tools screen: the arrangement questions
        // live in the same rows as the toggles now.
        XCTAssertEqual(OnboardStep.stored(OnboardStep.migratedIndex(12, from: 2)), .chooseTools)
        XCTAssertEqual(OnboardStep.stored(OnboardStep.migratedIndex(13, from: 2)), .permissions)
        XCTAssertEqual(OnboardStep.stored(OnboardStep.migratedIndex(14, from: 2)), .done)
    }

    func testOlderVersionsMigrateThroughTheChain() {
        // Version 0 and 1 indices renumber into version 2 first, then compress.
        // 0 welcome is start in every version.
        XCTAssertEqual(OnboardStep.stored(OnboardStep.migratedIndex(0, from: 0)), .start)
        XCTAssertEqual(OnboardStep.stored(OnboardStep.migratedIndex(1, from: 0)), .start)
        // A mid-groups index from version 0 (13 steps: groups at 3...9) ends in chooseTools.
        XCTAssertEqual(OnboardStep.stored(OnboardStep.migratedIndex(5, from: 0)), .chooseTools)
        // Version 1's last group indices reach chooseTools as well.
        XCTAssertEqual(OnboardStep.stored(OnboardStep.migratedIndex(10, from: 1)), .chooseTools)
        // Out-of-range indices restart rather than crash.
        XCTAssertEqual(OnboardStep.migratedIndex(-1, from: 0), 0)
        XCTAssertEqual(OnboardStep.migratedIndex(99, from: 0), 0)
        XCTAssertEqual(OnboardStep.migratedIndex(14, from: 1), 0)
    }

    func testVersion3ArrangeFoldsIntoTools() {
        // Five-step v3: 0 start, 1 chooseTools, 2 arrange, 3 permissions, 4 done.
        XCTAssertEqual(OnboardStep.stored(OnboardStep.migratedIndex(0, from: 3)), .start)
        XCTAssertEqual(OnboardStep.stored(OnboardStep.migratedIndex(1, from: 3)), .chooseTools)
        XCTAssertEqual(OnboardStep.stored(OnboardStep.migratedIndex(2, from: 3)), .chooseTools)
        XCTAssertEqual(OnboardStep.stored(OnboardStep.migratedIndex(3, from: 3)), .permissions)
        XCTAssertEqual(OnboardStep.stored(OnboardStep.migratedIndex(4, from: 3)), .done)
        XCTAssertEqual(OnboardStep.migratedIndex(5, from: 3), 0)
    }

    func testCurrentVersionIndicesAreIdentity() {
        for index in OnboardStep.ordered.indices {
            XCTAssertEqual(OnboardStep.migratedIndex(index, from: OnboardStep.sequenceVersion), index)
        }
    }

    func testStoredProgressMigratesOnlyOnceAcrossRelaunch() {
        let suite = "HopTests.OnboardingMigration." + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(5, forKey: SettingsKey.onboardingStep)   // a group screen in v0 terms
        OnboardStep.migrateStoredProgress(in: defaults)
        let first = defaults.integer(forKey: SettingsKey.onboardingStep)
        XCTAssertEqual(OnboardStep.stored(first), .chooseTools)
        XCTAssertEqual(defaults.integer(forKey: "onboardingSequenceVersion"), OnboardStep.sequenceVersion)
        OnboardStep.migrateStoredProgress(in: defaults)
        XCTAssertEqual(defaults.integer(forKey: SettingsKey.onboardingStep), first)
    }

    func testMergedSequenceIsFourSteps() {
        XCTAssertEqual(OnboardStep.ordered, [.start, .chooseTools, .permissions, .done])
    }
}
