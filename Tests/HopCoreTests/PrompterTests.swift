import XCTest
@testable import HopCore

/// SPEC: docs/spec.md — "Prompter".
final class PrompterTests: XCTestCase {

    func testSpeedStaysInsideItsRangeInStepsOfTwo() {
        XCTAssertEqual(PrompterSpeed.standard, 14)
        XCTAssertEqual(PrompterSpeed.faster(14), 16)
        XCTAssertEqual(PrompterSpeed.slower(14), 12)
        XCTAssertEqual(PrompterSpeed.faster(38), 40)
        XCTAssertEqual(PrompterSpeed.faster(40), 44)
        XCTAssertEqual(PrompterSpeed.slower(44), 40)
        XCTAssertEqual(PrompterSpeed.slower(40), 38)
        XCTAssertEqual(PrompterSpeed.faster(80), 80)
        XCTAssertEqual(PrompterSpeed.slower(4), 4)
        XCTAssertEqual(PrompterSpeed.clamped(100), 80)
        XCTAssertEqual(PrompterSpeed.clamped(-3), 4)
    }

    func testTheLastLineStopsOnTheReadingLevel() {
        var scroll = PrompterScroll(contentHeight: 1000, viewportHeight: 200, lineHeight: 34)
        XCTAssertEqual(scroll.maxOffset, 1000 - 17 - 94, accuracy: 0.001)
        scroll.advance(seconds: 3600, speed: 14)
        XCTAssertTrue(scroll.atEnd)
        let lastLineMiddleFromTop = scroll.contentHeight - scroll.lineHeight / 2 - scroll.offset
        XCTAssertEqual(lastLineMiddleFromTop, 200 * PrompterScroll.readingLevel, accuracy: 0.001)
    }

    /// 14 lines a minute at 34 pt lines is 7.93 pt a second.
    func testAutomaticScrollingMovesAtTheSetSpeed() {
        var scroll = PrompterScroll(contentHeight: 5000, viewportHeight: 200, lineHeight: 34)
        XCTAssertFalse(scroll.advance(seconds: 1.5, speed: 14))
        XCTAssertEqual(scroll.offset, 14 * 34 / 60 * 1.5, accuracy: 0.001)
        XCTAssertEqual(scroll.advance(seconds: 0, speed: 14), false)
    }

    func testWheelScrollingIsClampedToTheText() {
        var scroll = PrompterScroll(offset: 50, contentHeight: 1000, viewportHeight: 200, lineHeight: 34)
        scroll.scroll(by: 80)
        XCTAssertEqual(scroll.offset, 0)
        scroll.scroll(by: -5000)
        XCTAssertEqual(scroll.offset, scroll.maxOffset)
    }

    func testAShortTextHasNowhereToScroll() {
        let scroll = PrompterScroll(offset: 40, contentHeight: 60, viewportHeight: 200, lineHeight: 34)
        XCTAssertEqual(scroll.maxOffset, 0)
        XCTAssertEqual(scroll.offset, 0)
        XCTAssertEqual(scroll.progress, 0)
        XCTAssertTrue(scroll.atEnd)
    }

    func testPlayingToTheEndStopsExactlyOnIt() {
        var scroll = PrompterScroll(offset: 0, contentHeight: 1000, viewportHeight: 200, lineHeight: 30)
        scroll.offset = scroll.maxOffset - 0.2
        XCTAssertTrue(scroll.advance(seconds: 0.0001, speed: 4))
        XCTAssertEqual(scroll.offset, scroll.maxOffset)
        XCTAssertEqual(scroll.progress, 1)
    }

    func testAShortTextReadsAsFinishedOnceItWasPlayed() {
        var scroll = PrompterScroll(contentHeight: 60, viewportHeight: 200, lineHeight: 34)
        XCTAssertEqual(scroll.progress, 0)
        scroll.advance(seconds: 0.1, speed: 14)
        XCTAssertEqual(scroll.progress, 1)
        scroll.rewind()
        XCTAssertEqual(scroll.progress, 0)
    }

    func testRelayoutKeepsThePlaceAndClampsToTheNewEnd() {
        var scroll = PrompterScroll(offset: 300, contentHeight: 1000, viewportHeight: 200, lineHeight: 34)
        scroll.relayout(contentHeight: 1200, viewportHeight: 200, lineHeight: 34)
        XCTAssertEqual(scroll.offset, 300)
        scroll.relayout(contentHeight: 300, viewportHeight: 200, lineHeight: 34)
        XCTAssertEqual(scroll.offset, scroll.maxOffset)
    }

    func testProgressAndTimeLeft() {
        var scroll = PrompterScroll(contentHeight: 1000, viewportHeight: 200, lineHeight: 30)
        XCTAssertEqual(scroll.progress, 0)
        scroll.offset = scroll.maxOffset / 2
        XCTAssertEqual(scroll.progress, 0.5, accuracy: 0.0001)
        let perSecond = PrompterScroll.pointsPerSecond(speed: 12, lineHeight: 30)
        XCTAssertEqual(scroll.remainingSeconds(speed: 12), scroll.maxOffset / 2 / perSecond, accuracy: 0.001)
    }

