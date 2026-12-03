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

    func testJournalPathsAreSeparatePerApplicationAndUnknownIsRejected() {
        XCTAssertEqual(HardwareIdentity.journalPath(application: release), "/var/db/com.antonshakirov.hop-hardware")
        XCTAssertEqual(HardwareIdentity.journalPath(application: dev), "/var/db/com.antonshakirov.hop-hardware.dev")
        XCTAssertNil(HardwareIdentity.journalPath(application: "com.antonshakirov.minimo.other"))
        XCTAssertNil(FileHardwareJournal(application: "another.app"))
    }

    func testReleaseLockWithOverridesDoesNotBlockDevUpdate() throws {
        let root = try directory().appendingPathComponent("db").path, uid = geteuid()
        let releaseJournal = try XCTUnwrap(FileHardwareJournal(application: release, base: root, expectedUID: uid))
        let devJournal = try XCTUnwrap(FileHardwareJournal(application: dev, base: root, expectedUID: uid))
        try releaseJournal.acquire()
        try releaseJournal.save(HardwareRecovery(sleepDisabledBefore: false, lidOverrideApplied: true))
        let coordinator = HardwareCoordinator(backend: IdleBackend(), journal: devJournal, application: dev)
        let status = coordinator.handle(.init(.prepareUpdate, transaction: UUID()), owner: UUID(), user: 501)
        XCTAssertNotEqual(status.reason, .busy); XCTAssertTrue(status.maintenance)
        XCTAssertNil(try releaseJournal.load()?.maintenance)
        XCTAssertTrue(FileManager.default.fileExists(atPath: root))
        XCTAssertTrue(FileManager.default.fileExists(atPath: root + ".dev"))
    }

    private func legacyJournal(_ record: HardwareRecovery?) throws -> (String, FileHardwareJournal) {
        let url = try directory(), journal = FileHardwareJournal(path: url.path, expectedUID: geteuid())
        try journal.acquire()
        if let record { try journal.save(record) }
        journal.release()
        return (url.path, journal)
    }

    func testLegacyRecoveryRestoresOrphanOverridesAndDropsOnlyDevMarker() throws {
        let devMarker = HardwareMaintenance(transaction: UUID(), application: dev, user: 501)
        let orphan = HardwareRecovery(sleepDisabledBefore: false, fans: [1], maintenance: devMarker, lidOverrideApplied: true)
        let (path, journal) = try legacyJournal(orphan)
        let backend = IdleBackend()
        XCTAssertEqual(FileHardwareJournal.recoverLegacy(path: path, expectedUID: geteuid(), backend: backend, application: dev), .finished)
        XCTAssertEqual(backend.sleepSet, [false]); XCTAssertEqual(backend.fansRestored, [[1]]); XCTAssertEqual(backend.lidRestored, 1)
        try journal.acquire(); XCTAssertNil(try journal.load())
    }

    func testLegacyRecoveryKeepsReleaseMarker() throws {
        let releaseMarker = HardwareMaintenance(transaction: UUID(), application: release, user: 501)
        let devMarker = HardwareMaintenance(transaction: UUID(), application: dev, user: 501)
        let (path, journal) = try legacyJournal(HardwareRecovery(maintenance: releaseMarker))
        XCTAssertEqual(FileHardwareJournal.recoverLegacy(path: path, expectedUID: geteuid(), backend: IdleBackend(), application: dev), .finished)
        try journal.acquire(); XCTAssertEqual(try journal.load()?.maintenance, releaseMarker); journal.release()
        try journal.acquire(); try journal.save(HardwareRecovery(maintenance: devMarker)); journal.release()
        XCTAssertEqual(FileHardwareJournal.recoverLegacy(path: path, expectedUID: geteuid(), backend: IdleBackend(), application: dev), .finished)
        try journal.acquire(); XCTAssertNil(try journal.load())
    }

    func testLegacyRecoverySkipsHeldLockAndNeverCreatesTheDirectory() throws {
        let devMarker = HardwareMaintenance(transaction: UUID(), application: dev, user: 501)
        let orphan = HardwareRecovery(sleepDisabledBefore: false, maintenance: devMarker, lidOverrideApplied: true)
        let (path, holder) = try legacyJournal(orphan)
        let backend = IdleBackend()
        try holder.acquire()
        XCTAssertEqual(FileHardwareJournal.recoverLegacy(path: path, expectedUID: geteuid(), backend: backend, application: dev), .busy)
        XCTAssertTrue(backend.sleepSet.isEmpty); XCTAssertEqual(try holder.load(), orphan)
        let missing = path + "-absent"
        XCTAssertEqual(FileHardwareJournal.recoverLegacy(path: missing, expectedUID: geteuid(), backend: backend, application: dev), .finished)
        XCTAssertFalse(FileManager.default.fileExists(atPath: missing))
    }

    func testLegacyRecoveryFailureIsPermanentNotBusy() throws {
        let url = try directory()
        let journal = FileHardwareJournal(path: url.path, expectedUID: geteuid()); try journal.acquire(); journal.release()
        try Data("broken".utf8).write(to: url.appendingPathComponent("recovery.json"))
        try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: url.appendingPathComponent("recovery.json").path)
        XCTAssertEqual(FileHardwareJournal.recoverLegacy(path: url.path, expectedUID: geteuid(), backend: IdleBackend(), application: dev),
                       .failed(.restoreFailed))
        XCTAssertEqual(FileHardwareJournal.recoverLegacy(path: url.path, expectedUID: geteuid() &+ 1, backend: IdleBackend(), application: dev),
                       .failed(.unauthorized))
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
    var sleepSet: [Bool] = [], fansRestored: [[Int]] = [], lidRestored = 0
    var fanDiagnostic: FanFailure? { nil }
    func observe() -> HardwareObservation { HardwareObservation() }
    func sleepDisabled() throws -> Bool { sleepSet.last ?? false }
    func setSleepDisabled(_ disabled: Bool) throws { sleepSet.append(disabled) }
    func restoreClosedLidBehavior() throws { lidRestored += 1 }
    func setFans(_ targets: [Int: Double]) throws {}
    func restoreFans(_ indices: [Int]) throws { fansRestored.append(indices) }
}
