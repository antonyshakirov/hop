import AppKit
import HopCore
import SwiftUI

// SPEC: docs/spec.md — "Command palette".
// The app's one jump-to-anything surface: settings pages, handbook sections
// and app actions, searched by the same engine the settings window and the
// clipboard use. ⌘K toggles it while any Hop window is key.

/// What choosing a palette row does. The controller owns the window; the
/// app owns what the actions mean, so the palette stays a pure list.
enum PaletteAction: Equatable {
    /// Open the settings window on this section id.
    case settings(String)
    /// Open the settings window on the handbook page.
    case handbook
    /// Walk through setup again.
    case replayOnboarding
}

/// One row of the palette: what it says, the words it answers to, and the
/// action a click or ⏎ performs.
struct PaletteEntry: Identifiable, Equatable {
    let id: String
    let icon: String
    let title: String
    /// The quiet second line: which group the entry belongs to.
    let detail: String
    let keywords: String
    let action: PaletteAction
}

enum PaletteIndex {
    /// Every jump target, in the order a person would expect: app actions
    /// first (they are few and always wanted), then settings pages in the
    /// sidebar's order, then handbook sections.
    static func entries(lang: AppLanguage) -> [PaletteEntry] {
        var entries: [PaletteEntry] = [
            PaletteEntry(id: "action:replay-onboarding", icon: "arrow.counterclockwise",
                         title: "\(L10n.t(.setupReplayLabel, lang)) / \(L10n.t(.setupReplayButton, lang))",
                         detail: L10n.t(.settingsTitle, lang),
                         keywords: "\(L10n.t(.setupReplayLabel, lang)) \(L10n.t(.setupReplayButton, lang)) \(L10n.t(.setupReplayNote, lang))",
                         action: .replayOnboarding),
        ]
        let settingsGroup = L10n.t(.settingsTitle, lang)
        for page in SettingsSidebar.pages(lang: lang) {
            entries.append(PaletteEntry(id: "settings:\(page.id)", icon: page.icon,
                                        title: page.title, detail: settingsGroup,
                                        keywords: page.keywords, action: .settings(page.id)))
        }
        let handbookGroup = L10n.t(.guideTab, lang)
        entries.append(PaletteEntry(id: "handbook:general", icon: "book",
                                    title: L10n.t(.guideTab, lang),
                                    detail: handbookGroup,
                                    keywords: "\(L10n.t(.guideTab, lang)) \(t_body(.docGeneral, lang))",
                                    action: .handbook))
        for entry in ModuleCatalog.modules {
            let how = ModulePresentation.howKeys(entry.id)
            guard !how.isEmpty, let key = ModulePresentation.titleKey(entry.id) else { continue }
            let title = L10n.t(key, lang)
            let body = how.map { L10n.t($0, lang) }.joined(separator: "\n\n")
            entries.append(PaletteEntry(id: "handbook:\(entry.id)", icon: ModulePresentation.icon(entry.id),
                                        title: title, detail: handbookGroup,
                                        keywords: "\(title) \(body)", action: .handbook))
        }
        entries.append(PaletteEntry(id: "handbook:apps", icon: "app.badge",
                                    title: L10n.t(.appsLabel, lang),
                                    detail: handbookGroup,
                                    keywords: "\(L10n.t(.appsLabel, lang)) \(t_body(.docAppsFull, lang))",
                                    action: .handbook))
        return entries
    }

    private static func t_body(_ key: L10nKey, _ lang: AppLanguage) -> String {
        L10n.t(key, lang)
    }
}

@MainActor
final class CommandPaletteModel: ObservableObject {
    @Published var query = "" {
        didSet { if query != oldValue { selectedID = nil } }
    }
    @Published var selectedID: String?
    private(set) var entries: [PaletteEntry] = []

    var results: [PaletteEntry] {
        SearchMatcher.rank(entries, query: query,
                           title: { $0.title },
                           text: { "\($0.keywords) \($0.detail)" })
    }

