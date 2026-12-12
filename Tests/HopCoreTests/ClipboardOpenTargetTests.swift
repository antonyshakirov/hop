import XCTest
@testable import HopCore

final class ClipboardOpenTargetTests: XCTestCase {
    // MARK: - files and images

    func testFileEntryOpensItsFiles() {
        let item = ClipboardItem(text: "notes.txt", filePaths: ["/tmp/notes.txt"])
        XCTAssertEqual(ClipboardOpenTarget.target(for: item), .files(["/tmp/notes.txt"]))
    }

    func testFilesAreCapped() {
        let paths = (1...20).map { "/tmp/f\($0).txt" }
        let item = ClipboardItem(text: "f1.txt +19", filePaths: paths)
        guard case .files(let target) = ClipboardOpenTarget.target(for: item) else {
            return XCTFail("expected files")
        }
        XCTAssertEqual(target.count, ClipboardOpenTarget.maxFiles)
    }

    func testEmptyFileListIsNotOpenable() {
        let item = ClipboardItem(text: "notes.txt", filePaths: [])
        XCTAssertEqual(ClipboardOpenTarget.target(for: item), .none)
    }

    func testImageEntryOpensItsFile() {
        let item = ClipboardItem(text: "1280 × 800", imageFile: "abc.png")
        XCTAssertEqual(ClipboardOpenTarget.target(for: item), .image("abc.png"))
    }

    // MARK: - links

    func testBareLinkOpensInBrowser() {
        let item = ClipboardItem(text: "https://hop.tools")
        XCTAssertEqual(ClipboardOpenTarget.target(for: item),
                       .url(URL(string: "https://hop.tools")!))
    }

    func testLinkWithWhitespaceAroundItStillOpens() {
        let item = ClipboardItem(text: "  https://hop.tools \n")
        XCTAssertEqual(ClipboardOpenTarget.target(for: item),
                       .url(URL(string: "https://hop.tools")!))
    }

    func testLinkInsideProseIsNotOpenable() {
        XCTAssertEqual(ClipboardOpenTarget.target(for: ClipboardItem(text: "see https://hop.tools")), .none)
        XCTAssertEqual(ClipboardOpenTarget.target(for: ClipboardItem(text: "https://hop.tools is nice")), .none)
    }

    func testNonWebSchemesAreNotOpenable() {
        XCTAssertEqual(ClipboardOpenTarget.target(for: ClipboardItem(text: "ftp://example.com/x")), .none)
        XCTAssertEqual(ClipboardOpenTarget.target(for: ClipboardItem(text: "javascript:alert(1)")), .none)
    }

    func testHostlessUrlsAreNotOpenable() {
        XCTAssertEqual(ClipboardOpenTarget.target(for: ClipboardItem(text: "https://")), .none)
    }

    func testBareDomainWithoutSchemeIsNotOpenable() {
        XCTAssertEqual(ClipboardOpenTarget.target(for: ClipboardItem(text: "hop.tools")), .none)
    }

    // MARK: - paths as text

    func testAbsolutePathTextIsAPathCandidate() {
        XCTAssertEqual(ClipboardOpenTarget.target(for: ClipboardItem(text: "/tmp/notes.txt")),
                       .filePath("/tmp/notes.txt"))
    }

    func testRelativePathTextIsNotOpenable() {
        XCTAssertEqual(ClipboardOpenTarget.target(for: ClipboardItem(text: "tmp/notes.txt")), .none)
        XCTAssertEqual(ClipboardOpenTarget.target(for: ClipboardItem(text: "/")), .none)
    }

    // MARK: - the rest

    func testColorEntryIsNotOpenable() {
        let item = ClipboardItem(text: "#336699", colorHex: "336699")
        XCTAssertEqual(ClipboardOpenTarget.target(for: item), .none)
    }

    func testPlainTextIsNotOpenable() {
        XCTAssertEqual(ClipboardOpenTarget.target(for: ClipboardItem(text: "hello world")), .none)
        XCTAssertEqual(ClipboardOpenTarget.target(for: ClipboardItem(text: "")), .none)
    }
}

final class ClipboardOpenTargetRunnableTests: XCTestCase {
    func testAppsScriptsAndExecutablesAreRevealedNotOpened() {
        XCTAssertTrue(ClipboardOpenTarget.runs(path: "/Applications/Foo.app", isExecutableFile: false))
        XCTAssertTrue(ClipboardOpenTarget.runs(path: "/tmp/install.COMMAND", isExecutableFile: false))
        XCTAssertTrue(ClipboardOpenTarget.runs(path: "/usr/local/bin/tool", isExecutableFile: true))
    }

    func testDocumentsOpen() {
        XCTAssertFalse(ClipboardOpenTarget.runs(path: "/Users/me/notes.pdf", isExecutableFile: false))
        XCTAssertFalse(ClipboardOpenTarget.runs(path: "/Users/me/Folder", isExecutableFile: false))
    }
}
