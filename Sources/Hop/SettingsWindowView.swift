import SwiftUI
import HopCore

/// Which page the settings window shows. The raw id is what `--settings-section`
/// takes and what the window is left on.
/// SPEC: docs/spec.md — "Settings window".
enum SettingsSelection: Hashable {
    case general, menuBar, spaces, hotkeys, permissions, updates, guide, about, plugins, automation
    case module(String)

    var id: String {
        switch self {
        case .general: return "general"
        case .menuBar: return "menu-bar"
        case .spaces: return "layout"
        case .hotkeys: return "hotkeys"
        case .permissions: return "permissions"
        case .updates: return "updates"
        case .plugins: return "plugins"
        case .automation: return "automation"
        case .guide: return "guide"
        case .about: return "about"
        case .module(let key): return "\(Self.modulePrefix)\(key)"
        }
    }

    static let modulePrefix = "module:"

    /// The ids the older chip switcher took keep working: "timer" and "monitor"
    /// were sections of their own and are now the pages of those two modules.
    init(id: String) {
        switch id {
        case "menu-bar": self = .menuBar
        case "layout": self = .spaces
        case "hotkeys": self = .hotkeys
        case "permissions": self = .permissions
        case "updates": self = .updates
        case "plugins": self = .plugins
        case "automation": self = .automation
        case "guide": self = .guide
        case "about": self = .about
        case "modules": self = .spaces
        case "timer": self = .module("timer")
        case "monitor": self = .module("system")
        default:
            if id.hasPrefix(Self.modulePrefix) {
                self = .module(String(id.dropFirst(Self.modulePrefix.count)))
            } else {
                self = .general
            }
        }
    }
}

/// A group of settings drawn as one block: a filled, outlined card with its
/// rows inside. Groups are what a page is read by — a wall of rows on a flat
/// window has nothing to hold on to.
struct SettingsCard<Content: View>: View {
    var spacing: CGFloat = 14
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: spacing) { content() }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 10).fill(Theme.rowBg))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.divider, lineWidth: 1))
    }
}

/// The hairline between two rows of a card: a page of switches is read line by
/// line, and a line needs an edge to be read along.
struct SettingsRule: View {
    var body: some View {
        Rectangle()
            .fill(Theme.divider)
            .frame(height: 1)
            .padding(.vertical, -2)
    }
}

/// The caption above a card: what the group of settings is.
struct SettingsGroupLabel: View {
    let title: String

    var body: some View {
        Text(title)
            .font(Theme.mono(9, weight: .semibold))
            .foregroundStyle(Theme.textTertiary)
            .textCase(.uppercase)
            .tracking(0.6)
            .padding(.leading, 2)
    }
}

/// The explanatory line under a setting's title: one step under the title in
/// size, in the tertiary ink, and never wider than the title's own column —
/// the control on the trailing edge is not part of the sentence, so the text
/// stops short of it instead of running underneath it.
struct SettingsNote: View {
    let text: String

    var body: some View {
        Text(text)
            .font(Theme.mono(10))
            .foregroundStyle(Theme.textTertiary)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// A labelled switch with its explanation, the house shape for a setting that
/// needs a sentence: the title and the switch share the first line, the note
/// sits under the title with air around it, and the note's column ends before
/// the switch begins so the two never touch.
struct SettingsSwitchRow: View {
    let title: String
    let note: String?
    @Binding var isOn: Bool

    init(_ title: String, note: String? = nil, isOn: Binding<Bool>) {
        self.title = title
        self.note = note
        self._isOn = isOn
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SettingsNoteLayout.noteGap) {
            HStack(spacing: 12) {
                Text(title)
                    .font(Theme.mono(12))
                    .foregroundStyle(Theme.textPrimary)
                Spacer(minLength: 12)
                Theme.MiniSwitch(isOn: $isOn)
            }
            if let note {
                SettingsNote(text: note)
                    .padding(.trailing, SettingsNoteLayout.controlReserve)
            }
        }
        .help(title)
    }
}

/// The settings window's left column: the sections, then every module of the
/// registry in panel order.
struct SettingsSidebar: View {
    let lang: AppLanguage
    @Binding var selection: String

