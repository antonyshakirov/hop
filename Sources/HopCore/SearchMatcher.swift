import Foundation

/// One matching engine for every search surface in the app — settings pages,
/// the handbook, the command palette, the clipboard. A query is a bag of
/// whitespace-separated tokens and every token must appear; a single
/// substring test fails the moment a user types two words, which is how
/// people actually search.
///
/// Comparisons are case- and diacritic-insensitive: the app speaks
/// twenty-two languages and a search that demands exact accents is a
/// search that fails.
public enum SearchMatcher {
    /// A candidate: a title that outranks body text when both match, plus
    /// the haystack the tokens are looked up in.
    public struct Candidate {
        public var title: String
        public var text: String

        public init(title: String, text: String) {
            self.title = title
            self.text = text
        }
    }

    private static let options: String.CompareOptions = [.caseInsensitive, .diacriticInsensitive]

    /// The tokens of a query, normalized for comparison.
    public static func tokens(_ query: String) -> [String] {
        query.components(separatedBy: .whitespacesAndNewlines)
            .map { $0.folding(options: .diacriticInsensitive, locale: nil) }
            .filter { !$0.isEmpty }
    }

    /// Whether every token of the query appears in the candidate's title or
    /// text. An empty query matches everything.
    public static func matches(_ candidate: Candidate, query: String) -> Bool {
        score(candidate, query: query) != nil
    }

    /// How well a candidate answers the query, or nil when it does not
    /// answer at all. Title hits outrank text hits and a whole-query title
    /// hit outranks everything — the palette's first row should be the page
    /// the user meant, not the longest document that mentions the words.
    public static func score(_ candidate: Candidate, query: String) -> Int? {
        let queryTokens = tokens(query)
        guard !queryTokens.isEmpty else { return 0 }

        let haystacks = [(candidate.title, 3), (candidate.text, 1)]
        var total = 0
        for token in queryTokens {
            var best: Int?
            for (haystack, weight) in haystacks {
                if haystack.range(of: token, options: options) != nil {
                    best = max(best ?? 0, weight)
                }
            }
            guard let hit = best else { return nil }
            total += hit
        }
        // The untokenized query found whole in the title is the strongest
        // signal there is: "settings" should beat "the settings panel
        // mentions settings twice".
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty,
           candidate.title.range(of: trimmed, options: options) != nil {
            total += 10
        }
        return total
    }

    /// The candidates that answer the query, best first, ties keeping their
    /// incoming order — the caller's order is already the order a person
    /// would have picked by hand.
    public static func rank<T>(_ items: [T], query: String,
                               title: (T) -> String, text: (T) -> String) -> [T] {
        items.enumerated()
            .compactMap { index, item in
                score(Candidate(title: title(item), text: text(item)), query: query)
                    .map { (index, $0, item) }
            }
            .sorted { lhs, rhs in
                lhs.1 != rhs.1 ? lhs.1 > rhs.1 : lhs.0 < rhs.0
            }
            .map(\.2)
    }
}
