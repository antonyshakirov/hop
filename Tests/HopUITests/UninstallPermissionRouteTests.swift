import XCTest
import HopCore
@testable import Hop

final class UninstallPermissionRouteTests: XCTestCase {
    private func trace(_ path: String, _ kind: AppUninstall.Kind, bytes: Int64) -> UninstallController.Trace {
        .init(candidate: .init(path: path, kind: kind, match: .identifier), bytes: bytes, ticked: true)
    }

    private let refused = NSError(domain: NSCocoaErrorDomain, code: NSFileWriteNoPermissionError)

    func testARefusedAppStoreBundleIsMovedByTheAdministratorAndCounted() {
        let app = "/Applications/Clockify Desktop.app"
        let container = "/Users/t/Library/Containers/com.clockify"
        var asked: [String] = []
        let outcome = UninstallController.removeFromDisk(
            [trace(app, .app, bytes: 300), trace(container, .container, bytes: 20)],
            trash: { path in if path == app || path == container { throw self.refused } },
            asAdmin: { paths in asked = paths; return Set(paths) })
        XCTAssertEqual(asked, [app])
        XCTAssertEqual(outcome.trashed, 1)
        XCTAssertEqual(outcome.bytes, 300)
        XCTAssertEqual(outcome.protected, [container])
        XCTAssertTrue(outcome.failed.isEmpty)
    }

    func testACancelledPasswordPromptIsAFailureNotAFullDiskAccessRequest() {
        let app = "/Applications/Clockify Desktop.app"
        let outcome = UninstallController.removeFromDisk(
            [trace(app, .app, bytes: 300)],
            trash: { _ in throw self.refused },
            asAdmin: { _ in [] })
        XCTAssertEqual(outcome.trashed, 0)
        XCTAssertEqual(outcome.failed, [app])
        XCTAssertTrue(outcome.protected.isEmpty)
    }

    func testOnlyTheAdministratorMovesThatWentThroughAreCounted() {
        let receipt = "/var/db/receipts/com.x.bom"
        let support = "/Library/Application Support/X"
        let outcome = UninstallController.removeFromDisk(
            [trace(receipt, .receipt, bytes: 1), trace(support, .systemSupport, bytes: 5)],
            trash: { _ in XCTFail("system paths skip the user's move") },
            asAdmin: { _ in [support] })
        XCTAssertEqual(outcome.trashed, 1)
        XCTAssertEqual(outcome.bytes, 5)
        XCTAssertEqual(outcome.failed, [receipt])
    }

    func testAPOSIXRefusalFromAppManagementAlsoGoesToTheAdministrator() {
        let app = "/Applications/Guarded.app"
        let posix = NSError(domain: NSCocoaErrorDomain, code: NSFileWriteUnknownError,
                            userInfo: [NSUnderlyingErrorKey: NSError(domain: NSPOSIXErrorDomain, code: Int(EPERM))])
        var asked: [String] = []
        let outcome = UninstallController.removeFromDisk(
            [trace(app, .app, bytes: 7), trace(app, .app, bytes: 7)],
            trash: { _ in throw posix },
            asAdmin: { paths in asked = paths; return Set(paths) })
        XCTAssertEqual(asked, [app], "a path listed twice is moved and counted once")
        XCTAssertEqual(outcome.trashed, 1)
        XCTAssertEqual(outcome.bytes, 7)
    }

    func testALockedLibraryFileIsAFailureNotAFullDiskAccessRequest() {
        let file = "/Users/t/Library/Application Support/X/locked"
        let posix = NSError(domain: NSCocoaErrorDomain, code: NSFileWriteUnknownError,
                            userInfo: [NSUnderlyingErrorKey: NSError(domain: NSPOSIXErrorDomain, code: Int(EPERM))])
        let outcome = UninstallController.removeFromDisk(
            [trace(file, .support, bytes: 1)], trash: { _ in throw posix }, asAdmin: { _ in
                XCTFail("a user file never goes to root"); return [] })
        XCTAssertEqual(outcome.failed, [file])
        XCTAssertTrue(outcome.protected.isEmpty)
    }

    func testAPathTheAdministratorStepRefusesFailsAloneAndTheRestStillMoves() {
        let daemon = "/Library/Application Support/X"
        let odd = "/var/db/x"
        var asked: [String] = []
        let outcome = UninstallController.removeFromDisk(
            [trace(daemon, .systemSupport, bytes: 2), trace(odd, .receipt, bytes: 3)],
            trash: { _ in }, asAdmin: { paths in asked = paths; return Set(paths) })
        XCTAssertEqual(asked, [daemon])
        XCTAssertEqual(outcome.trashed, 1)
        XCTAssertEqual(outcome.failed, [odd])
    }
}
