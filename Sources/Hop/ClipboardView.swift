import AppKit
import HopCore
import SwiftUI

/// Clipboard tab: recently copied texts; clicking a row puts it back
/// on the clipboard (the row keeps its position).
struct ClipboardView: View {
    @AppStorage(SettingsKey.clipboardToFile) private var saveToFile = false
    @AppStorage(SettingsKey.clipboardToFileAsk) private var saveToFileAsk = false
    @AppStorage(SettingsKey.clipboardToFileFormat) private var saveToFileFormat = "txt"
    /// The entry whose save just succeeded — its icon shows a tick meanwhile.
    @State private var savedId: UUID?
    @ObservedObject var clipboard: ClipboardController
    let lang: AppLanguage
    var screenVisibleHeight: CGFloat?
    var pasteIntoPreviousApp: () -> Void = {}
    /// Fired when the search field gains (true) / loses (false) focus, so the
    /// panel holds the keyboard while typing a query — otherwise the panel's
    /// global ⌘V would feed the converter and digits could drive the timer,
    /// same reason the tracker/to-do fields surface their editing state.
    var onSearchFocusChanged: ((Bool) -> Void)? = nil
    var onExpandedChanged: ((Bool) -> Void)? = nil

    @State private var copiedId: UUID?
    @State private var expanded = false
    @State private var query = ""
    @State private var searchFocused = false
    /// The row the pointer rests on, for the shift-hold open gesture.
    @State private var watchedRowId: UUID?
    /// The row shift is currently held over — it draws tinted, so the hold is
    /// not a dead gesture for the 0.4 s before the entry opens.
    @State private var shiftArmedId: UUID?
    @State private var shiftWatch: Task<Void, Never>?

    // collapsed — the user-chosen number of rows (1...10, default 3);
    // expanded — up to 20, BUT with a height ceiling:
    // the panel must fit under the menu bar, otherwise the NSPopover doesn't fit
    // and drifts to the screen edge ("panel on the right", buttons unreachable).
    // The ceiling is DYNAMIC — screen height minus headroom for the other
    // modules: a fixed 430 broke as soon as more modules were added.
    // The tail of the list is reached via inner scrolling. Do NOT remove the ceiling!
    /// Entries filtered by search (search only exists in the expanded state).
    private var filteredItems: [ClipboardController.Item] {
        let q = query.trimmingCharacters(in: .whitespaces)
        guard expanded, !q.isEmpty else { return clipboard.items }
        return clipboard.items.filter { $0.text.localizedCaseInsensitiveContains(q) }
    }