    var selection: PaletteEntry? {
        let results = results
        guard !results.isEmpty else { return nil }
        if let selectedID, let index = results.firstIndex(where: { $0.id == selectedID }) {
            return results[index]
        }
        return results[0]
    }

    func reload(lang: AppLanguage) { entries = PaletteIndex.entries(lang: lang) }

    func move(_ delta: Int) {
        let results = results
        guard !results.isEmpty else { return }
        let current = selection.flatMap { sel in results.firstIndex { $0.id == sel.id } } ?? 0
        let next = max(0, min(results.count - 1, current + delta))
        selectedID = results[next].id
    }

    func choose(_ index: Int) -> PaletteEntry? {
        let results = results
        guard results.indices.contains(index) else { return nil }
        return results[index]
    }
}

enum PaletteKeys {
    enum Action: Equatable {
        case choose(Int), move(Int), dismiss
    }

    /// ⌘K toggles the palette itself; inside it, arrows move, ⏎ chooses,
    /// ⎋ and ⌘K dismiss, ⌘1–9 pick a row outright.
    static func action(keyCode: UInt16, modifiers: UInt) -> Action? {
        let chord = modifiers & ((1 << 20) | (1 << 19) | (1 << 18) | (1 << 17))
        if chord == 1 << 20 {
            if keyCode == 40 { return .dismiss } // ⌘K
            let digits: [UInt16] = [18, 19, 20, 21, 23, 22, 26, 28, 25]
            return digits.firstIndex(of: keyCode).map(Action.choose)
        }
        guard chord == 0 else { return nil }
        switch keyCode {
        case 125: return .move(1)
        case 126: return .move(-1)
        case 36, 76: return .choose(-1) // ⏎ picks the selection
        case 53: return .dismiss
        default: return nil
        }
    }
}

@MainActor
final class CommandPaletteController: NSObject, NSWindowDelegate {
    private(set) var window: NSPanel?
    let model = CommandPaletteModel()
    private let run: (PaletteAction) -> Void
    private var monitor: Any?

    init(run: @escaping (PaletteAction) -> Void) {
        self.run = run
        super.init()
    }

    var isVisible: Bool { window?.isVisible == true }

    func toggle() {
        if isVisible {
            dismiss()
            return
        }
        show()
    }

    func show() {
        model.query = ""
        model.selectedID = nil
        model.reload(lang: L10n.current)

        let window = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 560, height: 400),
            styleMask: [.titled, .closable, .fullSizeContentView], backing: .buffered, defer: false)
        window.title = L10n.t(.paletteTitle, L10n.current)
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.isReleasedWhenClosed = false
        window.hidesOnDeactivate = false
        window.delegate = self
        window.level = .floating
        window.appearance = NSAppearance(named: Theme.isDark ? .darkAqua : .aqua)
        window.backgroundColor = NSColor(Theme.background)
        let host = NSHostingController(rootView: CommandPaletteView(model: model,
            lang: L10n.current, choose: { [weak self] in self?.choose($0) }).hopLayoutDirection())
        host.sizingOptions = []
        window.contentViewController = host
        window.setContentSize(NSSize(width: 560, height: 400))
        window.layoutIfNeeded()
        if let screen = NSScreen.screens.first(where: { NSMouseInRect(NSEvent.mouseLocation, $0.frame, false) })
            ?? NSScreen.main {
            let visible = screen.visibleFrame
            // the palette floats in the upper third, where the eye already is
            window.setFrameOrigin(NSPoint(x: visible.midX - window.frame.width / 2,
                                          y: visible.maxY - window.frame.height - visible.height * 0.22))
        }
        self.window = window
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self, weak window] event in
            guard let self, let window, window.isVisible, event.window === window,
                  self.handle(keyCode: event.keyCode, modifiers: event.modifierFlags.rawValue,
                              editor: window.firstResponder as? NSTextView)
            else { return event }
            return nil
        }
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
    }

    @discardableResult
    func handle(keyCode: UInt16, modifiers: UInt, editor: NSTextView? = nil) -> Bool {
        guard editor?.hasMarkedText() != true else { return false }
        guard let action = PaletteKeys.action(keyCode: keyCode, modifiers: modifiers) else { return false }
        switch action {
        case .choose(let index):
            let entry: PaletteEntry?
            if index >= 0 {
                entry = model.choose(index)
            } else {
                entry = model.selection
            }
            if let entry { choose(entry) }
        case .move(let delta): model.move(delta)
        case .dismiss: dismiss()
        }
        return true
    }

    func choose(_ entry: PaletteEntry) {
        let action = entry.action
        dismiss()
        run(action)
    }

    func dismiss() {
        if let monitor { NSEvent.removeMonitor(monitor); self.monitor = nil }
        window?.orderOut(nil)
        window?.delegate = nil
        window = nil
    }

    func windowWillClose(_ notification: Notification) { dismiss() }
    func windowDidResignKey(_ notification: Notification) { dismiss() }
}

