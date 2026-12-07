import SwiftUI
import HopCore

/// The merged tools step of the onboarding: the arrangement itself as columns,
/// one per space, with drag-and-drop cards. Each card carries the module's
/// icon, name, the one-line purpose, its shortcut as text (solid when claimed,
/// dimmed when it is only the factory default) and the enable switch — so
/// reorganizing, toggling and reading what a tool does happen in one view.
/// Selecting a card opens the detail strip at the bottom: the full-size
/// preview, the complete description and the controls. Everything arrives as
/// closures; the component owns no state policy.
/// SPEC: docs/spec.md — "Onboarding", the tools step.
struct OnboardingToolsColumns: View {
    let lang: AppLanguage
    /// The spaces in display order: id, icon, number, module keys.
    let spaces: [(id: UUID, icon: String, number: Int, modules: [String])]
    /// Modules the arrangement does not place anywhere.
    let unplaced: [String]
    var isOn: (String) -> Bool
    var setOn: (String, Bool) -> Void
    var hotkeyText: (String) -> String?
    var hotkeyClaimed: (String) -> Bool
    var toggleHotkey: (String) -> Void
    var title: (String) -> String
    var blurb: (String) -> String
    /// The full-size preview of the module, drawn by the panel's own code.
    var preview: (String) -> AnyView?
    /// Move a module into a space at an index (clamped); index beyond the end appends.
    var move: (String, UUID, Int) -> Void

    @State private var selected: String? = nil
    @State private var dropTarget: String? = nil   // "column:<uuid>" or "card:<key>"
    @State private var didPreselect = false

    private func t(_ key: L10nKey) -> String { L10n.t(key, lang) }

    var body: some View {
        VStack(spacing: 12) {
            ScrollView(.vertical) {
                HStack(alignment: .top, spacing: 10) {
                    ForEach(spaces, id: \.id) { space in
                        column(space)
                    }
                    if !unplaced.isEmpty {
                        trayColumn
                    }
                }
                .padding(.horizontal, 2)
                .frame(maxWidth: .infinity)
            }
            .frame(maxHeight: .infinity)
            if let key = selected {
                detailStrip(key)
            }
        }
        .onAppear {
            // One card opens pre-selected: the strip is the only place the
            // full description lives, and a closed strip is a feature nobody
            // finds. The first card of the first space — the tool the panel
            // itself leads with.
            guard !didPreselect else { return }
            didPreselect = true
            if selected == nil {
                selected = spaces.first?.modules.first ?? unplaced.first
            }
        }
    }

    // MARK: - Columns

