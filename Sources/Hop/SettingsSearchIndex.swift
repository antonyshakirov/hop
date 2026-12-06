import Foundation
import HopCore

// SPEC: docs/spec.md — "Settings window", the search field.
// Test in SettingsSearchIndexTests.
/// One entry of the settings search: the page a match leads to, the title the
/// page carries, and the words that page answers to.
struct SettingsSearchEntry: Equatable {
    /// The page's own id, the same string the sidebar and `--settings-section`
    /// use.
    let section: String
    let title: String
    /// The words a query is matched against: the title, the page's subtitle
    /// and whatever else the page says about itself.
    let keywords: String

    init(section: String, title: String, keywords: String) {
        self.section = section
        self.title = title
        self.keywords = keywords
    }
}

/// The settings window's own search: the pages of the window, and the words
/// that lead to each of them. The window has thirty pages and no way to jump
/// to one, so a question like "where is the shortcut" means scrolling the
/// sidebar until the right entry happens to be on screen.
enum SettingsSearchIndex {
    /// Whether a page answers to the query. The comparison is case- and
    /// diacritic-insensitive: the window is in twenty-two languages and a
    /// search that demands exact accents is a search that fails.
    static func matches(_ entry: SettingsSearchEntry, query: String) -> Bool {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return true }
        let options: String.CompareOptions = [.caseInsensitive, .diacriticInsensitive]
        if entry.title.range(of: trimmed, options: options) != nil { return true }
        return entry.keywords.range(of: trimmed, options: options) != nil
    }

    /// The pages that answer to the query, in the order they were given. The
    /// order is the sidebar's own: the first match is the page a person would
    /// have picked by hand.
    static func filter(_ entries: [SettingsSearchEntry], query: String) -> [SettingsSearchEntry] {
        entries.filter { matches($0, query: query) }
    }
}
