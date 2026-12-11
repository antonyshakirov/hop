import AppKit
import Combine
import HopCore
import QuickLookThumbnailing
import UniformTypeIdentifiers
import os

/// The launcher module: grids of apps you keep at hand, so a program you open ten
/// times a day is one click away instead of a trip to the Applications folder.
///
/// There can be several grids — a short row on one space, a full square on
/// another — and each is its own module in the panel, so they are arranged the
/// same way every other module is.
@MainActor
final class AppShelvesController: ObservableObject {
    private static let log = Logger(subsystem: "com.antonshakirov.hop", category: "AppShelves")

    @Published private(set) var shelves: AppShelves

    private let storeDir: URL
    private var file: URL { storeDir.appendingPathComponent("app-shelves.json") }
    /// Icons are read from disk and cached: a grid redraws on every hover and
    /// asking the workspace each time made the panel stutter.
    private var iconCache: [String: NSImage] = [:]

    /// SPEC: docs/spec.md — "Onboarding", the module preview.
    private let demo: Bool

    init(demo: Bool = false) {
        self.demo = demo
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        storeDir = base.appendingPathComponent(Bundle.storageIdentifier, isDirectory: true)
        if Snapshot.active || demo {
            // Programs every Mac has, so a screenshot carries real icons rather
            // than an empty grid explaining how to fill it.
            let demo = ["/Applications/Safari.app", "/System/Applications/Mail.app",
                        "/System/Applications/Notes.app", "/System/Applications/Music.app",
                        "/System/Applications/Calendar.app", "/System/Applications/Photos.app",
                        "/System/Applications/Maps.app", "/System/Applications/Preview.app"]
                .filter { FileManager.default.fileExists(atPath: $0) }
                .map { path in
                    ShelfItem(path: path,
                              bundleIdentifier: Bundle(url: URL(fileURLWithPath: path))?.bundleIdentifier,
                              name: FileManager.default.displayName(atPath: path)
                                  .replacingOccurrences(of: ".app", with: ""))
                }
            shelves = AppShelves(shelves: [AppShelf(items: demo)])
            return
        }
        shelves = Self.load(from: storeDir.appendingPathComponent("app-shelves.json"))
    }

    // MARK: - Shelves

    /// A fresh grid, and the module key the panel should place for it.
    @discardableResult
    func addShelf() -> String {
        let shelf = shelves.addShelf()
        save()
        return shelf.moduleKey
    }

    func removeShelf(_ id: UUID) {
        shelves[id]?.items.forEach { discardParkedCopy($0.path) }
        shelves.removeShelf(id)
        save()
    }

    /// What this grid is called. Blank means "no name of its own" and the
    /// module falls back to the generic label.
    func setTitle(_ title: String, for shelfID: UUID) {
        guard var shelf = shelves[shelfID], shelf.title != title else { return }
        shelf.title = title
        shelves[shelfID] = shelf
        save()
    }

    /// How many icons this grid puts in a row, 3...9. The size follows from it,
    /// so this is also the "big icons" switch. Icons that no longer fit the
    /// eight rows a narrower grid holds stay in the file rather than being
    /// dropped: widening the grid again brings them back.
    func setColumns(_ columns: Int, for shelfID: UUID) {
        let value = AppShelf.clampColumns(columns)
        guard var shelf = shelves[shelfID], shelf.columns != value else { return }
        shelf.columns = value
        shelves[shelfID] = shelf
        save()
    }

    func setShowsLabels(_ shows: Bool, for shelfID: UUID) {
        guard var shelf = shelves[shelfID], shelf.showsLabels != shows else { return }
        shelf.showsLabels = shows
        shelves[shelfID] = shelf
        save()
    }

    /// Picks apps from disk. Dropping from Finder works, but a popover is an
    /// awkward drop target and nothing on screen said so — this is the path that
    /// can be found by looking at the module.
    func promptToAdd(to shelfID: UUID) {
        guard !demo else { return }
        for url in FilePicker.open(.filesAndFolders, multiple: true, types: [],
                                   startIn: URL(fileURLWithPath: "/Applications")) { add(path: url.path, to: shelfID) }
    }

    func shelf(withKey key: String) -> AppShelf? {
        guard let id = AppShelves.shelfID(fromModuleKey: key) else { return nil }
        return shelves[id]
    }

    // MARK: - Icons on a shelf

    /// Adds whatever was dropped: an app is parked as a launchable app, a
    /// folder opens in Finder, anything else opens with its default application.
    /// A file that lives somewhere the system cleans up — the temp folder, the
    /// caches — is copied into the shelf's own storage first: a shelf that
    /// referenced it would hold a dead icon within days.
    @discardableResult
    func add(path: String, to shelfID: UUID) -> Bool {
        guard var shelf = shelves[shelfID] else { return false }
        let parked = volatileCopy(path)
        let url = URL(fileURLWithPath: parked)
        let bundle = url.pathExtension.lowercased() == "app" ? Bundle(url: url) : nil
        var name = FileManager.default.displayName(atPath: parked)
        if url.pathExtension.lowercased() == "app" { name = name.replacingOccurrences(of: ".app", with: "") }
        let item = ShelfItem(path: parked, bundleIdentifier: bundle?.bundleIdentifier, name: name)
        guard shelf.add(item) else {
            discardParkedCopy(parked)
            return false
        }
        shelves[shelfID] = shelf
        save()
        return true
    }

