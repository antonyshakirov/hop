import AppKit
import HopCore
import ServiceManagement
import SwiftUI

/// First-launch wizard: one thing per screen, a step remembered across quits and
/// restarts, and no way out except through it.
/// SPEC: docs/spec.md — "Onboarding".
struct OnboardingView: View {
    let updater: UpdateChecker
    /// The app's own shelves store, so a grid chosen here is the same grid the
    /// panel shows a moment later.
    @ObservedObject var shelves: AppShelvesController
    /// Hands the chosen theme to the app, windows included.
    var applyTheme: () -> Void = {}
    let finish: () -> Void
    var openOnSummaryFrom: Int?

    private enum Phase {
        case steps
        case offer(UpdateChecker.ReleaseInfo)
    }
    @State private var phase: Phase = .steps

    @AppStorage(SettingsKey.appLanguage) private var languageRaw = "auto"
    @AppStorage(Theme.themeKey) private var themeRaw = "auto"
    @AppStorage(SettingsKey.onboardingStep) private var stepIndex = 0
    @AppStorage("onboardingSequenceVersion") private var sequenceVersion = 0
    /// A grid of apps is not a module until one exists, so the answer is kept
    /// here and acted on at the end.
    @AppStorage(SettingsKey.onboardingWantsApps) private var wantsApps = true
    /// Stored, not @State: the wizard is restarted by the permissions step, and
    /// an answer given on the first screen must still be there afterwards.
    @AppStorage(SettingsKey.onboardingLaunchAtLogin) private var launchAtLogin = true
    /// Bumped by every switch so the module rows redraw: their state lives in
    /// stored defaults, which SwiftUI does not observe.
    @State private var moduleRevision = 0
    @State private var entered = false
    /// The stored step stays where "skip" was pressed, so back and a restart land there.
    @State private var summary = OnboardSummary(
        returnIndex: Snapshot.wantsOnboardingSummary ? Snapshot.onboardingSummaryReturnIndex : nil)
    /// Kept in defaults: the wizard is restarted by the permissions step, and the
    /// seeding must not undo what the person switched off before the restart.
    @AppStorage("onboardingSeededAllOn") private var seededAllOn = false
    /// Opened again from settings or the palette after the wizard was finished
    /// (or skipped by an update). A replay walks the same steps but must not
    /// undo what the person already set: no seeding, no new donation date.
    @State private var isReplay = UserDefaults.standard.bool(forKey: "onboardingDone")
    /// Controllers of its own, with staged data: the pictures are the real
    /// modules, and must not touch what the person already has.
    @StateObject private var previewModel = AppModel(preview: true)

    /// Grids of apps are not in the registry — the module only exists once a
    /// grid does — so the checklist carries them under a key of their own.
    static let appsChoice = "apps"

    /// Window height minus the footer.
    private static let contentHeight: CGFloat = 600

    /// The module screens need room for a 368pt picture beside its text; a
    /// screen with one card underneath a heading does not, and a card stretched
    /// across the whole window reads as a stray band.
    private var contentWidth: CGFloat {
        if summary.isShown { return 780 }
        switch step {
        case .welcome, .setup, .privacy, .done: return 520
        default: return 780
        }
    }

    /// Every module starts switched ON, the opt-in ones included: the wizard is
    /// where a person decides what to keep, and deciding is easier by switching
    /// something off than by finding what was never offered. SPEC: docs/spec.md
    /// — "Onboarding".
    private func seedEverythingOn() {
        guard !seededAllOn,
              FirstRun.wizardEffects(isReplay: isReplay, wantsApps: false, hasAppsGrid: false).seedsEveryModule
        else { return }
        seededAllOn = true
        for module in ModuleCatalog.modules {
            PanelView.activateStoredModule(module.id)
        }
        moduleRevision += 1
    }

    private var resolvedStepIndex: Int { OnboardStep.migratedIndex(stepIndex, from: sequenceVersion) }
    private var step: OnboardStep { OnboardStep.stored(resolvedStepIndex) }
    @State private var shareAnchor = ShareAnchor()
    private var lang: AppLanguage { L10n.resolve(languageRaw) }
    private func t(_ key: L10nKey) -> String { L10n.t(key, lang) }

