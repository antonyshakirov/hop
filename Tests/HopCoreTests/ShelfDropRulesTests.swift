import XCTest
@testable import HopCore

final class ShelfDropRulesTests: XCTestCase {
    func testAnAppBundleIsAnApp() {
        XCTAssertEqual(ShelfDropRules.kind(path: "/Applications/Safari.app"), .app)
    }

    func testAPathWithoutExtensionIsAFolder() {
        XCTAssertEqual(ShelfDropRules.kind(path: "/Users/x/Documents"), .folder)
    }

    func testEverythingElseIsAFile() {
        XCTAssertEqual(ShelfDropRules.kind(path: "/Users/x/Desktop/note.pdf"), .file)
        XCTAssertEqual(ShelfDropRules.kind(path: "/Users/x/Downloads/picture.png"), .file)
    }

    func testTempIsVolatile() {
        XCTAssertTrue(ShelfDropRules.isVolatile(path: "/var/folders/xy/T/zipball.zip",
                                                temporaryDirectory: "/var/folders/xy/T/",
                                                cachesDirectory: "/Users/x/Library/Caches"))
    }

    func testCachesAreVolatile() {
        XCTAssertTrue(ShelfDropRules.isVolatile(path: "/Users/x/Library/Caches/download.part",
                                                temporaryDirectory: "/var/folders/xy/T/",
                                                cachesDirectory: "/Users/x/Library/Caches"))
    }

    func testTheDesktopIsNotVolatile() {
        XCTAssertFalse(ShelfDropRules.isVolatile(path: "/Users/x/Desktop/note.pdf",
                                                 temporaryDirectory: "/var/folders/xy/T/",
                                                 cachesDirectory: "/Users/x/Library/Caches"))
    }

    func testAResolvedTempPathDoesNotSlipPast() {
        // The system temp is a symlink into /private/var/folders; a path that
        // arrived already resolved is volatile all the same.
        XCTAssertTrue(ShelfDropRules.isVolatile(path: "/private/var/folders/xy/T/anything",
                                                temporaryDirectory: "/tmp/",
                                                cachesDirectory: nil))
    }

    func testTheTempRootItselfCounts() {
        XCTAssertTrue(ShelfDropRules.isVolatile(path: "/var/folders/xy/T",
                                                temporaryDirectory: "/var/folders/xy/T",
                                                cachesDirectory: nil))
    }

    func testCopyNamesKeepTheOriginalReadable() {
        let id = UUID()
        let name = ShelfDropRules.copyName(for: "/tmp/report.pdf", id: id)
        XCTAssertTrue(name.hasPrefix(id.uuidString.lowercased()))
        XCTAssertTrue(name.hasSuffix("-report.pdf"))
    }
}