    /// Copies a volatile file into the shelf storage and returns the copy's
    /// path; anything already living somewhere durable is returned unchanged.
    private func volatileCopy(_ path: String) -> String {
        guard ShelfDropRules.isVolatile(path: path) else { return path }
        let id = UUID()
        let target = shelfFilesDirectory.appendingPathComponent(ShelfDropRules.copyName(for: path, id: id))
        do {
            try FileManager.default.createDirectory(at: shelfFilesDirectory, withIntermediateDirectories: true)
            try FileManager.default.copyItem(at: URL(fileURLWithPath: path), to: target)
            return target.path
        } catch {
            Self.log.error("shelf volatile copy failed: \(error.localizedDescription, privacy: .public)")
            return path
        }
    }

    private var shelfFilesDirectory: URL {
        storeDir.appendingPathComponent("Shelf Files", isDirectory: true)
    }

    /// Only copies the shelf made itself are deleted; a path anywhere else
    /// belongs to the user.
    private func discardParkedCopy(_ path: String) {
        let parent = URL(fileURLWithPath: path).deletingLastPathComponent().standardizedFileURL.path
        guard !demo, parent == shelfFilesDirectory.standardizedFileURL.path else { return }
        try? FileManager.default.removeItem(atPath: path)
    }

    func remove(_ itemID: UUID, from shelfID: UUID) {
        guard var shelf = shelves[shelfID] else { return }
        if let item = shelf.items.first(where: { $0.id == itemID }) { discardParkedCopy(item.path) }
        shelf.remove(itemID)
        shelves[shelfID] = shelf
        save()
    }

    func move(_ itemID: UUID, to index: Int, in shelfID: UUID) {
        guard var shelf = shelves[shelfID] else { return }
        shelf.move(itemID, to: index)
        shelves[shelfID] = shelf
        save()
    }

    /// Opens the app. If it has moved since it was parked, the bundle id finds it
    /// again and the shelf quietly updates its path rather than failing.
    func launch(_ item: ShelfItem, from shelfID: UUID) {
        guard !Snapshot.active, !demo else { return }
        let manager = FileManager.default
        var url = URL(fileURLWithPath: item.path)
        if !manager.fileExists(atPath: item.path) {
            guard let bundle = item.bundleIdentifier,
                  let found = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundle) else {
                Self.log.info("shelf item is gone: \(item.name, privacy: .public)")
                return
            }
            url = found
            if var shelf = shelves[shelfID],
               let index = shelf.items.firstIndex(where: { $0.id == item.id }) {
                shelf.items[index].path = found.path
                shelves[shelfID] = shelf
                save()
            }
        }
        if url.pathExtension.lowercased() == "app" {
            let options = NSWorkspace.OpenConfiguration()
            options.activates = true
            NSWorkspace.shared.openApplication(at: url, configuration: options, completionHandler: nil)
        } else {
            // A document opens with its default application, a folder in
            // Finder — both are what a click on the real file would do.
            NSWorkspace.shared.open(url)
        }
    }

    /// The item's own look at the size the grid draws it: apps carry their
    /// icon, everything else asks Quick Look for the thumbnail a Finder window
    /// would show — a parked PDF reads as its first page, not as a generic
    /// sheet. Quick Look answers asynchronously, so the workspace icon stands
    /// in until the real thumbnail lands and redraws the grid.
    func icon(for item: ShelfItem) -> NSImage {
        if let cached = iconCache[item.path] { return cached }
        let icon = NSWorkspace.shared.icon(forFile: item.path)
        icon.size = NSSize(width: 44, height: 44)
        iconCache[item.path] = icon
        if item.path.hasSuffix(".app") == false {
            let path = item.path
            let request = QLThumbnailGenerator.Request(
                fileAt: URL(fileURLWithPath: path),
                size: CGSize(width: 88, height: 88),
                scale: 2,
                representationTypes: .thumbnail)
            QLThumbnailGenerator.shared.generateBestRepresentation(for: request) { [weak self] thumbnail, _ in
                guard let thumbnail else { return }
                let image = thumbnail.nsImage
                image.size = NSSize(width: 44, height: 44)
                Task { @MainActor in
                    guard self?.iconCache[path] !== image else { return }
                    self?.iconCache[path] = image
                    self?.objectWillChange.send()
                }
            }
        }
        return icon
    }

    // MARK: - Storage

    private static func load(from file: URL) -> AppShelves {
        guard let data = try? Data(contentsOf: file) else { return .empty }
        guard let decoded = try? JSONDecoder().decode(AppShelves.self, from: data) else {
            // Same rule as the other stores: an unreadable file is moved aside
            // once rather than overwritten silently.
            try? FileManager.default.moveItem(at: file, to: file.appendingPathExtension("bak"))
            return .empty
        }
        return decoded
    }

    private func save() {
        guard !Snapshot.active, !demo else { return }
        do {
            try FileManager.default.createDirectory(at: storeDir, withIntermediateDirectories: true)
            let data = try JSONEncoder().encode(shelves)
            try data.write(to: file, options: .atomic)
        } catch {
            Self.log.error("shelves save failed: \(error.localizedDescription, privacy: .public)")
        }
    }
}