    var body: some View {
        VStack(spacing: 0) {
            SnapshotAwareScroll {
                content
                    .frame(maxWidth: contentWidth)
                    .padding(.horizontal, 30)
                    .padding(.vertical, 30)
                    // A short screen sits in the middle of the window rather
                    // than at the top of it; a long one (permissions) outgrows
                    // this and scrolls as usual.
                    .frame(maxWidth: .infinity, minHeight: Self.contentHeight, alignment: .center)
            }
            .frame(maxHeight: .infinity)
            footer
        }
        .frame(minWidth: 880, maxWidth: .infinity, minHeight: 700, maxHeight: .infinity)
        .onAppear {
            OnboardStep.migrateStoredProgress(in: .standard)
            seedEverythingOn()
            if let from = openOnSummaryFrom { summary.skip(from: from) }
        }
        .background {
            Theme.panelBackground
            OnboardingBackdrop(focus: step == .welcome
                               ? UnitPoint(x: 0.5, y: 0.22) : UnitPoint(x: 0.5, y: 0.3))
        }
    }

    // MARK: - Steps

    @ViewBuilder private var content: some View {
        if summary.isShown {
            summaryStep
        } else {
            stepContent
        }
    }

    @ViewBuilder private var stepContent: some View {
        switch step {
        case .welcome: welcomeStep
        case .setup: setupStep
        case .privacy: privacyStep
        case .layout: layoutStep
        case .hotkeys: OnboardingHotkeysStep(lang: lang)
        case .permissions: permissionsStep
        case .done: doneStep
        default:
            if let index = step.groupIndex {
                groupStep(ModuleGroup.all[index])
            }
        }
    }

    private var welcomeStep: some View {
        VStack(spacing: 24) {
            VStack(spacing: 14) {
                asterisk(size: 84) // vector: the menu bar bitmap got blurry when scaled up
                    .modifier(Rises(after: 0, shown: entered))
                Text("hop")
                    .font(Theme.mono(30, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                    .modifier(Rises(after: 0.14, shown: entered))
                Text(t(.onbWelcomeBody))
                    .font(Theme.font(.title))
                    .foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: 420)
                    .modifier(Rises(after: 0.28, shown: entered))
                Text(t(.onbWelcomeSetup))
                    .font(Theme.font(.callout))
                    .foregroundStyle(Theme.textTertiary)
                    .modifier(Rises(after: 0.38, shown: entered))
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 26)

            opaque(10) { SettingsCard {
                HStack {
                    Text(t(.language))
                        .font(Theme.font(.body))
                        .foregroundStyle(Theme.textPrimary)
                    Spacer()
                    LanguagePicker(selection: $languageRaw)
                }
            } }
            .modifier(Rises(after: 0.5, shown: entered))
        }
        .onAppear { entered = true }
    }

    /// SPEC: docs/spec.md — "Onboarding".
    private struct Rises: ViewModifier {
        let after: Double
        let shown: Bool

        func body(content: Content) -> some View {
            let on = shown || Snapshot.active
            return content
                .opacity(on ? 1 : 0)
                .offset(y: on ? 0 : 14)
                .animation(.easeOut(duration: 0.45).delay(after), value: on)
        }
    }

    /// The second screen: what it looks like and when it starts. Split off the
    /// welcome, which is now the app introducing itself and asking one thing.
    private var setupStep: some View {
        VStack(spacing: 16) {
            stepHeading(t(.onbSetupTitle))
            opaque(10) { SettingsCard {
                HStack {
                    Text(t(.themeLabel))
                        .font(Theme.font(.body))
                        .foregroundStyle(Theme.textPrimary)
                    Spacer()
                    themeChip("auto", t(.themeAuto))
                    themeChip("dark", t(.themeDark))
                    themeChip("light", t(.themeLight))
                }
                SettingsRule()
                HStack {
                    Text(t(.launchAtLogin))
                        .font(Theme.font(.body))
                        .foregroundStyle(Theme.textPrimary)
                    Spacer()
                    Theme.MiniSwitch(isOn: $launchAtLogin)
                }
            } }
        }
    }

    private var privacyStep: some View {
        VStack(spacing: 14) {
            Image(systemName: "lock")
                .font(.system(size: 40, weight: .light))
                .foregroundStyle(Theme.textPrimary)
                .padding(.bottom, 6)
            stepHeading(t(.onbPrivacyTitle))
            VStack(spacing: 6) {
                privacyClaim("chart.bar.xaxis", t(.onbPrivacyNoAnalytics))
                privacyClaim("person.crop.circle.badge.xmark", t(.onbPrivacyNoServer))
                privacyClaim("chevron.left.forwardslash.chevron.right", t(.onbPrivacyOpenSource))
            }
            // Plain text and two links under the cards: everything in a card
            // made the screen read as a list of buttons.
            Text(t(.onbFreeBody))
                .font(Theme.font(.body))
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 30)
            HStack(spacing: 18) {
                privacyLink("heart.fill", t(.donateTitle), url: donateURL, tint: Theme.iconHealth)
                privacyLink("chevron.left.forwardslash.chevron.right", t(.permPledgeLink),
                            url: "https://github.com/antonyshakirov/hop")
            }
        }
    }