    static let width: CGFloat = 220

    private struct Item: Identifiable {
        let id: String
        let icon: String
        let title: String
    }

    private var sections: [Item] {
        [
            Item(id: SettingsSelection.general.id, icon: "gearshape", title: t(.aboutTabGeneral)),
            Item(id: SettingsSelection.menuBar.id, icon: "menubar.rectangle", title: t(.barTitle)),
            Item(id: SettingsSelection.spaces.id, icon: "square.grid.2x2", title: t(.settingsTabLayout)),
            Item(id: SettingsSelection.hotkeys.id, icon: "command", title: t(.hotkeysLabel)),
            Item(id: SettingsSelection.permissions.id, icon: "lock.shield", title: t(.permTab)),
            Item(id: SettingsSelection.plugins.id, icon: "puzzlepiece.extension", title: PluginCopy.text(.title, lang)),
            Item(id: SettingsSelection.automation.id, icon: "terminal", title: t(.automationTab)),
            Item(id: SettingsSelection.updates.id, icon: "arrow.down.circle", title: t(.updatesLabel)),
            Item(id: SettingsSelection.guide.id, icon: "book", title: t(.guideTab)),
            Item(id: SettingsSelection.about.id, icon: "info.circle", title: t(.aboutTitle)),
        ]
    }

    /// In the panel's own order, space by space: a module added to the middle
    /// of space one gets its page in the middle of this list too, not at the
    /// end. SPEC: docs/spec.md — "Settings window".
    private func modules(in group: SettingsModuleGroup) -> [Item] {
        group.modules.compactMap { id in
            guard let key = ModulePresentation.titleKey(id) else { return nil }
            return Item(id: SettingsSelection.module(id).id,
                        icon: ModulePresentation.icon(id), title: L10n.t(key, lang))
        }
    }

    static func groupTitle(_ id: String, lang: AppLanguage) -> String {
        let key: L10nKey
        switch id {
        case "time": key = .settingsGroupTime
        case "files": key = .settingsGroupFiles
        case "screen": key = .settingsGroupScreen
        case "system": key = .settingsGroupSystem
        case "network": key = .onbGroupNetwork
        default: key = .modulesLabel
        }
        return L10n.t(key, lang)
    }

    var body: some View {
        SnapshotAwareScroll {
            VStack(alignment: .leading, spacing: 1) {
                SettingsGroupLabel(title: t(.settingsTitle))
                    .padding(.leading, 10)
                    .padding(.bottom, 6)
                ForEach(sections) { row($0) }

                ForEach(ModuleCatalog.settingsGroups(in: PanelView.storedModuleOrder()), id: \.id) { group in
                    SettingsGroupLabel(title: Self.groupTitle(group.id, lang: lang))
                        .padding(.leading, 10)
                        .padding(.top, 18)
                        .padding(.bottom, 6)
                    ForEach(modules(in: group)) { row($0) }
                }
            }
            .padding(10)
            .padding(.top, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(width: Self.width)
        .background(Theme.rowBg)
    }

    private func row(_ item: Item) -> some View {
        let selected = selection == item.id
        return Button {
            selection = item.id
        } label: {
            HStack(spacing: 8) {
                Image(systemName: item.icon)
                    .font(.system(size: 11))
                    .frame(width: 16)
                Text(item.title)
                    .font(Theme.mono(11))
                    // two lines rather than an ellipsis: the longest module
                    // names in de/fr do not fit 220pt on one
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .foregroundStyle(selected ? Theme.textPrimary : Theme.textSecondary)
            .padding(.horizontal, 8)
            .padding(.vertical, 7)
            .background(
                RoundedRectangle(cornerRadius: 7)
                    .fill(selected ? Theme.chipBg : Color.clear)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 7)
                    .stroke(selected ? Theme.controlStroke : Color.clear, lineWidth: 1)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("settings." + item.id)
        .accessibilityAddTraits(selected ? [.isSelected] : [])
        .help(item.title)
        .hoverHighlight(6)
    }

    private func t(_ key: L10nKey) -> String { L10n.t(key, lang) }
}
