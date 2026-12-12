import HopCore
import SwiftUI

/// The wizard's hotkeys screen: one switch over every key, one per module, one
/// for the window zones, and a note on the keys that are only claimed while
/// something is on screen.
/// SPEC: docs/spec.md — "Onboarding", the hotkeys screen.
struct OnboardingHotkeysStep: View {
    let lang: AppLanguage

    @AppStorage(HotkeyManager.masterKey) private var masterOn = true
    @AppStorage(HotkeyManager.snapHotkeysKey) private var zonesOn = true
    /// The stored combinations are not observed by SwiftUI, so every switch
    /// bumps this to redraw the rows.
    @State private var revision = 0

    private func t(_ key: L10nKey) -> String { L10n.t(key, lang) }

    private var rows: [(label: String, action: ModuleAction)] {
        let modules = ModuleCatalog.modules.filter {
            !$0.hiddenOnFirstRun && $0.openAction?.defaultCombo != nil
                && !PanelView.storedModuleIsInactive($0.id)
        }
        return [(t(.hkPanel), ModuleCatalog.panelAction)] + modules.compactMap { module in
            module.openAction.map { (label(module.id), $0) }
        }
    }

    private func label(_ module: String) -> String {
        ModulePresentation.titleKey(module).map { t($0) } ?? module
    }

    private func isOn(_ module: String) -> Bool { !PanelView.storedModuleIsInactive(module) }

    var body: some View {
        VStack(spacing: 24) {
            heading
            VStack(alignment: .leading, spacing: 0) {
                switchBlock(icon: "command", title: t(.hotkeysMasterLabel), body: t(.hotkeysMasterBody),
                            isOn: $masterOn)
                VStack(alignment: .leading, spacing: 0) {
                    rule.padding(.top, 14)
                    moduleGrid.padding(.top, 10)
                    if isOn("windows") {
                        rule.padding(.top, 20)
                        zonesBlock.padding(.top, 13)
                    }
                    if isOn("prompter") || isOn("annotate") {
                        rule.padding(.top, 17)
                        screenNote.padding(.top, 17)
                    }
                }
                .opacity(masterOn ? 1 : 0.4)
                .allowsHitTesting(masterOn)
            }
        }
        .onChange(of: masterOn) { _, _ in HotkeyManager.shared.refreshModuleHotkeys() }
        .onChange(of: zonesOn) { _, _ in HotkeyManager.shared.refreshModuleHotkeys() }
    }

    private var heading: some View {
        VStack(spacing: 8) {
            Text(t(.hotkeysLabel))
                .font(Theme.mono(21, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Text(t(.onbHotkeysBody))
                .font(Theme.mono(11.5))
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: 480)
        }
        .frame(maxWidth: .infinity)
    }

    private var rule: some View {
        Rectangle().fill(Theme.divider).frame(height: 1)
    }

    private func switchBlock(icon: String, title: String, body: String, isOn: Binding<Bool>) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 13))
                .foregroundStyle(Theme.textSecondary)
                .frame(width: 16, alignment: .leading)
                .padding(.top, 1)
            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .font(Theme.font(.title, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                Text(body)
                    .font(Theme.font(.callout))
                    .foregroundStyle(Theme.textSecondary)
                    .lineSpacing(1)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: 470, alignment: .leading)
            }
            Spacer(minLength: 12)
            Theme.MiniSwitch(isOn: isOn)
        }
    }

    private var moduleGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 40, alignment: .leading), count: 2),
                  alignment: .leading, spacing: 9) {
            ForEach(rows, id: \.action.storageKey) { row in
                HStack(spacing: 10) {
                    Text(row.label)
                        .font(Theme.font(.body))
                        .foregroundStyle(Theme.textPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                    Spacer(minLength: 6)
                    chip(row.action)
                    Theme.MiniSwitch(isOn: Binding(
                        get: { HotkeyManager.shared.combo(for: row.action) != nil },
                        set: { on in
                            if on { HotkeyManager.shared.reset(row.action) } else { HotkeyManager.shared.disable(row.action) }
                            revision += 1
                        }
                    ))
                }
            }
        }
        .id(revision)
    }

    private var zonesBlock: some View {
        VStack(alignment: .leading, spacing: 6) {
            switchBlock(icon: "macwindow", title: t(.windowsLabel), body: t(.onbHotkeysZonesBody), isOn: $zonesOn)
            LazyVGrid(columns: Array(repeating: GridItem(.fixed(Self.chipWidth), spacing: 11), count: 9),
                      alignment: .leading, spacing: 5) {
                ForEach(ModuleCatalog.zoneActions, id: \.self) { chip($0) }
            }
            .padding(.leading, 28)
        }
    }

    private var screenNote: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(t(.onbHotkeysScreenTitle))
                .font(Theme.font(.title, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
            Text(L10n.fill(.onbHotkeysScreenBody, lang, [
                names([ModuleCatalog.prompterPlayAction, ModuleCatalog.prompterFasterAction,
                       ModuleCatalog.prompterSlowerAction]),
                names([ModuleCatalog.annotatePassAction]),
            ]))
            .font(Theme.font(.callout))
            .foregroundStyle(Theme.textSecondary)
            .lineSpacing(1)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: 520, alignment: .leading)
        }
    }

    private func names(_ actions: [ModuleAction]) -> String {
        actions.compactMap { shown($0)?.display }
            .joined(separator: ", ")
            .replacingOccurrences(of: " ", with: "\u{00A0}")
    }

    /// A key that was switched off still shows the combination it would have.
    private func shown(_ action: ModuleAction) -> HotkeyManager.Combo? {
        HotkeyManager.shared.combo(for: action) ?? action.defaultCombo.map(HotkeyManager.Combo.init)
    }

    private static let chipWidth: CGFloat = 65

    private func chip(_ action: ModuleAction) -> some View {
        Text(shown(action)?.display ?? "—")
            .font(Theme.font(.callout, weight: .semibold))
            .foregroundStyle(Theme.textPrimary)
            .lineLimit(1)
            .frame(width: Self.chipWidth)
            .padding(.vertical, 3)
            .background(Theme.fieldBg, in: RoundedRectangle(cornerRadius: 5))
    }
}