    func testAutoFontFollowsTheLanguageOfTheText() {
        XCTAssertNil(PrompterFont.autoFamily(languageCode: "ru"))
        XCTAssertNil(PrompterFont.autoFamily(languageCode: "ar"), "the system font carries Arabic itself")
        XCTAssertEqual(PrompterFont.autoFamily(languageCode: "ja"), "Hiragino Sans")
        XCTAssertEqual(PrompterFont.autoFamily(languageCode: "zh"), "PingFang SC")
        XCTAssertEqual(PrompterFont.autoFamily(languageCode: "zh", traditionalChinese: true), "PingFang TC")
        XCTAssertEqual(PrompterFont.lineSpacingFactor(languageCode: "ur"), 1.3)
        XCTAssertTrue(PrompterFont.isRightToLeft(languageCode: "he"))
        XCTAssertFalse(PrompterFont.isRightToLeft(languageCode: "en"))
    }
}

final class PrompterLibraryTests: XCTestCase {
    private var directory: URL!
    private var library: PrompterLibrary!

    override func setUpWithError() throws {
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("prompter-tests-\(UUID().uuidString)")
        library = PrompterLibrary(directory: directory)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: directory)
    }

    func testAMissingFolderIsAnEmptyList() {
        XCTAssertEqual(library.list(), [])
    }

    func testCreateSaveAndReadBack() throws {
        let script = try library.create(title: "Intro", text: "Hello")
        XCTAssertEqual(script.id, "Intro")
        try library.save(id: script.id, text: "Hello again")
        XCTAssertEqual(library.load(id: "Intro")?.text, "Hello again")
        XCTAssertTrue(FileManager.default.fileExists(atPath: directory.appendingPathComponent("Intro.md").path))
    }

    func testATakenTitleIsNumbered() throws {
        _ = try library.create(title: "Untitled")
        let second = try library.create(title: "untitled")
        let third = try library.create(title: "Untitled")
        XCTAssertEqual(second.id, "untitled 2")
        XCTAssertEqual(third.id, "Untitled 3")
    }

    func testNewestEditComesFirst() throws {
        let old = try library.create(title: "Old")
        _ = try library.create(title: "New")
        try FileManager.default.setAttributes([.modificationDate: Date(timeIntervalSinceNow: -3600)],
                                              ofItemAtPath: library.fileURL(old.id).path)
        XCTAssertEqual(library.list().map(\.id), ["New", "Old"])
    }

    func testRenameMovesTheFileAndAvoidsTakenNames() throws {
        _ = try library.create(title: "A", text: "one")
        _ = try library.create(title: "B", text: "two")
        XCTAssertEqual(try library.rename(id: "A", to: "B"), "B 2")
        XCTAssertEqual(library.load(id: "B 2")?.text, "one")
        XCTAssertNil(library.load(id: "A"))
        XCTAssertEqual(try library.rename(id: "B 2", to: "B 2"), "B 2")
        XCTAssertEqual(try library.rename(id: "B", to: "b"), "b", "a case-only rename keeps the text")
        XCTAssertEqual(library.load(id: "b")?.text, "two")
    }

    func testDeleteRemovesTheFile() throws {
        _ = try library.create(title: "Gone")
        try library.delete(id: "Gone")
        XCTAssertEqual(library.list(), [])
    }

    func testTitlesAreMadeSafeForAFileName() {
        XCTAssertEqual(PrompterLibrary.sanitized("a/b:c"), "a-b-c")
        XCTAssertEqual(PrompterLibrary.sanitized("  ..hidden  "), "hidden")
        XCTAssertEqual(PrompterLibrary.sanitized("   "), "Untitled")
        XCTAssertEqual(PrompterLibrary.sanitized("two\nlines"), "two lines")
        XCTAssertEqual(PrompterLibrary.sanitized(String(repeating: "x", count: 300)).count, 120)
    }

    func testLongTitlesFitTheFileNameLimitInBytes() throws {
        for sample in ["日本語の題名", "👨‍👩‍👧‍👦", "é"] {
            let name = PrompterLibrary.sanitized(String(repeating: sample, count: 200))
            XCTAssertLessThanOrEqual(name.utf8.count + " 99.md".utf8.count, 255)
            XCTAssertFalse(name.isEmpty)
        }
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("prompter-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: directory) }
        let library = PrompterLibrary(directory: directory)
        let title = String(repeating: "日", count: 300)
        _ = try library.create(title: title)
        _ = try library.create(title: title)
        XCTAssertEqual(library.list().count, 2)
    }

    func testOtherFilesInTheFolderAreIgnored() throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Data("x".utf8).write(to: directory.appendingPathComponent("notes.txt"))
        try Data("x".utf8).write(to: directory.appendingPathComponent(".hidden.md"))
        _ = try library.create(title: "Real")
        XCTAssertEqual(library.list().map(\.id), ["Real"])
    }

    func testWordCount() {
        XCTAssertEqual(PrompterLibrary.wordCount("Hello, world! Это тест."), 4)
        XCTAssertEqual(PrompterLibrary.wordCount(""), 0)
    }
}
