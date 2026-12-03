import Darwin
import Foundation
import Security
import XCTest
@testable import HopHardwareKit

final class HardwareJournalTests: XCTestCase {
    private func directory() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("hardware-journal-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: false,
                                                attributes: [.posixPermissions: 0o700])
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        return url
    }

    private let release = HardwareIdentity.releaseApplication, dev = "com.antonshakirov.minimo.dev"

    func testJournalPathsAreSeparatePerApplication() {
        XCTAssertEqual(HardwareIdentity.journalPath(application: release), "/var/db/com.antonshakirov.hop-hardware")
        XCTAssertEqual(HardwareIdentity.journalPath(application: dev), "/var/db/com.antonshakirov.hop-hardware.dev")
    }

    func testReleaseLockWithOverridesDoesNotBlockDevUpdate() throws {
        let releaseJournal = FileHardwareJournal(path: try directory().path, expectedUID: geteuid())
        let devJournal = FileHardwareJournal(path: try directory().path, expectedUID: geteuid())
        try releaseJournal.acquire()
        try releaseJournal.save(HardwareRecovery(sleepDisabledBefore: false, lidOverrideApplied: true))
        let coordinator = HardwareCoordinator(backend: IdleBackend(), journal: devJournal, application: dev)
        let status = coordinator.handle(.init(.prepareUpdate, transaction: UUID()), owner: UUID(), user: 501)
        XCTAssertNotEqual(status.reason, .busy); XCTAssertTrue(status.maintenance)
        XCTAssertNil(try releaseJournal.load()?.maintenance)
    }

    func testLegacyCleanupRemovesOnlyDevMarker() throws {
        let url = try directory(), uid = geteuid()
        let journal = FileHardwareJournal(path: url.path, expectedUID: uid)
        let devMarker = HardwareMaintenance(transaction: UUID(), application: dev, user: 501)
        try journal.acquire()
        try journal.save(HardwareRecovery(maintenance: devMarker)); journal.release()
        XCTAssertTrue(FileHardwareJournal.clearLegacyMaintenance(path: url.path, expectedUID: uid, application: dev))
        try journal.acquire(); XCTAssertNil(try journal.load())

        let releaseMarker = HardwareMaintenance(transaction: UUID(), application: release, user: 501)
        let overrides = HardwareRecovery(sleepDisabledBefore: false, fans: [1], maintenance: releaseMarker, lidOverrideApplied: true)
        try journal.save(overrides); journal.release()
        XCTAssertTrue(FileHardwareJournal.clearLegacyMaintenance(path: url.path, expectedUID: uid, application: dev))
        try journal.acquire(); XCTAssertEqual(try journal.load(), overrides)
        var mixed = overrides; mixed.maintenance = devMarker
        try journal.save(mixed); journal.release()
        XCTAssertTrue(FileHardwareJournal.clearLegacyMaintenance(path: url.path, expectedUID: uid, application: dev))
        try journal.acquire()
        var expected = overrides; expected.maintenance = nil
        XCTAssertEqual(try journal.load(), expected)
    }

    func testLegacyCleanupSkipsBusyAndMissingJournals() throws {
        let url = try directory(), uid = geteuid()
        let holder = FileHardwareJournal(path: url.path, expectedUID: uid)
        let devMarker = HardwareMaintenance(transaction: UUID(), application: dev, user: 501)
        try holder.acquire(); try holder.save(HardwareRecovery(maintenance: devMarker))
        XCTAssertFalse(FileHardwareJournal.clearLegacyMaintenance(path: url.path, expectedUID: uid, application: dev))
        XCTAssertEqual(try holder.load()?.maintenance, devMarker)
        let missing = url.appendingPathComponent("absent").path
        XCTAssertTrue(FileHardwareJournal.clearLegacyMaintenance(path: missing, expectedUID: uid, application: dev))
        XCTAssertFalse(FileManager.default.fileExists(atPath: missing))
    }

    func testJournalPersistsAcrossReopenAndExcludesAnotherOwner() throws {
        let url = try directory()
        let journal = FileHardwareJournal(path: url.path, expectedUID: geteuid())
        let competitor = FileHardwareJournal(path: url.path, expectedUID: geteuid())
        try journal.acquire()
        XCTAssertThrowsError(try competitor.acquire())
        let record = HardwareRecovery(sleepDisabledBefore: false, fans: [0, 2])
        try journal.save(record)
        XCTAssertEqual(try journal.load(), record)
        journal.release()
        try competitor.acquire()
        XCTAssertEqual(try competitor.load(), record)
        try competitor.clear(); competitor.release()
        try journal.acquire(); XCTAssertNil(try journal.load()); journal.release()
    }

    func testSymlinksPermissionsAndMalformedRecordsAreRejected() throws {
        let url = try directory(), target = url.appendingPathComponent("target")
        try Data("untouched".utf8).write(to: target)
        let record = url.appendingPathComponent("recovery.json")
        try FileManager.default.createSymbolicLink(at: record, withDestinationURL: target)
        let journal = FileHardwareJournal(path: url.path, expectedUID: geteuid())
        try journal.acquire()
        XCTAssertThrowsError(try journal.load())
        XCTAssertEqual(try String(contentsOf: target), "untouched")
        try FileManager.default.removeItem(at: record)
        try Data("broken".utf8).write(to: record)
        try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: record.path)
        XCTAssertThrowsError(try journal.load())
        journal.release()
        let unsafe = try directory()
        try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: unsafe.path)
        XCTAssertThrowsError(try FileHardwareJournal(path: unsafe.path, expectedUID: geteuid()).acquire())
    }

    func testNativeClamshellPolicyDoesNotSleepAnOpenLidOrExternalDisplayMode() throws {
        XCTAssertTrue(try SystemHardwareBackend.closedLidRequiresSleep(lidClosed: true, causesSleep: true))
        XCTAssertFalse(try SystemHardwareBackend.closedLidRequiresSleep(lidClosed: false, causesSleep: true))
        XCTAssertFalse(try SystemHardwareBackend.closedLidRequiresSleep(lidClosed: true, causesSleep: false))
        XCTAssertFalse(try SystemHardwareBackend.closedLidRequiresSleep(lidClosed: false, causesSleep: nil))
        XCTAssertThrowsError(try SystemHardwareBackend.closedLidRequiresSleep(lidClosed: true, causesSleep: nil))
        XCTAssertThrowsError(try SystemHardwareBackend.closedLidRequiresSleep(lidClosed: nil, causesSleep: true))
    }

    func testLegacyRecoveryDecodesWithoutAppliedStageAndInvalidStagesAreRejected() throws {
        let legacy = try JSONDecoder().decode(HardwareRecovery.self,
            from: Data(#"{"sleepDisabledBefore":false,"fans":[]}"#.utf8))
        XCTAssertFalse(legacy.lidOverrideApplied); XCTAssertTrue(legacy.valid)
        let applied = HardwareRecovery(sleepDisabledBefore: false, lidOverrideApplied: true)
        XCTAssertTrue(applied.valid)
        XCTAssertEqual(try JSONDecoder().decode(HardwareRecovery.self,
            from: JSONEncoder().encode(applied)), applied)
        XCTAssertFalse(HardwareRecovery(sleepDisabledBefore: false, sleepOverrideRestored: true).valid)
        XCTAssertFalse(HardwareRecovery(lidOverrideApplied: true).valid)
        XCTAssertFalse(HardwareRecovery(sleepDisabledBefore: true, lidOverrideApplied: true).valid)
    }

    func testPowerReadbackIsExactAndMissingOrConflictingOutputIsUnknown() {
        XCTAssertEqual(SystemHardwareBackend.parseSleepDisabled(" sleep 10\n SleepDisabled 0\n"), false)
        XCTAssertEqual(SystemHardwareBackend.parseSleepDisabled("SleepDisabled 1\n"), true)
        for text in ["", "sleep 10", "SleepDisabled 10", "SleepDisabled unknown", "SleepDisabled 0\nSleepDisabled 1", "SleepDisabled 0 (1)"] {
            XCTAssertNil(SystemHardwareBackend.parseSleepDisabled(text))
        }
    }

    func testCodeRequirementRejectsUnknownIdentityAndParsesForBothAppVariants() throws {
        for app in HardwareIdentity.applications {
            for identifier in [app, app + HardwareIdentity.helperSuffix] {
                let text = try XCTUnwrap(HardwareIdentity.requirement(identifier: identifier, team: "ABCDEFGHIJ"))
                var requirement: SecRequirement?
                XCTAssertEqual(SecRequirementCreateWithString(text as CFString, [], &requirement), errSecSuccess)
                XCTAssertNotNil(requirement)
            }
        }
        XCTAssertNil(HardwareIdentity.requirement(identifier: "another.app", team: "ABCDEFGHIJ"))
        XCTAssertNil(HardwareIdentity.requirement(identifier: HardwareIdentity.applications[0], team: "A\" or true"))
    }
}

private final class IdleBackend: HardwareBackend {
    var fanDiagnostic: FanFailure? { nil }
    func observe() -> HardwareObservation { HardwareObservation() }
    func sleepDisabled() throws -> Bool { false }
    func setSleepDisabled(_ disabled: Bool) throws {}
    func restoreClosedLidBehavior() throws {}
    func setFans(_ targets: [Int: Double]) throws {}
    func restoreFans(_ indices: [Int]) throws {}
}
