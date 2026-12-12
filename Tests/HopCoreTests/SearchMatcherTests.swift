import XCTest
@testable import HopCore

final class SearchMatcherTests: XCTestCase {
    private func candidate(_ title: String, text: String = "") -> SearchMatcher.Candidate {
        SearchMatcher.Candidate(title: title, text: text)
    }

    func testEmptyQueryMatchesEverything() {
        XCTAssertTrue(SearchMatcher.matches(candidate("timer"), query: ""))
        XCTAssertTrue(SearchMatcher.matches(candidate("timer"), query: "   "))
        XCTAssertEqual(SearchMatcher.score(candidate("timer"), query: ""), 0)
    }

    func testSingleTokenMatchesTitleAndText() {
        XCTAssertNotNil(SearchMatcher.score(candidate("hotkeys", text: "keyboard"), query: "hotkey"))
        XCTAssertNotNil(SearchMatcher.score(candidate("settings", text: "change the shortcut"), query: "shortcut"))
        XCTAssertNil(SearchMatcher.score(candidate("timer"), query: "shortcut"))
    }

    func testEveryTokenMustMatch() {
        let c = candidate("time tracker", text: "record sessions")
        XCTAssertNotNil(SearchMatcher.score(c, query: "time sessions"))
        XCTAssertNil(SearchMatcher.score(c, query: "time banana"))
    }

    func testCaseAndDiacriticInsensitive() {
        XCTAssertNotNil(SearchMatcher.score(candidate("Réglages"), query: "reglages"))
        XCTAssertNotNil(SearchMatcher.score(candidate("café"), query: "CAFE"))
    }

    func testTitleOutranksText() {
        let titleHit = candidate("clipboard", text: "")
        let textHit = candidate("modules", text: "the clipboard keeps history")
        let qt = SearchMatcher.score(titleHit, query: "clipboard")!
        let xh = SearchMatcher.score(textHit, query: "clipboard")!
        XCTAssertGreaterThan(qt, xh)
    }

    func testWholeQueryInTitleIsStrongest() {
        let exact = candidate("system settings")
        let scattered = candidate("system", text: "settings and more settings")
        XCTAssertGreaterThan(
            SearchMatcher.score(exact, query: "system settings")!,
            SearchMatcher.score(scattered, query: "system settings")!)
    }

    func testRankOrdersByScoreAndKeepsTieOrder() {
        let items = ["clipboard module", "general page", "clipboard handbook"]
        let ranked = SearchMatcher.rank(items, query: "clipboard",
                                        title: { $0 }, text: { _ in "" })
        XCTAssertEqual(ranked.first, "clipboard module")
        // ties keep incoming order
        let tied = SearchMatcher.rank(["a x", "b x"], query: "x", title: { $0 }, text: { _ in "" })
        XCTAssertEqual(tied, ["a x", "b x"])
    }
}