    private func column(_ space: (id: UUID, icon: String, number: Int, modules: [String])) -> some View {
        VStack(spacing: 6) {
            HStack(spacing: 5) {
                Image(systemName: space.icon)
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.textPrimary)
                Text("#\(space.number)")
                    .font(Theme.font(.caption, weight: .semibold))
                    .foregroundStyle(Theme.textTertiary)
                Spacer()
            }
            .padding(.horizontal, 4)
            ForEach(space.modules, id: \.self) { key in
                card(key, in: space)
            }
            // The empty-column drop target: a column you can always drop into,
            // even when nothing is in it yet.
            if space.modules.isEmpty {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Theme.divider, style: StrokeStyle(lineWidth: 1, dash: [4]))
                    .frame(height: 44)
            }
        }
        .frame(maxWidth: .infinity, alignment: .top)
        .padding(6)
        .background(dropTarget == "column:\(space.id.uuidString)" ? Theme.chipBg : Color.clear,
                    in: RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.divider, lineWidth: 1))
        .dropDestination(for: String.self) { keys, _ in
            guard let key = keys.first, key.hasPrefix("module:") else { return false }
            move(String(key.dropFirst(7)), space.id, Int.max)
            return true
        } isTargeted: { inside in
            dropTarget = inside ? "column:\(space.id.uuidString)" : (dropTarget == "column:\(space.id.uuidString)" ? nil : dropTarget)
        }
    }

    /// The tray column: modules no space claims, so they are never invisible.
    private var trayColumn: some View {
        VStack(spacing: 6) {
            HStack(spacing: 5) {
                Image(systemName: "tray")
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.textTertiary)
                Text(t(.catalogTrayTitle))
                    .font(Theme.font(.micro, weight: .semibold))
                    .foregroundStyle(Theme.textTertiary)
                    .lineLimit(1)
                Spacer()
            }
            .padding(.horizontal, 4)
            ForEach(unplaced, id: \.self) { key in
                card(key, in: nil)
            }
        }
        .frame(maxWidth: .infinity, alignment: .top)
        .padding(6)
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.divider, lineWidth: 1))
    }

    // MARK: - Cards

    private func card(_ key: String, in space: (id: UUID, icon: String, number: Int, modules: [String])?) -> some View {
        let on = isOn(key)
        let isSelected = selected == key
        return VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 7) {
                Image(systemName: ModulePresentation.icon(key))
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textPrimary)
                    .frame(width: 22, height: 22)
                    .background(RoundedRectangle(cornerRadius: 6).fill(Theme.chipBg))
                Text(title(key))
                    .font(Theme.font(.caption, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(1)
                Spacer(minLength: 2)
                Theme.MiniSwitch(isOn: Binding(
                    get: { isOn(key) },
                    set: { setOn(key, $0) }
                ))
            }
            Text(blurb(key))
                .font(Theme.font(.micro))
                .foregroundStyle(Theme.textTertiary)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 6) {
                shortcutCap(key)
                Spacer()
                permissionGlyphs(key)
            }
        }
        .padding(8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.rowBg, in: RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(
            isSelected ? Theme.accentYellow.opacity(0.7) : (dropTarget == "card:\(key)" ? Theme.textTertiary : Color.clear),
            lineWidth: 1))
        .opacity(on ? 1 : 0.45)
        .contentShape(Rectangle())
        .onTapGesture {
            selected = isSelected ? nil : key
        }
        .draggable("module:\(key)")
        .dropDestination(for: String.self) { keys, location in
            guard let dropped = keys.first, dropped.hasPrefix("module:"),
                  let space else { return false }
            let droppedKey = String(dropped.dropFirst(7))
            guard droppedKey != key else { return false }
            let at = space.modules.firstIndex(of: key) ?? space.modules.count
            move(droppedKey, space.id, at)
            return true
        } isTargeted: { inside in
            dropTarget = inside ? "card:\(key)" : (dropTarget == "card:\(key)" ? nil : dropTarget)
        }
    }

    /// The shortcut combination as text: solid when claimed, dimmed when it is
    /// only the factory default the module would claim. Clicking flips the
    /// opt-in. Nothing when the module has no open action.
    @ViewBuilder
    private func shortcutCap(_ key: String) -> some View {
        if ModuleCatalogMeta.hasShortcutOptIn(key) {
            Button { toggleHotkey(key) } label: {
                if let combo = hotkeyText(key), hotkeyClaimed(key) {
                    Text(combo)
                        .font(Theme.font(.micro, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .background(Theme.fieldBg, in: RoundedRectangle(cornerRadius: 4))
                } else if let combo = defaultComboText(key) {
                    Text(combo)
                        .font(Theme.font(.micro, weight: .semibold))
                        .foregroundStyle(Theme.textTertiary.opacity(0.55))
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .background(Theme.fieldBg.opacity(0.5), in: RoundedRectangle(cornerRadius: 4))
                }
            }
            .buttonStyle(.plain)
            .help(t(.hotkeysLabel))
        }
    }

    /// The full description: the same handbook text the settings guide page
    /// prints for the module, so the strip teaches what the documentation
    /// teaches rather than a second, shorter truth.
    private func detailText(_ key: String) -> String {
        let keys = ModulePresentation.howKeys(key)
        if keys.isEmpty { return blurb(key) }
        return keys.map { L10n.t($0, lang) }.joined(separator: "\n\n")
    }

    private func defaultComboText(_ key: String) -> String? {
        guard let action = ModuleCatalog.open(key),
              let fallback = action.defaultCombo else { return nil }
        return HotkeyManager.Combo(fallback).display.replacingOccurrences(of: " ", with: "\u{00A0}")
    }

    @ViewBuilder
    private func permissionGlyphs(_ key: String) -> some View {
        let permissions = ModuleCatalogMeta.permissions(for: key)
        if !permissions.isEmpty {
            HStack(spacing: 4) {
                ForEach(Array(permissions).sorted(by: { $0.rawValue < $1.rawValue }), id: \.self) { permission in
                    Image(systemName: symbol(for: permission))
                        .font(.system(size: 7))
                        .foregroundStyle(Theme.iconHealth)
                }
            }
        }
    }

    private func symbol(for permission: ModulePermission) -> String {
        switch permission {
        case .accessibility: return "accessibility"
        case .screen: return "rectangle.dashed"
        case .microphone: return "mic"
        }
    }

    // MARK: - Detail strip

    /// Master-detail, not overlay: the strip is part of the layout, so there
    /// is nothing to dismiss — clicking another card swaps the content, and
    /// re-clicking the selected card collapses it. Browsing nineteen modules
    /// costs nineteen single clicks and zero close gestures.
    private func detailStrip(_ key: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            if let art = preview(key) {
                art
                    .frame(width: 300, height: 190, alignment: .topLeading)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .allowsHitTesting(false)
            }
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(title(key))
                        .font(Theme.font(.title, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                    Spacer()
                    Button {
                        selected = nil
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(Theme.textTertiary)
                            .frame(width: 18, height: 18)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                ScrollView(.vertical) {
                    Text(detailText(key))
                        .font(Theme.font(.caption))
                        .foregroundStyle(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(maxHeight: .infinity)
                HStack(spacing: 10) {
                    shortcutCap(key)
                    permissionGlyphs(key)
                    if ModuleCatalogMeta.isAgentControllable(key) {
                        Image(systemName: "terminal")
                            .font(.system(size: 9))
                            .foregroundStyle(Theme.textTertiary)
                            .help(t(.catalogAgentNote))
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(.vertical, 2)
        }
        .padding(12)
        // Fixed height: the strip is pinned layout, not an overlay — a strip
        // that resized per module would bounce the columns above it on every
        // click, and an overlay would cover the wizard's back/next bar.
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .frame(height: 200)
        .background(Theme.background, in: RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.controlStroke, lineWidth: 1))
        .transition(.opacity.combined(with: .move(edge: .bottom)))
    }
}
