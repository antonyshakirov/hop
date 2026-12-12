import XCTest
import HopCore
@testable import Hop

final class ArchiveSweepTests: XCTestCase {
    func testLaunchSweepRemovesOlderStagingOnItsOwnQueue() throws {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("HopTests.ArchiveSweep." + UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: folder) }
        let old = folder.appendingPathComponent(
            ArchiveStaging.directoryName(sessionID: UUID(), operationID: UUID()))
        try FileManager.default.createDirectory(at: old, withIntermediateDirectories: true)

        let finished = expectation(description: "sweep finished")
        let label = LabelBox()
        ArchiveController.sweepOrphans(in: [folder], preserving: UUID()) {
            label.value = String(cString: __dispatch_queue_get_label(nil))
            finished.fulfill()
        }
        wait(for: [finished], timeout: 5)

        XCTAssertFalse(FileManager.default.fileExists(atPath: old.path))
        XCTAssertEqual(label.value, ArchiveController.sweepQueue.label)
    }
}

private final class LabelBox: @unchecked Sendable {
    var value = ""
}