    /// How many ROWS are visible without scrolling (list window height);
    /// all entries remain reachable by scrolling even when collapsed.
    @AppStorage(ClipboardController.visibleRowsKey) private var visibleRows = ClipboardController.defaultVisibleRows
    private var visibleCount: Int {
        // collapsed shows the user-chosen number of rows (1...10, default 3);
        // the rest is always reachable by scrolling inside the fixed height
        expanded ? min(filteredItems.count, 20) : min(filteredItems.count, max(1, min(visibleRows, 10)))
    }
    private var expandedCeiling: CGFloat {
        PanelHeightLimit.clipboardCeiling(
            screenVisibleHeight: screenVisibleHeight ?? NSScreen.main?.visibleFrame.height)
    }
    private var height: CGFloat {
        let searchRow: CGFloat = expanded ? 40 : 0 // 32 field + spacing
        let content = CGFloat(max(visibleCount, 1)) * 36 + 28 + searchRow
        return expanded ? min(expandedCeiling, content) : content
    }
    private var canExpand: Bool { clipboard.items.count > visibleCount }

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                HStack(spacing: 5) {
                    Image(systemName: "doc.on.clipboard")
                        .font(.system(size: 10))
                    Text(L10n.t(.tabClipboard, lang))
                        .font(Theme.mono(10))
                }
                .foregroundStyle(Theme.textTertiary)
                .help(L10n.t(.tabClipboard, lang) + ": " + L10n.t(.purposeClipboard, lang))
                if canExpand {
                    // expand — on the left, next to the title; clear — on the opposite edge
                    Button {
                        let next = !expanded
                        onExpandedChanged?(next)
                        expanded = next // the panel grows downward without intermediate jumps
                    } label: {
                        // swap via opacity ONLY; geometryGroup detaches the icon
                        // from the layout animation — without it the panel height
                        // recalculation dragged the arrow away from its spot
                        ZStack {
                            Image(systemName: "arrow.up.left.and.arrow.down.right")
                                .opacity(expanded ? 0 : 1)
                            Image(systemName: "arrow.down.right.and.arrow.up.left")
                                .opacity(expanded ? 1 : 0)
                        }
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundStyle(Theme.textTertiary)
                        .animation(.easeInOut(duration: 0.2), value: expanded)
                        .frame(width: 20, height: 18)
                        .geometryGroup()
                        .contentShape(Rectangle())
                        .help(L10n.t(expanded ? .tipCollapse : .tipExpand, lang))
                    }
                    .buttonStyle(.plain)
                    .hoverHighlight(4)
                }
                Spacer()
                if !clipboard.items.isEmpty {
                    Button {
                        clipboard.clear()
                    } label: {
                        Text(L10n.t(.clipboardClear, lang))
                            .font(Theme.mono(9))
                            .foregroundStyle(Theme.textTertiary)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .hoverHighlight(4)
                    .help(L10n.t(.tipClipClear, lang))
                }
            }
            if expanded {
                // search only in the expanded state: the collapsed clipboard is already in view
                HStack(spacing: 6) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 9))
                        .foregroundStyle(Theme.textTertiary)
                    SteadyField(text: $query, placeholder: L10n.t(.searchLabel, lang),
                                size: 10, focus: $searchFocused)
                        .frame(height: 18)
                    if !query.isEmpty {
                        Button {
                            query = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 9))
                                .foregroundStyle(Theme.textTertiary)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .help(L10n.t(.tipClearSearch, lang))
                    }
                }
                .padding(.horizontal, 8)
                .frame(height: 32) // same as a clipboard row
                .background(Theme.fieldBg, in: RoundedRectangle(cornerRadius: 5))
            }
            if clipboard.items.isEmpty {
                Text(L10n.t(.clipboardEmpty, lang))
                    .font(Theme.mono(10))
                    .foregroundStyle(Theme.textTertiary)
                    .frame(maxHeight: .infinity)
            } else if Snapshot.active {
                // snapshots: ImageRenderer can't render ScrollView —
                // draw the visible rows as a flat stack
                VStack(spacing: 4) {
                    ForEach(filteredItems.prefix(visibleCount)) { item in
                        itemRow(item)
                    }
                }
                .frame(maxHeight: .infinity, alignment: .top)
            } else {
                ScrollView(showsIndicators: false) {
                    // SPEC: docs/spec.md — "Clipboard", the list is built as it scrolls.
                    LazyVStack(spacing: 4) {
                        ForEach(filteredItems) { item in
                            itemRow(item)
                        }
                    }
                }
            }
        }
        .frame(height: height, alignment: .top)
        .onChange(of: clipboard.items.count) { _, count in
            if count <= visibleCount { expanded = false }
        }
        .onChange(of: expanded) { _, isExpanded in
            onExpandedChanged?(isExpanded)
            if !isExpanded {
                query = ""
                searchFocused = false
            }
        }
        // Surface the field focus the same way the tracker/to-do fields do, so
        // the panel keeps the keyboard and its ⌘V doesn't hijack search paste.
        // Snapshots never carry live focus.
        .onChange(of: searchFocused) { _, focused in
            onSearchFocusChanged?(focused && !Snapshot.active)
        }
        // @State survives the popover hide/show and this view is torn down on a
        // space switch — report "not focused" so a stale focus can't linger in
        // the panel's editing gate after the clipboard leaves the space.
        .onDisappear {
            onSearchFocusChanged?(false)
            onExpandedChanged?(false)
            stopShiftWatch()
        }
    }

    private func itemRow(_ item: ClipboardController.Item) -> some View {
        let isCopied = copiedId == item.id
        return HStack(spacing: 4) {
            Button {
                // A shift-click is the impatient form of the shift-hold: same
                // target, no wait. Without it a user who found the gesture
                // would still copy the entry onto the pasteboard by reflex.
                if NSEvent.modifierFlags.contains(.shift), isOpenable(item) {
                    open(item)
                    return
                }
                clipboard.copy(item)
                markCopied(item)
            } label: {
                HStack(spacing: 6) {
                    // file entries lead with a small doc glyph, image entries with
                    // a thumbnail, picked colors with the color itself; all leave
                    // the label (a file name / dimensions / the notation)
                    if let color = ColorSwatch.color(item.colorHex) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(color)
                            .frame(width: 16, height: 16)
                            // a white swatch would vanish on the light theme
                            .overlay(RoundedRectangle(cornerRadius: 3)
                                .stroke(Theme.controlStroke, lineWidth: 1))
                    } else if item.filePaths != nil {
                        Image(systemName: "doc")
                            .font(.system(size: 11))
                            .foregroundStyle(Theme.textTertiary)
                            .frame(width: 16)
                    } else if let file = item.imageFile, let thumb = ClipThumbCache.image(file) {
                        Image(nsImage: thumb)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 26, height: 16)
                            .clipShape(RoundedRectangle(cornerRadius: 3))
                    }
                    Text(oneLine(item))
                        .font(Theme.mono(10))
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
                // text truncates a bit earlier — the icons need breathing room
                .padding(.trailing, 10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .frame(height: 32)
                .contentShape(Rectangle())
            }
            .buttonStyle(ClipboardRowStyle(isCopied: isCopied))
            .accessibilityHint(L10n.t(.clipRowHint, lang))
            .background(ClipboardHoverAnchor(id: item.id,
                text: ClipboardHoverPreview.text(for: item), imageFile: item.imageFile, lang: lang))

            // swap without changing geometry: the icons and the "copied" mark live
            // in one fixed-height layer — the row doesn't twitch
            ZStack(alignment: .trailing) {
                HStack(spacing: 4) {
                    // Leftmost, before copy and paste: it acts on the entry
                    // rather than on the pasteboard, and only a text entry has
                    // a document in it — an image or a copied file has nothing
                    // to write.
                    if saveToFile, item.imageFile == nil, item.filePaths == nil {
                        // The written file is somewhere else on disk, so the
                        // row is the only place that can say it happened: the
                        // icon becomes a green tick and comes back a few
                        // seconds later. A cancelled save panel returns nothing
                        // and the tick never appears.
                        if savedId == item.id {
                            Image(systemName: "checkmark")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(Theme.accentGreen)
                                .frame(width: 22, height: 20)
                                .transition(.opacity)
                        } else {
                            rowIcon("square.and.arrow.down", help: L10n.t(.clipSaveToFile, lang)) {
                                let saved = clipboard.saveAsDocument(
                                    item, askForLocation: saveToFileAsk,
                                    format: ClipboardDocument.Format.named(saveToFileFormat))
                                if saved != nil { markSaved(item) }
                            }
                        }
                    }
                    rowIcon("doc.on.doc", help: L10n.t(.tipCopy, lang)) {
                        clipboard.copy(item)
                        markCopied(item)
                    }
                    rowIcon("text.insert", help: L10n.t(.tipPasteInto, lang)) {
                        markCopied(item)
                        clipboard.copyAndPaste(item, deliverPaste: pasteIntoPreviousApp)
                    }
                }
                .opacity(isCopied ? 0 : 1)
                // SPEC: docs/spec.md — "Saying where the picture went": a tick
                // on its own is the one confirmation that says no word.
                HStack(spacing: 4) {
                    Text(L10n.t(.clipboardCopied, lang))
                        .font(Theme.mono(9, weight: .semibold))
                    Image(systemName: "checkmark")
                        .font(.system(size: 10, weight: .bold))
                }
                .foregroundStyle(Theme.accentGreen)
                .opacity(isCopied ? 1 : 0)
            }
            .frame(height: 20)
        }
        .padding(.horizontal, 8)
        .background(shiftArmedId == item.id ? Theme.chipBg : Theme.rowBg,
                    in: RoundedRectangle(cornerRadius: 5))
        .contentShape(Rectangle())
        .onHover { inside in updateRowHover(item, inside: inside) }
        .menuTargetOutline(5)
        // SPEC: docs/spec.md — "Clipboard", the row's right-click menu.
        .contextMenu {
            Button(L10n.t(.tipCopy, lang).capitalizedFirst) {
                clipboard.copy(item)
                markCopied(item)
            }
            Button(L10n.t(.tipPasteInto, lang).capitalizedFirst) {
                markCopied(item)
                clipboard.copyAndPaste(item, deliverPaste: pasteIntoPreviousApp)
            }
            if item.imageFile == nil, item.filePaths == nil {
                Button(L10n.t(.clipSaveToFile, lang).capitalizedFirst + "…") {
                    let saved = clipboard.saveAsDocument(
                        item, askForLocation: true,
                        format: ClipboardDocument.Format.named(saveToFileFormat))
                    if saved != nil { markSaved(item) }
                }
            }
        }
        .animation(.easeOut(duration: 0.12), value: isCopied)
        .animation(.easeOut(duration: 0.12), value: savedId == item.id)
    }

    private func rowIcon(_ symbol: String, help: String? = nil,
                         action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Theme.textSecondary)
                .frame(width: 22, height: 20)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .hoverHighlight(4)
        .help(help ?? "")
    }

    /// The tick that replaces the save icon after a file is written. Longer than
    /// the copy tick: copying is confirmed by the thing you paste a second later,
    /// while a saved file gives no other sign that it exists.
    private func markSaved(_ item: ClipboardController.Item) {
        savedId = item.id
        Task {
            try? await Task.sleep(for: .seconds(4))
            if savedId == item.id { savedId = nil }
        }
    }

    private func markCopied(_ item: ClipboardController.Item) {
        copiedId = item.id
        Task {
            try? await Task.sleep(for: .seconds(1))
            if copiedId == item.id { copiedId = nil }
        }
    }

    // MARK: - Shift-hover open

    /// SPEC: docs/spec.md — "Clipboard", the shift-hold open gesture.
    /// Entering a row arms the watch, leaving it disarms. Row order of the two
    /// events is not guaranteed when the pointer crosses straight from one row
    /// into the next, so the leave only cancels when it belongs to the watched
    /// row.
    private func updateRowHover(_ item: ClipboardController.Item, inside: Bool) {
        guard !Snapshot.active else { return }
        if inside {
            watchedRowId = item.id
            startShiftWatch(item)
        } else if watchedRowId == item.id {
            watchedRowId = nil
            stopShiftWatch()
        }
    }

    /// Polls the modifier flags while a row is hovered: a flagsChanged monitor
    /// only fires for the app that owns the keyboard, and the panel does not
    /// always. 50 ms for the seconds a hover lasts is nothing, and it can never
    /// miss a press that happened between events.
    private func startShiftWatch(_ item: ClipboardController.Item) {
        stopShiftWatch()
        guard isOpenable(item) else { return }
        let armed = $shiftArmedId
        // A binding reads LIVE state inside the loop — the struct value the
        // task captured is stale the moment any redraw happens. It matters for
        // the search field: typing capitals holds shift, and the pointer often
        // rests over a row meanwhile, so a focused field must disarm the hold.
        let searchFocused = $searchFocused
        shiftWatch = Task { @MainActor in
            var heldSince: Date?
            var fired = false
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(50))
                guard !Task.isCancelled else { return }
                if NSEvent.modifierFlags.contains(.shift), !searchFocused.wrappedValue {
                    armed.wrappedValue = item.id
                    let now = Date()
                    let since = heldSince ?? now
                    heldSince = since
                    if !fired, now.timeIntervalSince(since) >= 0.4 {
                        fired = true
                        armed.wrappedValue = nil
                        open(item)
                    }
                } else {
                    // releasing shift re-arms the gesture, so several entries
                    // can be opened in one hover session without re-entering
                    heldSince = nil
                    fired = false
                    armed.wrappedValue = nil
                }
            }
        }
    }

    private func stopShiftWatch() {
        shiftWatch?.cancel()
        shiftWatch = nil
        shiftArmedId = nil
    }

    /// What the gesture can open. Existence is checked here rather than at
    /// fire time so a dead row never even tints: a file entry whose files are
    /// all gone and a text path pointing nowhere have no target.
    private func isOpenable(_ item: ClipboardController.Item) -> Bool {
        switch ClipboardOpenTarget.target(for: item) {
        case .none:
            return false
        case .files(let paths):
            return paths.contains { FileManager.default.fileExists(atPath: $0) }
        case .image(let file):
            let path = ClipboardController.imagesDir.appendingPathComponent(file).path
            return FileManager.default.fileExists(atPath: path)
        case .filePath(let path):
            return FileManager.default.fileExists(atPath: path)
        case .url:
            return true
        }
    }

    private func open(_ item: ClipboardController.Item) {
        switch ClipboardOpenTarget.target(for: item) {
        case .files(let paths):
            for path in paths where FileManager.default.fileExists(atPath: path) {
                NSWorkspace.shared.open(URL(fileURLWithPath: path))
            }
        case .image(let file):
            NSWorkspace.shared.open(ClipboardController.imagesDir.appendingPathComponent(file))
        case .url(let url):
            NSWorkspace.shared.open(url)
        case .filePath(let path):
            if FileManager.default.fileExists(atPath: path) {
                NSWorkspace.shared.open(URL(fileURLWithPath: path))
            }
        case .none:
            break
        }
    }

    private func oneLine(_ item: ClipboardController.Item) -> String {
        Substitutions.isolate(ClipPreviewCache.line(for: item))
    }
}

