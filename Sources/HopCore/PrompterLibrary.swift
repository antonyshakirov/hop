import Foundation

/// One prompter script: a plain-text `.md` file whose name is the title.
public struct PrompterScript: Equatable, Identifiable, Sendable {
    public let id: String
    public var text: String
    public var modified: Date

    public var title: String { id }

    public init(id: String, text: String, modified: Date) {
        self.id = id
        self.text = text
        self.modified = modified
    }
}

/// The prompter's scripts as files in one folder, so they can be opened in any
/// editor and go away with Hop's other data.
/// SPEC: docs/spec.md — "Prompter", scripts.
public struct PrompterLibrary: Sendable {
    public static let fileExtension = "md"
    static let maxTitleLength = 120
    /// APFS allows 255 UTF-8 bytes per name; room is kept for " 99" and ".md".
    static let maxTitleBytes = 255 - 3 - 3 - 4

    public let directory: URL

    public init(directory: URL) {
        self.directory = directory
    }

    public func list() -> [PrompterScript] {
        let names = (try? FileManager.default.contentsOfDirectory(atPath: directory.path)) ?? []
        return names
            .filter { ($0 as NSString).pathExtension.lowercased() == Self.fileExtension && !$0.hasPrefix(".") }
            .compactMap { load(id: ($0 as NSString).deletingPathExtension) }
            .sorted { $0.modified != $1.modified ? $0.modified > $1.modified : $0.id < $1.id }
    }

    public func load(id: String) -> PrompterScript? {
        let url = fileURL(id)
        guard let data = try? Data(contentsOf: url) else { return nil }
        let text = String(decoding: data, as: UTF8.self)
        let attributes = try? FileManager.default.attributesOfItem(atPath: url.path)
        let modified = attributes?[.modificationDate] as? Date ?? .distantPast
        return PrompterScript(id: id, text: text, modified: modified)
    }

    public func create(title: String, text: String = "") throws -> PrompterScript {
        try ensureDirectory()
        let id = uniqueID(for: Self.sanitized(title))
        try save(id: id, text: text)
        return load(id: id) ?? PrompterScript(id: id, text: text, modified: Date())
    }

    public func save(id: String, text: String) throws {
        try ensureDirectory()
        try Data(text.utf8).write(to: fileURL(id), options: .atomic)
    }

    /// Renames the file; returns the id it ended up under, which differs from
    /// the title asked for when that name is taken or holds characters a file
    /// name cannot.
    public func rename(id: String, to title: String) throws -> String {
        let wanted = Self.sanitized(title)
        if wanted == id { return id }
        let newID = uniqueID(for: wanted, ignoring: id)
        if newID.lowercased() == id.lowercased() {
            // Case-only rename on a case-insensitive volume goes through a temporary name.
            let temp = fileURL(".rename-\(UUID().uuidString)")
            try FileManager.default.moveItem(at: fileURL(id), to: temp)
            try FileManager.default.moveItem(at: temp, to: fileURL(newID))
        } else {
            try FileManager.default.moveItem(at: fileURL(id), to: fileURL(newID))
        }
        return newID
    }

    public func delete(id: String) throws {
        try FileManager.default.removeItem(at: fileURL(id))
    }

    func fileURL(_ id: String) -> URL {
        directory.appendingPathComponent(id).appendingPathExtension(Self.fileExtension)
    }

    private func ensureDirectory() throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    private func uniqueID(for base: String, ignoring current: String? = nil) -> String {
        let taken = Set(list().map { $0.id.lowercased() }).subtracting(current.map { [$0.lowercased()] } ?? [])
        if !taken.contains(base.lowercased()) { return base }
        var number = 2
        while taken.contains("\(base) \(number)".lowercased()) { number += 1 }
        return "\(base) \(number)"
    }

    public static func sanitized(_ title: String) -> String {
        var name = title
            .replacingOccurrences(of: "/", with: "-")
            .replacingOccurrences(of: ":", with: "-")
            .components(separatedBy: .newlines).joined(separator: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        while name.hasPrefix(".") { name.removeFirst() }
        name = name.trimmingCharacters(in: .whitespaces)
        if name.count > maxTitleLength { name = String(name.prefix(maxTitleLength)) }
        if name.utf8.count > maxTitleBytes {
            var cut = ""
            for character in name {
                if cut.utf8.count + String(character).utf8.count > maxTitleBytes { break }
                cut.append(character)
            }
            name = cut
        }
        name = name.trimmingCharacters(in: .whitespaces)
        return name.isEmpty ? "Untitled" : name
    }

    public static func wordCount(_ text: String) -> Int {
        var count = 0
        text.enumerateSubstrings(in: text.startIndex..., options: [.byWords, .substringNotRequired]) { _, _, _, _ in
            count += 1
        }
        return count
    }
}