    private func privacyLink(_ symbol: String, _ text: String,
                            url: String, tint: Color = Theme.textTertiary) -> some View {
        Button {
            if let link = URL(string: url) { NSWorkspace.shared.open(link) }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: symbol)
                    .font(.system(size: 10))
                    .foregroundStyle(tint)
                Text(text)
                    .font(Theme.font(.callout))
                    .foregroundStyle(Theme.textSecondary)
                Image(systemName: "arrow.up.forward")
                    .font(.system(size: 8, weight: .semibold))
                    .foregroundStyle(Theme.textTertiary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .hoverDim()
    }

    /// Russian routes to the ru card, every other locale to the neutral one —
    /// the same rule the settings page and the localized READMEs follow.
    private var donateURL: String {
        DonationBanner.pageURL(russian: lang == .ru)
    }

    /// Every card sits on the panel's own colour: `Theme.rowBg` is 4.5% ink, so
    /// without this the backdrop's dots read straight through the cards.
    private func opaque<V: View>(_ radius: CGFloat, @ViewBuilder _ content: () -> V) -> some View {
        content().background(RoundedRectangle(cornerRadius: radius).fill(Theme.background))
    }

    /// One claim: mark and words as one group in the middle of a narrow card.
    /// With a `url` the whole card opens it and says so with the external-page
    /// glyph — the claim about open source is checkable, so it is a link.
    private func privacyClaim(_ symbol: String, _ text: String,
                              tint: Color = Theme.accentGreen) -> some View {
        HStack(spacing: 9) {
            Image(systemName: symbol)
                .font(.system(size: 12))
                .foregroundStyle(tint)
            Text(text)
                .font(Theme.font(.body))
                .foregroundStyle(Theme.textPrimary)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 9).fill(Theme.background))
        .background(Theme.rowBg, in: RoundedRectangle(cornerRadius: 9))
        .overlay(RoundedRectangle(cornerRadius: 9).stroke(Theme.controlStroke, lineWidth: 1))
        .frame(maxWidth: 360)
    }

    private func groupStep(_ group: ModuleGroup) -> some View {
        VStack(spacing: 16) {
            stepHeading(t(group.titleKey), subtitle: t(.onbGroupHint))
            VStack(spacing: 10) {
                ForEach(group.modules, id: \.self) { key in
                    opaque(10) { SettingsCard(spacing: 10) { moduleRow(key) } }
                }
            }
        }
    }

