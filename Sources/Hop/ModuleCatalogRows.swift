import SwiftUI
import HopCore

/// The one module catalog both the organizer and the onboarding draw:
/// grouped rows, each with a compact preview hook, the enable state, the
/// permission cost as chips, the shortcut opt-in control, and the
/// automation-availability note. Everything the row needs arrives as
/// closures, so the component itself owns no state policy — the organizer
/// answers from the live panel arrangement, the onboarding from its staged
/// seeding, and neither shape leaks into the other.
/// SPEC: docs/spec.md — "Modules", the catalog rows.
struct ModuleCatalogRows: View {
    let lang: AppLanguage
    /// The groups in display order: id, title, module keys.
    let groups: [(id: String, title: String, modules: [String])]
    /// Whether the module is currently enabled/placed.
    var isOn: (String) -> Bool
    /// Flip the module; the host decides what "on" means (visible on a
    /// space for the organizer, seeded-on for the onboarding).
    var setOn: (String, Bool) -> Void
    /// The effective combo text of the module's open action, or nil when
    /// nothing is claimed. Only consulted for modules with an open action.
    var hotkeyText: (String) -> String?
    /// Whether the module's open action currently claims ITS DEFAULT key —
    /// the opt-in state. Flipped by `toggleHotkey`: claim writes the default
    /// combo, unclaim writes the empty value.
    var hotkeyClaimed: (String) -> Bool
    var toggleHotkey: (String) -> Void
    /// The compact preview hook: a thumbnail of the module as it will look,
    /// or nil for rows that cannot be previewed. Tapping the row's disclosure
    /// toggles the expansion; the host owns the drawing, the component owns
    /// the mechanics.
    var preview: (String) -> AnyView?
    /// Extra modules not in the catalog ("apps" is a shelf, not a module) can
    /// ride along: the row asks these for their title and blurb instead.
    var extraTitle: (String) -> String? = { _ in nil }
    var extraBlurb: (String) -> String? = { _ in nil }
    /// An optional per-row placement control — the merged onboarding step
    /// uses it for tap-to-move between spaces; the organizer, which owns
    /// arrangement through its own columns, leaves it nil.
    var moveControl: ((String) -> AnyView?)? = nil

    @State private var expanded: Set<String> = []

