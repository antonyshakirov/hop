import Foundation

/// What "open" means for a clipboard entry when the user shift-hovers a row:
/// a file entry opens its files, an image entry opens the stored PNG, a text
/// entry that IS a link opens in the browser, and one that is an existing
/// absolute path opens that file. Everything else has no target — a colour or
/// a paragraph of prose is not openable, so the gesture does nothing there.
/// Pure and in HopCore so the rules are unit-tested without AppKit; the view
/// owns the gesture and NSWorkspace.
public enum ClipboardOpenTarget: Equatable {
    case files([String])
    /// PNG file name in the images dir — the controller owns the location.
    case image(String)
    case url(URL)
    /// Text that looks like an absolute path. Existence is the caller's check:
    /// the rules never touch the disk.
    case filePath(String)
    case none

    /// The cap mirrors the hover preview's eight paths: opening is a batch of
    /// windows, and a copy of fifty files must not open fifty windows.
    public static let maxFiles = 8

    public static func target(for item: ClipboardItem) -> ClipboardOpenTarget {
        if let paths = item.filePaths, !paths.isEmpty {
            return .files(Array(paths.prefix(maxFiles)))
        }
        if let file = item.imageFile {
            return .image(file)
        }
        guard item.colorHex == nil else { return .none }
        let trimmed = item.text.trimmingCharacters(in: .whitespacesAndNewlines)
        // A link is the WHOLE entry: "see https://x" opening a browser on a
        // shift-hover would fire when the user never aimed at a link.
        if let url = webURL(trimmed) { return .url(url) }
        if isAbsolutePath(trimmed) { return .filePath(trimmed) }
        return .none
    }

    public static func webURL(_ text: String) -> URL? {
        guard !text.isEmpty,
              !text.contains(where: { $0.isWhitespace }),
              let url = URL(string: text),
              let scheme = url.scheme?.lowercased(),
              scheme == "http" || scheme == "https",
              url.host != nil
        else { return nil }
        return url
    }

    public static func isAbsolutePath(_ text: String) -> Bool {
        text.count > 1 && text.hasPrefix("/") && !text.contains("\0") && !text.contains("\n")
    }
}
