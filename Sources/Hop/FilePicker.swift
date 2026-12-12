import AppKit
import UniformTypeIdentifiers

/// The app's only Open and Save panels. SPEC: docs/spec.md, "Shared components".
@MainActor
enum FilePicker {
    enum Pick { case files, folders, filesAndFolders }

    /// The chosen URLs; empty when cancelled or under `Snapshot.active`.
    static func open(_ pick: Pick = .files, multiple: Bool = false,
                     types: [UTType] = [], startIn directory: URL? = nil) -> [URL] {
        guard !Snapshot.active else { return [] }
        let panel = NSOpenPanel()
        panel.canChooseFiles = pick != .folders
        panel.canChooseDirectories = pick != .files
        panel.allowsMultipleSelection = multiple
        if !types.isEmpty { panel.allowedContentTypes = types }
        panel.directoryURL = directory
        raise(panel)
        guard panel.runModal() == .OK else { return [] }
        return panel.urls
    }

    /// SPEC: docs/spec.md, "Shared components": a picker opens above whatever of Hop's is on screen.
    private static func raise(_ panel: NSSavePanel) {
        let top = NSApp.windows.filter(\.isVisible).map(\.level.rawValue).max() ?? 0
        panel.level = NSWindow.Level(rawValue: max(top + 1, NSWindow.Level.modalPanel.rawValue))
        NSApp.activate(ignoringOtherApps: true)
    }

    /// The chosen destination; nil when cancelled or under `Snapshot.active`.
    static func save(name: String, types: [UTType] = [], startIn directory: URL? = nil) -> URL? {
        guard !Snapshot.active else { return nil }
        let panel = NSSavePanel()
        panel.nameFieldStringValue = name
        if !types.isEmpty { panel.allowedContentTypes = types }
        panel.directoryURL = directory
        raise(panel)
        guard panel.runModal() == .OK else { return nil }
        return panel.url
    }

    /// A save panel with a format menu under the name field. Picking a format
    /// swaps the name's extension and the type the panel enforces. Returns the
    /// destination and the index of the chosen format; nil when cancelled or
    /// under `Snapshot.active`.
    static func save(baseName: String, formats: [(title: String, type: UTType)], formatLabel: String,
                     startIn directory: URL? = nil) -> (url: URL, format: Int)? {
        guard !Snapshot.active, let first = formats.first else { return nil }
        let panel = NSSavePanel()
        panel.allowedContentTypes = [first.type]
        panel.nameFieldStringValue = baseName + "." + (first.type.preferredFilenameExtension ?? "")
        panel.directoryURL = directory
        let chooser = FormatChooser(panel: panel, baseName: baseName, formats: formats, label: formatLabel)
        panel.accessoryView = chooser.view
        raise(panel)
        guard panel.runModal() == .OK, let url = panel.url else { return nil }
        return (url, chooser.selected)
    }

    @MainActor
    private final class FormatChooser: NSObject {
        let view = NSStackView()
        private let popup = NSPopUpButton(frame: .zero, pullsDown: false)
        private let panel: NSSavePanel
        private let baseName: String
        private let formats: [(title: String, type: UTType)]
        var selected: Int { max(popup.indexOfSelectedItem, 0) }

        init(panel: NSSavePanel, baseName: String, formats: [(title: String, type: UTType)], label: String) {
            self.panel = panel
            self.baseName = baseName
            self.formats = formats
            super.init()
            popup.addItems(withTitles: formats.map(\.title))
            popup.target = self
            popup.action = #selector(changed)
            let caption = NSTextField(labelWithString: label)
            view.orientation = .horizontal
            view.spacing = 8
            view.edgeInsets = NSEdgeInsets(top: 10, left: 12, bottom: 10, right: 12)
            view.setViews([caption, popup], in: .leading)
        }

        @objc private func changed() {
            let type = formats[selected].type
            panel.allowedContentTypes = [type]
            // Keep a name the user already typed; only the extension follows the format.
            let typed = (panel.nameFieldStringValue as NSString).deletingPathExtension
            panel.nameFieldStringValue = (typed.isEmpty ? baseName : typed) + "." + (type.preferredFilenameExtension ?? "")
        }
    }
}