    private func t(_ key: L10nKey) -> String { L10n.t(key, lang) }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            ForEach(groups, id: \.id) { group in
                VStack(alignment: .leading, spacing: 8) {
                    Text(group.title)
                        .font(Theme.font(.caption, weight: .semibold))
                        .foregroundStyle(Theme.textTertiary)
                    VStack(spacing: 6) {
                        ForEach(group.modules, id: \.self) { key in
                            row(key)
                        }
                    }
                }
            }
        }
    }

    private func row(_ key: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: 12) {
                if preview(key) != nil {
                    disclosureButton(key)
                }
                Image(systemName: ModulePresentation.icon(key))
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textPrimary)
                    .frame(width: 26, height: 26)
                    .background(RoundedRectangle(cornerRadius: 7).fill(Theme.chipBg))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title(key))
                        .font(Theme.font(.body))
                        .foregroundStyle(Theme.textPrimary)
                    Text(blurb(key))
                        .font(Theme.font(.micro))
                        .foregroundStyle(Theme.textTertiary)
                        .lineLimit(expanded.contains(key) ? nil : 1)
                        .fixedSize(horizontal: false, vertical: true)
                    chips(key)
                }
                Spacer(minLength: 8)
                if let moveControl, let control = moveControl(key) {
                    control
                }
                shortcutControl(key)
                enableControl(key)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            if expanded.contains(key), let art = preview(key) {
                art
                    .frame(width: 368, alignment: .topLeading)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .allowsHitTesting(false)
                    .padding(.horizontal, 12)
                    .padding(.bottom, 10)
            }
        }
        .background(Theme.rowBg, in: RoundedRectangle(cornerRadius: 9))
    }

    private func disclosureButton(_ key: String) -> some View {
        Button {
            withAnimation(.easeOut(duration: 0.18)) {
                if expanded.contains(key) { expanded.remove(key) } else { expanded.insert(key) }
            }
        } label: {
            Image(systemName: "chevron.right")
                .font(.system(size: 8, weight: .bold))
                .foregroundStyle(Theme.textTertiary)
                .rotationEffect(.degrees(expanded.contains(key) ? 90 : 0))
                .frame(width: 12, height: 12)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// The cost and capability chips: one per permission the module's real
    /// use asks for, the automation note when an agent can drive it. Chips
    /// are glyphs with tooltips — a row that spells out "screen recording"
    /// per module stops being a list.
    @ViewBuilder
    private func chips(_ key: String) -> some View {
        let permissions = ModuleCatalogMeta.permissions(for: key)
        if !permissions.isEmpty || ModuleCatalogMeta.isAgentControllable(key) {
            HStack(spacing: 6) {
                ForEach(Array(permissions).sorted(by: { $0.rawValue < $1.rawValue }), id: \.self) { permission in
                    Image(systemName: symbol(for: permission))
                        .font(.system(size: 8))
                        .foregroundStyle(Theme.iconHealth)
                        .help(helpText(for: permission))
                }
                if ModuleCatalogMeta.isAgentControllable(key) {
                    Image(systemName: "terminal")
                        .font(.system(size: 8))
                        .foregroundStyle(Theme.textTertiary)
                        .help(t(.catalogAgentNote))
                }
            }
            .padding(.top, 2)
        }
    }

    private func symbol(for permission: ModulePermission) -> String {
        switch permission {
        case .accessibility: return "accessibility"
        case .screen: return "rectangle.dashed"
        case .microphone: return "mic"
        }
    }

    private func helpText(for permission: ModulePermission) -> String {
        switch permission {
        case .accessibility: return t(.permAccessibilityTitle)
        case .screen: return t(.permScreenTitle)
        case .microphone: return t(.soundInput)
        }
    }

    /// The shortcut opt-in control: the combination as text, always. A
    /// claimed key is a solid key cap; an unclaimed one is the SAME text
    /// dimmed — the combo the module would claim, visible before any click,
    /// because a keyboard glyph that hides the keys behind a click per row
    /// makes comparing twenty shortcuts impossible. Only exists for modules
    /// with an open action at all — zones and keyless modules draw nothing.
    /// The full recorder stays on the module's settings page; this is the
    /// opt-in switch, no more.
    @ViewBuilder
    private func shortcutControl(_ key: String) -> some View {
        if ModuleCatalogMeta.hasShortcutOptIn(key) {
            Button { toggleHotkey(key) } label: {
                if let combo = hotkeyText(key), hotkeyClaimed(key) {
                    Text(combo)
                        .font(Theme.font(.micro, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(Theme.fieldBg, in: RoundedRectangle(cornerRadius: 4))
                } else if let combo = defaultComboText(key) {
                    Text(combo)
                        .font(Theme.font(.micro, weight: .semibold))
                        .foregroundStyle(Theme.textTertiary.opacity(0.55))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(Theme.fieldBg.opacity(0.5), in: RoundedRectangle(cornerRadius: 4))
                }
            }
            .buttonStyle(.plain)
            .help(t(.hotkeysLabel))
        }
    }

    /// The combination the module WOULD claim: its factory default, whether
    /// or not anything is claimed right now. Modules without a default
    /// answer nil and draw no dimmed cap — there is nothing to offer.
    private func defaultComboText(_ key: String) -> String? {
        guard let action = ModuleCatalog.open(key),
              let fallback = action.defaultCombo else { return nil }
        return HotkeyManager.Combo(fallback).display.replacingOccurrences(of: " ", with: "\u{00A0}")
    }

    @ViewBuilder
    private func enableControl(_ key: String) -> some View {
        Theme.MiniSwitch(isOn: Binding(
            get: { isOn(key) },
            set: { setOn(key, $0) }
        ))
    }

    private func title(_ key: String) -> String {
        extraTitle(key) ?? ModulePresentation.titleKey(key).map { t($0) } ?? key
    }

    private func blurb(_ key: String) -> String {
        extraBlurb(key) ?? ModulePresentation.purposeKey(key).map { t($0) } ?? ""
    }
}