struct CommandPaletteView: View {
    @ObservedObject var model: CommandPaletteModel
    let lang: AppLanguage
    var choose: (PaletteEntry) -> Void
    var preview = false
    @State private var searchFocused = false

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 9) {
                Image(systemName: "magnifyingglass").foregroundStyle(Theme.textTertiary)
                if preview {
                    Text(model.query.isEmpty ? L10n.t(.searchLabel, lang) : model.query)
                        .font(Theme.font(.body)).foregroundStyle(Theme.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    SteadyField(text: $model.query, placeholder: L10n.t(.palettePlaceholder, lang),
                        size: 13, focus: $searchFocused)
                }
                Text("esc").font(Theme.font(.caption)).foregroundStyle(Theme.textTertiary)
            }
            .padding(10)
            .background(Theme.fieldBg, in: RoundedRectangle(cornerRadius: 8))

            if model.results.isEmpty {
                Text(L10n.t(.paletteEmpty, lang))
                    .font(Theme.font(.callout)).foregroundStyle(Theme.textSecondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if preview {
                VStack(spacing: 3) {
                    ForEach(Array(model.results.prefix(8).enumerated()), id: \.element.id) { index, entry in
                        row(entry, index: index)
                    }
                    Spacer(minLength: 0)
                }
            } else {
                ScrollViewReader { scroll in
                    ScrollView {
                        LazyVStack(spacing: 3) {
                            ForEach(Array(model.results.enumerated()), id: \.element.id) { index, entry in
                                row(entry, index: index).id(entry.id)
                            }
                        }
                    }
                    .onChange(of: model.selectedID) { _, id in
                        if let id { scroll.scrollTo(id) }
                    }
                }
            }
        }
        .padding(16).padding(.top, 18)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background)
        .onAppear { if !preview { searchFocused = true } }
    }

    private func row(_ entry: PaletteEntry, index: Int) -> some View {
        let selected = model.selection?.id == entry.id
        return Button { choose(entry) } label: {
            HStack(spacing: 10) {
                Image(systemName: entry.icon)
                    .foregroundStyle(Theme.textTertiary).frame(width: 20)
                VStack(alignment: .leading, spacing: 1) {
                    Text(entry.title).font(Theme.font(.callout))
                        .foregroundStyle(Theme.textPrimary)
                        .lineLimit(1)
                    Text(entry.detail).font(Theme.font(.micro))
                        .foregroundStyle(Theme.textTertiary)
                        .lineLimit(1)
                }
                Spacer(minLength: 8)
                if index < 9 {
                    Text("⌘ \(index + 1)").font(Theme.font(.caption)).foregroundStyle(Theme.textSecondary)
                }
            }
            .padding(.horizontal, 10).frame(height: 40)
            .background(selected ? Theme.chipBg : Theme.rowBg, in: RoundedRectangle(cornerRadius: 6))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain).hoverHighlight(6)
    }
}