/// Highlights the text instantly on press (isPressed), without waiting for release.
private struct ClipboardRowStyle: ButtonStyle {
    let isCopied: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(
                configuration.isPressed || isCopied ? Theme.textPrimary : Theme.listText
            )
    }
}

/// Downscaled thumbnails for image entries: the stored PNGs are full-size
/// screenshots, decoding them per render would chew memory and CPU.
@MainActor
/// The row label of an entry, worked out once. `ClipboardRules.previewLine`
/// walks the text, and an entry holds up to 20 000 characters; the panel
/// rebuilds its rows on every publish of the model, so the walk used to run
/// per row per redraw.
enum ClipPreviewCache {
    private static let cache = NSCache<NSString, NSString>()

    static func line(for item: ClipboardController.Item) -> String {
        let key = item.id.uuidString as NSString
        if let cached = cache.object(forKey: key) { return cached as String }
        let line = ClipboardRules.previewLine(item.text) as NSString
        cache.setObject(line, forKey: key)
        return line as String
    }
}

enum ClipThumbCache {
    private static let cache = NSCache<NSString, NSImage>()

    static func image(_ file: String) -> NSImage? {
        if let cached = cache.object(forKey: file as NSString) { return cached }
        let url = ClipboardController.imagesDir.appendingPathComponent(file)
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
              let cg = CGImageSourceCreateThumbnailAtIndex(source, 0, [
                  kCGImageSourceCreateThumbnailFromImageAlways: true,
                  kCGImageSourceThumbnailMaxPixelSize: 80,
              ] as CFDictionary)
        else { return nil }
        let thumb = NSImage(cgImage: cg, size: .zero)
        cache.setObject(thumb, forKey: file as NSString)
        return thumb
    }
}