    private func moduleRow(_ key: String) -> some View {
        let isOn = Binding<Bool>(
            get: { moduleIsOn(key) },
            set: { setModule(key, on: $0) }
        )
        return HStack(alignment: .top, spacing: 12) {
            // Each module carries its OWN picture, beside its own row: one
            // picture per screen said nothing about the two modules under it.
            modulePreview(key)
            VStack(alignment: .leading, spacing: 3) {
                Text(moduleTitle(key))
                    .font(Theme.font(.body))
                    .foregroundStyle(Theme.textPrimary)
                Text(moduleBlurb(key))
                    .font(Theme.mono(10.5))
                    .foregroundStyle(Theme.textTertiary)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
                if let combo = moduleHotkey(key) {
                    Text("\(t(.hotkeysLabel)): \(combo)")
                        .font(Theme.font(.micro))
                        .foregroundStyle(Theme.textTertiary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if key == "torrent" {
                    Text(t(.torrentEngineNote))
                        .font(Theme.font(.micro))
                        .foregroundStyle(Theme.textTertiary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 8)
            Theme.MiniSwitch(isOn: isOn)
                .padding(.top, 6)
        }
        .id("\(key)-\(moduleRevision)")
    }

    /// The module as it will actually look, drawn by the panel's own code with
    /// the preview model's staged data. Nothing to redraw per language or theme:
    /// it is the same view the panel shows.
    /// The module drawn by the panel's own code, scaled down to a thumbnail that
    /// sits beside its row. `scaleEffect` does not change the layout size, so the
    /// panel is laid out at its real 368pt and then cropped to the tile.
    private func modulePreview(_ key: String) -> some View {
        // The panel's own width, unscaled: at 170pt the rows were a grey blur
        // and said nothing about the module. "apps" is not a module key: the
        // launcher exists as a shelf, so the preview asks the staged model for
        // the one it made.
        let drawn = key == Self.appsChoice
            ? previewModel.appShelves.shelves.shelves.first.map { "apps:\($0.id.uuidString)" }
            : key
        return previewBody(drawn)
            .frame(width: 368, alignment: .topLeading)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .allowsHitTesting(false)
    }

    /// SPEC: docs/spec.md — "Onboarding", the module preview.
    @ViewBuilder
    private func previewBody(_ key: String?) -> some View {
        switch key {
        case "sound":
            SoundOnboardingArt(lang: lang)
        case "prompter":
            PrompterArt()
        case "convert":
            ConvertWindowView(preview: true).environmentObject(previewModel)
        case "archive":
            ArchiveWindowView(preview: true).environmentObject(previewModel)
        case "ocr":
            ScreenTextArt(lang: lang)
        case "shot":
            ShotArt()
        case "annotate":
            AnnotateArt(lang: lang)
        case "keyboard":
            KeyboardLockArt(lang: lang)
        case "network":
            NetworkArt(lang: lang)
        case "uninstall":
            UninstallWindowView(uninstall: previewModel.uninstall, lang: lang, preview: true)
                .environmentObject(previewModel)
        default:
            PanelView(previewModules: [key].compactMap { $0 })
                .environmentObject(previewModel)
        }
    }

    /// SPEC: docs/spec.md — "Onboarding", the summary screen.
    private var summaryStep: some View {
        VStack(spacing: 16) {
            stepHeading(t(.onbSummaryTitle), subtitle: t(.onbSummarySubtitle))
            PanelView(summaryTable: true)
                .environmentObject(previewModel)
                .id(moduleRevision)
            VStack(spacing: 14) {
                Text(t(.onbFreeBody))
                    .font(Theme.font(.body))
                    .foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                privacyLink("heart.fill", t(.donateTitle), url: donateURL, tint: Theme.iconHealth)
            }
            .padding(.top, 16)
        }
    }

    /// The settings page's own table, so what is learned here is what settings show later.
    /// SPEC: docs/spec.md — "Onboarding", the layout screen.
    private var layoutStep: some View {
        VStack(spacing: 16) {
            stepHeading(t(.onbLayoutTitle), subtitle: t(.onbLayoutBody))
            PanelView(layoutTableOnly: true)
                .environmentObject(previewModel)
                .id(moduleRevision)
        }
    }

    private var permissionsStep: some View {
        VStack(spacing: 16) {
            stepHeading(t(.permTab), subtitle: t(.onbPermBody))
            PermissionsView(lang: lang, showsPledge: false, large: true)
        }
    }

    private var doneStep: some View {
        VStack(spacing: 18) {
            asterisk(size: 104)
                .padding(.top, 20)
            Text(t(.onbDoneTitle))
                .font(Theme.mono(28, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
            Text(t(.onbDoneBody))
                .font(Theme.font(.title))
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: 420)
            Button {
                if let view = shareAnchor.view { HopShare.present(from: view, lang) }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 10))
                        .foregroundStyle(Theme.textTertiary)
                    Text(t(.shareTitle))
                        .font(Theme.font(.callout))
                        .foregroundStyle(Theme.textSecondary)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .hoverDim()
            .shareAnchor(shareAnchor)
            if case .offer(let info) = phase {
                VStack(spacing: 10) {
                    Text(L10n.fill(.updateAvailable, lang, info.version))
                        .font(Theme.font(.callout, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                    Button {
                        Task { await updater.install(info) } // restarts on its own
                    } label: {
                        Text(t(.updateNow))
                            .font(Theme.font(.body, weight: .bold))
                            .foregroundStyle(Theme.playFg)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 8)
                            .background(Theme.playBg, in: RoundedRectangle(cornerRadius: 8))
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .help(t(.updateNow))
                    .hoverDim()
                }
                .padding(.top, 6)
            }
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Chrome

    private func stepHeading(_ title: String, subtitle: String? = nil) -> some View {
        VStack(spacing: 8) {
            Text(title)
                .font(Theme.mono(21, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            if let subtitle {
                Text(subtitle)
                    .font(Theme.mono(11.5))
                    .foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.bottom, 4)
    }

    /// Back, the step dots, skip, and the one button forward. There is no close.
    private var footer: some View {
        HStack(spacing: 12) {
            Button { goBack() } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Theme.textTertiary)
                    .frame(width: 26, height: 26)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .hoverDim()
            .help(t(.onbBack))
            .opacity(step == .welcome && !summary.isShown ? 0 : 1)
            .disabled(step == .welcome && !summary.isShown)

            HStack(spacing: 5) {
                ForEach(Array(OnboardStep.ordered.enumerated()), id: \.offset) { index, _ in
                    Capsule()
                        .fill(index == resolvedStepIndex ? Theme.textPrimary : Theme.divider)
                        .frame(width: index == resolvedStepIndex ? 14 : 5, height: 4)
                }
            }
            .opacity(summary.isShown ? 0 : 1)
            Spacer()
            if !summary.isShown && step.allowsSkip {
                Button { skip() } label: {
                    Text(t(.onbSkip))
                        .font(Theme.font(.body))
                        .foregroundStyle(Theme.textTertiary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 9)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .hoverDim()
            }
            Button { goForward() } label: {
                Text(step == .done || summary.isShown ? t(.onboardStart) : t(.onbNext))
                    .font(Theme.font(.body, weight: .bold))
                    .foregroundStyle(Theme.playFg)
                    .padding(.horizontal, 22)
                    .padding(.vertical, 9)
                    .background(Theme.playBg, in: RoundedRectangle(cornerRadius: 8))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .keyboardShortcut(.defaultAction)
            .hoverDim()
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
    }

    private func skip() {
        guard summary.skip(from: resolvedStepIndex) else { return }
        PanelView.dropEmptyOnboardingSpaces()
        ModuleActivation.announceChange()
        moduleRevision += 1
    }

    private func goBack() {
        if summary.isShown {
            summary.back()
            moduleRevision += 1
            return
        }
        guard stepIndex > 0 else { return }
        stepIndex -= 1
    }

    private func goForward() {
        if summary.isShown { return finishOnboarding() }
        let all = OnboardStep.ordered
        guard stepIndex + 1 < all.count else { return finishOnboarding() }
        stepIndex += 1
        if all[stepIndex] == .layout {
            PanelView.dropEmptyOnboardingSpaces()
        ModuleActivation.announceChange()
            moduleRevision += 1
        }
        if all[stepIndex] == .done { checkForUpdate() }
    }

    // MARK: - Module state

    /// The switches write straight through to the stored arrangement, so the
    /// answers survive the restart a permission asks for.
    private func moduleIsOn(_ key: String) -> Bool {
        key == Self.appsChoice ? wantsApps : !PanelView.storedModuleIsInactive(key)
    }

    private func setModule(_ key: String, on: Bool) {
        if key == Self.appsChoice {
            wantsApps = on
        } else if on {
            PanelView.activateStoredModule(key)
        } else {
            PanelView.deactivateStoredModule(key)
        }
        ModuleActivation.announceChange()
        moduleRevision += 1
    }

    private func moduleTitle(_ key: String) -> String {
        if key == "sound" { return t(.onbSoundTitle) }
        if key == Self.appsChoice { return t(.appsLabel) }
        return ModulePresentation.titleKey(key).map { t($0) } ?? key
    }

    private func purposeKey(_ key: String) -> L10nKey? {
        key == Self.appsChoice ? .purposeApps : ModulePresentation.purposeKey(key)
    }

    /// The key the module answers to, for the modules that ship with one. The
    /// window zones are eighteen actions and name none of them here.
    /// SPEC: docs/spec.md — "Onboarding", the module description.
    private func moduleHotkey(_ key: String) -> String? {
        guard let entry = ModuleCatalog.modules.first(where: { $0.id == key }),
              let action = entry.actions.first(where: { !$0.isWindowZone }),
              let combo = HotkeyManager.shared.combo(for: action) else { return nil }
        return combo.display.replacingOccurrences(of: " ", with: "\u{00A0}")
    }

    /// SPEC: docs/spec.md — "Onboarding", the module description.
    private func moduleBlurb(_ key: String) -> String {
        if key == "sound" { return t(.onbSoundBody) }
        let short = purposeKey(key).map { t($0) } ?? ""
        guard let doc = ModulePresentation.howKeys(key == Self.appsChoice ? "apps" : key).first
        else { return short }
        let opening = t(doc).components(separatedBy: "\n\n").first ?? ""
        // A sentence ends at a period FOLLOWED BY A SPACE: cutting at any
        // period ends the archiver's list in the middle of "tar.gz".
        if opening.count > 260, let stop = opening.prefix(260).range(of: ". ", options: .backwards) {
            return String(opening[..<stop.lowerBound]) + "."
        }
        return opening.count < 60 && !short.isEmpty ? "\(short). \(opening)" : opening
    }

    // MARK: - Pieces

    /// Color taken directly from the theme picked in the form — the global
    /// Theme.isDark lagged behind here during a live switch.
    private var asteriskColor: Color { Theme.accentYellow }

    private func asterisk(size: CGFloat = 44) -> some View {
        // geometry 1:1 with the menu bar icon: 8 rays offset by half a step
        Canvas { ctx, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let radius = size.width * 0.38
            for ray in 0..<8 {
                let angle = CGFloat(ray) * .pi / 4 + .pi / 8
                var path = Path()
                path.move(to: center)
                path.addLine(to: CGPoint(
                    x: center.x + cos(angle) * radius,
                    y: center.y + sin(angle) * radius
                ))
                ctx.stroke(path, with: .color(asteriskColor),
                           style: StrokeStyle(lineWidth: size.width * 0.095, lineCap: .round))
            }
        }
        .frame(width: size, height: size)
        // SwiftUI does not redraw a Canvas with no input dependencies on a
        // theme change — the id forces it to be recreated with the new color
        .id(themeRaw)
    }

    /// Applying it to the WINDOW as well: a popover (the language list) is a
    /// window of its own and inherits the parent's appearance, so without this
    /// the list opened in the old theme — dark text on a dark sheet.
    private func themeChip(_ raw: String, _ label: String) -> some View {
        SettingChip(label, active: themeRaw == raw) {
            themeRaw = raw
            applyTheme()
        }
    }

    // MARK: - Finishing

    /// SPEC: docs/spec.md — "Onboarding": "start" never waits for this check.
    private func checkForUpdate() {
        Task {
            if let info = await updater.newerReleaseIfAny() {
                phase = .offer(info)
            } else {
                phase = .steps
            }
        }
    }

    private func finishOnboarding() {
        // Claimed here so the upgrade rule in App.swift (which writes the old
        // grid for anyone whose onboarding predates the key) never mistakes a
        // fresh install for an upgrader.
        if UserDefaults.standard.string(forKey: "windowsLayout") == nil {
            UserDefaults.standard.set("row", forKey: "windowsLayout")
        }
        UserDefaults.standard.set(true, forKey: "onboardingDone")
        let effects = FirstRun.wizardEffects(isReplay: isReplay, wantsApps: wantsApps,
                                             hasAppsGrid: !shelves.shelves.shelves.isEmpty)
        if effects.stampsDonationDate {
            UserDefaults.standard.set(DonationBanner.dueDateAfterWizard(now: Date()), forKey: DonationBanner.dueAtKey)
        }
        UserDefaults.standard.removeObject(forKey: SettingsKey.onboardingStep)
        // Apps is the one choice that has nothing to switch on: the module only
        // exists once a grid does, so saying yes here makes the first one.
        if effects.addsAppsGrid {
            PanelView.activateStoredModule(shelves.addShelf())
        }
        // Switching the monitor / tracker / to-dos off can empty their canonical
        // spaces (space 2, space 3); drop any that ended up empty so the app
        // never opens onto a blank tab.
        PanelView.dropEmptyOnboardingSpaces()
        // Mark EVERY "what's new" announcement as seen — the top-of-panel
        // banner exists for people who updated INTO a feature, and this user
        // has just been asked about all of them by name. Listing the ids by
        // hand meant a new announcement started greeting fresh installs with a
        // question they had already answered.
        for id in PanelView.featureAnnouncementIDs {
            UserDefaults.standard.set(true, forKey: "featureSeen.\(id)")
        }
        // The release cards go with them, for the same reason: a fresh install
        // has no release to catch up on — everything the cards announce is
        // simply how the app it just installed works.
        for id in PanelView.releaseCardIDs {
            UserDefaults.standard.set(true, forKey: PanelView.newsSeenKey(id))
        }
        if launchAtLogin {
            Task { await LaunchAtLogin.shared.set(true) }
        }
        finish()
    }
}
