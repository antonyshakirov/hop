import Carbon.HIToolbox
import AppKit
import CoreServices
import ServiceManagement
import SwiftUI
import UniformTypeIdentifiers
import HopCore
import HopPluginAPI

struct PanelView: View {
    /// A panel screen: one of the user's spaces.
    enum Screen: Equatable {
        case space(UUID)
    }

    /// What to show when the panel is (re)built. Resolved against the stored
    /// tabs into a concrete `Screen`: `.restore` is the normal open (last
    /// active space); the rest drive snapshots and status-item targets.
    enum InitialScreen {
        case restore
        case firstSpace
        case spaceContaining(String)
        case space(UUID)
    }

    @EnvironmentObject private var model: AppModel
    @Environment(\.layoutDirection) private var layoutDirection
    @AppStorage(SettingsKey.showMenuBarCountdown) private var showCountdown = true
    @AppStorage(MarkupSettings.formatKey) private var shotFormat = "png"
    @AppStorage(MarkupSettings.folderKey) private var shotFolder = ""
    @AppStorage(MarkupSettings.delayKey) private var shotDelay = 0
    @AppStorage(MarkupSettings.pointerKey) private var shotPointer = false
    /// One colour for every markup tool, or a colour each. Off: a red pencil
    /// beside a yellow marker is what a hand reaches for.
    @AppStorage(MarkupSettings.sharedColourKey) private var shotSharedColour = false
    @AppStorage(ShotEditorWindows.oneWindowKey) private var shotOneWindow = false
    @AppStorage(MarkupSettings.startsDrawingKey) private var annotateStartsDrawing = true
    @AppStorage(MarkupSettings.holdOnKey) private var holdDrawOn = true
    @AppStorage(MarkupSettings.holdChordKey) private var holdChordStored = ""
    @AppStorage(SettingsKey.trackerTimeInBar) private var trackerTimeInBar = false
    @AppStorage(SettingsKey.alertMode) private var alertModeRaw = AlertMode.soundAndBanner.rawValue
    @AppStorage(MediaPauser.settingKey) private var pauseMedia = false
    @AppStorage(SettingsKey.appLanguage) private var languageRaw = "auto"

    @AppStorage(Thresholds.loadYellowKey) private var loadYellow = Thresholds.loadYellowDefault
    @AppStorage(Thresholds.loadRedKey) private var loadRed = Thresholds.loadRedDefault
    @AppStorage(Thresholds.gpuYellowKey) private var gpuYellow = Thresholds.gpuYellowDefault
    @AppStorage(Thresholds.gpuRedKey) private var gpuRed = Thresholds.gpuRedDefault
    @AppStorage(Thresholds.diskYellowKey) private var diskYellow = Thresholds.diskYellowDefault
    @AppStorage(Thresholds.diskRedKey) private var diskRed = Thresholds.diskRedDefault
    @AppStorage(Thresholds.battYellowKey) private var battYellow = Thresholds.battYellowDefault
    @AppStorage(Thresholds.battRedKey) private var battRed = Thresholds.battRedDefault
    @AppStorage(Thresholds.swapYellowKey) private var swapYellow = Thresholds.swapYellowDefault
    @AppStorage(Thresholds.swapRedKey) private var swapRed = Thresholds.swapRedDefault

    @AppStorage(ClipboardController.maxItemsKey) private var clipboardMax = ClipboardController.defaultMaxItems
    @AppStorage(ClipboardController.maxColorsKey) private var colorMax =
        ClipboardController.defaultMaxColors
    @AppStorage(ClipboardController.colorRowsKey) private var colorVisibleRows =
        ClipboardController.defaultColorRows
    @AppStorage(ClipboardController.visibleRowsKey) private var clipboardVisibleRows = ClipboardController.defaultVisibleRows
    @AppStorage(TrackerController.visibleRowsKey) private var trackerVisibleRows = TrackerController.defaultVisibleRows
    @AppStorage(TodosController.visibleRowsKey) private var todosVisibleRows = TodosController.defaultVisibleRows
    @AppStorage(SettingsKey.todoRemindBanner) private var todoRemindBanner = true
    @AppStorage(SettingsKey.todoRemindSound) private var todoRemindSound = true
    @AppStorage(SettingsKey.todoRemindMark) private var todoRemindMark = true
    @AppStorage(SettingsKey.todoImportantOnTop) private var todoImportantOnTop = false
    @AppStorage(SettingsKey.todoArchiveCompleted) private var todoArchiveCompleted = true
    @AppStorage(SettingsKey.trackerImportantOnTop) private var trackerImportantOnTop = true
    @AppStorage(SettingsKey.firstWeekday) private var firstWeekday = FirstWeekday.auto
    @AppStorage(VPNController.visibleRowsKey) private var vpnVisibleRows = VPNController.defaultVisibleRows
    @AppStorage("timerCompact") private var timerCompact = true
    @AppStorage("displayStyle") private var displayStyle = "dots" // dots | text | units
    @AppStorage("digitsSize") private var digitsSize = "large" // large | small
    @AppStorage("tempUnit") private var tempUnitRaw = "auto"
    @AppStorage(StatsFormatting.diskDisplayKey) private var diskDisplay = StatsFormatting.DiskDisplay.used
    @AppStorage("monitorDetailed") private var monitorDetailed = false
    @AppStorage(SettingsKey.monitorCoolingVisible) private var monitorCoolingVisible = true
    @AppStorage("monitorWindowMin") private var monitorWindowMin = 5
    @AppStorage(HotkeyManager.snapHotkeysKey) private var windowsHotkeysOn = true
    @AppStorage(HotkeyManager.masterKey) private var hotkeysMasterOn = true
    @AppStorage(SettingsKey.menuBarRedAlert) private var menuBarRedAlert = false
    @AppStorage(SettingsKey.menuBarRedAlertBattery) private var menuBarRedAlertBattery = false
    @AppStorage(SettingsKey.menuBarIconOnly) private var menuBarIconOnly = false
    @AppStorage(SettingsKey.soundMenuBarMark) private var soundMenuBarMark = true
    @AppStorage(SettingsKey.coloredIndicators) private var coloredIndicators = true
    @AppStorage(SettingsKey.vpnMenuBarMark) private var vpnMenuBarMark = true
    @AppStorage(SettingsKey.ocrShowsWindow) private var ocrShowsWindow = true
    @AppStorage(SettingsKey.networkAsk) private var networkAsk = false
    @AppStorage(SettingsKey.vpnHoldOff) private var vpnHoldOff = true
    @AppStorage(SettingsKey.toolsOneRow) private var toolsOneRow = false
    @AppStorage(SettingsKey.clipboardToFile) private var clipboardToFile = false
    @AppStorage(SettingsKey.clipboardToFileAsk) private var clipboardToFileAsk = false
    @AppStorage(SettingsKey.clipboardToFileFormat) private var clipboardToFileFormat = "txt"
    @AppStorage(SettingsKey.showWindowsInDock) private var showWindowsInDock = true
    @AppStorage(Theme.themeKey) private var themeRaw = "auto"
    @AppStorage(AppIcon.styleKey) private var appIconStyle = "auto"
    // Default ON — registered as a UserDefaults default in applicationDidFinishLaunching,
    // which wins over this literal; kept in sync here so the two don't read as contradictory.
    @AppStorage(KeepAwakeController.keepDisplayKey) private var awakeKeepDisplay = true

    @State private var screen: Screen
    // nil → the overlay back button falls through to the restored space
    @State private var scrubBaseDuration: TimeInterval?
    @State private var scrubUnit: TimeInterval?
    @State private var launchAtLogin = false
    // "--news" opens the what's-new section directly in a `--window-about`
    // snapshot, so the release-notes design can be reviewed as a picture.
    @State private var settingsSection = Snapshot.settingsSectionForRender
    // The settings window's own search: the query filters the sidebar's pages.
    // "--settings-query <text>" fills it in a snapshot, so the filtered sidebar
    // can be reviewed as a picture.
    @State private var settingsQuery = Snapshot.settingsQueryForRender
    @State private var editUnit: TimeInterval? // digit group being edited (3600/60/1)
    @State private var pointerOnDigits = false
    @State private var digitFocusRelease: DispatchWorkItem?
    // A tracker inline field (project/task name or "today" time) is focused.
    // Feeds `panelKeyboardCaptured` alongside `editUnit` so `handleKey` lets
    // Return/Space/digits reach the field instead of driving the timer.
    @State private var trackerEditing = false
    @State private var trackerDragging = false
    // A to-do inline field is focused — same keyboard-capture concern as the
    // tracker's fields (digits must not leak to the timer sharing this space).
    @State private var todosEditing = false
    // The clipboard search field is focused — same keyboard-capture concern:
    // its ⌘V must paste into the search, not the converter sharing this space.
    @State private var clipboardSearching = false
    @State private var languageMenuTarget: MenuPickTarget?
    // one hand-rolled drag moves a module chip between/within columns; a header
    // drag reorders whole tab columns. Column and chip frames are measured in
    // the "modTable" coordinate space so a drop resolves to a column + index.
    @State private var dragChip: String?                 // module key being dragged
    @State private var dragChipTranslation: CGSize = .zero
    @State private var dropColumn: String?               // highlighted target: a tab uuid
    @State private var columnFrames: [String: CGRect] = [:]
    @State private var chipFrames: [String: CGRect] = [:]
    // Chip-area frame per space column (in table space), so the insertion
    // indicator has a spot to sit in an empty column with no chips to anchor to.
    @State private var chipAreaFrames: [String: CGRect] = [:]
    // Live pointer position (table space) during a chip or header drag — drives
    // the insertion indicators, which re-run the same resolver the commit uses.
    @State private var dragLocation: CGPoint?
    @State private var dragHeaderTab: UUID?              // tab column being header-dragged
    @State private var dragHeaderTranslation: CGFloat = 0
    @State private var confirmDeleteTab: UUID?          // inline delete confirmation target
    @State private var confirmDeleteShelf: UUID?        // same, for a grid of apps
    @State private var confirmModuleOff: String?        // a busy module about to be switched off
    @State private var hoveredChip: String?             // chip under the pointer (shows its ✕)
    // non-nil while the icon picker grid is open for that tab column
    @State private var iconPickerTabID: UUID?
    // which tab column header is hovered: its delete xmark shows only then
    @AppStorage("cycleTemplates") private var cycleTemplatesRaw = "25/5x4,52/17x3,90/15x2"
    @AppStorage("showPresetsRow") private var showPresetsRow = true
    @AppStorage("showCyclesRow") private var showCyclesRow = true
    @AppStorage(FileConverter.formatKey) private var convFormat = "jpeg"
    @AppStorage(FileConverter.scaleKey) private var convScale = 1.0
    @AppStorage(FileConverter.qualityKey) private var convQuality = 55
    @AppStorage(FileConverter.destKey) private var convDest = "downloads"
    @AppStorage(FileConverter.destPathKey) private var convDestPath = ""
    @AppStorage(FileConverter.autoClearKey) private var convAutoClear = true
    @AppStorage(TorrentController.downloadDirKey) private var torrentDownloadDir = ""
    @AppStorage(TorrentController.stopAtRatio1Key) private var torrentStopAtRatio1 = false
    @AppStorage(TorrentController.rateDownKey) private var torrentRateDown = 0
    @AppStorage(TorrentController.rateUpKey) private var torrentRateUp = 0
    @AppStorage(TorrentController.rateUnitKey) private var torrentRateUnitRaw = RateUnit.kb.rawValue
    @AppStorage(TorrentController.showWhenEmptyKey) private var torrentShowWhenEmpty = true
    /// "What's new" banner: dismissed once the user saves their choice.
    @AppStorage("featureSeen.torrent") private var torrentFeatureSeen = false
    @AppStorage("featureSeen.tools150") private var toolsFeatureSeen = false
    @AppStorage("featureSeen.modules160") private var modulesFeatureSeen = false
    @AppStorage("featureSeen.prompter260") private var prompterFeatureSeen = false
    /// The one permission three modules share.
    @ObservedObject private var permissions = AccessibilityWatch.shared
    @State private var hardwareIssue: HardwarePermissionIssue?
    /// Release card: read so SwiftUI re-renders the moment it is dismissed.
    @AppStorage("newsSeen.1.9") private var news19Seen = false
    @AppStorage("newsSeen.1.9.1") private var news191Seen = false
    @AppStorage("newsSeen.1.10") private var news110Seen = false
    @AppStorage("newsSeen.2.4") private var news24Seen = false
    @AppStorage("newsSeen.2.4.5") private var news245Seen = false
    @AppStorage("newsSeen.2.5") private var news25Seen = false
    @AppStorage("newsSeen.2.6") private var news26Seen = false
    /// Read so the donation banner leaves the moment it is dismissed.
    @AppStorage(DonationBanner.doneKey) private var donateDone = false
    /// Whether THIS opening has already been counted against the card's two.
    @State private var releaseCardCounted = false
    // Two-step "what's new" card: step 1 = opt-in (enable/hide), step 2 = the
    // follow-up toggles while the engine fetches in the background.
    @State private var bannerEnabled = false
    @State private var bannerMakeDefault = false   // step-2 toggle: make Hop default handler
    /// What the user ticked in a checklist card, per module key. Everything
    /// starts off: a new module appears only when it is asked for.
    @State private var bannerChoices: [String: Bool] = [:]
    // The tracker run the user has dismissed the 8-hour overrun banner for,
    // stored as `Date.timeIntervalSinceReferenceDate` (0 = none acknowledged).
    // Tied to the open interval's START, so a new run is a fresh episode.
    @AppStorage("trackerOverrunAckStart") private var trackerOverrunAckStart = 0.0
    // torrent and speedtest are appended by `allModules` rather than listed
    // here; torrent stays last because it ships off.
    @AppStorage("moduleOrder") private var moduleOrderRaw = PanelView.defaultModuleOrder
    @AppStorage(SettingsKey.panelTabs) private var panelTabsRaw = ""
    // Last space the user viewed; restored on the next open (mirrors initialTab).
    @AppStorage("activeSpaceID") private var activeSpaceRaw = ""
    @AppStorage("windowsLayout") private var windowsLayout = "row" // grid | row

    @AppStorage("monitorColorful") private var monitorColorful = false
    @State private var dropTargeted = false
    /// Pause ring flash: click on the locked button while a countdown is running.
    @State private var stopHintPulse = false
    @State private var resetHintPulse = false
    // actual width of the time display: scrub and digit-group click zones
    // derive from it, not from the dot font — scrubbing is uniform across styles
    @State private var displayMeasuredWidth: CGFloat = 0
    // Fixed chrome (banner + header) height and the scrollable content's natural
    // height, measured separately so the header can live OUTSIDE the scroll
    // while the panel still clamps its total height to the screen. Their
    // sum is the full natural panel height; only the content feeds the flexing
    // scroll frame — the chrome never moves.
    @State private var chromeHeight: CGFloat = 0
    @State private var contentHeight: CGFloat = 0
    @State private var spaceHeightCache = PanelSpaceHeightCache()
    @State private var awaitingUncachedSpaceHeight: UUID?
    @State private var newCycleWork = 25
    @State private var newCycleRest = 5
    @State private var newCycleRounds = 4
    @State private var lastDisplayTap = Date.distantPast
    @State private var chosenPreset: Int?
    @State private var recordingHotkey: ModuleAction?
    @State private var hotkeyMonitor: Any?
    @State private var holdInk = MarkupSettings.holdInk()
    @State private var showingHoldColour = false
    @State private var showingHoldWidth = false
    @State private var recordingHoldChord = false
    @State private var holdChordRefused = false
    @State private var holdRecorder = HoldRecorder()
    @State private var holdChordMonitor: Any?
    @ObservedObject private var hotkeys = HotkeyManager.shared
    @AppStorage(Sounds.enabledKey) private var appSoundsOn = true


    // defaults: breaks/pomodoro/academic hour/hour/ultradian cycle
    static let defaultPresets = "5,10,15,25,45,60,90"
    @AppStorage("timerPresets") private var presetsRaw = PanelView.defaultPresets
    @AppStorage(UpdateChecker.autoUpdateKey) private var autoUpdateOn = true
    @State private var newPresetMinutes = 20

    private var presets: [Int] {
        let parsed = presetsRaw.split(separator: ",").compactMap { Int($0) }
            .filter { (1...999).contains($0) }
        return parsed.isEmpty
            ? Self.defaultPresets.split(separator: ",").compactMap { Int($0) }
            : Array(Set(parsed)).sorted()
    }

    /// true — standalone settings window (no panel header, wider).
    var standaloneSettings = false

    /// Draw these modules and nothing else, for the onboarding's picture of them.
    /// SPEC: docs/spec.md — "Onboarding", the module preview.
    private let previewModules: [String]

    /// Only the table of tabs and modules, for the onboarding's layout screen.
    /// SPEC: docs/spec.md — "Onboarding", the layout screen.
    private let layoutTableOnly: Bool

    /// The table plus its hint and the tray of switched-off modules: the settings
    /// "modules & tabs" page without the rest of it, for the wizard's summary.
    /// SPEC: docs/spec.md — "Onboarding", the summary screen.
    private let summaryTable: Bool

    init(initial: InitialScreen = .restore, standaloneSettings: Bool = false,
         previewModules: [String] = [], layoutTableOnly: Bool = false,
         summaryTable: Bool = false) {
        // The panel content view is built once at launch, so this resolves the
        // restored space from UserDefaults directly.
        _screen = State(initialValue: Self.resolve(initial))
        self.standaloneSettings = standaloneSettings
        self.previewModules = previewModules
        self.layoutTableOnly = layoutTableOnly
        self.summaryTable = summaryTable
    }

    private var cycleTemplates: [(work: Int, rest: Int, rounds: Int)] {
        cycleTemplatesRaw.split(separator: ",").compactMap { chunk in
            let parts = chunk.split(whereSeparator: { $0 == "/" || $0 == "x" })
            guard parts.count == 3,
                  let w = Int(parts[0]), let r = Int(parts[1]), let n = Int(parts[2])
            else { return nil }
            return (w, r, n)
        }
    }

    private var lang: AppLanguage { L10n.resolve(languageRaw) }
    private func t(_ key: L10nKey) -> String { L10n.t(key, lang) }

    /// Product landing in the app's language when it exists (8 languages),
    /// English for everyone else.
    private var productPageURL: String { ProductLink.page(for: lang.rawValue) }

    var body: some View {
        if !previewModules.isEmpty {
            VStack(spacing: 14) {
                ForEach(Array(previewModules.enumerated()), id: \.element) { index, key in
                    if index > 0 {
                        Rectangle().fill(Theme.divider).frame(height: 1)
                    }
                    moduleContent(key, in: tabsModel.tabs[0].id)
                }
            }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .frame(width: panelWidth)
                .background(Theme.panelBackground)
                .allowsHitTesting(false)   // a picture, not a control
                .id(model.themeVersion)
        } else if layoutTableOnly {
            modulesTable
                .id(model.themeVersion)
                .onDisappear { resetLayoutDrag() }
        } else if summaryTable {
            VStack(alignment: .leading, spacing: 12) {
                modulesTable
                Text(t(.modulesTableHint))
                    .font(Theme.font(.caption))
                    .foregroundStyle(Theme.textTertiary)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                catalogTray
            }
            .id(model.themeVersion)
            .overlay { moduleOffConfirmLayer }
            .onDisappear { resetLayoutDrag() }
        } else if standaloneSettings {
            settingsScreen
                // a theme change must rebuild ALL child views: LanguagePicker
                // and others get unchanged inputs, so SwiftUI skips them
                .id(model.themeVersion)
                // a snapshot has no window to be sized by, so it takes the
                // window's own width and reports its natural height
                .frame(width: Snapshot.active ? 940 : nil)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .background(Theme.panelBackground)
                .overlay { moduleOffConfirmLayer }
                .onAppear { consumeSettingsSectionRequest() }
                .onChange(of: model.settingsSectionRequest) { _, _ in consumeSettingsSectionRequest() }
        } else {
            panelBody
                .overlay { moduleOffConfirmLayer }
        }
    }

    /// Invariant #1: the panel must fit below the menu bar. We measure the content
    /// and, if it is taller than the screen, enable a shared fixed-height scroll —
    /// protection against any future module growth, not per-module caps.
    private var maxPanelHeight: CGFloat {
        PanelHeightLimit.ceiling(
            screenVisibleHeight: model.panelScreenVisibleHeight ?? NSScreen.main?.visibleFrame.height)
    }

    private var panelBody: some View {
        // The fixed chrome (banner + header) is a SIBLING of the scroll region,
        // pinned to the top of the panel; ONLY the active space's module stack
        // scrolls. A header inside the ScrollView moves with any scroll offset
        // and with the one-runloop height trail of a space switch; out of it,
        // the scroll region absorbs every height change at its bottom edge.
        // All the panel-wide plumbing (click-outside, key capture,
        // keyboard-capture sync, disappear cleanup) lives here so it covers
        // both the chrome and the content.
        VStack(spacing: 0) {
            chrome
                .background(chromeHeightReader)
                // dev-only: logs the fixed chrome's global minY on every layout
                // change, so one reproduction says numerically whether the
                // header top is identical across spaces
                .background(chromeFrameLogReader)
            panelScrollRegion
        }
        .frame(width: panelWidth)
        .background(Theme.panelBackground)
        .onAppear { dropOrphanedShelfKeys() }
        .simultaneousGesture(TapGesture().onEnded {
            // a click outside the display clears the digit-group selection (yellow highlight = focus)
            let tappedAt = Date()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.06) {
                if lastDisplayTap < tappedAt {
                    editUnit = nil
                }
                // every resolved click may change who owns the keyboard:
                // the controller hands focus back to the app underneath
                // unless the panel is actually typing (digits/search)
                model.panelFocusChanged?()
            }
        })
        .focusable()
        .focusEffectDisabled()
        .onKeyPress { press in
            handleKey(press)
        }
        .onChange(of: editUnit) { _, _ in syncKeyboardCapture() }
        .onChange(of: trackerEditing) { _, _ in syncKeyboardCapture() }
        .onChange(of: trackerDragging) { _, _ in syncKeyboardCapture() }
        .onChange(of: todosEditing) { _, _ in syncKeyboardCapture() }
        .onChange(of: clipboardSearching) { _, _ in syncKeyboardCapture() }
        .onChange(of: panelTabsRaw) { _, _ in panelConfigurationChanged() }
        .onDisappear {
            model.panelKeyboardCaptured = false
            // A normal left-click / hotkey reopen does not fire the openTab
            // handler (openTab stays nil), and @State survives the popover
            // hide/show — so clear the picker here too, or the panel comes
            // back stuck on the icon grid instead of the space.
            iconPickerTabID = nil
        }
        .onReceive(model.$openTab) { target in
            guard let target else { return }
            iconPickerTabID = nil
            let resolved = Self.resolve(target)
            if case .space(let id) = resolved { switchToSpace(id) }
            model.openTab = nil
        }
    }

    // MARK: - "What's new" announcement banner (top of the panel, above the tabs)

    private struct FeatureAnnouncement {
        let id: String            // seen flag lives at featureSeen.<id>
        let moduleKeys: [String]  // modules activated (lifted out of inactive) on "enable"
        let title: L10nKey
        let body: L10nKey
        /// The honest price of saying yes, when there is one (the torrent engine
        /// download). nil for features that cost nothing.
        var note: L10nKey?
        /// Whether "enable" opens a second step with the module's follow-up
        /// settings. Only torrents have one; everything else closes right away.
        var hasFollowUp = false
        /// A line under the list for something that is NOT a module and needs no
        /// switch (documents inside the converter).
        var footnote: L10nKey?
        /// The card lists its modules with a switch each and a save button, so
        /// nothing appears in the panel that the user did not tick.
        var checklist = false
        /// A picture card: a mini picture on top, a title, one line, and two
        /// buttons. For a module that is ALREADY on for everybody who updated;
        /// it informs and offers to switch it off, so it shows even though the
        /// module is active, and never retires itself.
        var art: Art?
        enum Art { case prompter }
    }
    // New features are appended here as the app gains them; each shows a one-time
    // top-of-panel banner to users who updated into it.
    /// Announcements: the picture card for the prompter, and nothing else.
    ///
    /// A card offering to switch a module on has exactly one honest reader: a
    /// person who was using Hop before that module existed. Everybody else has
    /// already chosen - an old user arranged their panel by hand, a new one
    /// answered the same question in the wizard - and asking them again reads
    /// as if the app had forgotten them. The four cards that used to live here
    /// (torrents, the 1.5 tools, vpn and a grid of apps, the uninstaller)
    /// outlived their releases by years and are gone.
    ///
    /// The machinery stays for the one case that earns it: a module that did
    /// NOT exist before the release being shipped. Add the entry then, and only
    /// then; it retires itself once every module in it is in the panel
    /// (`retireSatisfiedAnnouncements`).
    /// SPEC: docs/spec.md - "What's-new card (module checklist)".
    private static let featureAnnouncements: [FeatureAnnouncement] = [
        .init(id: "prompter260", moduleKeys: ["prompter"], title: .featurePrompterTitle,
              body: .featurePrompterBody, art: .prompter),
    ]

    /// An offer whose modules are all in the panel already has nothing to say.
    /// Marked seen at launch rather than merely hidden, so switching one of them
    /// off later does not bring the question back.
    static func retireSatisfiedAnnouncements() {
        let defaults = UserDefaults.standard
        let model = storedTabsModel()
        var active = Set(model.tabs.flatMap(\.moduleKeys).filter { !storedModuleIsInactive($0) })
        if model.tabs.flatMap(\.moduleKeys).contains(where: {
            AppShelves.shelfID(fromModuleKey: $0) != nil && !storedModuleIsInactive($0)
        }) {
            active.insert(appsChoice)
        }
        for announcement in featureAnnouncements {
            let key = "featureSeen.\(announcement.id)"
            guard !defaults.bool(forKey: key) else { continue }
            // A picture card shows a module that is on; once it is off there is
            // nothing to show, and it must not come back when it is switched on.
            let retired = announcement.art != nil
                ? !announcement.moduleKeys.allSatisfy { active.contains($0) }
                : !FeatureOffer.worthShowing(announcement.moduleKeys, active: active)
            if retired { defaults.set(true, forKey: key) }
        }
    }

    /// One-time undo of an early 2.6 build that hid the prompter on first launch.
    /// SPEC: docs/spec.md - "The feature card".
    static func undoPrompterSeed(defaults: UserDefaults = .standard) {
        let flag = "prompterIntroduced"
        guard defaults.object(forKey: flag) != nil else { return }
        defer { defaults.removeObject(forKey: flag) }
        guard var model = PanelTabsModel.decode(defaults.string(forKey: SettingsKey.panelTabs) ?? "")
        else { return }
        model.liftInactiveIntoHidden()
        guard model.isHidden("prompter") else { return }
        model.setHidden("prompter", hidden: false)
        defaults.set(model.encoded(), forKey: SettingsKey.panelTabs)
    }

    /// Every announcement's id — onboarding marks them all seen, since a fresh
    /// install has just answered the same question in the form.
    static var featureAnnouncementIDs: [String] { featureAnnouncements.map(\.id) }

    // MARK: - Release cards ("what's new in this version")

    /// What a release brought, in a line per thing.
    ///
    /// A card is WRITTEN per release rather than derived from the version, which
    /// is what makes "only the second number earns a card" true without a rule in
    /// the code: a fix rolled out on top of a release simply gets no card, so
    /// there is nothing to suppress. `ReleaseNews` decides which one is owed.
    private struct ReleaseCard {
        /// The release it speaks for, "1.9"; its state lives at `newsSeen.<id>`,
        /// `newsShown.<id>` and `newsFirstShown.<id>`.
        let id: String
        var lines: [L10nKey]
        /// Where the card's main button leads, and what it says.
        var destination: SettingsSelection = .updates
        var action: L10nKey = .newsMore
        /// The release card this one follows; its lines come first for somebody who never saw it.
        var catchUp: String?
        /// A module the release brought: the card's main button switches it on and
        /// starts it, and says "got it" instead once the module is already on.
        var enables: String?
    }
    private static let releaseCards: [ReleaseCard] = [
        .init(id: "1.9", lines: [.news19Tracker, .news19Presets, .news19Remux,
                                 .news19IWork, .news19Vpn]),
        .init(id: "1.9.1", lines: [.news191Signed, .news191Permissions]),
        .init(id: "1.10", lines: [.news110Permissions, .news110Settings, .news110Lock],
              destination: .permissions, action: .permGrant),
        // The id stays "2.0": a card is state, not text. Somebody who dismissed
        // it never sees it again, and somebody still holding it gets these lines
        // instead of the ones written before the release went out.
        .init(id: "2.0", lines: [.news20Lighter, .news20Adds, .news20Ahead]),
        .init(id: "2.1", lines: [.news21Shot, .news21Draw, .news21More]),
        .init(id: "2.1.2", lines: [.news211Hold], catchUp: "2.1"),
        .init(id: "2.2", lines: [.news22Network, .news22Mac27, .news22More], enables: "network"),
        ReleaseCard(id: "2.3", lines: [.news23Leftovers, .news23Mac, .news23Clipboard, .news23More]),
        ReleaseCard(id: "2.4", lines: [.news24Mixer, .news24AI, .news24Icon, .news24Torrents, .news24Windows]),
        ReleaseCard(id: "2.4.5", lines: [.news245Bar, .news245Groups, .news245Panel],
                    destination: .menuBar, action: .news245Action),
        ReleaseCard(id: "2.5", lines: [.news25Cooling, .news25Lid, .news25Clipboard]),
        ReleaseCard(id: "2.5.3", lines: [.news26Plugins]),
        ReleaseCard(id: "2.6", lines: [.news26Steady, .news26Fixes]),
    ]

    /// Every release card's id — onboarding marks them seen for the same reason
    /// it marks the announcements: a fresh install has nothing to catch up on.
    static var releaseCardIDs: [String] { releaseCards.map(\.id) }

    private func consumeSettingsSectionRequest() {
        guard let requested = model.settingsSectionRequest else { return }
        settingsSection = requested
        model.settingsSectionRequest = nil
    }

    static func newsSeenKey(_ id: String) -> String { "newsSeen.\(id)" }
    static func prepareLatestReleasePreview(_ defaults: UserDefaults = .standard) {
        guard let card = releaseCards.last else { return }
        defaults.set(false, forKey: newsSeenKey(card.id))
        defaults.set(0, forKey: newsShownKey(card.id))
        defaults.removeObject(forKey: newsFirstShownKey(card.id))
        defaults.removeObject(forKey: newsCatchUpKey(card.id))
    }

    private static func newsShownKey(_ id: String) -> String { "newsShown.\(id)" }
    private static func newsFirstShownKey(_ id: String) -> String { "newsFirstShown.\(id)" }
    private static func newsCatchUpKey(_ id: String) -> String { "newsCatchUp.\(id)" }

    /// The card with the lines of the release it follows put first, when the user never saw that one.
    /// The answer is stored on first showing: the showing itself marks the older card seen.
    private static func withCatchUp(_ card: ReleaseCard, _ defaults: UserDefaults) -> ReleaseCard {
        guard let previousID = card.catchUp,
              let previous = releaseCards.first(where: { $0.id == previousID }) else { return card }
        let stored = defaults.object(forKey: newsCatchUpKey(card.id)) as? Bool
        let catchUp = stored ?? ReleaseNews.needsCatchUp(previous: ReleaseNews.Card(
            id: previousID,
            seen: defaults.bool(forKey: newsSeenKey(previousID)),
            shownCount: defaults.integer(forKey: newsShownKey(previousID)),
            firstShownAt: defaults.object(forKey: newsFirstShownKey(previousID)) as? Date))
        guard catchUp else { return card }
        var joined = card
        joined.lines = previous.lines + card.lines
        return joined
    }

    /// The release card owed right now, or nil. Never at the same time as a
    /// module announcement: that one asks a question and this one only tells, so
    /// the question goes first and the news waits for the next open.
    private var pendingRelease: ReleaseCard? {
        if Snapshot.active {
            guard CommandLine.arguments.contains("--news-banner"), let last = Self.releaseCards.last else { return nil }
            guard CommandLine.arguments.contains("--news-catch-up"), let previousID = last.catchUp,
                  let previous = Self.releaseCards.first(where: { $0.id == previousID }) else { return last }
            var joined = last
            joined.lines = previous.lines + last.lines
            return joined
        }
        _ = news19Seen   // read so SwiftUI re-renders when it flips
        _ = news191Seen
        _ = news110Seen
        _ = news24Seen
        _ = news245Seen
        _ = news25Seen
        _ = news26Seen
        // A picture card only informs, so the release card sits right under it;
        // a question still goes alone.
        if let announcement = pendingAnnouncement, announcement.art == nil { return nil }
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: "onboardingDone") else { return nil }
        let state = Self.releaseCards.map { card in
            ReleaseNews.Card(
                id: card.id,
                seen: defaults.bool(forKey: Self.newsSeenKey(card.id)),
                shownCount: defaults.integer(forKey: Self.newsShownKey(card.id)),
                firstShownAt: defaults.object(forKey: Self.newsFirstShownKey(card.id)) as? Date)
        }
        guard let owed = ReleaseNews.visible(state, installed: model.updater.currentVersion,
                                             now: Date()) else { return nil }
        return Self.releaseCards.first { $0.id == owed.id }.map { Self.withCatchUp($0, defaults) }
    }

    /// The card, on the same surface as the announcement above it: what the
    /// release brought, a line each, with the full notes one button away.
    @ViewBuilder private var newsBanner: some View {
        if let card = pendingRelease {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 6) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.accentGreen)
                    Text(t(.featureNewBadge))
                        .font(Theme.font(.callout, weight: .semibold))
                        .foregroundStyle(Theme.accentGreen)
                    Text("·").foregroundStyle(Theme.textTertiary)
                    // The version is not translated, so it is a literal rather
                    // than a string table entry.
                    Text("Hop \(card.id)")
                        .font(Theme.font(.callout, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                    Spacer(minLength: 0)
                }
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(card.lines, id: \.self) { line in
                        HStack(alignment: .top, spacing: 6) {
                            Text("•")
                                .font(Theme.font(.caption))
                                .foregroundStyle(Theme.textTertiary)
                            Text(t(line))
                                .font(Theme.font(.caption))
                                .foregroundStyle(Theme.textSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                            Spacer(minLength: 0)
                        }
                    }
                }
                .padding(.top, 8)
                if card.id == "2.4" {
                    HStack(spacing: 8) {
                        Text("\(t(.soundLabel)) · \(t(moduleIsActive("sound") ? .soundEnabled : .soundDisabled))")
                            .font(Theme.font(.caption))
                            .foregroundStyle(Theme.textSecondary)
                        Theme.MiniSwitch(isOn: Binding(
                            get: { moduleIsActive("sound") },
                            set: { on in
                                model.stopSoundMixers()
                                setModuleHidden("sound", !on)
                            }))
                            .accessibilityLabel(t(.soundLabel))
                        Spacer(minLength: 0)
                        if moduleIsActive("sound") {
                            quietCardButton(t(.soundOpen)) { model.openSoundWindow?() }
                        }
                    }
                    .padding(.top, 10)
                }
                HStack(spacing: 14) {
                    Spacer(minLength: 0)
                    Button {
                        openReleaseNotes(card)
                    } label: {
                        HoverLabel(text: t(card.action), size: 10, color: Theme.textTertiary)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .help(t(card.action))
                    if let module = card.enables, !moduleRuns(module) {
                        quietCardButton(t(.newsNotNow)) { markReleaseSeen(card) }
                        filledCardButton(t(.newsEnableNetwork)) { enableFromCard(module, card) }
                    } else if let module = card.enables, module == "network" {
                        // SPEC: docs/spec.md — "Network access", the release card that brings it.
                        quietCardButton(t(.newsDisableNetwork)) { disableFromCard(module, card) }
                        if model.networkFilter.state == .needsApproval {
                            filledCardButton(t(.networkAllow)) { model.networkFilter.guideApproval() }
                        } else {
                            filledCardButton(t(.newsGotIt)) { markReleaseSeen(card) }
                        }
                    } else {
                    // Reading the card IS the whole ask, so "got it" is the
                    // filled one and sits on the trailing edge, where the house
                    // keeps the action a card is about. The full notes are the
                    // quiet way out for anyone who wants more.
                    Button {
                        markReleaseSeen(card)
                    } label: {
                        Text(t(.newsGotIt))
                            .font(Theme.font(.caption, weight: .bold))
                            .foregroundStyle(Theme.playFg)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 6)
                            .background(Theme.playBg, in: RoundedRectangle(cornerRadius: 7))
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .help(t(.newsGotIt))
                    }
                }
                .padding(.top, 10)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.rowBg, in: RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10)
                .stroke(Theme.accentGreen.opacity(0.35), lineWidth: 1))
            .onAppear { releaseCardAppeared(card) }
            .onDisappear { releaseCardDisappeared(card) }
        }
    }

    private var donateBannerDue: Bool {
        if Snapshot.active { return CommandLine.arguments.contains("--donate-banner") }
        _ = donateDone
        guard pendingAnnouncement == nil else { return false }
        let defaults = UserDefaults.standard
        return DonationBanner.isDue(
            done: defaults.bool(forKey: DonationBanner.doneKey),
            dueAt: defaults.object(forKey: DonationBanner.dueAtKey) as? Date,
            onboardingDone: defaults.bool(forKey: "onboardingDone"),
            now: Date())
    }

    private static let donateRed = Color(red: 0.86, green: 0.13, blue: 0.18)
    private static let donateCoral = Color(red: 1.0, green: 0.42, blue: 0.34)

    /// SPEC: docs/spec.md — "The donation banner": shown once per install, under the release card.
    @ViewBuilder private var donateBanner: some View {
        if donateBannerDue {
            let shape = RoundedRectangle(cornerRadius: 10)
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "heart.fill")
                    .font(.system(size: 28))
                    .foregroundStyle(Theme.iconHealth)
                    .shadow(color: Theme.iconHealth.opacity(Theme.isDark ? 0.6 : 0.35), radius: 8)
                    .frame(width: 28)
                    .padding(.top, 2)
                VStack(alignment: .leading, spacing: 6) {
                    Text(t(.donateTitle))
                        .font(Theme.font(.title, weight: .semibold))
                        .tracking(-0.5)
                        .foregroundStyle(Theme.textPrimary)
                        .padding(.trailing, 22)
                    Text(t(.donateBody))
                        .font(Theme.font(.callout))
                        .foregroundStyle(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    HStack {
                        Spacer(minLength: 0)
                        Button {
                            donateDone = true
                            if let link = URL(string: DonationBanner.pageURL(russian: lang == .ru)) {
                                NSWorkspace.shared.open(link)
                            }
                        } label: {
                            Text(t(.donateAction))
                                .font(Theme.font(.caption, weight: .bold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 6)
                                .background(
                                    LinearGradient(colors: [Self.donateRed, Self.donateCoral],
                                                   startPoint: .leading, endPoint: .trailing),
                                    in: Capsule())
                                .contentShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .help(t(.donateTitle))
                    }
                    .padding(.top, 4)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                ZStack {
                    Theme.rowBg
                    LinearGradient(
                        stops: [.init(color: Self.donateRed.opacity(Theme.isDark ? 0.34 : 0.14), location: 0),
                                .init(color: Self.donateCoral.opacity(Theme.isDark ? 0.10 : 0.05), location: 0.4),
                                .init(color: .clear, location: 0.8)],
                        startPoint: UnitPoint(x: 0, y: 0.85), endPoint: UnitPoint(x: 0.75, y: 0.35))
                }
                .clipShape(shape))
            .overlay(alignment: .topTrailing) {
                HoverIconButton(symbol: "xmark", action: { donateDone = true }, size: 10,
                                help: PrompterCopy.text(.close, lang))
                    .padding(6)
            }
        }
    }

    /// SPEC: docs/spec.md — "Network access": one button switches the module on
    /// and starts the filter, whose approval opens System Settings by itself.
    private func enableFromCard(_ module: String, _ card: ReleaseCard) {
        setModuleHidden(module, false)
        if module == "network" { model.networkFilter.switchOn() }
        markReleaseSeen(card)
    }

    private func disableFromCard(_ module: String, _ card: ReleaseCard) {
        setModuleHidden(module, true)
        markReleaseSeen(card)
    }

    private func moduleRuns(_ module: String) -> Bool {
        let shown = (Snapshot.active && module == "network") || moduleIsActive(module)
        return shown && (module != "network" || model.networkFilter.state.wantsOn)
    }

    private func quietCardButton(_ title: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HoverLabel(text: title, size: 10, color: Theme.textTertiary)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(title)
    }

    private func filledCardButton(_ title: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Theme.font(.caption, weight: .bold))
                .foregroundStyle(Theme.playFg)
                .padding(.horizontal, 16)
                .padding(.vertical, 6)
                .background(Theme.playBg, in: RoundedRectangle(cornerRadius: 7))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(title)
    }

    /// Starts the card's two-day clock on the opening that actually drew it, and
    /// retires whatever older cards this one overtook.
    private func releaseCardAppeared(_ card: ReleaseCard) {
        guard !Snapshot.active else { return }
        let defaults = UserDefaults.standard
        if defaults.object(forKey: Self.newsFirstShownKey(card.id)) == nil {
            defaults.set(Date(), forKey: Self.newsFirstShownKey(card.id))
        }
        if card.catchUp != nil, defaults.object(forKey: Self.newsCatchUpKey(card.id)) == nil {
            let base = Self.releaseCards.first { $0.id == card.id }
            defaults.set(card.lines.count != base?.lines.count, forKey: Self.newsCatchUpKey(card.id))
        }
        let state = Self.releaseCards.map {
            ReleaseNews.Card(id: $0.id, seen: defaults.bool(forKey: Self.newsSeenKey($0.id)))
        }
        for old in ReleaseNews.overtaken(state, installed: model.updater.currentVersion) {
            defaults.set(true, forKey: Self.newsSeenKey(old.id))
        }
        releaseCardCounted = false
    }

    /// The showing is counted on the way OUT, not on the way in: counting on
    /// appear can push the card past its limit while it is still on screen, and a
    /// banner that vanishes mid-read is worse than one shown once too often.
    private func releaseCardDisappeared(_ card: ReleaseCard) {
        guard !Snapshot.active, !releaseCardCounted else { return }
        releaseCardCounted = true
        let defaults = UserDefaults.standard
        defaults.set(defaults.integer(forKey: Self.newsShownKey(card.id)) + 1,
                     forKey: Self.newsShownKey(card.id))
    }

    private func markReleaseSeen(_ card: ReleaseCard) {
        UserDefaults.standard.set(true, forKey: Self.newsSeenKey(card.id))
        news19Seen = UserDefaults.standard.bool(forKey: Self.newsSeenKey("1.9"))
        news191Seen = UserDefaults.standard.bool(forKey: Self.newsSeenKey("1.9.1"))
        news110Seen = UserDefaults.standard.bool(forKey: Self.newsSeenKey("1.10"))
        news24Seen = UserDefaults.standard.bool(forKey: Self.newsSeenKey("2.4"))
        news245Seen = UserDefaults.standard.bool(forKey: Self.newsSeenKey("2.4.5"))
        news25Seen = UserDefaults.standard.bool(forKey: Self.newsSeenKey("2.5"))
        news26Seen = UserDefaults.standard.bool(forKey: Self.newsSeenKey("2.6"))
    }

    /// The full notes for the release; the card is a summary of what the updates
    /// page carries. A card whose release asks something of the user goes where
    /// that is done instead.
    private func openReleaseNotes(_ card: ReleaseCard) {
        markReleaseSeen(card)
        model.settingsSectionRequest = card.destination.id
        model.openSettingsWindow?()
    }

    /// The checklist entry that stands for "a grid of apps". Deliberately the
    /// bare word: a real shelf key carries a uuid that does not exist yet.
    static let appsChoice = "apps"


    /// The first announcement the user hasn't acted on (enabled or hidden). In a
    /// snapshot it's forced on by `--feature-banner` so the design can be reviewed.
    private var pendingAnnouncement: FeatureAnnouncement? {
        if Snapshot.active {
            // --feature-banner renders the first announcement, --feature-banner-latest
            // the newest one, --feature-banner-prompter the picture card.
            if CommandLine.arguments.contains("--feature-banner-latest") {
                return Self.featureAnnouncements.last
            }
            if CommandLine.arguments.contains("--feature-banner-prompter") {
                return Self.featureAnnouncements.first { $0.art == .prompter }
            }
            let wantsBanner = CommandLine.arguments.contains("--feature-banner")
            return wantsBanner ? Self.featureAnnouncements.first : nil
        }
        // Nothing is announced until the wizard has been through: it asks the
        // same questions by name, and a card over the panel while it is still
        // open offers a module the person is about to be offered anyway.
        // SPEC: docs/spec.md - "Onboarding".
        guard UserDefaults.standard.bool(forKey: "onboardingDone") else { return nil }
        // The @AppStorage flags are read here so SwiftUI re-renders when one
        // flips; the lookup itself goes through UserDefaults by id.
        _ = (torrentFeatureSeen, toolsFeatureSeen, modulesFeatureSeen, prompterFeatureSeen)
        return Self.featureAnnouncements.first {
            !UserDefaults.standard.bool(forKey: "featureSeen.\($0.id)")
                && ($0.art != nil
                    ? $0.moduleKeys.allSatisfy { moduleIsActive($0) }
                    : FeatureOffer.worthShowing($0.moduleKeys, active: activeOfferKeys))
        }
    }

    /// The keys an offer must not repeat: the modules the panel already shows.
    /// `apps` stands for "a grid of apps", and one grid is enough to make the
    /// offer pointless.
    private var activeOfferKeys: Set<String> {
        var active = Set(tabsModel.tabs.flatMap(\.moduleKeys).filter { moduleIsActive($0) })
        if model.appShelves.shelves.moduleKeys.contains(where: { moduleIsActive($0) }) {
            active.insert(Self.appsChoice)
        }
        return active
    }

    /// Two-step announcement, because the module ships off and needs a real
    /// opt-in rather than a visibility toggle:
    ///  step 1 - "new · torrents" + description + the honest cost ("enabling
    ///           downloads the engine, ~26 MB") with [enable] / [hide];
    ///  step 2 — enable starts the background engine fetch and the SAME card
    ///           swaps to the follow-up settings: show-when-empty and
    ///           default-handler toggles + save.
    @ViewBuilder private var featureBanner: some View {
        if let ann = pendingAnnouncement, ann.art != nil {
            pictureBanner(ann)
        } else if let ann = pendingAnnouncement {
            VStack(alignment: .leading, spacing: 0) {
                // "new · <feature>" in ONE type size
                HStack(spacing: 6) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.accentGreen)
                    Text(t(.featureNewBadge))
                        .font(Theme.font(.callout, weight: .semibold))
                        .foregroundStyle(Theme.accentGreen)
                    Text("·").foregroundStyle(Theme.textTertiary)
                    Text(t(ann.title))
                        .font(Theme.font(.callout, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                    Spacer(minLength: 0)
                }
                if ann.checklist {
                    bannerChecklist(ann)
                } else if bannerEnabled {
                    bannerFollowUp(ann)
                } else {
                    bannerOptIn(ann)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.rowBg, in: RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10)
                .stroke(Theme.accentGreen.opacity(0.35), lineWidth: 1))
        }
    }

    /// SPEC: docs/spec.md — "The feature card".
    private func pictureBanner(_ ann: FeatureAnnouncement) -> some View {
        let shape = RoundedRectangle(cornerRadius: 10)
        return VStack(alignment: .leading, spacing: 0) {
            Group {
                switch ann.art {
                case .prompter: PrompterArt()
                case nil: EmptyView()
                }
            }
            // The live panel measures its chrome without a height proposal, which
            // collapses a GeometryReader; the snapshot renderer never does.
            .frame(height: (panelWidth - 2 * 14 - 2 * 12) / PrompterArt.aspect)
            .clipShape(RoundedRectangle(cornerRadius: 7))
            Text(t(ann.title))
                .font(Theme.font(.title, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)
                .padding(.top, 12)
            Text(t(ann.body))
                .font(Theme.font(.callout))
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
            HStack(spacing: 14) {
                Spacer(minLength: 0)
                quietCardButton(t(.newsDisableNetwork)) {
                    ann.moduleKeys.forEach { requestModuleOff($0) }
                    markSeen(ann)
                }
                greyCardButton(t(.featureTry)) {
                    markSeen(ann)
                    model.closePanel?()
                    switch ann.art {
                    case .prompter: model.prompter.expand()
                    case nil: break
                    }
                }
                filledGreenCardButton(t(.newsGotIt)) { markSeen(ann) }
            }
            .padding(.top, 12)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            ZStack {
                Theme.rowBg
                LinearGradient(colors: [Theme.accentGreen.opacity(Theme.isDark ? 0.16 : 0.12), .clear],
                               startPoint: .topLeading, endPoint: .center)
            }
            .clipShape(shape))
        .overlay(shape.stroke(Theme.accentGreen.opacity(0.35), lineWidth: 1))
    }

    private func filledGreenCardButton(_ title: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Theme.font(.caption, weight: .bold))
                .foregroundStyle(Color(white: 0.06))
                .padding(.horizontal, 16)
                .padding(.vertical, 6)
                .background(Theme.accentGreen, in: RoundedRectangle(cornerRadius: 7))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(title)
    }

    private func greyCardButton(_ title: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Theme.font(.caption, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
                .padding(.horizontal, 16)
                .padding(.vertical, 6)
                .background(Theme.textPrimary.opacity(0.1), in: RoundedRectangle(cornerRadius: 7))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(title)
    }

    /// A release that brought several modules: each one gets a switch, all of
    /// them start OFF, and only what the user ticks is placed in the panel.
    /// Saving puts the ticked ones on the FIRST space, whichever space happens
    /// to be open.
    @ViewBuilder private func bannerChecklist(_ ann: FeatureAnnouncement) -> some View {
        Text(t(ann.body))
            .font(Theme.font(.caption))
            .foregroundStyle(Theme.textSecondary)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 5)
        VStack(spacing: 7) {
            ForEach(FeatureOffer.remaining(ann.moduleKeys, active: activeOfferKeys), id: \.self) { key in
                HStack(spacing: 8) {
                    Image(systemName: moduleGlyph(key))
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.textTertiary)
                        .frame(width: 16)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(moduleTitle(key))
                            .font(Theme.font(.caption))
                            .foregroundStyle(Theme.textPrimary)
                            .lineLimit(1)
                        // what a module covers, where the name alone leaves it
                        // open
                        if let detail = moduleDetail(key) {
                            Text(t(detail))
                                .font(Theme.font(.micro))
                                .foregroundStyle(Theme.textTertiary)
                                .lineLimit(1)
                        }
                    }
                    Spacer(minLength: 8)
                    Theme.MiniSwitch(isOn: Binding(
                        get: { bannerChoices[key] ?? false },
                        set: { bannerChoices[key] = $0 }))
                }
                // Archives carry a second decision: whether a double-clicked
                // archive opens through Hop. It is independent of showing the
                // module, so it is offered even when the module stays hidden.
                if key == "archive" {
                    HStack(spacing: 8) {
                        Text(t(.archiveMakeDefault))
                            .font(Theme.font(.micro))
                            .foregroundStyle(Theme.textTertiary)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 8)
                        Theme.MiniSwitch(isOn: Binding(
                            get: { bannerChoices[Self.archiveHandlerChoice] ?? false },
                            set: { bannerChoices[Self.archiveHandlerChoice] = $0 }))
                    }
                    .padding(.leading, 24)
                }
            }
        }
        .padding(.top, 10)
        if let footnote = ann.footnote {
            Text(t(footnote))
                .font(Theme.font(.micro))
                .foregroundStyle(Theme.textTertiary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
        }
        HStack(spacing: 14) {
            Spacer(minLength: 0)
            Button {
                markSeen(ann)
            } label: {
                HoverLabel(text: t(.featureHide), size: 10, color: Theme.textTertiary)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help(t(.featureHide))
            Button {
                saveModuleChoices(ann)
            } label: {
                Text(t(.featureSave))
                    .font(Theme.font(.caption, weight: .bold))
                    .foregroundStyle(Theme.playFg)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 6)
                    .background(Theme.playBg, in: RoundedRectangle(cornerRadius: 7))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help(t(.featureSave))
            .hoverDim()
        }
        .padding(.top, 12)
    }

    /// Not a module: the checklist's extra decision about Finder. Kept out of
    /// `moduleKeys` so it can never be mistaken for something to place in a tab.
    private static let archiveHandlerChoice = "archive.defaultHandler"

    /// Ticked modules go onto the first space, unticked ones stay hidden (and
    /// are moved out if an earlier version had placed them).
    private func saveModuleChoices(_ ann: FeatureAnnouncement) {
        let destination = tabsModel.tabs[0].id
        for key in ann.moduleKeys {
            guard bannerChoices[key] == true else {
                // Nothing to hide for an apps grid that was never made.
                if key != Self.appsChoice { deactivateModule(key) }
                continue
            }
            if key == Self.appsChoice {
                // A brand-new shelf key is unknown to the tabs model, and
                // placing an unknown module is a no-op — introduce it first.
                let shelfKey = model.appShelves.addShelf()
                mutateTabs { $0.ensure(modules: [shelfKey]) }
                placeModule(shelfKey, onTab: destination)
            } else {
                placeModule(key, onTab: destination)
            }
        }
        askForTheScreenIfNeeded(ann.moduleKeys.filter { bannerChoices[$0] == true })
        // Only ever CLAIM, and only what macOS does not open itself: an
        // untouched switch must not disturb an opener the user chose earlier.
        if bannerChoices[Self.archiveHandlerChoice] == true {
            Task {
                await ArchiveController.claimDefaultHandler()
            }
        }
        markSeen(ann)
    }

    /// The card is done with: remember it and let the @AppStorage mirrors
    /// re-render the panel without it.
    private func markSeen(_ ann: FeatureAnnouncement) {
        UserDefaults.standard.set(true, forKey: "featureSeen.\(ann.id)")
        torrentFeatureSeen = UserDefaults.standard.bool(forKey: "featureSeen.torrent")
        toolsFeatureSeen = UserDefaults.standard.bool(forKey: "featureSeen.tools150")
        modulesFeatureSeen = UserDefaults.standard.bool(forKey: "featureSeen.modules160")
        prompterFeatureSeen = UserDefaults.standard.bool(forKey: "featureSeen.prompter260")
        bannerEnabled = false
    }

    /// Step 1: the pitch, the price, and the decision.
    @ViewBuilder private func bannerOptIn(_ ann: FeatureAnnouncement) -> some View {
        Text(t(ann.body))
            .font(Theme.font(.caption))
            .foregroundStyle(Theme.textSecondary)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 5)
        // Honest cost of saying yes — BEFORE the choice, not after.
        if let note = ann.note {
            Text(t(note))
                .font(Theme.font(.micro))
                .foregroundStyle(Theme.textTertiary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 3)
        }
        HStack(spacing: 14) {
            Spacer(minLength: 0)
            Button {
                UserDefaults.standard.set(true, forKey: "featureSeen.\(ann.id)")
                // mirror into the @AppStorage flags so the banner disappears now
                torrentFeatureSeen = UserDefaults.standard.bool(forKey: "featureSeen.torrent")
                toolsFeatureSeen = UserDefaults.standard.bool(forKey: "featureSeen.tools150")
                modulesFeatureSeen = UserDefaults.standard.bool(forKey: "featureSeen.modules160")
            } label: {
                HoverLabel(text: t(.featureHide), size: 10, color: Theme.textTertiary)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help(t(.featureHide))
            Button {
                // Always the FIRST space: whichever tab the user happens to be
                // on, an enabled module appears in the same place. Showing it
                // also fetches the torrent engine now, so the first download
                // doesn't stall behind an install.
                let destination = tabsModel.tabs[0].id
                for key in ann.moduleKeys {
                    placeModule(key, onTab: destination)
                    setModuleHidden(key, false)
                }
                if ann.hasFollowUp {
                    bannerEnabled = true    // same card swaps to follow-up settings
                } else {
                    UserDefaults.standard.set(true, forKey: "featureSeen.\(ann.id)")
                    toolsFeatureSeen = true
                }
            } label: {
                Text(t(.featureEnable))
                    .font(Theme.font(.caption, weight: .bold))
                    .foregroundStyle(Theme.playFg)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 6)
                    .background(Theme.playBg, in: RoundedRectangle(cornerRadius: 7))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help(t(.featureEnable))
            .hoverDim()
        }
        .padding(.top, 12)
    }

    /// Step 2: the engine is fetching in the background; the card becomes the
    /// module's two follow-up choices.
    @ViewBuilder private func bannerFollowUp(_ ann: FeatureAnnouncement) -> some View {
        // Live engine progress while it downloads; silent once installed.
        if let progress = bannerEngineProgress {
            Text(progress)
                .font(Theme.font(.micro))
                .foregroundStyle(Theme.textTertiary)
                .padding(.top, 5)
        }
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(t(.torrentShowWhenEmpty))
                    .font(Theme.font(.caption))
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                Theme.MiniSwitch(isOn: $torrentShowWhenEmpty)
            }
            HStack {
                Text(t(.torrentMakeDefault))
                    .font(Theme.font(.caption))
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                Theme.MiniSwitch(isOn: $bannerMakeDefault)
            }
        }
        .padding(.top, 14)
        HStack(spacing: 0) {
            Spacer(minLength: 0)
            Button { saveAnnouncement(ann) } label: {
                Text(t(.featureSave))
                    .font(Theme.font(.caption, weight: .bold))
                    .foregroundStyle(Theme.playFg)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 6)
                    .background(Theme.playBg, in: RoundedRectangle(cornerRadius: 7))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help(t(.featureSave))
            .hoverDim()
        }
        .padding(.top, 12)
    }

    /// One dim line of engine-install progress for the banner's step 2, nil once
    /// the engine is in place. The snapshot variant fakes mid-download so the
    /// state can be design-reviewed.
    private var bannerEngineProgress: String? {
        switch model.torrent.installer.state {
        case .downloading(let p):
            return "\(t(.torrentGetting)) · \(Int(p * 100))%"
        case .verifying:
            return t(.torrentVerifying)
        default:
            return nil
        }
    }

    private func saveAnnouncement(_ ann: FeatureAnnouncement) {
        if bannerMakeDefault { makeHopDefaultForTorrent() }
        UserDefaults.standard.set(true, forKey: "featureSeen.\(ann.id)")
        // re-render: the banner drops away (and the next unseen one, if any,
        // appears on the following panel open)
        torrentFeatureSeen = UserDefaults.standard.bool(forKey: "featureSeen.torrent")
        bannerEnabled = false
    }

    // MARK: - Accessibility banner (above everything: nothing else is broken)

    /// One line, and it leaves on its own. macOS is already asking with its own
    /// dialog, so the panel's whole job here is to leave a mark saying what just
    /// did not happen.
    /// SPEC: docs/spec.md - "A permission that goes missing says so".
    @ViewBuilder private var permissionBanner: some View {
        if permissions.showsBanner {
            HStack(spacing: 6) {
                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.accentYellow)
                Text(t(.permNoAccess))
                    .font(Theme.font(.caption))
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                // Asks macOS, rather than sending the user to a pane where Hop's
                // switch may already be on and change nothing when pressed.
                Button {
                    PermissionRepair.askByHand(.accessibility)
                } label: {
                    HoverLabel(text: t(.permGrant), size: 10,
                               color: Theme.accentYellow)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help(t(.permGrant))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.rowBg, in: RoundedRectangle(cornerRadius: 9))
            .transition(.opacity)
        }
    }

    // MARK: - 8-hour overrun banner (top of the panel, above the tabs)

    /// A dismissable notice, on the same surface as the "what's new" banner, that
    /// the active tracker task has been running for over 8 hours. Recomputed off
    /// `tracker.heartbeat` (no timer of its own), it appears once the open
    /// interval crosses 8h and the user hasn't acknowledged THIS run; dismissing
    /// records the run's start so it stays gone until a new run overruns.
    /// `TrackerOverrun` holds the pure episode logic; the in-module long-run row
    /// is unchanged and independent.
    private var showsTrackerOverrun: Bool {
        TrackerOverrun.isBannerVisible(
            activeStart: model.tracker.engine.activeIntervalStart, now: model.tracker.heartbeat,
            acknowledged: trackerOverrunAckStart == 0
                ? nil : Date(timeIntervalSinceReferenceDate: trackerOverrunAckStart))
    }

    @ViewBuilder private var overrunBanner: some View {
        if showsTrackerOverrun {
            HStack(spacing: 8) {
                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.accentYellow)
                Text(t(.trackerOverrunBanner))
                    .font(Theme.font(.callout))
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                Button {
                    // Acknowledge THIS run only — the banner returns for the next
                    // run that overruns (a different open-interval start).
                    if let start = model.tracker.engine.activeIntervalStart {
                        trackerOverrunAckStart = start.timeIntervalSinceReferenceDate
                    }
                } label: {
                    Text(t(.trackerOverrunDismiss))
                        .font(Theme.font(.caption, weight: .bold))
                        .foregroundStyle(Theme.textSecondary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 5)
                        .background(Theme.chipBg, in: RoundedRectangle(cornerRadius: 6))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help(t(.trackerOverrunDismiss))
                .hoverDim()
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.rowBg, in: RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10)
                .stroke(Theme.accentYellow.opacity(0.35), lineWidth: 1))
        }
    }

    /// Fixed chrome pinned to the top of the panel: the optional module
    /// announcement, the release card and the 8-hour overrun banner, then the
    /// header (space switcher + service trio, or
    /// the overlay back-chevron). A SIBLING of the scroll region, never inside it,
    /// so it cannot move when the scrolled content's height changes on a space
    /// switch. The bottom padding reproduces the 16pt gap the old single VStack
    /// kept between the header and the first module (it was the VStack spacing).
    private var hasPanelChrome: Bool {
        tabsModel.tabs.count > 1 || permissions.showsBanner || hardwareIssue != nil || pendingAnnouncement != nil
            || pendingRelease != nil || showsTrackerOverrun || donateBannerDue
    }

    private var chrome: some View {
        VStack(spacing: 16) {
            permissionBanner
            if let hardwareIssue {
                HardwarePermissionBanner(issue: hardwareIssue, lang: lang) {
                    switch hardwareIssue {
                    case .missing, .approval: CoolingController.shared.requestPermission()
                    case .unavailable: model.openCoolingWindow?()
                    case .connection: CoolingController.shared.reconnect()
                    }
                }
            }
            featureBanner
            newsBanner
            donateBanner
            overrunBanner
            header
        }
        // A stale verdict needs measuring rather than reading: macOS reports
        // that one as granted before and after the repair.
        .onAppear {
            permissions.refresh()
            CoolingController.shared.checkPermissions()
            if permissions.alert == .stale { model.keyboardLock.remeasure() }
        }
        .onReceive(CoolingController.shared.$permissionIssue) { issue in
            if !Snapshot.active { hardwareIssue = issue }
        }
        .padding(.horizontal, 14)
        .padding(.top, 18)
        .padding(.bottom, hasPanelChrome ? 16 : 0)
        .frame(width: panelWidth)
    }

    /// The scrollable region — ONLY the active space's module stack (or the
    /// settings/about overlay body) scrolls. Before it is measured (first open)
    /// and in snapshots it renders flat at natural height: ImageRenderer does not
    /// render ScrollView content, and the async measurement has not run yet, so
    /// the flat branch keeps snapshots and the very first frame correct. Once
    /// measured, a fixed-height ScrollView clamps the whole panel to the screen
    /// while the chrome above stays put.
    @ViewBuilder private var panelScrollRegion: some View {
        if contentHeight == 0 || Snapshot.active {
            panelContent
                .background(contentHeightReader)
        } else {
            ScrollView(showsIndicators: false) {
                panelContent
                    .background(contentHeightReader)
            }
            // Scroll height = the natural content height, capped so chrome +
            // content never outgrows the screen (invariant #1). The chrome is a
            // fixed sibling above, so the cap subtracts its measured height.
            // alignment .top pins content to the top while the height trails by
            // one runloop — though the header is already immovable up in `chrome`.
            .frame(height: max(0, min(contentHeight, maxPanelHeight - chromeHeight)),
                   alignment: .top)
            // inert until the whole panel (chrome + content) exceeds the screen
            .scrollDisabled(chromeHeight + contentHeight <= maxPanelHeight)
            // a fresh identity per space/overlay starts every switch at scroll
            // offset 0, so a scrolled-down space can never drag the next one up
            .id(scrollResetKey)
        }
    }

    /// The body of the active screen — the space's module stack, or the
    /// settings/about overlay content. This is the ONLY part that scrolls.
    private var pluginModuleIDs: Set<String> {
        func collect(_ nodes: [PluginNode]) -> Set<String> {
            nodes.reduce(into: Set<String>()) { result, node in
                if let module = node.module { result.insert(module) }
                result.formUnion(collect(node.children ?? []))
            }
        }
        return collect(model.plugins.panel?.panel.nodes ?? [])
    }

    private var panelWidth: CGFloat {
        let screenLimit = NSScreen.screens.map { $0.visibleFrame.width - 32 }.min() ?? 800
        return min(screenLimit, model.plugins.panel?.panel.width ?? 368)
    }

    private var panelContent: some View {
        VStack(spacing: 16) {
            if let contribution = model.plugins.panel {
                PluginNodeView(nodes: contribution.panel.nodes,
                    action: { model.plugins.action(contribution.owner, generation: contribution.generation, action: $0) },
                    module: { key in
                        ModuleActivation.isOn(key) ? AnyView(moduleBlock(key, in: currentSpaceID ?? tabsModel.tabs[0].id)) : AnyView(EmptyView())
                    })
            }
            switch screen {
            case .space(let rawID):
                // resolve a possibly-dead id (its space may have been deleted
                // from the settings window since this panel was built)
                let id = effectiveSpaceID(rawID)
                let modules = model.plugins.panel?.panel.mode == "replace" ? [] : visibleModules(in: id).filter { !pluginModuleIDs.contains($0) }
                if modules.isEmpty && model.plugins.panel == nil {
                    Text(t(.tabEmptyHint))
                        .font(Theme.font(.callout))
                        .foregroundStyle(Theme.textTertiary)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 28)
                } else {
                    // a stack of the space's modules in order. Inner spacing equals
                    // the outer one (16): the divider sits exactly midway between
                    // modules, with equal space above and below
                    // With the setting on, the three window modules are drawn as
                    // ONE row where the first of them sits, and the other two drop
                    // out of the list — see `collapsedModules`.
                    let rendered = collapsedModules(modules)
                    ForEach(Array(rendered.enumerated()), id: \.element) { index, key in
                        if index == 0 {
                            moduleBlock(key, in: id)
                        } else {
                            VStack(spacing: 16) {
                                Rectangle()
                                    .fill(Theme.divider)
                                    .frame(height: 1)
                                moduleBlock(key, in: id)
                            }
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.bottom, 18)
        .frame(width: panelWidth)
    }

    /// Fresh ScrollView identity per screen so switching always starts at the top.
    private var scrollResetKey: String {
        switch screen {
        case .space(let id): return "space:\(effectiveSpaceID(id).uuidString)"
        }
    }

    private var chromeHeightReader: some View {
        GeometryReader { geo in
            Color.clear
                // mutate state OUTSIDE the layout pass — see contentHeightReader
                .onAppear { updateChromeHeight(geo.size.height) }
                .onChange(of: geo.size.height) { _, h in updateChromeHeight(h) }
        }
    }

    /// Dev-only: the fixed chrome's top edge in global coordinates.
    /// Appends to the SAME panel-frames.log the window-frame observers use
    /// (`debugPanelFrameLog` flag), tagged `chromeY`, alongside the active space
    /// key — so a space-switch reproduction shows, on one timeline, whether the
    /// chrome's minY actually moves inside the (proven pixel-stable) window. Pure
    /// read: `Color.clear` in a background never affects layout, and the write is
    /// a no-op unless the flag is set.
    private var chromeFrameLogReader: some View {
        GeometryReader { geo in
            Color.clear
                .onAppear { logChromeY(geo.frame(in: .global).minY) }
                .onChange(of: geo.frame(in: .global).minY) { _, y in logChromeY(y) }
        }
    }

    private func logChromeY(_ minY: CGFloat) {
        guard PanelFrameLog.enabled else { return }
        PanelFrameLog.write("chromeY",
                            String(format: "minY=%.2f space=%@", minY, scrollResetKey))
    }

    private var contentHeightReader: some View {
        GeometryReader { geo in
            Color.clear
                // IMPORTANT: mutate state OUTSIDE the current layout pass.
                // Assigning directly from GeometryReader flips the branch during
                // AppKit's layout cycle, NSHostingView throws an NSException and
                // the app crashes. Async + a 1pt hysteresis in the update
                // helpers keep it off the pass.
                .onAppear { updateContentHeight(geo.size.height) }
                .onChange(of: geo.size.height) { _, h in updateContentHeight(h) }
        }
        .id(currentSpaceID.map { spaceHeightCache.revision(for: $0) })
    }

    /// Every keyboard-capture source in one place: the timer digit editor
    /// (`editUnit`) and any focused tracker or to-do field. While one is live
    /// the controller keeps focus in the panel; once all drop, hand the
    /// keyboard back to the app underneath.
    private func syncKeyboardCapture() {
        let captured = editUnit != nil || trackerEditing || trackerDragging || todosEditing || clipboardSearching
        model.panelKeyboardCaptured = captured
        if !captured { model.panelFocusChanged?() }
    }

    /// Keyboard time entry into the selected digit group: digits slide in from the
    /// right (0 → 2 gives :02). The group is picked by clicking/hovering the display.
    private func handleKey(_ press: KeyPress) -> KeyPress.Result {
        // A focused tracker/to-do field or the clipboard search field owns the
        // keyboard: Return commits the field's own text (and ⌘V pastes into it),
        // it must NOT drive the timer or the converter. Bailing here lets the key
        // fall through to the TextField's own paste / onSubmit.
        guard !trackerEditing, !todosEditing, !clipboardSearching else { return .ignored }

        // Cmd+V / Cmd+Shift+V feed the clipboard into the converter, exactly
        // like a drop onto its row. Gated to the converter being on the ACTIVE
        // space with no timer-digit entry open (tracker/todos/search field
        // editing already returned above) — so this never steals paste from a
        // field or the clipboard module. When the converter isn't here the keys
        // pass through unchanged. An empty/text-only clipboard is a silent no-op,
        // but the key is still swallowed: the converter is the paste target here,
        // so there is nothing else for Cmd+V to do inside the panel.
        //
        // Match the PHYSICAL V key (keyCode 9) via the keyDown NSEvent being
        // dispatched, NOT the produced character: on a non-Latin layout ⌘V maps
        // to a different character (Cyrillic on a Russian layout), and
        // `KeyPress.key.character == "v"` silently dropped the paste. Fall back
        // to the character only if the event bridge is somehow unavailable, so
        // ANSI layouts never regress.
        let isPasteChord: Bool
        if let ev = NSApp.currentEvent, ev.type == .keyDown {
            isPasteChord = KeyChord.isPasteChord(
                keyCode: ev.keyCode, modifierFlags: ev.modifierFlags.rawValue)
        } else {
            isPasteChord = press.modifiers.contains(.command)
                && press.key.character.lowercased() == "v"
        }
        if isPasteChord {
            guard let id = currentSpaceID,
                  visibleModules(in: id).contains("convert"),
                  editUnit == nil
            else { return .ignored }
            if model.converter.addFromPasteboard() {
                model.openConverterWindow?()
            }
            return .handled
        }

        guard let id = currentSpaceID,
              visibleModules(in: id).contains("timer"),
              !model.engine.isStopwatch,
              model.engine.state == .idle || model.engine.state == .finished
        else { return .ignored }

        if let ch = press.characters.first, ch.isNumber, let d = ch.wholeNumberValue {
            if editUnit == nil { editUnit = 60 } // no selection — edit minutes
            mutateSelectedUnit { ($0 * 10 + d) % 100 }
            if !pointerOnDigits { releaseDigitFocusSoon() }
            return .handled
        }
        switch press.key {
        case .delete:
            mutateSelectedUnit { $0 / 10 }
            if !pointerOnDigits { releaseDigitFocusSoon() }
            return .handled
        case .escape:
            editUnit = nil
            return .handled
        case .return:
            // Return ends digit entry (like Esc) and must NOT start the timer,
            // which starts/stops ONLY via its play button.
            // Without this, Return would fall through to `.ignored` while
            // `editUnit` keeps the keyboard captured, so the capture would never
            // release. Matches "capture ends on Esc/Enter" in the spec.
            if editUnit != nil {
                editUnit = nil
                return .handled
            }
            return .ignored
        default:
            // Return/Space do not toggle the timer: it starts and stops ONLY
            // via its on-screen play button.
            return .ignored
        }
    }

    private func mutateSelectedUnit(_ transform: (Int) -> Int) {
        let unit = editUnit ?? 60
        let total = Int(model.engine.duration)
        var h = total / 3600
        var m = (total % 3600) / 60
        var s = total % 60
        switch unit {
        case 3600: h = transform(h)
        case 60: m = transform(m)
        default: s = transform(s)
        }
        chosenPreset = nil
        Sounds.scrubTick()
        model.engine.setDuration(TimeInterval(h * 3600 + m * 60 + s))
    }

    /// Digit sizes: a single "large/small" setting for all formats
    /// and both layouts (full and compact module row); small is roughly
    /// half of large, so the difference is immediately visible.
    private var digitsLarge: Bool { digitsSize != "small" }
    // large dots sit at the panel's width ceiling: 39 columns × 8.6 ≈ 335 of
    // the ~340 available, so there is no room to grow
    private var dotCellFull: CGFloat { digitsLarge ? 8.6 : 5.6 }
    private var textSizeFull: CGFloat { digitsLarge ? 62 : 33 }
    private var unitsSizeFull: CGFloat { digitsLarge ? 52 : 29 }
    // compact row must fit the widest control set + HH:MM:SS at "large":
    // [start 34 · reset 26 · spacer 6 · display · stopwatch 24] + 4×8 gaps
    // = 122pt of chrome inside the 340pt content width, leaving ~218pt for the
    // display. Dots "00:00:00" = 39 columns, so 39 × 5.3 ≈ 207 → ~329 total,
    // ~11pt of margin. 6.0 overflowed (39 × 6.0 = 234 → 356, off the edge).
    // text/units carry `minimumScaleFactor` so they never hard-overflow; they
    // shrink in step only to stay visually balanced with the smaller dots.
    private var dotCellCompact: CGFloat { digitsLarge ? 5.3 : 2.9 }
    private var textSizeCompact: CGFloat { digitsLarge ? 29 : 15.5 }
    private var unitsSizeCompact: CGFloat { digitsLarge ? 25.5 : 13.7 }

    /// Yellow highlight of the digit group being edited on the display.
    private var editHighlight: Range<Int>? {
        guard digitsEditable, let unit = editUnit else { return nil }
        return TimerDigits.range(for: unit)
    }

    private var digitsEditable: Bool {
        displayStyle == "dots" && !model.engine.isStopwatch
            && (model.engine.state == .idle || model.engine.state == .finished)
    }

    private func selectUnit(atX x: CGFloat, cell: CGFloat) {
        editUnit = unitForScrub(fraction: fraction(atX: x, cell: cell))
    }

    /// The selection lives one second past the pointer leaving the digits, and
    /// every typed digit starts that second over: a number half entered from the
    /// keyboard must not lose its group mid-word.
    private static let digitFocusGrace: TimeInterval = 1

    private func digitPointer(_ inside: Bool) {
        pointerOnDigits = inside
        digitFocusRelease?.cancel()
        digitFocusRelease = nil
        guard !inside else { return }
        releaseDigitFocusSoon()
    }

    private func releaseDigitFocusSoon() {
        guard !Snapshot.active, editUnit != nil else { return }
        digitFocusRelease?.cancel()
        let release = DispatchWorkItem { editUnit = nil }
        digitFocusRelease = release
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.digitFocusGrace, execute: release)
    }

    private func fraction(atX x: CGFloat, cell: CGFloat) -> CGFloat {
        let fallback = CGFloat(DotFont.columns(for: "00:00:00")) * cell
        let width = displayMeasuredWidth > 0 ? displayMeasuredWidth : fallback
        return x / max(width, 1)
    }

    private func unitForScrub(fraction: CGFloat) -> TimeInterval {
        TimerDigits.unit(atFraction: Double(fraction),
                         hoursHidden: displayStyle == "units" && model.engine.remaining < 3600)
    }

    /// Measured-geometry updates run async and with hysteresis, to never mutate
    /// state inside a layout pass (NSHostingView crash). Chrome and the scrollable
    /// content are measured separately: their sum is the panel's full
    /// natural height, but only the content's height feeds the flexing scroll
    /// frame while the chrome stays fixed above it.
    ///
    /// Both are rounded UP to whole points. The window size is a
    /// ceil of the natural panel height (IntegralSizeHostingController), so a
    /// FRACTIONAL scroll-frame height left the composed panel (chrome + content)
    /// a sub-point shorter than its own ceil'd window. Different spaces have
    /// different fractional parts, so that leftover — however the hosting view
    /// distributes it — surfaced as a persistent per-space 1px vertical shift of
    /// the fixed chrome (the header sat a point lower on taller spaces). Feeding
    /// whole-point heights makes chrome + content equal the window EXACTLY: there
    /// is no leftover to place, so the chrome cannot shift between spaces. The
    /// content reader still measures the module stack's natural (fractional)
    /// height, so rounding here is stable — it never feeds back into the measure.
    private func updateChromeHeight(_ height: CGFloat) {
        let rounded = height.rounded(.up)
        guard abs(rounded - chromeHeight) >= 1 else { return }
        let measuredSpace = scrollResetKey
        DispatchQueue.main.async {
            guard scrollResetKey == measuredSpace else { return }
            chromeHeight = rounded
            model.panelContentSizeChanged?(CGSize(
                width: panelWidth, height: min(maxPanelHeight, rounded + contentHeight)))
        }
    }

    private func updateContentHeight(_ height: CGFloat) {
        let rounded = height.rounded(.up)
        PanelFrameLog.write("measure", "space=\(scrollResetKey) measured=\(height) stored=\(contentHeight)")
        let measuredSpace = scrollResetKey
        let measuredID = currentSpaceID
        let revision = measuredID.map { spaceHeightCache.revision(for: $0) }
        DispatchQueue.main.async {
            guard scrollResetKey == measuredSpace else { return }
            if let measuredID, let revision {
                guard revision == spaceHeightCache.revision(for: measuredID) else { return }
                spaceHeightCache.store(rounded, for: measuredID, revision: revision)
            }
            let restoreNudge = awaitingUncachedSpaceHeight == measuredID
            if restoreNudge { awaitingUncachedSpaceHeight = nil }
            let changed = abs(rounded - contentHeight) >= 1
            guard changed || restoreNudge else { return }
            if changed {
                PanelFrameLog.write("height", "space=\(scrollResetKey) old=\(contentHeight) new=\(rounded)")
                contentHeight = rounded
            }
            model.panelContentSizeChanged?(CGSize(
                width: panelWidth, height: min(maxPanelHeight, chromeHeight + rounded)))
        }
    }

    private func updateDisplayWidth(_ width: CGFloat) {
        guard abs(width - displayMeasuredWidth) > 1 else { return }
        DispatchQueue.main.async { displayMeasuredWidth = width }
    }

    private func reportAboutHeight(_ height: CGFloat) {
        DispatchQueue.main.async {
            NotificationCenter.default.post(
                name: .init("hopAboutContentHeight"), object: nil,
                userInfo: ["height": height]
            )
        }
    }

    private var displayWidthReader: some View {
        GeometryReader { geo in
            Color.clear
                .onAppear { updateDisplayWidth(geo.size.width) }
                .onChange(of: geo.size.width) { _, w in updateDisplayWidth(w) }
        }
    }

    // MARK: - Header

    @ViewBuilder private var header: some View {
        if tabsModel.tabs.count > 1 {
            HStack(spacing: 8) {
                tabSwitcher
                Spacer()
                headerIcon("gearshape", help: t(.settingsTitle)) {
                    model.openSettingsWindow?()
                }
                headerIcon("power", help: t(.menuQuit)) {
                    model.requestQuit?()
                }
            }
            .frame(height: 34)
        }
    }

    /// Every icon in the header carries its name on hover: an icon alone is a
    /// guess, and the panel is full of them.
    private func headerIcon(_ symbol: String, help: String = "",
                            action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 12))
                .foregroundStyle(Theme.textTertiary)
                .frame(width: 24, height: 24)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .hoverHighlight()
        .help(help)
    }

    // At maxTabs (4): 4×56 + inner gaps + the 3-icon service trio still fit
    // the 340pt header content.
    private static let tabSpacing: CGFloat = 2

    // an icon row of the user's spaces, chip-highlighting the active one. Pure
    // switcher: add/reorder/rename/delete all moved to settings, so there is no
    // "+", drag, or context menu here. The stroke container groups the icons.
    private var tabSwitcher: some View {
        HStack(spacing: Self.tabSpacing) {
            ForEach(tabsModel.tabs) { tab in
                spaceTabButton(tab)
            }
        }
        .padding(2)
        .overlay(RoundedRectangle(cornerRadius: 7).stroke(Theme.divider, lineWidth: 1))
        .background(GeometryReader { geo in
            Color.clear
                .onAppear { reportTabHitRect(geo.frame(in: .global)) }
                .onChange(of: geo.frame(in: .global)) { _, rect in reportTabHitRect(rect) }
        })
    }

    private func reportTabHitRect(_ rect: CGRect) {
        DispatchQueue.main.async {
            guard tabsModel.tabs.count > 1, model.panelTabHitRect != rect else { return }
            model.panelTabHitRect = rect
            PanelFrameLog.write("tabRect", "rect=\(rect)")
            model.panelTabGeometryChanged?()
        }
    }

    private func spaceTabButton(_ tab: PanelTab) -> some View {
        SpaceTabButton(icon: tab.icon, active: currentSpaceID == tab.id) {
            switchToSpace(tab.id)
        }
        .background(GeometryReader { geo in
            Color.clear
                .onAppear { reportTabButtonRect(geo.frame(in: .global), id: tab.id) }
                .onChange(of: geo.frame(in: .global)) { _, rect in
                    reportTabButtonRect(rect, id: tab.id)
                }
        })
    }

    private func reportTabButtonRect(_ rect: CGRect, id: UUID) {
        DispatchQueue.main.async {
            guard tabsModel.tabs.count > 1, tabsModel.tabs.contains(where: { $0.id == id }),
                  model.panelTabButtonRects[id] != rect else { return }
            model.panelTabButtonRects[id] = rect
        }
    }

    /// First catalog icon no tab already uses (fallback: the first entry), so a
    /// new tab does not duplicate an existing icon at birth.
    private var firstUnusedIcon: String {
        let used = Set(tabsModel.tabs.map(\.icon))
        return IconCatalog.symbols.first { !used.contains($0) } ?? IconCatalog.symbols[0]
    }

    /// Delete a tab from settings; HopCore appends its modules to the space on
    /// its left. Settings is a separate window, so this can't
    /// touch the live panel screen; instead clear the saved active space if it
    /// pointed at the deleted tab, so the panel reopens on a valid space.
    private func deleteTab(_ id: UUID) {
        mutateTabs { $0.deleteTab(id) }
        if activeSpaceRaw == id.uuidString { activeSpaceRaw = "" }
        // in-panel path (if ever shown there): fall back off the deleted space
        if screen == .space(id), let first = tabsModel.tabs.first {
            switchToSpace(first.id)
        }
        // a stale picker / confirmation for the gone tab would dangle open
        if iconPickerTabID == id { iconPickerTabID = nil }
        if confirmDeleteTab == id { confirmDeleteTab = nil }
    }

    private func panelConfigurationChanged() {
        spaceHeightCache.clear()
        if tabsModel.tabs.count == 1 {
            model.panelTabHitRect = nil
            model.panelTabButtonRects = [:]
            model.panelTabGeometryChanged?()
        }
        awaitingUncachedSpaceHeight = currentSpaceID
        if #available(macOS 27.0, *) {
            let height = min(chromeHeight + contentHeight, maxPanelHeight)
            model.panelContentSizeWillChange?(CGSize(width: panelWidth, height: max(1, height - 1)))
        }
    }

    private func switchToSpace(_ id: UUID) {
        PanelFrameLog.write("switch", "from=\(scrollResetKey) to=\(id.uuidString) contentHeight=\(contentHeight)")
        guard screen != .space(id) else { return }
        editUnit = nil
        let cachedHeight = spaceHeightCache.height(for: id)
        let currentHeight = min(chromeHeight + contentHeight, maxPanelHeight)
        let preferredHeight: CGFloat
        if let cachedHeight {
            preferredHeight = min(chromeHeight + cachedHeight, maxPanelHeight)
            contentHeight = cachedHeight
            awaitingUncachedSpaceHeight = nil
        } else {
            awaitingUncachedSpaceHeight = id
            // macOS 27 needs a real size change to lay out a newly selected
            // tab while the popover is inactive. Older systems need no nudge.
            if #available(macOS 27.0, *) {
                preferredHeight = max(1, currentHeight - 1)
            } else {
                preferredHeight = currentHeight
            }
        }
        // A measured space can be sized in the click handler without building
        // another complete PanelView. An unseen space is measured by its real
        // content reader on the next layout pass.
        screen = .space(id)
        PanelFrameLog.write("screenSet", "space=\(id.uuidString)")
        activeSpaceRaw = id.uuidString
        PanelFrameLog.write("spacePersisted", "space=\(id.uuidString)")
        // macOS 27 does not lay out a changed SwiftUI tab in an inactive
        // popover until AppKit sees a window-size change. A one-point nudge
        // starts the first visit's measurement; its actual height replaces it.
        PanelFrameLog.write("resizeStart", "space=\(id.uuidString) height=\(preferredHeight)")
        model.panelContentSizeWillChange?(CGSize(width: panelWidth, height: preferredHeight))
        PanelFrameLog.write("switchEnd", "space=\(id.uuidString) cached=\(cachedHeight != nil)")
    }

    // MARK: - Settings module table (columns = tabs)

    private static let tableCoordinateSpace = "modTable"

    private struct ColumnFrameKey: PreferenceKey {
        static let defaultValue: [String: CGRect] = [:]
        static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) {
            value.merge(nextValue(), uniquingKeysWith: { $1 })
        }
    }
    private struct ChipFrameKey: PreferenceKey {
        static let defaultValue: [String: CGRect] = [:]
        static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) {
            value.merge(nextValue(), uniquingKeysWith: { $1 })
        }
    }
    /// The chip stack's own frame per space column — used to place the insertion
    /// indicator inside an empty column (no chips to anchor between).
    private struct ChipAreaKey: PreferenceKey {
        static let defaultValue: [String: CGRect] = [:]
        static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) {
            value.merge(nextValue(), uniquingKeysWith: { $1 })
        }
    }

    /// One tab column: header (icon picker + "#N" + hover delete) over its
    /// module chips. The whole column offsets while its header is being dragged
    /// to reorder tabs; it highlights when it is the chip drop target.
    private func tabColumn(_ tab: PanelTab, number: Int) -> some View {
        let headerDragging = dragHeaderTab == tab.id
        return VStack(spacing: 8) {
            tabColumnHeader(tab, number: number)
            // Visible-only columns (the Android pattern): a hidden module keeps
            // its place in the model but takes no slot on screen — it waits in
            // the catalog tray below, and re-enabling returns it exactly here.
            columnChips(keys: tabsModel.visibleKeys(inTab: tab.id), columnID: tab.id.uuidString)
        }
        .frame(maxWidth: .infinity, alignment: .top)
        .padding(6)
        .background(dropColumn == tab.id.uuidString ? Theme.chipBg : Color.clear,
                    in: RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.divider, lineWidth: 1))
        .background(columnFrameReader(tab.id.uuidString))
        .opacity(headerDragging ? 0.5 : 1)
        .offset(x: headerDragging ? dragHeaderTranslation : 0)
        .zIndex(headerDragging ? 2 : 0)
    }

    /// Tab column header. Tapping the icon (or its rotating chevron) toggles an
    /// icon-picker popover anchored under the control; the hover-only xmark opens
    /// the delete confirmation (an overlay over the table). A horizontal drag on
    /// the header reorders the tab columns (`moveTab`).
    private func tabColumnHeader(_ tab: PanelTab, number: Int) -> some View {
        let expanded = iconPickerTabID == tab.id
        return HStack(spacing: 4) {
            Button {
                // A drag owns the pointer: never pop the picker open mid-drag
                // (a starting header drag already clears any open one).
                guard dragChip == nil, dragHeaderTab == nil else { return }
                iconPickerTabID = expanded ? nil : tab.id
            } label: {
                HStack(spacing: 3) {
                    Image(systemName: tab.icon)
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textPrimary)
                    // "forward" points the way the language reads; the open
                    // state rotates towards the list below, which is the
                    // opposite turn once the chevron itself has flipped.
                    Image(systemName: "chevron.forward")
                        .font(.system(size: 8, weight: .semibold))
                        .foregroundStyle(Theme.textTertiary)
                        .rotationEffect(.degrees(expanded ? (layoutDirection == .rightToLeft ? -90 : 90) : 0))
                }
                // breathing room around icon+chevron so the hover highlight
                // isn't cramped and the hit target stays comfortable
                .padding(.horizontal, 6)
                .padding(.vertical, 5)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .hoverHighlight(6)
            .help(t(.tabChangeIcon))
            .animation(.easeInOut(duration: 0.15), value: expanded)
            // The settings window is a real NSWindow (not the transient
            // status-bar panel), so a popover is safe: it floats under the
            // icon, dismisses on outside click / Escape / selection, and never
            // reflows the table the way the old inline grid did.
            .popover(isPresented: Binding(
                get: { iconPickerTabID == tab.id },
                set: { if !$0 { iconPickerTabID = nil } }
            ), attachmentAnchor: .rect(.bounds), arrowEdge: .bottom) {
                iconPickerPopover(for: tab.id)
            }
            Text("#\(number)")
                .font(Theme.font(.callout))
                .foregroundStyle(Theme.textTertiary)
            Spacer(minLength: 0)
            if number > 1 {
                Button { confirmDeleteTab = tab.id } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 10))
                        .foregroundStyle(Theme.textTertiary)
                        .frame(width: 18, height: 18)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .hoverHighlight(4)
                .help(t(.tabDelete))
            }
        }
        .frame(height: 26)
        .contentShape(Rectangle())
        .gesture(headerDragGesture(tab.id))
    }

    /// The stacked module chips of one column. An empty column keeps a small
    /// clear area so it is still a reachable drop target.
    private func columnChips(keys: [String], columnID: String) -> some View {
        VStack(spacing: 6) {
            ForEach(keys, id: \.self) { key in
                moduleChip(key)
            }
            if keys.isEmpty {
                Color.clear.frame(height: 26)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 40, alignment: .top)
        .background(chipAreaReader(columnID))
    }

    /// SPEC: docs/spec.md — a chip name wraps at word boundaries. Each size is
    /// tried only if its longest word fits a line, so a long German compound
    /// shrinks a step instead of breaking mid-word.
    private func chipTitle(_ title: String) -> some View {
        let longestWord = title.components(separatedBy: " ").max(by: { $0.count < $1.count }) ?? title
        return ViewThatFits(in: .horizontal) {
            chipTitleCandidate(title, longestWord: longestWord, role: .callout)
            chipTitleCandidate(title, longestWord: longestWord, role: .caption)
            chipTitleCandidate(title, longestWord: longestWord, role: .micro)
        }
    }

    private func chipTitleCandidate(_ title: String, longestWord: String, role: Theme.TextRole) -> some View {
        ZStack(alignment: .leading) {
            Text(longestWord).font(Theme.font(role)).fixedSize().hidden()
            Text(title)
                .font(Theme.font(role))
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
                .frame(minWidth: 0, idealWidth: 0, maxWidth: .infinity, alignment: .leading)
        }
    }

    private func moduleChip(_ key: String) -> some View {
        let dragging = dragChip == key
        let shelf = AppShelves.shelfID(fromModuleKey: key)
        let hidden = tabsModel.isHidden(key)
        return HStack(spacing: 4) {
            chipTitle(moduleTitle(key))
                .foregroundStyle(hidden ? Theme.textTertiary : Theme.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            // Grids of apps are the only modules that can cease to exist — every
            // other one can be hidden but never deleted — so they are the only
            // chips carrying a ✕. It sits LEFT of the eye and its slot is
            // reserved whether or not the chip is hovered: the eye then keeps
            // the same trailing position on every chip, deletable or not, and
            // the chip never resizes under the pointer.
            if let shelf, !layoutTableOnly {
                ZStack {
                    if hoveredChip == key, dragChip == nil {
                        Button { confirmDeleteShelf = shelf } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 9, weight: .semibold))
                                .foregroundStyle(Theme.textSecondary)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .hoverDim()
                        .help(t(.appsRemoveShelf))
                    }
                }
                .frame(width: 12, height: 13)
            }
            // SPEC: docs/spec.md — the power button on a chip; "Onboarding", the layout screen has none.
            if !layoutTableOnly {
                Button {
                    if hidden { setModuleHidden(key, false) } else { requestModuleOff(key) }
                } label: {
                    Image(systemName: "power")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(hidden ? Theme.textTertiary : Theme.accentGreen)
                        .frame(width: 14, height: 13)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .hoverDim()
                .help(t(hidden ? .moduleEnable : .moduleDisable))
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(Theme.rowBg, in: RoundedRectangle(cornerRadius: 6))
        .background(chipFrameReader(key))
        .opacity(dragging ? 0.35 : 1)
        .offset(dragging ? dragChipTranslation : .zero)
        .zIndex(dragging ? 3 : 0)
        .onHover { inside in
            if inside { hoveredChip = key } else if hoveredChip == key { hoveredChip = nil }
        }
        .gesture(chipDragGesture(key))
    }

    // The "+" tile never disappears at the cap: it stays visible but inert and
    // dimmed, and its tooltip explains the four-space limit — otherwise a fresh
    // install (which seeds exactly maxTabs spaces) offers no hint that spaces can
    // be added at all after one is deleted. (spec: The add-space tile)
    private var addColumnStub: some View {
        let atCap = tabsModel.tabs.count >= PanelTabsModel.maxTabs
        return Button {
            mutateTabs { $0.addTab(icon: firstUnusedIcon) }
        } label: {
            // A compact square tile aligned to the TOP of its slot: the HStack
            // top-aligns, so no stretch is needed.
            Image(systemName: "plus")
                .font(.system(size: 13))
                .foregroundStyle(Theme.textTertiary)
                .frame(width: 30, height: 30)
                .overlay(RoundedRectangle(cornerRadius: 8)
                    .stroke(Theme.divider, style: StrokeStyle(lineWidth: 1, dash: [3, 3])))
                .contentShape(Rectangle())
                .opacity(atCap ? 0.35 : 1)
        }
        .buttonStyle(.plain)
        .hoverHighlight(8)
        .disabled(atCap)
        .help(t(atCap ? .tabMaxHint : .tabNew))
    }

    // MARK: - Table geometry + drag

    private func columnFrameReader(_ id: String) -> some View {
        GeometryReader { geo in
            Color.clear.preference(
                key: ColumnFrameKey.self,
                value: [id: geo.frame(in: .named(Self.tableCoordinateSpace))]
            )
        }
    }

    private func chipFrameReader(_ key: String) -> some View {
        GeometryReader { geo in
            Color.clear.preference(
                key: ChipFrameKey.self,
                value: [key: geo.frame(in: .named(Self.tableCoordinateSpace))]
            )
        }
    }

    private func chipAreaReader(_ id: String) -> some View {
        GeometryReader { geo in
            Color.clear.preference(
                key: ChipAreaKey.self,
                value: [id: geo.frame(in: .named(Self.tableCoordinateSpace))]
            )
        }
    }

    /// SPEC: `SettingsDropGeometry` — the "+" tile is never a target.
    private func columnID(at point: CGPoint) -> String? {
        SettingsDropGeometry.columnID(at: point, frames: columnFrames)
    }

    private func columnKeys(_ columnID: String) -> [String] {
        guard let uuid = UUID(uuidString: columnID) else { return [] }
        return tabsModel.visibleKeys(inTab: uuid)
    }

    /// Insert index for `key` dropped at `point` in `columnID`, ignoring `key`
    /// itself. THE single resolver: both the live insertion indicator and the
    /// committed drop call it, so the line can never disagree with the landing
    /// spot.
    private func insertIndex(for key: String, in columnID: String, at point: CGPoint) -> Int {
        // Thin wrapper: hand the frame dictionary and point to the pure resolver.
        SettingsDropGeometry.insertIndex(
            point: point,
            keys: columnKeys(columnID),
            excluding: key,
            frames: chipFrames)
    }

    private func chipDragGesture(_ key: String) -> some Gesture {
        DragGesture(minimumDistance: 6, coordinateSpace: .named(Self.tableCoordinateSpace))
            .onChanged { value in
                if dragChip == nil { dragChip = key }
                dragChipTranslation = value.translation
                dragLocation = value.location
                dropColumn = columnID(at: value.location)
            }
            .onEnded { value in
                applyChipDrop(key: key, to: columnID(at: value.location), at: value.location)
                dragChip = nil
                dragChipTranslation = .zero
                dragLocation = nil
                dropColumn = nil
            }
    }

    private func applyChipDrop(key: String, to columnID: String?, at point: CGPoint) {
        guard let columnID, let uuid = UUID(uuidString: columnID) else { return }
        // The index the geometry resolves counts only the chips on screen, and
        // hidden modules hold no screen slot — the model maps it back.
        mutateTabs {
            $0.applyDropAtVisibleIndex(module: key, toTab: uuid,
                                       visibleIndex: insertIndex(for: key, in: columnID, at: point))
        }
    }

    /// The line reads the same `insertIndex` the drop commits, so they agree.
    private func chipInsertionLine(column columnID: String, key: String, at point: CGPoint) -> CGRect? {
        guard let col = columnFrames[columnID] else { return nil }
        let siblings = columnKeys(columnID).filter { $0 != key }
        let index = insertIndex(for: key, in: columnID, at: point)
        let inset: CGFloat = 8
        let x = col.minX + inset
        let width = max(col.width - inset * 2, 0)
        let y: CGFloat
        if siblings.isEmpty {
            y = (chipAreaFrames[columnID] ?? col).midY   // empty column: centre of its chip area
        } else if index <= 0 {
            y = (chipFrames[siblings[0]]?.minY ?? col.minY) - 3
        } else if index >= siblings.count {
            y = (chipFrames[siblings[siblings.count - 1]]?.maxY ?? col.maxY) + 3
        } else {
            let above = chipFrames[siblings[index - 1]]?.maxY ?? col.minY
            let below = chipFrames[siblings[index]]?.minY ?? col.maxY
            y = (above + below) / 2
        }
        return CGRect(x: x, y: y - 1, width: width, height: 2)
    }

    /// The vertical insertion line (table space) marking where a header-dragged
    /// space column will land — same target `columnID(at:)`/`moveTab` commits to,
    /// so the line and the reorder agree. Nil when the drop is a no-op.
    private func columnInsertionLine(dragging id: UUID, at point: CGPoint) -> CGRect? {
        guard let from = tabsModel.tabs.firstIndex(where: { $0.id == id }),
              let targetID = columnID(at: point),
              let to = tabsModel.tabs.firstIndex(where: { $0.id.uuidString == targetID }),
              to != from,
              let target = columnFrames[targetID] else { return nil }
        let inset: CGFloat = 4
        let x = to < from ? target.minX : target.maxX
        return CGRect(x: x - 1, y: target.minY + inset, width: 2, height: max(target.height - inset * 2, 0))
    }

    /// The insertion indicators drawn over the table while dragging: a horizontal
    /// line for a chip landing in a space column, a vertical line for a column
    /// being reordered. Both use the shared `Theme.editing` accent (the same
    /// token the timer digit-group highlight uses), 2pt with rounded caps.
    @ViewBuilder private var dragIndicators: some View {
        if let key = dragChip, let loc = dragLocation,
           let target = columnID(at: loc),
           let line = chipInsertionLine(column: target, key: key, at: loc) {
            Capsule(style: .continuous)
                .fill(Theme.editing)
                .frame(width: line.width, height: line.height)
                .position(x: line.midX, y: line.midY)
        }
        if let headerTab = dragHeaderTab, let loc = dragLocation,
           let line = columnInsertionLine(dragging: headerTab, at: loc) {
            Capsule(style: .continuous)
                .fill(Theme.editing)
                .frame(width: line.width, height: line.height)
                .position(x: line.midX, y: line.midY)
        }
    }

    /// Horizontal header drag reorders tab columns. Commits on release from the
    /// pointer's column against the measured column frames (same slot-detection
    /// family as the chip drop); no live column shuffle keeps it robust. A
    /// vertical insertion line marks the landing slot while dragging.
    private func headerDragGesture(_ id: UUID) -> some Gesture {
        DragGesture(minimumDistance: 8, coordinateSpace: .named(Self.tableCoordinateSpace))
            .onChanged { value in
                if dragHeaderTab == nil {
                    dragHeaderTab = id
                    iconPickerTabID = nil   // an open picker would fight the offset
                }
                dragHeaderTranslation = value.translation.width
                dragLocation = value.location
            }
            .onEnded { value in
                withAnimation(.easeInOut(duration: 0.15)) {
                    if let from = tabsModel.tabs.firstIndex(where: { $0.id == id }),
                       let targetID = columnID(at: value.location),
                       let to = tabsModel.tabs.firstIndex(where: { $0.id.uuidString == targetID }),
                       to != from {
                        mutateTabs { $0.moveTab(from: from, to: to) }
                    }
                    dragHeaderTab = nil
                    dragHeaderTranslation = 0
                    dragLocation = nil
                }
            }
    }

    /// Delete confirmation for a tab column, drawn as an overlay ON the table: a
    /// dimmed scrim + a centered card (the house-style question + cancel/delete).
    /// An overlay rather than a bar below the table keeps the columns from
    /// reflowing; a scrim tap or Escape cancels. Button order is the macOS one:
    /// the action the sheet is about sits on the TRAILING edge with cancel to its
    /// leading side, everywhere in the app.
    private func deleteTabConfirmOverlay(_ id: UUID) -> some View {
        ZStack {
            Theme.background.opacity(0.88)
                .contentShape(Rectangle())
                .onTapGesture { confirmDeleteTab = nil } // backdrop-click cancels
            VStack(spacing: 12) {
                Text(t(.tabDeleteConfirm))
                    .font(Theme.font(.callout))
                    .foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 18) {
                    Button { confirmDeleteTab = nil } label: {
                        HoverLabel(text: t(.quitCancel), size: 11, color: Theme.textTertiary)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .help(t(.quitCancel))
                    .keyboardShortcut(.cancelAction) // Escape cancels
                    Button { deleteTab(id) } label: {
                        HoverLabel(text: t(.trackerDelete), size: 11, color: Theme.accentRed)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .help(t(.trackerDelete))
                }
            }
            .padding(18)
            .frame(maxWidth: 260)
            .background(Theme.panelBackground)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.controlStroke, lineWidth: 1))
            .shadow(color: .black.opacity(0.3), radius: 14, y: 4)
        }
    }

    /// SPEC: docs/spec.md — "Switching a module off". Not red: nothing is lost.
    @ViewBuilder private var moduleOffConfirmLayer: some View {
        if let key = confirmModuleOff, let message = moduleOffMessage(key) {
            ZStack {
                Theme.background.opacity(0.88)
                    .contentShape(Rectangle())
                    .onTapGesture { confirmModuleOff = nil }
                VStack(spacing: 12) {
                    Text(message)
                        .font(Theme.font(.callout))
                        .foregroundStyle(Theme.textSecondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                    HStack(spacing: 18) {
                        Button { confirmModuleOff = nil } label: {
                            HoverLabel(text: t(.quitCancel), size: 11, color: Theme.textTertiary)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .help(t(.quitCancel))
                        .keyboardShortcut(.cancelAction)
                        Button { turnModuleOff(key) } label: {
                            HoverLabel(text: t(.moduleTurnOff), size: 11, color: Theme.textPrimary)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .help(t(.moduleTurnOff))
                    }
                }
                .padding(18)
                .frame(maxWidth: 300)
                .background(Theme.panelBackground)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.controlStroke, lineWidth: 1))
                .shadow(color: .black.opacity(0.3), radius: 14, y: 4)
            }
        }
    }

    /// Delete confirmation for a grid of apps, the same scrim + card the tab
    /// delete uses. Deleting a grid is not the same as hiding it: the module
    /// stops existing, so it says out loud that the apps themselves are fine.
    private func deleteShelfConfirmOverlay(_ id: UUID) -> some View {
        ZStack {
            Theme.background.opacity(0.88)
                .contentShape(Rectangle())
                .onTapGesture { confirmDeleteShelf = nil }
            VStack(spacing: 12) {
                Text(t(.appsDeleteConfirm))
                    .font(Theme.font(.callout))
                    .foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 18) {
                    Button { confirmDeleteShelf = nil } label: {
                        HoverLabel(text: t(.quitCancel), size: 11, color: Theme.textTertiary)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .help(t(.quitCancel))
                    .keyboardShortcut(.cancelAction)
                    Button {
                        removeShelf(id)
                        confirmDeleteShelf = nil
                    } label: {
                        HoverLabel(text: t(.trackerDelete), size: 11, color: Theme.accentRed)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .help(t(.trackerDelete))
                }
            }
            .padding(18)
            .frame(maxWidth: 260)
            .background(Theme.panelBackground)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.controlStroke, lineWidth: 1))
            .shadow(color: .black.opacity(0.3), radius: 14, y: 4)
        }
    }

    /// Icon-picker content for the header popover: a scrollable grid of the
    /// catalog, each thematic group set off by extra vertical spacing (no
    /// labels — that would cost a translation per group in every language).
    /// The tab's current icon is highlighted; a pick applies it and closes.
    private func iconPickerPopover(for tabID: UUID) -> some View {
        let current = tabsModel.tabs.first { $0.id == tabID }?.icon
        // Plain rows, not a stack of lazy grids: several `LazyVGrid`s in one
        // scroll view report a height each computes on its own, and the picker
        // opened with a band of empty space and no icons in it.
        return ScrollView(showsIndicators: true) {
            VStack(alignment: .leading, spacing: 18) {
                ForEach(Array(IconCatalog.available.enumerated()), id: \.offset) { _, group in
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(Array(stride(from: 0, to: group.count, by: 7)), id: \.self) { start in
                            HStack(spacing: 6) {
                                ForEach(group[start..<min(start + 7, group.count)], id: \.self) { symbol in
                                    iconPickerCell(symbol, current: current, tabID: tabID)
                                }
                            }
                        }
                    }
                }
            }
            .padding(12)
        }
        // 7 columns × 30 + gaps + padding; the capped height keeps it a small
        // floating grid that scrolls rather than a full-height symbol browser.
        .frame(width: 7 * 30 + 6 * 6 + 24, height: 320)
        .background(Theme.panelBackground)
    }

    private func iconPickerCell(_ symbol: String, current: String?, tabID: UUID) -> some View {
        Button {
            mutateTabs { $0.setIcon(symbol, tabID: tabID) }
            iconPickerTabID = nil
        } label: {
            Image(systemName: symbol)
                .font(.system(size: 14))
                .foregroundStyle(symbol == current ? Theme.textPrimary : Theme.textSecondary)
                .frame(width: 30, height: 30)
                .background(
                    symbol == current ? Theme.chipBg : .clear,
                    in: RoundedRectangle(cornerRadius: 6)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .hoverHighlight(6)
    }

    // MARK: - Presets

    private var presetsRow: some View {
        HStack {
            if timerCompact {
                // compact: presets only (time is set by dragging the display)
                HStack(spacing: 12) {
                    ForEach(presets, id: \.self) { minutes in
                        presetButton(minutes)
                    }
                }
                if let stash = model.engine.stash {
                    restoreButton(stash)
                }
                Spacer()
            } else {
                adjustButton(label: "−5 \(t(.minUnit))", delta: -TimerEngine.step)
                Spacer()
                HStack(spacing: 12) {
                    ForEach(presets, id: \.self) { minutes in
                        presetButton(minutes)
                    }
                }
                Spacer()
                adjustButton(label: "+5 \(t(.minUnit))", delta: TimerEngine.step)
            }
        }
    }

    /// SPEC: docs/spec.md — "Timer", the hint points at the button that frees the timer.
    private func nudgeStopFirst() {
        let onReset = model.engine.state == .paused
        func set(_ on: Bool) {
            withAnimation(.easeInOut(duration: 0.18)) {
                if onReset { resetHintPulse = on } else { stopHintPulse = on }
            }
        }
        set(true)
        for (delay, on) in [(0.18, false), (0.40, true), (0.58, false)] {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { set(on) }
        }
    }

    /// Timer ↔ stopwatch: in stopwatch mode time counts up from zero.
    private var stopwatchToggle: some View {
        let active = model.engine.isStopwatch
        return Button {
            // while running — a "press pause" hint; switching from pause is
            // allowed: the timer is already stopped, the mode change is deliberate
            if model.engine.state == .running {
                nudgeStopFirst()
            } else {
                model.engine.setStopwatch(!active)
            }
        } label: {
            Image(systemName: "stopwatch")
                .font(.system(size: 12))
                .foregroundStyle(active ? Theme.editing : Theme.textTertiary)
                .frame(width: 24, height: 24)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .hoverHighlight()
        .help(t(.stopwatchLabel))
    }

    // MARK: - Work-rest cycles

    private var cyclesRow: some View {
        HStack(spacing: 8) {
            // templates on the left: "work/rest ×rounds"
            HStack(spacing: 12) {
                ForEach(Array(cycleTemplates.enumerated()), id: \.offset) { _, template in
                    Button {
                        // same as presets: hint while a countdown is active
                        if model.engine.state == .running || model.engine.state == .paused {
                            nudgeStopFirst()
                            return
                        }
                        chosenPreset = nil
                        model.engine.prepareCycle(
                            work: TimeInterval(template.work * 60),
                            rest: TimeInterval(template.rest * 60),
                            rounds: template.rounds
                        )
                    } label: {
                        HoverLabel(text: "\(template.work)/\(template.rest) ×\(template.rounds)")
                            .lineLimit(1)
                            .fixedSize()
                            .padding(.vertical, 3)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    // "25/5 ×4" is a shorthand nobody is born knowing
                    .help(t(.tipCycleTemplate)
                        .replacingOccurrences(of: "{w}", with: "\(template.work)")
                        .replacingOccurrences(of: "{r}", with: "\(template.rest)")
                        .replacingOccurrences(of: "{n}", with: "\(template.rounds)"))
                }
            }
            Spacer(minLength: 4)
            // cycle status on the right; color = state:
            // yellow — armed, green — work, cyan — rest, orange — paused
            if let cycle = model.engine.cycle {
                let color: Color = switch model.engine.state {
                case .idle, .finished: Theme.editing
                case .paused: Theme.accentOrange
                case .running: cycle.isWork ? Theme.accentGreen : Theme.accentCyan
                }
                Text("\(t(cycle.isWork ? .workLabel : .restLabel)) \(cycle.round)/\(cycle.rounds)")
                    .font(Theme.font(.caption, weight: .bold))
                    .foregroundStyle(color)
                    .lineLimit(1)
                    .fixedSize()
            }
        }
    }

    // MARK: - Compact timer (default)

    private var compactTimer: some View {
        let engine = model.engine
        let state = model.engine.state
        let finished = state == .finished
        let running = state == .running
        let isStart = state == .idle || finished
        return HStack(spacing: 8) {
            // start button on the left, before the display
            Button {
                model.engine.toggle()
            } label: {
                // the transport tracks the DIGIT SIZE setting, not the layout:
                // big digits deserve the big button, small ones the small
                let size: CGFloat = digitsLarge ? 34 : 27
                let glyph = isStart ? Theme.playFg : Theme.textPrimary
                Group {
                    if running {
                        Image(systemName: "pause.fill")
                            .font(.system(size: digitsLarge ? 12 : 10, weight: .semibold))
                            .foregroundStyle(glyph)
                    } else {
                        // the house rounded play triangle, not SF's sharp play.fill
                        PlayGlyph(color: glyph, box: size * 0.315)
                    }
                }
                    .frame(width: size, height: size)
                    .background(isStart ? Theme.playBg : .clear, in: Circle())
                    .overlay {
                        if running {
                            RunningRing()
                        } else if !isStart {
                            Circle().stroke(Theme.controlStroke, lineWidth: 1.5)
                        }
                    }
                    .overlay {
                        Circle()
                            .stroke(Theme.textPrimary, lineWidth: 2)
                            .opacity(stopHintPulse ? 0.9 : 0)
                    }
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .hoverDim()
            if state != .idle {
                // reset — right next to start
                Button {
                    model.engine.reset()
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: digitsLarge ? 11 : 9, weight: .semibold))
                        .foregroundStyle(Theme.textSecondary)
                        .frame(width: digitsLarge ? 26 : 21, height: digitsLarge ? 26 : 21)
                        .overlay {
                            Circle()
                                .stroke(Theme.textPrimary, lineWidth: 1.5)
                                .opacity(resetHintPulse ? 0.9 : 0)
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .hoverHighlight()
            }
            Spacer(minLength: 6)
            // digits on the right, with breathing room from the buttons
            TimerReadout(
                engine: engine,
                usesElapsed: true,
                style: displayStyle,
                cell: dotCellCompact,
                textSize: textSizeCompact,
                unitsSize: unitsSizeCompact,
                highlight: editHighlight,
                lang: lang
            )
            .background(displayWidthReader)
            .contentShape(Rectangle())
            .simultaneousGesture(SpatialTapGesture().onEnded { value in
                if engine.state == .finished {
                    engine.reset() // "okay, got it" — same as on the large display
                    return
                }
                guard !engine.isStopwatch, displayStyle == "dots" else { return }
                lastDisplayTap = Date()
                selectUnit(atX: value.location.x, cell: dotCellCompact)
            })
            .simultaneousGesture(scrubGesture(cell: dotCellCompact))
            .modifier(DigitPointerTracking(changed: digitPointer))
            // always here, whatever the templates below are doing: a control that
            // moves when the thing it controls changes is a control you have to
            // hunt for
            stopwatchToggle
        }
        .padding(.vertical, 2)
    }

    private func adjustButton(label: String, delta: TimeInterval) -> some View {
        let explains = delta > 0 ? L10nKey.tipAddMinutes : .tipTakeMinutes
        return Button {
            Sounds.scrubTick()
            model.engine.adjust(by: delta)
        } label: {
            Text(label)
                .font(Theme.font(.callout))
                .foregroundStyle(Theme.textSecondary)
                .lineLimit(1)
                .fixedSize()
                .padding(.horizontal, 7)
                .padding(.vertical, 4)
                .overlay(RoundedRectangle(cornerRadius: 5).stroke(Theme.divider, lineWidth: 1))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(t(explains))
    }

    private func presetButton(_ minutes: Int) -> some View {
        // highlight only an explicitly chosen preset: custom time
        // and armed cycles leave the numbers untouched
        let isActive = chosenPreset == minutes
            && model.engine.state == .idle
            && model.engine.cycle == nil
            && model.engine.duration == TimeInterval(minutes * 60)
        return Button {
            // while a countdown is active the template does not apply — stop first
            // (an accidental click must not reset a running timer)
            if model.engine.state == .running || model.engine.state == .paused {
                nudgeStopFirst()
                return
            }
            chosenPreset = minutes
            model.engine.setPreset(minutes: minutes)
        } label: {
            HoverLabel(
                text: "\(minutes)",
                size: 11,
                weight: isActive ? .bold : .medium,
                color: isActive ? Theme.textPrimary : Theme.textTertiary
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        // the number itself, not "a preset": hovering 90 should say what 90 does
        .help(t(.tipPresetSet).replacingOccurrences(of: "{n}", with: "\(minutes)"))
    }

    private func restoreButton(_ stash: TimerEngine.Stash) -> some View {
        Button {
            model.engine.restoreStash()
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "arrow.uturn.backward")
                    .font(.system(size: 8, weight: .semibold))
                Text(TimeFormatting.short(stash.remaining))
                    .font(Theme.font(.caption))
            }
            .foregroundStyle(Theme.textSecondary)
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .overlay(
                RoundedRectangle(cornerRadius: 3)
                    .stroke(Theme.divider, lineWidth: 1)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(t(.tipRestoreTo).replacingOccurrences(
            of: "{n}", with: TimeFormatting.display(stash.remaining)))
    }

    private var resetButton: some View {
        Button {
            model.engine.reset()
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 9, weight: .semibold))
                Text("reset")
                    .font(Theme.font(.micro))
            }
            .foregroundStyle(Theme.textSecondary)
            .padding(.horizontal, 4)
            .padding(.vertical, 2)
            .overlay {
                RoundedRectangle(cornerRadius: 5)
                    .stroke(Theme.textPrimary, lineWidth: 1.5)
                    .opacity(resetHintPulse ? 0.9 : 0)
            }
            .padding(.horizontal, -4)
            .padding(.vertical, -2)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        // the time it goes back to, which is the set duration however it was
        // set: a preset, a drag, or typed in
        .help(t(.tipResetTo).replacingOccurrences(
            of: "{n}", with: TimeFormatting.display(model.engine.duration)))
    }

    // MARK: - Display

    private var display: some View {
        let state = model.engine.state
        let scrubbable = state == .idle || state == .finished
        return VStack(spacing: 6) {
            TimerReadout(
                engine: model.engine,
                usesElapsed: false,
                style: displayStyle,
                cell: dotCellFull,
                textSize: textSizeFull,
                unitsSize: unitsSizeFull,
                highlight: editHighlight,
                lang: lang
            )
            .background(displayWidthReader)
            .contentShape(Rectangle())
            .simultaneousGesture(SpatialTapGesture().onEnded { value in
                // "okay, got it": clicking the blinking digits silences the ring
                // and returns the timer to the set time
                if model.engine.state == .finished {
                    model.engine.reset()
                    return
                }
                guard displayStyle == "dots" else { return }
                lastDisplayTap = Date()
                selectUnit(atX: value.location.x, cell: dotCellFull)
            })
            .simultaneousGesture(scrubGesture(cell: dotCellFull))
            .modifier(DigitPointerTracking(changed: digitPointer))
            // fixed row under the display: hint ↔ reset, with the stash next to it
            HStack(spacing: 14) {
                if !scrubbable {
                    resetButton
                }
                if let stash = model.engine.stash {
                    restoreButton(stash)
                }
            }
            .frame(height: 18)
        }
        .padding(.top, 6)
    }

    /// Scrubbing on the display: dragging over hours/minutes/seconds spins that digit group.
    /// Overflow carries over by itself — everything is computed in seconds internally.
    private func scrubGesture(cell: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 4)
            .onChanged { value in
                guard !model.engine.isStopwatch else { return }
                guard model.engine.state == .idle || model.engine.state == .finished else { return }
                if scrubBaseDuration == nil {
                    scrubBaseDuration = model.engine.duration
                    // digit group — from the point where the drag started: HH | MM | SS;
                    // width — measured on the visible display (any style)
                    let fallback = CGFloat(DotFont.columns(for: "00:00:00")) * cell
                    let width = displayMeasuredWidth > 0 ? displayMeasuredWidth : fallback
                    let fraction = value.startLocation.x / max(width, 1)
                    scrubUnit = unitForScrub(fraction: fraction)
                    editUnit = scrubUnit
                }
                let unit = scrubUnit ?? 60
                let pxPerStep: CGFloat = unit == 3600 ? 14 : (unit == 60 ? 7 : 3)
                // scrubbing works in any direction: right/up — more,
                // left/down — less; on a diagonal take the dominant axis
                // so the speed does not double
                let dx = value.translation.width
                let dy = -value.translation.height
                let travel = abs(dx) >= abs(dy) ? dx : dy
                let steps = (travel / pxPerStep).rounded()
                let newDuration = (scrubBaseDuration ?? 0) + Double(steps) * unit
                if newDuration != model.engine.duration {
                    chosenPreset = nil // custom time — no preset highlight
                    Sounds.scrubTick() // quiet ratchet tick on each step
                }
                model.engine.setDuration(newDuration)
            }
            .onEnded { _ in
                scrubBaseDuration = nil
                scrubUnit = nil
            }
    }

    // MARK: - Transport

    private var transport: some View {
        // The play button stays centred in the row and the mode toggle sits at
        // the trailing edge — the same place it holds in the compact clock.
        HStack(spacing: 0) {
            // mirror weight, keeps play centred — invisible AND untouchable, or
            // it would be a live button nobody can see
            stopwatchToggle
                .opacity(0)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            Spacer(minLength: 0)
            playPauseButton
            Spacer(minLength: 0)
            stopwatchToggle
        }
    }

    private var playPauseButton: some View {
        let state = model.engine.state
        let running = state == .running
        let isStart = state == .idle || state == .finished
        let glyph = isStart ? Theme.playFg : Theme.textPrimary
        return Button {
            model.engine.toggle()
        } label: {
            Group {
                if running {
                    Image(systemName: "pause.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(glyph)
                } else {
                    // the house rounded play triangle, not SF's sharp play.fill
                    PlayGlyph(color: glyph, box: 48 * 0.315)
                }
            }
                .frame(width: 48, height: 48)
                .background(isStart ? Theme.playBg : .clear, in: Circle())
                .overlay {
                    if running {
                        RunningRing()
                    } else if !isStart {
                        Circle().stroke(Theme.controlStroke, lineWidth: 1.5)
                    }
                }
                .overlay {
                    Circle()
                        .stroke(Theme.textPrimary, lineWidth: 2)
                        .opacity(stopHintPulse ? 0.9 : 0)
                }
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        // what this press does right now, not "start or pause" forever
        .help(t(running ? .tipPlayPauseNow : (state == .paused ? .tipPlayResume : .tipPlayStart)))
    }

    // MARK: - Converter

    private var convertZone: some View {
        Button {
            model.openConverterWindow?()
        } label: {
            HStack(spacing: 6) {
                ModuleMarkIcon(symbol: "doc.zipper",
                               color: dropTargeted ? Theme.editing : Theme.textSecondary)
                // "file converter", not just "converter": next to "file
                // archives" the bare word leaves people guessing. lineLimit
                // keeps the card exactly as tall as the archive one, since an
                // unclamped label reports a taller line box.
                Text(t(.convertLabel))
                    .font(Theme.font(.callout))
                    .foregroundStyle(Theme.textSecondary)
                    .lineLimit(1)
                Spacer()
                RowActionIcon(symbol: "arrow.up.forward.app", compact: true)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 9)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(t(.convertLabel))
        .background(Theme.rowBg, in: RoundedRectangle(cornerRadius: 7))
        .overlay(
            RoundedRectangle(cornerRadius: 7)
                .stroke(dropTargeted ? Theme.editing : .clear, lineWidth: 1)
        )
        .hoverHighlight(7)
        .snapshotAwareDrop(of: [.fileURL], isTargeted: $dropTargeted) { providers in
            Task {
                var urls: [URL] = []
                for provider in providers {
                    if let url = await loadFileURL(provider) {
                        urls.append(url)
                    }
                }
                model.converter.addToBatch(urls)
                model.openConverterWindow?()
            }
            return true
        }
    }

    // MARK: - Main screen modules

    // "system"/"tracker"/"todos" are deliberately NOT here: they live only in
    // the tabs model (the monitor tab and the tracker+todos tab from `migrate`).
    // Adding one here would make `moduleOrder` append it AND `migrate` place it
    // in its own tab — a duplicate key the tabs model rejects.
    private static let allModules = ["timer", "awake", "clipboard", "convert", "sound", "windows", "speedtest", "torrent", "color", "ocr", "shot", "annotate", "archive", "keyboard", "vpn", "uninstall", "network", "prompter"]
    static let defaultModuleOrder = ModuleCatalog.defaultModuleOrder

    /// Modules that ship HIDDEN. They serve a narrower audience (designers,
    /// developers) and must be a deliberate opt-in: an ordinary user should not
    /// find them cluttering the panel after an update. Torrent is not here, it
    /// is handled by its own toggle below.
    private static let optInModules = ["color", "ocr", "vpn"]

    /// Modules INTRODUCED in this release that must NOT appear until they are
    /// asked for. Empty for the markup pair by Anton's decision (2026-09-09):
    /// they ship on, at the foot of the first space, and the what's-new card
    /// tells everyone they are there rather than asking a question. Switching
    /// one off is a click in the settings.
    private static let newInThisRelease: [String] = []

    private var moduleOrder: [String] {
        Self.normalizedOrder(moduleOrderRaw)
    }

    private static func normalizedOrder(_ raw: String) -> [String] {
        var order = raw.split(separator: ",").map(String.init)
            .filter { allModules.contains($0) }
        for key in allModules where !order.contains(key) {
            order.append(key)
        }
        return order
    }

    /// Current spaces model: stored JSON if valid, otherwise migrated from the
    /// legacy flat module order. New module keys are appended on the fly so an
    /// app update never loses a module.
    private var tabsModel: PanelTabsModel {
        Self.loadTabs(panelTabsRaw: panelTabsRaw, moduleOrder: moduleOrder)
    }

    /// Decodes the stored tabs, or migrates from the legacy order on first
    /// launch. The migrated model is persisted immediately: `migrate` mints
    /// fresh UUIDs on every call, so without persisting, the tab id captured in
    /// `screen` (resolved once, in `init`) would never match a later read of the
    /// model and the space would render empty. Shared by the instance property
    /// and the `init`-time resolver so both see the same, stable ids.
    private static func loadTabs(panelTabsRaw: String, moduleOrder: [String]) -> PanelTabsModel {
        if let decoded = PanelTabsModel.decode(panelTabsRaw) {
            var model = decoded
            // SPEC: docs/spec.md — "Modules": withdraw the Media prototype
            // without resetting the user's spaces or other module positions.
            model.remove(module: "media")
            if model != decoded {
                UserDefaults.standard.set(model.encoded(), forKey: SettingsKey.panelTabs)
            }
            model.liftInactiveIntoHidden()
            model.ensure(modules: allModules + ["system", "tracker", "todos"])
            // Migrate legacy visibility BEFORE seeding: a legacy
            // `showTrackerModule=false` state must deactivate the tracker
            // first, so `seedCanonicalLayout` reads the true active set
            // instead of rebuilding a tab around a module the user turned off.
            migrateModuleVisibility(&model)
            // BEFORE canonicalization: a module `ensure` has just placed on a
            // space must already be hidden when the layout is rebuilt, or the
            // rebuild would carry it onto space 1 for good.
            seedOptInModules(&model)
            seedCanonicalLayout(&model)
            return model
        }
        var model = PanelTabsModel.migrate(moduleOrder: moduleOrder)
        model.ensure(modules: allModules + ["system", "tracker", "todos"])
        deactivateOptInModules(&model)
        // Apply the legacy toggles on EVERY fresh-migrate call (it is
        // deterministic — same toggles, same result), NOT behind the one-shot
        // flag: `tabsModel` recomputes many times per render, and if a later
        // recompute still sees an empty `panelTabsRaw` it must produce the same
        // hidden set, or torrent (default off) would flicker back visible.
        deactivateOffModules(&model)
        UserDefaults.standard.set(model.encoded(), forKey: SettingsKey.panelTabs)
        // A fresh migrate already gives the system monitor and the tracker
        // each their own tab (with todos paired beside the tracker) — the
        // same shape `seedCanonicalLayout` converges decoded states onto —
        // and has just applied the toggles, so claim every one-shot flag
        // here too, so none of them rerun for a new install.
        UserDefaults.standard.set(true, forKey: SettingsKey.trackerTabSeeded)
        UserDefaults.standard.set(true, forKey: SettingsKey.todosSeeded)
        UserDefaults.standard.set(true, forKey: SettingsKey.moduleVisibilityMigrated)
        UserDefaults.standard.set(true, forKey: SettingsKey.canonicalLayoutSeeded)
        UserDefaults.standard.set(true, forKey: SettingsKey.optInModulesSeeded)
        UserDefaults.standard.set(true, forKey: SettingsKey.optInModulesSeeded170)
        return model
    }

    /// Hide every opt-in module. Deterministic, so it can run on EVERY
    /// fresh-migrate call (same reason as `deactivateOffModules`): a later
    /// recompute that still sees empty storage must produce the same hidden set,
    /// otherwise the module would flicker back visible mid-render.
    private static func deactivateOptInModules(_ model: inout PanelTabsModel) {
        for key in optInModules { model.setHidden(key, hidden: true) }
    }

    /// One-shot: hide this release's new modules once, so a later showing sticks.
    private static func seedOptInModules(_ model: inout PanelTabsModel) {
        let defaults = UserDefaults.standard
        guard !defaults.bool(forKey: SettingsKey.optInModulesSeeded170) else { return }
        for key in newInThisRelease { model.setHidden(key, hidden: true) }
        defaults.set(true, forKey: SettingsKey.optInModulesSeeded)
        defaults.set(true, forKey: SettingsKey.optInModulesSeeded170)
        defaults.set(model.encoded(), forKey: SettingsKey.panelTabs)
    }

    /// Every module's legacy visibility toggle: UserDefaults key + its default.
    private static let legacyVisibilityToggles: [(module: String, key: String, defaultOn: Bool)] = [
        ("timer", "showTimerModule", true),
        ("awake", "showAwakeModule", true),
        ("clipboard", "showClipboardModule", true),
        ("convert", "showConvertModule", true),
        ("windows", "showWindowsModule", true),
        ("speedtest", "showSpeedtestModule", true),
        ("system", "showSystemModule", true),
        ("tracker", "showTrackerModule", true),
        ("torrent", "showTorrentModule", false),
    ]

    /// Hide every module whose legacy toggle is OFF. `UserDefaults.bool` reads a
    /// missing key as false, so an unset toggle falls back to the module's real
    /// default (otherwise everything a user never touched — most modules, default
    /// ON — would migrate to hidden). Deterministic and idempotent.
    private static func deactivateOffModules(_ model: inout PanelTabsModel) {
        let defaults = UserDefaults.standard
        for toggle in legacyVisibilityToggles {
            let on = defaults.object(forKey: toggle.key) == nil
                ? toggle.defaultOn
                : defaults.bool(forKey: toggle.key)
            if !on { model.setHidden(toggle.module, hidden: true) }
        }
    }

    /// One-shot for models saved BEFORE the inactive bucket existed (real
    /// updating users): fold the old toggles in once, then never again so the
    /// user's later re-activations stick. The fresh-migrate path sets the flag
    /// itself, so this only ever fires on a decoded legacy model.
    private static func migrateModuleVisibility(_ model: inout PanelTabsModel) {
        let defaults = UserDefaults.standard
        guard !defaults.bool(forKey: SettingsKey.moduleVisibilityMigrated) else { return }
        deactivateOffModules(&model)
        defaults.set(true, forKey: SettingsKey.moduleVisibilityMigrated)
        defaults.set(model.encoded(), forKey: SettingsKey.panelTabs)
    }

    static func introduceStoredModule(_ key: String) {
        let defaults = UserDefaults.standard
        let raw = defaults.string(forKey: SettingsKey.panelTabs) ?? ""
        var model = PanelTabsModel.decode(raw) ?? storedTabsModel()
        model.ensure(modules: [key])
        defaults.set(model.encoded(), forKey: SettingsKey.panelTabs)
    }

    static func activateStoredModule(_ key: String) {
        let defaults = UserDefaults.standard
        let raw = defaults.string(forKey: SettingsKey.panelTabs) ?? ""
        // Nothing stored yet means the panel has never been built (a .torrent
        // opened right after install, a snapshot render): materialize the
        // migrated model first, or the activation would silently no-op.
        var model = PanelTabsModel.decode(raw) ?? storedTabsModel()
        model.liftInactiveIntoHidden()
        guard model.isHidden(key) else { return }
        model.setHidden(key, hidden: false)
        defaults.set(model.encoded(), forKey: SettingsKey.panelTabs)
        HotkeyManager.shared.refreshModuleHotkeys()
        ModuleActivation.announceChange()
    }

    static func deactivateStoredModule(_ key: String) {
        let defaults = UserDefaults.standard
        let raw = defaults.string(forKey: SettingsKey.panelTabs) ?? ""
        var model = PanelTabsModel.decode(raw) ?? storedTabsModel()
        model.liftInactiveIntoHidden()
        guard !model.isHidden(key) else { return }
        model.setHidden(key, hidden: true)
        defaults.set(model.encoded(), forKey: SettingsKey.panelTabs)
        HotkeyManager.shared.refreshModuleHotkeys()
        ModuleActivation.announceChange()
    }

    /// Whether `key` is hidden right now (AppDelegate: torrent engine prefetch).
    static func storedModuleIsInactive(_ key: String) -> Bool {
        let raw = UserDefaults.standard.string(forKey: SettingsKey.panelTabs) ?? ""
        guard var model = PanelTabsModel.decode(raw) else { return false }
        model.liftInactiveIntoHidden()
        return model.isHidden(key)
    }

    /// Called once, right after onboarding reconciles the fresh install's module
    /// choices into the membership model. The launch-time fresh migrate always
    /// lays down the canonical three spaces (general | system | tracker+todos),
    /// so turning the monitor, tracker AND to-dos off in onboarding leaves their
    /// spaces empty — and the app must not open onto a blank tab. Drop every
    /// empty space EXCEPT the first: space 1 always stays (it still holds the
    /// speed test, which has no onboarding toggle, so it is never truly empty),
    /// even if thin. This mirrors what `seedCanonicalLayout` does for decoded
    /// legacy models — it only ever creates a system/tracker space when that
    /// space has an active module — closing the same gap on the fresh-migrate
    /// path, whose fixed `PanelTabsModel.migrate` shape cannot prune itself.
    static func dropEmptyOnboardingSpaces() {
        let defaults = UserDefaults.standard
        let raw = defaults.string(forKey: SettingsKey.panelTabs) ?? ""
        guard var model = PanelTabsModel.decode(raw), model.tabs.count > 1 else { return }
        model.liftInactiveIntoHidden()
        // A space whose every module is hidden draws nothing, so it counts as empty.
        for tab in model.tabs.dropFirst()
        where tab.moduleKeys.allSatisfy({ model.isHidden($0) }) {
            model.deleteTab(tab.id)
        }
        defaults.set(model.encoded(), forKey: SettingsKey.panelTabs)
    }

    /// One-shot layout repair for decoded legacy models. Rather than nudge one
    /// module at a time, it rebuilds the ENTIRE active layout in one pass,
    /// converging on the shape a fresh install gets:
    ///   - tab 1: every other active module, in the order first encountered
    ///     scanning the existing tabs front to back, keeping tab 1's current
    ///     icon
    ///   - tab 2: "system" alone (icon "display"), only if system is active
    ///   - tab 3: "tracker" then "todos" (icon "clock"), only whichever of the
    ///     two are active
    /// `inactive` is left untouched: hidden modules stay hidden exactly where
    /// they were left, and this only rearranges what is ON a tab. Any tab beyond
    /// these three dissolves, its active modules having been folded into tab 1.
    /// `canonicalLayoutSeeded` is false for every decoded state, so this runs
    /// once for everybody and claims `trackerTabSeeded` and `todosSeeded` with
    /// it, leaving no path that could still nudge a single module afterwards.
    private static func seedCanonicalLayout(_ model: inout PanelTabsModel) {
        let defaults = UserDefaults.standard
        guard !defaults.bool(forKey: SettingsKey.canonicalLayoutSeeded) else { return }
        defer {
            defaults.set(true, forKey: SettingsKey.canonicalLayoutSeeded)
            defaults.set(true, forKey: SettingsKey.trackerTabSeeded)
            defaults.set(true, forKey: SettingsKey.todosSeeded)
        }

        // The whole active layout converges on the canonical three-space shape in
        // one shot via the tested pure transform in HopCore. The new tracker +
        // to-dos come up immediately (no opt-in banner); `inactive` is preserved,
        // so any module the user had off (e.g. a monitor they disabled) stays off.
        model = model.canonicalized()

        // The rebuild mints fresh tab ids, so a persisted `activeSpaceID`
        // pointing into the old board can now be dangling. `effectiveSpaceID`
        // already falls back gracefully at render time either way, but reset
        // the stored value too when it no longer resolves, instead of leaving
        // it stale.
        let activeSpaceKey = "activeSpaceID"
        if let raw = defaults.string(forKey: activeSpaceKey), let id = UUID(uuidString: raw),
           !model.tabs.contains(where: { $0.id == id }) {
            defaults.set("", forKey: activeSpaceKey)
        }

        defaults.set(model.encoded(), forKey: SettingsKey.panelTabs)
    }

    /// The tabs model read straight from UserDefaults, usable from `init` before
    /// the @AppStorage wrappers are readable.
    static func storedTabsModel() -> PanelTabsModel {
        let defaults = UserDefaults.standard
        let raw = defaults.string(forKey: SettingsKey.panelTabs) ?? ""
        let orderRaw = defaults.string(forKey: "moduleOrder") ?? defaultModuleOrder
        return loadTabs(panelTabsRaw: raw, moduleOrder: normalizedOrder(orderRaw))
    }

    /// The modules in the order the panel itself shows them, space by space, so
    /// another list can follow the same map.
    /// SPEC: docs/spec.md — "Settings window".
    static func storedModuleOrder() -> [String] {
        storedTabsModel().tabs.flatMap(\.moduleKeys)
    }

    /// Resolves a requested initial screen against the stored tabs. The stored
    /// model always has at least one tab, so `tabs[0]` is a safe fallback.
    private static func resolve(_ initial: InitialScreen) -> Screen {
        switch initial {
        case .firstSpace:
            return .space(storedTabsModel().tabs[0].id)
        case .spaceContaining(let module):
            let model = storedTabsModel()
            return .space(model.tabID(containing: module) ?? model.tabs[0].id)
        case .space(let id):
            let model = storedTabsModel()
            return .space(model.tabs.contains(where: { $0.id == id }) ? id : model.tabs[0].id)
        case .restore:
            let model = storedTabsModel()
            let saved = UserDefaults.standard.string(forKey: "activeSpaceID") ?? ""
            if let id = UUID(uuidString: saved), model.tabs.contains(where: { $0.id == id }) {
                return .space(id)
            }
            return .space(model.tabs[0].id)
        }
    }

    private func mutateTabs(_ body: (inout PanelTabsModel) -> Void) {
        var model = tabsModel
        body(&model)
        panelTabsRaw = model.encoded()
        // Module-gated combos follow visibility: showing a module claims its
        // hotkey, hiding it hands the combo back to the rest of the system.
        HotkeyManager.shared.refreshModuleHotkeys()
    }

    /// The three window modules, in the order the row shows them. The
    /// uninstaller is NOT here: its row is already two buttons, remove an app
    /// and clear the cache, and a one-word row holds one of them at most.
    private static let toolModules = ["convert", "archive"]
    /// The synthetic key the collapsed row is rendered under. Never stored: it
    /// exists only for one draw, so the spaces model keeps holding the real three
    /// and switching the setting back changes nothing else.
    private static let toolsRowKey = "tools:row"

    /// The module list as it is DRAWN. With `toolsOneRow` on, the first of the
    /// three tools becomes the combined row and the others disappear from the
    /// list; with it off, nothing changes.
    private func collapsedModules(_ modules: [String]) -> [String] {
        guard toolsOneRow else { return modules }
        let present = modules.filter { Self.toolModules.contains($0) }
        guard present.count > 1 else { return modules }
        var replaced = false
        return modules.compactMap { key in
            guard Self.toolModules.contains(key) else { return key }
            guard !replaced else { return nil }
            replaced = true
            return Self.toolsRowKey
        }
    }

    /// Which tools the collapsed row offers, in the panel's own order.
    private func toolsInRow(_ id: UUID) -> [ToolsRowView.Tool] {
        visibleModules(in: id)
            .filter { Self.toolModules.contains($0) }
            .compactMap { ToolsRowView.Tool(rawValue: $0) }
    }

    private func visibleModules(in id: UUID) -> [String] {
        (tabsModel.tabs.first { $0.id == id }?.moduleKeys ?? [])
            .filter { moduleVisible($0) }
    }

    /// The space id to actually render and highlight for a stored `screen` id.
    /// The panel is built once at launch and `screen` only resolves in `init`,
    /// so a space deleted meanwhile (from the standalone settings window, a
    /// separate PanelView instance) leaves a dead id in this instance's state.
    /// Derive the live id at every read site — do NOT mutate `@State` in body —
    /// so the rendered content and the tab highlight always agree. `tabs` is
    /// never empty (the model guarantees 1...maxTabs), so `tabs[0]` is safe.
    private func effectiveSpaceID(_ id: UUID) -> UUID {
        tabsModel.tabs.contains { $0.id == id } ? id : tabsModel.tabs[0].id
    }

    /// The live space currently shown, or nil when the panel isn't on a space.
    private var currentSpaceID: UUID? {
        if case .space(let id) = screen { return effectiveSpaceID(id) }
        return nil
    }

    /// The rule itself lives in HopCore so it can be tested; see
    /// `ModuleVisibility` for why the torrent engine's state is not part of it.
    private func moduleVisible(_ key: String) -> Bool {
        ModuleVisibility.isVisible(
            module: key,
            hidden: tabsModel.hidden,
            torrentCount: model.torrent.torrents.count,
            showTorrentWhenEmpty: torrentShowWhenEmpty)
    }

    private func placeModule(_ key: String, onTab tabID: UUID, at position: Int? = nil) {
        mutateTabs {
            if let position {
                $0.applyDrop(module: key, toTab: tabID, at: position)   // drag: resolved index
            } else {
                $0.move(module: key, toTab: tabID)                      // menu: append
            }
        }
    }

    private func setModuleHidden(_ key: String, _ hidden: Bool) {
        mutateTabs { $0.setHidden(key, hidden: hidden) }
        HotkeyManager.shared.refreshModuleHotkeys()
        ModuleActivation.announceChange()
        if key == "torrent", !hidden { model.torrent.prefetchEngineIfNeeded() }
        if !hidden { askForTheScreenIfNeeded([key]) }
    }

    /// SPEC: docs/spec.md — "Screen recording is asked for before a module that reads the screen opens".
    private func askForTheScreenIfNeeded(_ keys: [String]) {
        guard keys.contains(where: { ModuleCatalog.needsScreenRecording.contains($0) }),
              !Snapshot.active, !CGPreflightScreenCaptureAccess() else { return }
        PermissionRepair.askForTheScreen()
    }

    private func deactivateModule(_ key: String) {
        setModuleHidden(key, true)
    }

    /// SPEC: docs/spec.md — "Switching a module off".
    private var moduleActivity: ModuleShutdown.Activity {
        let now = Date()
        let engineState = model.engine.state
        let downloading = model.torrent.torrents.filter {
            !($0.optimisticPaused ?? ($0.pausedByPolicy || $0.stats?.state == .paused))
        }
        return ModuleShutdown.Activity(
            timerRunning: engineState == .running || engineState == .paused,
            keepAwakeActive: model.keepAwake.hasModuleWork,
            trackerRunning: model.tracker.isTracking,
            activeDownloads: downloading.count,
            converterBusy: model.converter.busy,
            archiveRunning: model.archive.jobs.contains { $0.state == .running },
            armedReminders: model.todos.list.items.filter {
                (RemindSchedule.effectiveFiring($0).map { $0 > now }) ?? false
            }.count)
    }

    private func requestModuleOff(_ key: String) {
        if ModuleShutdown.needsConfirmation(module: key, activity: moduleActivity) {
            confirmModuleOff = key
        } else {
            setModuleHidden(key, true)
        }
    }

    private func turnModuleOff(_ key: String) {
        stopModuleWork(key)
        setModuleHidden(key, true)
        confirmModuleOff = nil
    }

    /// SPEC: docs/spec.md — "Switching a module off", the table of stops.
    private func stopModuleWork(_ key: String) {
        switch key {
        case "timer": model.engine.reset()
        case "awake": model.keepAwake.stopForModuleOff()
        case "tracker": model.tracker.engine.stopActive()
        case "torrent":
            for torrent in model.torrent.torrents { model.torrent.pause(id: torrent.id) }
            model.torrent.stopEngine()
        default: break
        }
    }

    private func moduleOffMessage(_ key: String) -> String? {
        switch ModuleShutdown.consequence(module: key, activity: moduleActivity) {
        case .countdownStops: return t(.moduleOffCountdown)
        case .sleepAllowedAgain: return t(.moduleOffAwake)
        case .openStretchFiled: return t(.moduleOffTracker)
        case .downloadsPause: return t(.moduleOffTorrent)
        case .jobFinishesInItsWindow: return t(.moduleOffJob)
        case .remindersGoQuiet: return t(.moduleOffReminders)
        case nil: return nil
        }
    }

    /// SPEC: docs/spec.md — "Tooltips", a module says what it is for wherever it is hovered.
    private func moduleHint(_ key: String) -> String {
        if AppShelves.shelfID(fromModuleKey: key) != nil { return t(.purposeApps) }
        guard let purpose = ModulePresentation.purposeKey(key) else { return "" }
        return "\(moduleTitle(key)): \(t(purpose))"
    }

    private func moduleTitle(_ key: String) -> String {
        switch key {
        case "timer": return t(.aboutTabTimer)
        case "awake": return t(.awakeOff)
        case "clipboard": return t(.tabClipboard)
        case "sound": return t(.soundLabel)
        case "convert": return t(.convertLabel)
        case "windows": return t(.windowsLabel)
        case "speedtest": return t(.speedtestLabel)
        case "torrent": return t(.torrentLabel)
        case "color": return t(.colorLabel)
        case "ocr": return t(.ocrLabel)
        case "shot": return t(.shotLabel)
        case "annotate": return t(.annotateLabel)
        case "vpn": return t(.vpnLabel)
        case "network": return t(.networkLabel)
        case Self.appsChoice: return t(.appsLabel)
        case let key where AppShelves.shelfID(fromModuleKey: key) != nil:
            return Substitutions.isolate(model.appShelves.shelf(withKey: key)?.title ?? "",
                                         or: t(.appsLabel))
        case "archive": return t(.archiveLabel)
        case "uninstall": return t(.uninstallLabel)
        case "keyboard": return t(.keylockLabel)
        case "system": return t(.tabSystem)
        case "tracker": return t(.trackerLabel)
        case "todos": return t(.todosLabel)
        case "prompter": return t(.prompterLabel)
        default: return key
        }
    }


    @ViewBuilder private func moduleContent(_ key: String, in spaceID: UUID) -> some View {
        switch key {
        case "timer": timerModule
        case "awake": keepAwakeSection
        case "clipboard":
            ClipboardView(clipboard: model.clipboard, lang: lang,
                          screenVisibleHeight: model.panelScreenVisibleHeight,
                          pasteIntoPreviousApp: { model.pasteIntoPreviousApp?() },
                          onSearchFocusChanged: { clipboardSearching = $0 },
                          onExpandedChanged: { expanded in
                              spaceHeightCache.setExpanded(expanded, module: "clipboard", in: spaceID)
                          })
                .id(model.themeVersion)
        case "sound":
            SoundRow(lang: lang, status: model.soundStatus, open: { model.openSoundWindow?() })
                .id(model.themeVersion)
        case "convert": convertZone
        case "windows": windowSnapRow
        case "speedtest": speedtestRow
        case "torrent":
            TorrentView(torrent: model.torrent, lang: lang)
                .id(model.themeVersion)
        case "color":
            ColorPickerView(picker: model.colorPicker, clipboard: model.clipboard, lang: lang,
                            closePanel: { model.closePanel?() },
                            reopenPanel: { [weak model] in
                                // back to the space the eyedropper lives on, so
                                // the new colour is the thing you land on
                                model?.reopenPanel?(.spaceContaining("color"))
                            })
                .id(model.themeVersion)
        case "vpn":
            VPNView(vpn: model.vpn, lang: lang)
                .id(model.themeVersion)
        case "network":
            NetworkView(network: model.networkFilter, lang: lang,
                        openWindow: { model.openNetworkWindow?() })
                .id(model.themeVersion)
        case let key where AppShelves.shelfID(fromModuleKey: key) != nil:
            // Shelves are the one module that exists in several copies, so the
            // key carries which one this is.
            if let id = AppShelves.shelfID(fromModuleKey: key) {
                AppShelfView(shelves: model.appShelves, shelfID: id, lang: lang)
                    .id(model.themeVersion)
            }
        case "ocr":
            ScreenTextView(reader: model.screenText, lang: lang,
                           closePanel: { model.closePanel?() },
                           openWindow: { model.openScreenTextWindow?() })
                .id(model.themeVersion)
        case "shot":
            ShotView(shot: model.shot, lang: lang,
                     closePanel: { model.closePanel?() })
                .id(model.themeVersion)
        case "annotate":
            ScreenAnnotateRow(annotate: model.annotate, lang: lang,
                              closePanel: { model.closePanel?() })
                .id(model.themeVersion)
        case "archive":
            ArchiveView(archive: model.archive, lang: lang,
                        openWindow: { model.openArchiveWindow?() })
                .id(model.themeVersion)
        case "uninstall":
            UninstallView(uninstall: model.uninstall, lang: lang,
                          openWindow: { model.openUninstallWindow?() })
                .id(model.themeVersion)
        case "prompter":
            PrompterRow(prompter: model.prompter, lang: lang,
                        closePanel: { model.closePanel?() })
                .id(model.themeVersion)
        case Self.toolsRowKey:
            ToolsRowView(lang: lang, tools: toolsInRow(spaceID)) { tool in
                switch tool {
                case .convert: model.openConverterWindow?()
                case .archive: model.openArchiveWindow?()
                }
            }
            .id(model.themeVersion)
        case "keyboard":
            KeyboardLockView(lock: model.keyboardLock, lang: lang,
                             closePanel: { model.closePanel?() })
                .id(model.themeVersion)
        case "system":
            StatsView(stats: model.stats, cooling: .shared, lang: lang, preview: !previewModules.isEmpty,
                      openCooling: { model.openCoolingWindow?() })
                .id(model.themeVersion)
        case "tracker":
            TrackerView(tracker: model.tracker, lang: lang,
                        onEditingChanged: { trackerEditing = $0 },
                        onDraggingChanged: { trackerDragging = $0; syncKeyboardCapture() },
                        onCardExpandedChanged: { expanded in
                            spaceHeightCache.setExpanded(expanded, module: "tracker", in: spaceID)
                        })
                .id(model.themeVersion)
        case "todos":
            TodosView(todos: model.todos, lang: lang,
                      onEditingChanged: { todosEditing = $0 },
                      onCardExpandedChanged: { expanded in
                          spaceHeightCache.setExpanded(expanded, module: "todos", in: spaceID)
                      })
                .id(model.themeVersion)
        default: EmptyView()
        }
    }

    @ViewBuilder private func moduleContentWithHint(_ key: String, in tabID: UUID) -> some View {
        if key == "sound" || key == "clipboard" {
            // Independent controls and clipboard previews must not inherit module-wide help.
            moduleContent(key, in: tabID)
        } else {
            moduleContent(key, in: tabID).help(moduleHint(key))
        }
    }

    @ViewBuilder private func moduleBlock(_ key: String, in tabID: UUID) -> some View {
        let others = tabsModel.tabs.enumerated().filter { $0.element.id != tabID }
        moduleContentWithHint(key, in: tabID)
            // The collapsed tools row stands for three modules at once, so the
            // "move to / hide" menu would be lying about what it moves.
            .contextMenu {
                if key != Self.toolsRowKey {
                if !others.isEmpty {
                    Menu(t(.moduleMoveTo).capitalizedFirst) {
                        ForEach(others, id: \.element.id) { index, tab in
                            Button {
                                placeModule(key, onTab: tab.id)
                            } label: {
                                Label("#\(index + 1)", systemImage: tab.icon)
                            }
                        }
                    }
                }
                Button {
                    requestModuleOff(key)
                } label: {
                    Label(t(.moduleDisable).capitalizedFirst, systemImage: "power")
                }
                }
            }
    }

    /// Clock first, templates under it. The clock row never moves: the mode
    /// toggle is always at its trailing edge, and the templates appear and
    /// disappear BELOW, where nothing above them can shift. The stopwatch has
    /// no templates, and switching to it must not pull the clock upward.
    private var timerModule: some View {
        VStack(spacing: 16) {
            if timerCompact {
                compactTimer
            } else {
                VStack(spacing: 8) {
                    display
                    transport
                }
            }
            if !model.engine.isStopwatch, showPresetsRow || showCyclesRow {
                VStack(spacing: 3) {
                    if showPresetsRow {
                        presetsRow
                    }
                    if showCyclesRow {
                        cyclesRow
                    }
                }
            }
        }
    }

    // MARK: - Speed test

    private var speedtestRow: some View {
        let speed = model.speedTest
        // tight spacing: every language should fit the label without an ellipsis
        return HStack(spacing: 6) {
            Image(systemName: "speedometer")
                .font(.system(size: 12))
                .foregroundStyle(Theme.textSecondary)
            // SPEC: docs/spec.md — "Speed test": the row keeps the short word beside its figures.
            Text(t(.speedtestRowLabel))
                .font(Theme.font(.callout))
                .foregroundStyle(Theme.textSecondary)
                .lineLimit(1)
            Spacer()
            Group {
                if speed.isRunning {
                    // live digits from the pty + honest seconds
                    let down = speed.liveDown.map { speedValueText($0) } ?? "—"
                    let up = speed.liveUp.map { speedValueText($0) } ?? "—"
                    Text("↓ \(down) · ↑ \(up) · \(speed.elapsed)s")
                        .font(Theme.font(.caption))
                        .foregroundStyle(Theme.textSecondary)
                        .monospacedDigit()
                        .lineLimit(1)
                        .fixedSize()
                    speedStopIcon
                } else if let last = speed.last {
                    // stale (30+ min or a different network): barely visible.
                    // RPM sits in the row itself, not in a tooltip
                    Text("\(speedPairText(down: last.down, up: last.up)) · \(last.rpm.map(String.init) ?? "—") RPM")
                        .font(Theme.font(.caption))
                        // an old measurement stays readable but clearly "faded"
                        .foregroundStyle(speed.isStale ? Theme.textTertiary.opacity(0.45) : Theme.textPrimary)
                        .lineLimit(1)
                        .fixedSize()
                        .help("\(t(.speedResponsiveness)): \(last.rpm.map(String.init) ?? "—") RPM")
                    if !Snapshot.active {
                        // hidden in product-page screenshots: the row reaches
                        // the panel edge and reads as broken alignment
                        speedRefreshIcon
                    }
                } else if speed.failed {
                    Text(t(.speedtestFail))
                        .font(Theme.font(.caption))
                        .foregroundStyle(Theme.textTertiary)
                    speedRefreshIcon
                } else {
                    // the first button is light, like the other text actions
                    Button {
                        model.speedTest.run()
                    } label: {
                        HoverLabel(text: t(.speedtestRun), size: 10, color: Theme.textTertiary)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .help(t(.speedtestRun))
                }
            }
            .frame(height: 24) // row height does not shift between states
        }
    }

    /// Speed with its own unit: a slow upload does not hide
    /// behind a generic "Mbps" (620 Kbps instead of "1").
    private func speedValueText(_ mbps: Double) -> String {
        if mbps >= 10 { return "\(Int(mbps.rounded())) \(t(.unitMbps))" }
        if mbps >= 1 { return String(format: "%.1f %@", mbps, t(.unitMbps)) }
        return "\(Int((mbps * 1000).rounded())) \(t(.unitKbps))"
    }

    /// "↓ 834 Mbps · ↑ 112 Mbps" — every value carries its OWN unit
    /// (a bare number is ambiguous, and the two can differ: Kbit/s vs
    /// Mbit/s); thin spaces keep the row compact enough for the label
    private func speedPairText(down: Double?, up: Double?) -> String {
        "↓ \(down.map(speedValueText) ?? "—") · ↑ \(up.map(speedValueText) ?? "—")"
    }

    /// SPEC: docs/spec.md — "Speed test", stopping early.
    private var speedStopIcon: some View {
        Button {
            model.speedTest.stop()
        } label: {
            Image(systemName: "stop.fill")
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(Theme.textTertiary)
                .frame(width: 20, height: 24)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(t(.speedtestStop))
        .hoverHighlight(4)
    }

    private var speedRefreshIcon: some View {
        Button {
            model.speedTest.run()
        } label: {
            // 12pt — same as all action icons; height 24 centers
            // the glyph within the row rather than on its bottom edge
            Image(systemName: "arrow.clockwise")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Theme.textTertiary)
                .frame(width: 20, height: 24)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(t(.tipRunSpeedtest))
        .hoverHighlight(4)
    }



    // MARK: - Window manager

    private var windowSnapRow: some View {
        // The short layout is one row of 8, the full one is TWO rows of 8.
        // Rows must be exactly equal length, otherwise Spacers stretch the
        // shorter row and the columns drift.
        let essentials: [WindowSnapController.Position] =
            [.leftHalf, .rightHalf, .topHalf, .bottomHalf, .center, .maximize]
        return Group {
            if windowsLayout == "row" {
                // short: 8 zones — no big gaps between buttons
                snapButtonsRow(essentials + [.leftTwoThirds, .rightTwoThirds])
            } else {
                // full: two even rows of 8 (rarely used top/bottom thirds removed)
                VStack(spacing: 6) {
                    snapButtonsRow(essentials + [.leftTwoThirds, .rightTwoThirds])
                    snapButtonsRow([.topLeft, .topRight, .bottomLeft, .bottomRight,
                                    .leftThird, .centerThird, .rightThird, .centerHalf])
                }
            }
        }
    }

    private func snapButtonsRow(_ positions: [WindowSnapController.Position]) -> some View {
        // edge glyphs flush with the panel's overall padding, equal air in between
        HStack(spacing: 0) {
            ForEach(Array(positions.enumerated()), id: \.element) { index, position in
                if index > 0 {
                    Spacer(minLength: 4)
                }
                Button {
                    WindowSnapController.shared.apply(position)
                } label: {
                    snapGlyph(position)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 4)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .hoverHighlight(5)
                .help(t(snapHelp(position)))
            }
        }
        .padding(.horizontal, -5) // compensates the inner padding of the edge buttons
    }

    /// Each zone glyph names itself on hover — the diagrams are small, and
    /// "top left" is not always obvious at 14pt.
    private func snapHelp(_ position: WindowSnapController.Position) -> L10nKey {
        switch position {
        case .leftHalf: return .tipSnapLeftHalf
        case .rightHalf: return .tipSnapRightHalf
        case .topHalf: return .tipSnapTopHalf
        case .bottomHalf: return .tipSnapBottomHalf
        case .topLeft: return .tipSnapTopLeft
        case .topRight: return .tipSnapTopRight
        case .bottomLeft: return .tipSnapBottomLeft
        case .bottomRight: return .tipSnapBottomRight
        case .center: return .tipSnapCenter
        case .maximize: return .tipSnapMaximize
        case .leftThird: return .tipSnapLeftThird
        case .centerThird: return .tipSnapCenterThird
        case .rightThird: return .tipSnapRightThird
        case .leftTwoThirds: return .tipSnapLeftTwoThirds
        case .rightTwoThirds: return .tipSnapRightTwoThirds
        case .centerHalf: return .tipSnapCenterHalf
        case .topThird: return .tipSnapTopThird
        case .bottomThird: return .tipSnapBottomThird
        }
    }

    /// Mini zone diagram: screen frame + filled area.
    private func snapGlyph(_ position: WindowSnapController.Position) -> some View {
        Canvas { ctx, size in
            let outer = CGRect(origin: .zero, size: size).insetBy(dx: 0.5, dy: 0.5)
            ctx.stroke(
                Path(roundedRect: outer, cornerRadius: 3),
                with: .color(Theme.textTertiary), lineWidth: 1
            )
            // for "center" the glyph fill is smaller than the real zone —
            // otherwise it is indistinguishable from "maximize"
            let u = position == .center
                ? CGRect(x: 0.24, y: 0.2, width: 0.52, height: 0.6)
                : position.unit
            // fill inset is minimal: with a bigger inset "half" collapsed
            // into a sliver at the edge and proportions were unreadable
            let inner = CGRect(
                x: outer.minX + u.minX * outer.width,
                y: outer.minY + (1 - u.maxY) * outer.height,
                width: u.width * outer.width,
                height: u.height * outer.height
            ).insetBy(dx: 1, dy: 1)
            ctx.fill(Path(roundedRect: inner, cornerRadius: 1.5), with: .color(Theme.textSecondary))
        }
        .frame(width: 26, height: 16)
    }

    private func loadFileURL(_ provider: NSItemProvider) async -> URL? {
        await withCheckedContinuation { continuation in
            provider.loadItem(forTypeIdentifier: "public.file-url", options: nil) { item, _ in
                if let data = item as? Data,
                   let url = URL(dataRepresentation: data, relativeTo: nil) {
                    continuation.resume(returning: url)
                } else if let url = item as? URL {
                    continuation.resume(returning: url)
                } else {
                    continuation.resume(returning: nil)
                }
            }
        }
    }

    private var converterSettings: some View {
        VStack(spacing: 14) {
            HStack {
                Text(t(.convAutoClearLabel))
                    .font(Theme.font(.body))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                Theme.MiniSwitch(isOn: $convAutoClear)
            }

            // format/scale/quality are asked in the converter window itself
            // on every conversion — here only where to put the result
            HStack {
                Text(t(.convDestLabel))
                    .font(Theme.font(.body))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                destChip("downloads", t(.convDestDownloads))
                destChip("same", t(.convDestSame))
                Button {
                    chooseDestinationFolder()
                } label: {
                    Text(convDest == "custom" && !convDestPath.isEmpty
                        ? Substitutions.isolate(
                            URL(fileURLWithPath: convDestPath).lastPathComponent, or: "…")
                        : "…")
                        .font(Theme.font(.caption))
                        .foregroundStyle(convDest == "custom" ? Theme.textPrimary : Theme.textTertiary)
                        .lineLimit(1)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            convDest == "custom" ? Theme.chipBg : .clear,
                            in: RoundedRectangle(cornerRadius: 5)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 5)
                                .stroke(convDest == "custom" ? Theme.controlStroke : Theme.divider, lineWidth: 1)
                        )
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help(t(.convDestLabel))
                .hoverHighlight(5)
            }
        }
    }

    private func convChip(_ raw: String, _ label: String) -> some View {
        settingChip(label, active: convFormat == raw) { convFormat = raw }
    }

    private func scaleChip(_ value: Double) -> some View {
        settingChip(value == 1.0 ? "1×" : String(format: "%.2g×", value), active: convScale == value) {
            convScale = value
        }
    }

    private func destChip(_ raw: String, _ label: String) -> some View {
        settingChip(label, active: convDest == raw) { convDest = raw }
    }

    private func settingChip(_ label: String, active: Bool, action: @escaping () -> Void) -> some View {
        SettingChip(label, active: active, action: action)
    }

    private func chooseDestinationFolder() {
        guard let url = FilePicker.open(.folders).first else { return }
        convDestPath = url.path
        convDest = "custom"
    }

    // MARK: - Keep awake

    private var keepAwakeSection: some View {
        let awake = model.keepAwake
        return VStack(spacing: 12) {
            HStack(spacing: 6) {
                // moon + status = the toggle itself: off ↔ ∞, clicking the time turns it off
                Button {
                    if awake.isActive {
                        awake.deactivate()
                    } else if let longest = KeepAwakeController.options.last {
                        awake.activate(longest) // ∞
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: awake.isActive ? "moon.fill" : "moon")
                            .font(.system(size: 12))
                        Text(awake.isActive ? awakeRemaining : t(.awakeOff))
                            .font(Theme.mono(awakeRemaining == "∞" && awake.isActive ? 16 : 11,
                                             weight: awakeRemaining == "∞" && awake.isActive
                                                 ? .medium
                                                 : (awake.isActive ? .semibold : .medium)))
                            .lineLimit(1)
                            .fixedSize()
                    }
                    .foregroundStyle(awake.isActive ? Theme.editing : Theme.textSecondary)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                Spacer(minLength: 4)
                HStack(spacing: 5) {
                    ForEach(KeepAwakeController.options, id: \.label) { option in
                        awakeChip(option)
                    }
                }
                Button {
                    awake.toggleLid()
                } label: {
                    // same shape always: only color shows activity
                    lidGlyph(
                        closed: false,
                        color: awake.lidShown
                            ? Theme.editing
                            : (awake.isActive ? Theme.textSecondary : Theme.textTertiary)
                    )
                    .frame(width: 24, height: 20)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .hoverHighlight(4)
                .help(t(awake.pendingLidTarget.map { $0 ? L10nKey.awakeLidEnabling : .awakeLidDisabling } ?? .awakeLid))
                .accessibilityIdentifier("hop.awake.lid")
                .accessibilityValue(t(awake.pendingLidTarget.map { $0 ? L10nKey.awakeLidEnabling : .awakeLidDisabling } ?? .awakeLid))
                .padding(.leading, 1)
            }
            if let failure = awake.lidFailure {
                AwakeLidFailureView(reason: failure, lang: lang)
            }
        }
    }

    /// Side-view laptop: the screen tilted left of vertical, the base extending
    /// right of the hinge, and inside an arc arrow falling towards the base.
    private func lidGlyph(closed: Bool, color: Color) -> some View {
        Canvas { ctx, size in
            let w = size.width
            let h = size.height
            let stroke = StrokeStyle(lineWidth: 1.4, lineCap: .round)
            let baseY = h * 0.82
            if closed {
                // closed: a flat laptop — base and lid pressed together
                var base = Path()
                base.move(to: CGPoint(x: 2, y: baseY))
                base.addLine(to: CGPoint(x: w - 2, y: baseY))
                ctx.stroke(base, with: .color(color), style: stroke)
                var lid = Path()
                lid.move(to: CGPoint(x: 2, y: baseY - 3.2))
                lid.addLine(to: CGPoint(x: w - 2, y: baseY - 3.2))
                ctx.stroke(lid, with: .color(color), style: stroke)
                return
            }
            // hinge at a third of the width, the base extends to the right
            let hinge = CGPoint(x: w * 0.24, y: baseY)
            var base = Path()
            base.move(to: hinge)
            base.addLine(to: CGPoint(x: w - 1.5, y: baseY))
            ctx.stroke(base, with: .color(color), style: stroke)
            // screen: tilted ~18° left of vertical, nearly full height
            let screenLength = baseY - 1.5
            let top = CGPoint(x: hinge.x - screenLength * 0.31,
                              y: hinge.y - screenLength * 0.95)
            var screen = Path()
            screen.move(to: hinge)
            screen.addLine(to: top)
            ctx.stroke(screen, with: .color(color), style: stroke)
            // closing arc: from the top of the screen rightward and down to the base
            let arcStart = CGPoint(x: w * 0.38, y: h * 0.18)
            let arcEnd = CGPoint(x: w * 0.76, y: h * 0.60)
            let control = CGPoint(x: w * 0.82, y: h * 0.16)
            var arc = Path()
            arc.move(to: arcStart)
            arc.addQuadCurve(to: arcEnd, control: control)
            ctx.stroke(arc, with: .color(color),
                       style: StrokeStyle(lineWidth: 1.1, lineCap: .round))
            // chevron arrowhead pointing down
            var head = Path()
            head.move(to: CGPoint(x: arcEnd.x - 2.6, y: arcEnd.y - 2.4))
            head.addLine(to: arcEnd)
            head.addLine(to: CGPoint(x: arcEnd.x + 2.6, y: arcEnd.y - 2.4))
            ctx.stroke(head, with: .color(color),
                       style: StrokeStyle(lineWidth: 1.1, lineCap: .round, lineJoin: .round))
        }
        .frame(width: 20, height: 14)
    }

    /// Inline awake options: keep the display on / run with the lid closed.
    private func awakeOptionIcon(
        _ symbol: String, isOn: Bool, help: String, action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(isOn ? Theme.editing : Theme.textTertiary)
                .frame(width: 20, height: 20)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .hoverHighlight(4)
        .help(help)
    }

    private var awakeRemaining: String {
        guard model.keepAwake.isActive else { return "" }
        guard let remaining = model.keepAwake.remaining else { return "∞" }
        // compact, no seconds: 29m / 1h59m — unit letters are localized
        let minutes = max(1, Int((remaining / 60).rounded(.up)))
        if minutes >= 60 {
            return "\(minutes / 60)\(t(.unitHour))\(String(format: "%02d", minutes % 60))\(t(.unitMin))"
        }
        return "\(minutes)\(t(.unitMin))"
    }

    /// No-sleep option label: minutes as a bare number, hours with the
    /// localized hour letter (1h in each language), infinity as the symbol.
    private func awakeOptionLabel(_ option: KeepAwakeController.Option) -> String {
        guard let seconds = option.seconds else { return "∞" }
        if seconds >= 3600 { return "\(Int(seconds) / 3600)\(t(.unitHour))" }
        return "\(Int(seconds) / 60)"
    }

    /// "15 m" / "2 h" — the chip's own figure with its unit spelled out, for the
    /// tooltip. The chip itself shows the bare number.
    private func awakeDurationText(_ option: KeepAwakeController.Option) -> String {
        guard let seconds = option.seconds else { return "∞" }
        if seconds >= 3600 { return "\(Int(seconds) / 3600) \(t(.unitHour))" }
        return "\(Int(seconds) / 60) \(t(.unitMin))"
    }

    private func awakeChip(_ option: KeepAwakeController.Option) -> some View {
        let isActive = model.keepAwake.isActive && model.keepAwake.selected == option
        let isInfinity = option.seconds == nil
        return Button {
            model.keepAwake.toggle(option)
        } label: {
            Text(awakeOptionLabel(option))
                .font(Theme.mono(isInfinity ? 15 : 11, weight: .medium)) // activity shown by color, not weight
                .foregroundStyle(isActive ? Theme.textPrimary : Theme.textSecondary)
                .lineLimit(1)
                // the mono font's ∞ sits below the optical center — nudge it up
                .offset(y: isInfinity ? -1 : 0)
                .frame(minWidth: 18)
                .padding(.horizontal, 3)
                .frame(height: 22) // glyph centered in the frame
                .overlay(
                    RoundedRectangle(cornerRadius: 3)
                        .stroke(isActive ? Theme.controlStroke : .clear, lineWidth: 1)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        // the figure itself: "15" and "∞" mean nothing without the sentence
        .help(isInfinity
              ? t(.tipAwakeForever)
              : t(.tipAwakeFor).replacingOccurrences(of: "{n}", with: awakeDurationText(option)))
    }

    // MARK: - Settings

    private var settingsScreen: some View {
        HStack(alignment: .top, spacing: 0) {
            SettingsSidebar(lang: lang, selection: $settingsSection,
                            query: $settingsQuery)

            Rectangle()
                .fill(Theme.divider)
                .frame(width: 1)

            SnapshotAwareScroll {
                settingsPage
                    .padding(24)
                    // a line of settings is easier to follow when the switch on
                    // its right is not a screen away from the label on its left
                    .frame(maxWidth: 680, alignment: .leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    @ViewBuilder private var settingsPage: some View {
        switch SettingsSelection(id: settingsSection) {
        case .general:
            page("gearshape", t(.aboutTabGeneral)) { generalBasics }
        case .menuBar:
            page("menubar.rectangle", t(.barTitle)) { MenuBarSettingsView(lang: lang) }
        case .spaces:
            page("square.grid.2x2", t(.settingsTabLayout)) { layoutSettings }
        case .hotkeys:
            page("command", t(.hotkeysLabel)) { hotkeysSection }
        case .permissions:
            page("lock.shield", t(.permTab)) {
                PermissionsView(lang: lang,
                                removeLidRule: { model.keepAwake.removeLidRule() })
            }
        case .updates:
            page("arrow.down.circle", t(.updatesLabel)) { updatesSection }
        case .plugins:
            page("puzzlepiece.extension", PluginCopy.text(.title, lang)) { PluginSettingsView(manager: model.plugins, lang: lang) }
        case .automation:
            page("terminal", t(.automationTab)) { AutomationSettingsView(lang: lang) }
        case .guide:
            page("book", t(.guideTab)) { guidePage }
        case .about:
            page("info.circle", t(.aboutTitle)) { aboutPage }
        case .module(let key):
            modulePage(key)
        }
    }

    private func page<Content: View>(_ icon: String, _ title: String,
                                     @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            pageHeader(icon: icon, title: title, subtitle: nil)
            content()
        }
    }

    @ViewBuilder private func moduleSettings(_ key: String) -> some View {
        switch key {
        case "timer": timerSettings
        case "system": thresholdsSection
        case "awake": awakeSettings
        case "clipboard": clipboardSettings
        case "color": colorSettings
        case "tracker": trackerSettings
        case "todos": todosSettings
        case "vpn": vpnSettings
        case "sound":
            switchSetting(t(.soundMenuBarMark), isOn: $soundMenuBarMark)
                .disabled(menuBarIconOnly)
                .accessibilityIdentifier("sound.settings.menuBarMark")
            Button { model.openSoundWindow?() } label: {
                Label(t(.soundOpen), systemImage: "slider.horizontal.3")
                    .font(Theme.font(.body)).foregroundStyle(Theme.textPrimary)
            }.buttonStyle(.plain).hoverDim()
        case "convert": converterSettings
        case "archive": archiveSettings
        case "torrent": torrentSettings
        case "windows": windowsSettings
        case "shot": shotSettings
        case "annotate": annotateSettings
        case "ocr": ocrSettings
        case "network": networkSettings
        case "prompter": PrompterSettingsSection(prompter: model.prompter, lang: lang)
        default: EmptyView()
        }
    }

    @ViewBuilder private func modulePage(_ key: String) -> some View {
        // SPEC: docs/spec.md — the module page of a module that is off.
        let switchable = ModulePresentation.titleKey(key) != nil
        let on = !switchable || moduleIsActive(key)
        VStack(alignment: .leading, spacing: 10) {
            pageHeader(icon: ModulePresentation.icon(key),
                       title: moduleTitle(key),
                       subtitle: ModulePresentation.purposeKey(key).map { t($0) })

            SettingsCard {
                // The same state the power button in "modules & tabs" holds, in words.
                if switchable {
                    switchSetting(t(.moduleEnable), isOn: Binding(
                        get: { moduleIsActive(key) },
                        set: { on in
                            if on { setModuleHidden(key, false) } else { requestModuleOff(key) }
                        }))
                }
                if on, ModuleCatalog.hasSettings(key) {
                    if switchable { SettingsRule() }
                    moduleSettings(key)
                }
            }

            if on, key == "windows" {
                windowZonesSection(title: t(.hotkeysLabel))
            }

            let keys = moduleHotkeyActions(key)
            if on, !keys.isEmpty {
                SettingsGroupLabel(title: t(.hotkeysLabel))
                    .padding(.top, 8)
                SettingsCard {
                    ForEach(keys, id: \.self) { action in
                        hotkeyRow(action,
                                  label: action.id == "open" ? moduleTitle(key) : actionLabel(action))
                    }
                }
            }

            let how = ModulePresentation.howKeys(key)
            if !how.isEmpty {
                Rectangle()
                    .fill(Theme.divider)
                    .frame(height: 1)
                    .padding(.top, 14)
                settingsSectionHeader(t(.moduleHowTitle))
                    .padding(.top, 6)
                DocView(text: how.map { t($0) }.joined(separator: "\n\n"))
                    .padding(.top, 6)
            }

            Link(destination: URL(string: guideURL(module: key))!) {
                HStack(spacing: 5) {
                    Text(t(.guideLink))
                    Image(systemName: "arrow.up.forward")
                        .font(.system(size: 8, weight: .semibold))
                }
                .font(Theme.font(.caption))
                .foregroundStyle(Theme.textTertiary)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .hoverDim()
            .padding(.top, 4)
        }
    }

    /// A page's own heading: what it is, and one line on what it is for.
    private func pageHeader(icon: String, title: String, subtitle: String?) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center, spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundStyle(Theme.textPrimary)
                    .frame(width: 34, height: 34)
                    .background(RoundedRectangle(cornerRadius: 9).fill(Theme.chipBg))
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(Theme.mono(15, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                    if let subtitle {
                        Text(subtitle)
                            .font(Theme.font(.caption))
                            .foregroundStyle(Theme.textTertiary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Spacer(minLength: 0)
            }
            Rectangle()
                .fill(Theme.divider)
                .frame(height: 1)
        }
        .padding(.bottom, 6)
    }

    /// SPEC: hop-website/docs/guide-code.md; docs/spec.md — the module page's link.
    private func guideURL(module: String? = nil) -> String {
        let code: String
        if let module {
            code = ModuleCatalog.guideCode(shown: [module])
        } else {
            let shown = Set(tabsModel.tabs.flatMap(\.moduleKeys).filter { moduleVisible($0) })
            code = ModuleCatalog.guideCode(shown: shown)
        }
        let onSite: Set<String> = ["ru", "de", "es", "pt", "fr", "zh", "ja"]
        let prefix = onSite.contains(lang.rawValue) ? "\(lang.rawValue)/" : ""
        return "https://hop.tools/\(prefix)guide/?m=\(code)"
    }

    /// Everyday options: theme, language, launch, sounds, updates, app icon and
    /// hotkeys, the window-snap ones included. Everything on the "general"
    /// section EXCEPT the spaces/module arrangement, which is its own top-level
    /// "modules & tabs" section.
    private var generalBasics: some View {
        VStack(alignment: .leading, spacing: 10) {
            SettingsCard {
            HStack {
                Text(t(.themeLabel))
                    .font(Theme.font(.body))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                themeIcon("auto", "circle.lefthalf.filled", t(.themeAuto))
                themeIcon("dark", "moon", t(.themeDark))
                themeIcon("light", "sun.max", t(.themeLight))
            }


            SettingsRule()
            HStack {
                Text(t(.language))
                    .font(Theme.font(.body))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                languageDropdown
            }
            SettingsRule()

            HStack {
                Text(t(.launchAtLogin))
                    .font(Theme.font(.body))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                Theme.MiniSwitch(isOn: $launchAtLogin)
                    .onChange(of: launchAtLogin) { _, on in
                        setLaunchAtLogin(on)
                    }
            }
            .onAppear {
                if let known = LaunchAtLogin.shared.known { launchAtLogin = known }
                Task {
                    if let actual = await LaunchAtLogin.shared.read(), actual != launchAtLogin { launchAtLogin = actual }
                }
            }

            SettingsRule()
            soundsSettings
            }

            SettingsGroupLabel(title: t(.groupAppearance))
                .padding(.top, 8)
            SettingsCard {
            // Finder icon lives away from the theme row on purpose: right
            // under it the two pickers read as one confusing "theme" block
            HStack {
                Text(t(.appIconLabel))
                    .font(Theme.font(.body))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                appIconChip(dark: false)
                appIconChip(dark: true)
            }

            SettingsRule()
            switchSetting(t(.menuBarIconOnly), isOn: $menuBarIconOnly)
            SettingsRule()
            SettingsSwitchRow(t(.coloredIndicators), note: t(.coloredIndicatorsNote),
                              isOn: $coloredIndicators)
            .disabled(menuBarIconOnly)
            .opacity(menuBarIconOnly ? 0.45 : 1)

            SettingsRule()
            // a Dock icon while one of Hop's own windows is open, so the window
            // can be reached without opening the panel first. OFF keeps Hop out
            // of the Dock entirely, which is why some people run a menu-bar app
            SettingsSwitchRow(t(.windowsInDock), note: t(.windowsInDockNote),
                              isOn: $showWindowsInDock)

            SettingsRule()
            // The first-run wizard, replayable. Nothing is reset by replaying:
            // the wizard's switches write through the live arrangement, so a
            // replay reviews and re-tunes what is there — it never wipes it.
            // Manual QA rides on this too: any onboarding change is one click
            // away instead of a wiped install.
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 12) {
                    Text(t(.setupReplayLabel))
                        .font(Theme.font(.body))
                        .foregroundStyle(Theme.textPrimary)
                    Spacer(minLength: 12)
                    Button(t(.setupReplayButton)) {
                        UserDefaults.standard.set(0, forKey: SettingsKey.onboardingStep)
                        NotificationCenter.default.post(name: .init("hop.continueOnboarding"), object: nil)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
                SettingsNote(text: t(.setupReplayNote))
                    .padding(.trailing, SettingsNoteLayout.controlReserve)
            }
            }
        }
    }

    /// Window-manager options on the module settings tab: the grid/row layout
    /// picker and the "resize windows with hotkeys" toggle with its ⌃⌥ zone-key
    /// grid. Toggling the switch re-registers the snap hotkeys.
    private var windowsSettings: some View {
        HStack {
            Text(t(.windowsLayoutLabel))
                .font(Theme.font(.body))
                .foregroundStyle(Theme.textPrimary)
            Spacer()
            settingChip(t(.windowsGrid), active: windowsLayout == "grid") { windowsLayout = "grid" }
            settingChip(t(.windowsRow), active: windowsLayout == "row") { windowsLayout = "row" }
        }
    }

    /// The panel layout as one table, on the Android pattern: visible-only
    /// columns on top — one per space, then the "+" add-tab tile — and the
    /// categorized catalog tray below. Chips drag between and within columns
    /// with a live insertion indicator; a column header drags to reorder
    /// spaces; the power button on a chip sends the module to the tray (it
    /// keeps its place in the model, so re-enabling returns it exactly here),
    /// and tapping a tray row's switch places it back — through position
    /// memory when the module has one. The icon picker opens in a popover
    /// under each header; the delete confirmations float over the table as a
    /// scrim + card (neither reflows the columns).
    private var modulesTable: some View {
        HStack(alignment: .top, spacing: 10) {
            ForEach(Array(tabsModel.tabs.enumerated()), id: \.element.id) { index, tab in
                tabColumn(tab, number: index + 1)
            }
            addColumnStub
        }
        .coordinateSpace(name: Self.tableCoordinateSpace)
        .onPreferenceChange(ColumnFrameKey.self) { columnFrames = $0 }
        .onPreferenceChange(ChipFrameKey.self) { chipFrames = $0 }
        .onPreferenceChange(ChipAreaKey.self) { chipAreaFrames = $0 }
        .overlay { dragIndicators.allowsHitTesting(false) }
        .overlay {
            if let id = confirmDeleteTab {
                deleteTabConfirmOverlay(id)
            }
        }
        .overlay {
            if let id = confirmDeleteShelf {
                deleteShelfConfirmOverlay(id)
            }
        }
    }

    private var layoutSettings: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(t(.modulesLabel))
                    .font(Theme.font(.caption, weight: .semibold))
                    .foregroundStyle(Theme.textTertiary)
                Spacer()
            }
            modulesTable
            // Chips can only move what exists, and grids of apps are the one
            // module that comes in copies, so the table itself has to be able to
            // make another one. ABOVE the caption and drawn as a real button:
            // under a paragraph of grey text it reads as part of the paragraph.
            Button { addShelf() } label: {
                HStack(spacing: 6) {
                    Image(systemName: "plus")
                        .font(.system(size: 10, weight: .semibold))
                    Text(t(.appsAddShelf))
                        .font(Theme.font(.caption, weight: .semibold))
                }
                .foregroundStyle(Theme.textPrimary)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(Theme.rowBg, in: RoundedRectangle(cornerRadius: 7))
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .hoverHighlight(7)
            .help(t(.appsAddShelf))
            // Airy caption under the table: what "inactive" means, and that both
            // columns and the chips inside them are draggable.
            Text(t(.modulesTableHint))
                .font(Theme.font(.caption))
                .foregroundStyle(Theme.textTertiary)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)

            catalogTray

            appShelvesSettings

            SettingsCard {
                switchSetting(t(.settingsToolsOneRow), isOn: $toolsOneRow)
            }
            .padding(.top, 8)
        }
        .onDisappear { resetLayoutDrag() }
    }

    /// The categorized catalog tray (the Android pattern's lower half): every
    /// module currently OFF, grouped the way the settings sidebar groups them,
    /// one tap on the switch to bring it back. On modules never draw here, so
    /// the tray is the complete answer to "where did it go" — a module is
    /// either in a column above or in the tray below, never in neither.
    /// Hidden in the onboarding's layout table: there every module starts on.
    @ViewBuilder private var catalogTray: some View {
        if !layoutTableOnly {
            let groups = trayGroups()
            if !groups.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text(t(.catalogTrayTitle))
                        .font(Theme.font(.caption, weight: .semibold))
                        .foregroundStyle(Theme.textTertiary)
                        .padding(.top, 6)
                    ModuleCatalogRows(
                        lang: lang,
                        groups: groups,
                        isOn: { _ in false },   // the tray only holds off modules
                        setOn: { key, on in if on { enableFromTray(key) } },
                        hotkeyText: { key in
                            ModuleCatalog.open(key).flatMap { hotkeys.combo(for: $0)?.display }
                        },
                        hotkeyClaimed: { key in
                            ModuleCatalog.open(key).map { hotkeys.combo(for: $0) != nil } ?? false
                        },
                        toggleHotkey: { key in
                            guard let action = ModuleCatalog.open(key) else { return }
                            if hotkeys.combo(for: action) != nil {
                                hotkeys.disable(action)
                            } else {
                                hotkeys.reset(action)
                            }
                        },
                        preview: { _ in nil },
                        extraTitle: { key in
                            AppShelves.shelfID(fromModuleKey: key) != nil ? moduleTitle(key) : nil
                        },
                        extraBlurb: { key in
                            AppShelves.shelfID(fromModuleKey: key) != nil ? t(.purposeApps) : nil
                        }
                    )
                }
            }
        }
    }

    /// The tray's groups: the settings grouping, minus every module that is
    /// on — a group with nothing off collapses, and the whole tray hides
    /// when everything is on (nothing to add back).
    private func trayGroups() -> [(id: String, title: String, modules: [String])] {
        var groups = ModuleCatalog.settingsGroups(in: Self.storedModuleOrder()).compactMap {
            group -> (id: String, title: String, modules: [String])? in
            let off = group.modules.filter { !moduleIsActive($0) }
            guard !off.isEmpty else { return nil }
            return (id: group.id, title: SettingsSidebar.groupTitle(group.id, lang: lang), modules: off)
        }
        // Shelves are their own row type: not catalog modules, but they hide
        // the same way, and a hidden shelf must be findable somewhere.
        let hiddenShelves = tabsModel.tabs.flatMap(\.moduleKeys).filter {
            AppShelves.shelfID(fromModuleKey: $0) != nil && tabsModel.isHidden($0)
        }
        if !hiddenShelves.isEmpty {
            groups.append((id: "shelves", title: t(.appsLabel), modules: hiddenShelves))
        }
        return groups
    }

    /// Tap-to-add from the tray: a hidden module simply turns back on in the
    /// place it never left; one that is off the spaces entirely goes through
    /// position memory first, the end of the first space as the fallback.
    private func enableFromTray(_ key: String) {
        if tabsModel.tabID(containing: key) != nil {
            setModuleHidden(key, false)
        } else {
            mutateTabs {
                $0.placeRestoringMemory(module: key)
                $0.setHidden(key, hidden: false)
            }
            HotkeyManager.shared.refreshModuleHotkeys()
            ModuleActivation.announceChange()
            askForTheScreenIfNeeded([key])
        }
    }

    private func resetLayoutDrag() {
        dragChip = nil
        dragChipTranslation = .zero
        dragLocation = nil
        dropColumn = nil
        hoveredChip = nil
        confirmDeleteShelf = nil
        dragHeaderTab = nil
        dragHeaderTranslation = 0
        iconPickerTabID = nil
        confirmDeleteTab = nil
    }

    private var timerSettings: some View {
        VStack(spacing: 14) {
            HStack {
                Text(t(.menuBarCountdown))
                    .font(Theme.font(.body))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                Theme.MiniSwitch(isOn: $showCountdown)
            }

            HStack {
                Text(t(.onFinish))
                    .font(Theme.font(.body))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                ForEach(AlertMode.allCases) { mode in
                    alertModeButton(mode)
                }
            }

            HStack {
                Text(t(.pauseMediaLabel))
                    .font(Theme.font(.body))
                    .foregroundStyle(Theme.textPrimary)
                    .help(t(.pauseMediaHint))
                Spacer()
                Theme.MiniSwitch(isOn: $pauseMedia)
            }

            HStack {
                Text(t(.timerStyle))
                    .font(Theme.font(.body))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                styleChip(t(.styleCompact), compact: true)
                styleChip(t(.styleLarge), compact: false)
            }

            HStack {
                Text(t(.displayStyleLabel))
                    .font(Theme.font(.body))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                displayStyleCard("dots", t(.styleDots))
                displayStyleCard("text", t(.styleText))
                displayStyleCard("units", t(.styleUnits))
            }
            HStack {
                Text(t(.digitsSizeLabel))
                    .font(Theme.font(.body))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                // chips sized like the "timer size" ones — paired settings stay uniform
                bigToggleChip(t(.digitsLargeLabel), active: digitsSize == "large") { digitsSize = "large" }
                bigToggleChip(t(.digitsSmallLabel), active: digitsSize == "small") { digitsSize = "small" }
            }

            Rectangle()
                .fill(Theme.divider)
                .frame(height: 1)

            presetsEditor

            Rectangle()
                .fill(Theme.divider)
                .frame(height: 1)

            cyclesEditor
        }
    }

    /// Keep-awake, clipboard and converter have few settings, so they live as
    /// sections on a single tab, alongside torrent. Windows is not here: it sits
    /// on "general", next to the other hotkeys.
    private var trackerSettings: some View {
        VStack(spacing: 14) {
            visibleRowsSetting(stored: $trackerVisibleRows)
            switchSetting(t(.settingsImportantOnTop), isOn: $trackerImportantOnTop)
            switchSetting(t(.trackerBarTime), isOn: $trackerTimeInBar)
            // The streak heatmap lives in settings rather than the row list:
            // it is an ambient stats surface, and the list's lean silhouette
            // is a feature of its own. Nothing here is interactive — the
            // math is pure HopCore, the grid is color and squares.
            if !model.tracker.engine.data.intervals.isEmpty {
                StreakHeatmap(intervals: model.tracker.engine.data.intervals, lang: lang)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            trackerExportRow
        }
    }

    /// SPEC: docs/spec.md, "Tracker" — the history leaves as a file from here.
    private var trackerExportRow: some View {
        HStack {
            Text(t(.trackerExportLabel))
                .font(Theme.font(.body))
                .foregroundStyle(Theme.textPrimary)
            Spacer()
            CoolingSettingsLink(title: t(.trackerExportButton), action: exportTrackerHistory,
                                glyph: #"<path d="M7 2v9M3.5 7.5 7 11l3.5-3.5"/>"#,
                                identifier: "hop.tracker.export")
                .fixedSize()
                .disabled(model.tracker.engine.data.intervals.isEmpty && model.tracker.engine.data.corrections.isEmpty)
        }
    }

    private func exportTrackerHistory() {
        let engine = model.tracker.engine
        let day = DateFormatter()
        day.calendar = engine.calendar
        day.locale = Locale(identifier: "en_US_POSIX")
        day.dateFormat = "yyyy-MM-dd"
        let now = Date()
        guard let picked = FilePicker.save(baseName: "hop-tracker-" + day.string(from: now),
                                           formats: [("CSV", .commaSeparatedText), ("JSON", .json)],
                                           formatLabel: t(.trackerExportFormat).capitalizedFirst)
        else { return }
        do {
            let bytes: Data
            if picked.format == 0 {
                bytes = Data(TrackerExport.csv(engine.data, now: now, calendar: engine.calendar).utf8)
            } else {
                bytes = try TrackerExport.json(engine.data, now: now, calendar: engine.calendar)
            }
            try bytes.write(to: picked.url, options: .atomic)
        } catch {
            NSAlert(error: error).runModal()
        }
    }

    private var todosSettings: some View {
        VStack(spacing: 14) {
            visibleRowsSetting(stored: $todosVisibleRows)
            switchSetting(t(.settingsImportantOnTop), isOn: $todoImportantOnTop)
            switchSetting(t(.settingsArchiveCompleted), isOn: $todoArchiveCompleted)
            switchSetting(t(.settingsRemindBanner), isOn: $todoRemindBanner)
            switchSetting(t(.settingsRemindSound), isOn: $todoRemindSound)
            switchSetting(t(.settingsRemindMark), isOn: $todoRemindMark)
            firstWeekdaySetting
        }
    }

    private var vpnSettings: some View {
        VStack(spacing: 14) {
            HStack {
                Text(t(.clipVisibleRows))
                    .font(Theme.font(.body))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                NumericField(value: $vpnVisibleRows, range: 1...10)
            }
            switchSetting(t(.settingsVpnMark), isOn: $vpnMenuBarMark)
            switchSetting(t(.settingsVpnHoldOff), isOn: $vpnHoldOff)
            SettingsNote(text: t(.settingsVpnHoldOffNote))
        }
    }

    private var networkSettings: some View {
        VStack(spacing: 14) {
            switchSetting(t(.settingsNetworkAsk), isOn: $networkAsk)
            SettingsNote(text: t(.settingsNetworkAskNote))
        }
        .onChange(of: networkAsk) { _, _ in model.networkFilter.syncAsking() }
    }

    private var ocrSettings: some View {
        VStack(spacing: 14) {
            switchSetting(t(.settingsOcrWindow), isOn: $ocrShowsWindow)
        }
    }

    private var archiveSettings: some View {
        VStack(spacing: 14) {
            ArchiveDefaultHandlerRow(label: t(.archiveMakeDefault),
                                     doneLabel: t(.defaultHandlerDone),
                                     restoreLabel: t(.archiveRestoreSystemHandlers))
        }
    }

    @ViewBuilder private var appShelvesSettings: some View {
        if !model.appShelves.shelves.shelves.isEmpty {
            SettingsGroupLabel(title: t(.appsLabel))
                .padding(.top, 8)
            SettingsCard {
                AppShelvesSettingsView(shelves: model.appShelves, lang: lang) {
                    removeShelf($0)
                }
            }
        }
    }

    /// The eyedropper's list is a slice of the clipboard history, so it carries
    /// the same two knobs the clipboard has: how many colours to keep and how
    /// many rows to show before scrolling.
    private var shotSettings: some View {
        VStack(spacing: 14) {
            shotFolderRow
            shotFormatRow
            HStack {
                Text(t(.shotDelayLabel)).font(Theme.font(.body)).foregroundStyle(Theme.textPrimary)
                Spacer()
                Picker("", selection: $shotDelay) {
                    Text(t(.shotDelayOff)).tag(0)
                    Text("3").tag(3)
                    Text("5").tag(5)
                    Text("10").tag(10)
                }
                .labelsHidden()
                .frame(width: 90)
            }
            HStack {
                Text(t(.shotPointerLabel)).font(Theme.font(.body)).foregroundStyle(Theme.textPrimary)
                Spacer()
                Theme.MiniSwitch(isOn: $shotPointer)
            }
            HStack {
                Text(t(.shotOneWindow)).font(Theme.font(.body)).foregroundStyle(Theme.textPrimary)
                Spacer()
                Theme.MiniSwitch(isOn: $shotOneWindow)
            }
            HStack {
                Text(t(.shotSharedColour)).font(Theme.font(.body)).foregroundStyle(Theme.textPrimary)
                Spacer()
                Theme.MiniSwitch(isOn: $shotSharedColour)
            }
        }
    }

    /// SPEC: docs/spec.md — both markup modules save into one folder, in one format.
    private var annotateSettings: some View {
        VStack(spacing: 14) {
            HStack {
                Text(t(.annotateDrawMode)).font(Theme.font(.body)).foregroundStyle(Theme.textPrimary)
                Spacer()
                Theme.MiniSwitch(isOn: $annotateStartsDrawing)
            }
            holdDrawRows
            shotFolderRow
            shotFormatRow
        }
    }

    /// SPEC: docs/spec.md — "Ink while a key is held", the settings.
    @ViewBuilder
    private var holdDrawRows: some View {
        HStack(spacing: 6) {
            Text(t(.holdDrawLabel)).font(Theme.font(.body)).foregroundStyle(Theme.textPrimary)
            Spacer()
            if holdChordRefused {
                Text(t(.hkTaken))
                    .font(Theme.font(.micro))
                    .foregroundStyle(Theme.accentRed)
                    .lineLimit(1)
            }
            comboResetButton(isDefault: holdChordIsStandard) { MarkupSettings.store(holdChord: nil) }
            comboChip(recordingHoldChord ? t(.hkRecord) : holdChordText, recording: recordingHoldChord) {
                recordingHoldChord ? stopRecordingHoldChord() : startRecordingHoldChord()
            }
            Theme.MiniSwitch(isOn: $holdDrawOn)
        }
        .onDisappear { stopRecordingHoldChord() }

        if holdDrawOn {
            HStack {
                Text(t(.holdDrawColour)).font(Theme.font(.body)).foregroundStyle(Theme.textPrimary)
                Spacer()
                Button { showingHoldColour.toggle() } label: {
                    Circle()
                        .fill(Color(markupHex: holdInk.hex))
                        .frame(width: 16, height: 16)
                        .overlay(Circle().strokeBorder(Theme.glyphInk.opacity(0.2), lineWidth: 1))
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .popover(isPresented: $showingHoldColour) {
                    MarkupColourPopover(ink: holdInkBinding)
                }
            }
            HStack {
                Text(t(.mkWidth)).font(Theme.font(.body)).foregroundStyle(Theme.textPrimary)
                Spacer()
                Button { showingHoldWidth.toggle() } label: {
                    Text("\(Int(holdInk.width.rounded()))")
                        .font(Theme.font(.callout, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                        .frame(minWidth: 32)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Theme.fieldBg, in: RoundedRectangle(cornerRadius: 5))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .hoverHighlight(5)
                .popover(isPresented: $showingHoldWidth) {
                    MarkupWidthPopover(ink: holdInkBinding, lang: lang)
                }
            }
            if !AXIsProcessTrusted() || model.holdDraw?.tapFailed == true {
                HStack(spacing: 6) {
                    Text(t(.permNoAccess))
                        .font(Theme.font(.caption))
                        .foregroundStyle(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 8)
                    Button {
                        PermissionRepair.askByHand(.accessibility)
                    } label: {
                        HoverLabel(text: t(.permGrant), size: 10, color: Theme.accentYellow)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .help(t(.permGrant))
                }
            }
        }
    }

    private var holdChord: HoldChord {
        HoldChord(storage: holdChordStored) ?? .standard
    }

    private var holdChordIsStandard: Bool { holdChord == .standard }

    private var holdChordText: String {
        holdChord.display(keyName: { HotkeyManager.Combo.keyName(UInt32($0)) })
    }

    private var holdInkBinding: Binding<MarkupInk> {
        Binding(
            get: { holdInk },
            set: { ink in
                holdInk = ink
                MarkupSettings.store(holdInk: ink)
            }
        )
    }

    private func startRecordingHoldChord() {
        stopRecordingHoldChord()
        holdChordRefused = false
        holdRecorder = HoldRecorder()
        recordingHoldChord = true
        model.holdDraw?.suspended = true
        holdChordMonitor = NSEvent.addLocalMonitorForEvents(matching: [.flagsChanged, .keyDown]) { event in
            let outcome = event.type == .flagsChanged
                ? holdRecorder.flagsChanged(keyCode: event.keyCode, flags: UInt64(event.modifierFlags.rawValue))
                : holdRecorder.keyDown(event.keyCode)
            switch outcome {
            case .waiting:
                break
            case .cancelled:
                stopRecordingHoldChord()
            case let .recorded(chord):
                if holdChordClashes(chord) {
                    holdChordRefused = true
                } else {
                    MarkupSettings.store(holdChord: chord == .standard ? nil : chord)
                }
                stopRecordingHoldChord()
            }
            return nil
        }
    }

    private func stopRecordingHoldChord() {
        if let monitor = holdChordMonitor {
            NSEvent.removeMonitor(monitor)
            holdChordMonitor = nil
        }
        guard recordingHoldChord else { return }
        recordingHoldChord = false
        model.holdDraw?.suspended = false
    }

    private func holdChordClashes(_ chord: HoldChord) -> Bool {
        guard let carbon = chord.carbonModifiers, let key = chord.keyCode else { return false }
        return ModuleCatalog.allActions.contains { action in
            guard let combo = hotkeys.combo(for: action) else { return false }
            return combo.keyCode == UInt32(key) && combo.modifiers == carbon
        }
    }

    private var shotFolderRow: some View {
        HStack {
            Text(t(.shotFolderLabel)).font(Theme.font(.body)).foregroundStyle(Theme.textPrimary)
            Spacer()
            Button(Substitutions.isolate(MarkupExport.folder().lastPathComponent, or: "…")) {
                pickShotFolder()
            }
                .buttonStyle(.plain)
                .font(Theme.font(.callout))
                .foregroundStyle(Theme.textSecondary)
                .id(shotFolder)
        }
    }

    private var shotFormatRow: some View {
        HStack {
            Text(t(.shotFormatLabel)).font(Theme.font(.body)).foregroundStyle(Theme.textPrimary)
            Spacer()
            Picker("", selection: $shotFormat) {
                Text("png").tag("png")
                Text("jpg").tag("jpg")
            }
            .labelsHidden()
            .frame(width: 90)
        }
    }

    private func pickShotFolder() {
        guard let url = FilePicker.open(.folders).first else { return }
        shotFolder = url.path
    }

    private var colorSettings: some View {
        VStack(spacing: 14) {
            HStack {
                Text(t(.colorLimit))
                    .font(Theme.font(.body))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                NumericField(value: $colorMax, range: 3...100)
            }
            HStack {
                Text(t(.clipVisibleRows))
                    .font(Theme.font(.body))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                NumericField(value: $colorVisibleRows, range: 1...10)
            }
        }
    }

    /// The chosen display unit for the torrent speed-limit fields.
    private var torrentRateUnit: RateUnit { RateUnit(rawValue: torrentRateUnitRaw) ?? .kb }

    private var torrentSettings: some View {
        VStack(spacing: 14) {
            HStack {
                Text(t(.torrentFolderLabel))
                    .font(Theme.font(.body))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                settingChip(t(.convDestDownloads), active: torrentDownloadDir.isEmpty) {
                    torrentDownloadDir = ""
                }
                Button {
                    chooseTorrentFolder()
                } label: {
                    Text(torrentDownloadDir.isEmpty
                        ? "…"
                        : Substitutions.isolate(
                            URL(fileURLWithPath: torrentDownloadDir).lastPathComponent, or: "…"))
                        .font(Theme.font(.caption))
                        .foregroundStyle(torrentDownloadDir.isEmpty ? Theme.textTertiary : Theme.textPrimary)
                        .lineLimit(1)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            torrentDownloadDir.isEmpty ? .clear : Theme.chipBg,
                            in: RoundedRectangle(cornerRadius: 5)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 5)
                                .stroke(torrentDownloadDir.isEmpty ? Theme.divider : Theme.controlStroke, lineWidth: 1)
                        )
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help(t(.torrentFolderLabel))
                .hoverHighlight(5)
            }

            HStack {
                Text(t(.torrentStopRatio))
                    .font(Theme.font(.body))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                Theme.MiniSwitch(isOn: $torrentStopAtRatio1)
            }

            // blank / 0 = unlimited. The canonical value is KB/s; the shared unit
            // toggle only changes how both fields display/accept it (RateLimit).
            HStack {
                Text(t(.torrentRateLabel))
                    .font(Theme.font(.body))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                Image(systemName: "arrow.down")
                    .font(.system(size: 10))
                    .foregroundStyle(Theme.textTertiary)
                RateLimitField(kb: $torrentRateDown, unit: torrentRateUnit)
                Image(systemName: "arrow.up")
                    .font(.system(size: 10))
                    .foregroundStyle(Theme.textTertiary)
                RateLimitField(kb: $torrentRateUp, unit: torrentRateUnit)
                // shared unit toggle (segmented, like the window-layout picker).
                // Resign a focused rate field FIRST so it normalizes its display
                // off the canonical kb before the unit flips — the field's parse
                // guard must not depend on macOS's implicit blur ordering.
                settingChip(t(.unitKBs), active: torrentRateUnit == .kb) {
                    NSApp.keyWindow?.makeFirstResponder(nil)
                    torrentRateUnitRaw = RateUnit.kb.rawValue
                }
                settingChip(t(.unitMBs), active: torrentRateUnit == .mb) {
                    NSApp.keyWindow?.makeFirstResponder(nil)
                    torrentRateUnitRaw = RateUnit.mb.rawValue
                }
            }
            // clarifies that a dimmed 0 in either field means "no limit"
            HStack {
                Spacer(minLength: 0)
                Text(t(.torrentRateHint))
                    .font(Theme.font(.micro))
                    .foregroundStyle(Theme.textTertiary)
            }

            HStack {
                Text(t(.torrentShowWhenEmpty))
                    .font(Theme.font(.body))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                Theme.MiniSwitch(isOn: $torrentShowWhenEmpty)
            }

            // An offer, never automatic on install: register Hop as the system
            // handler for .torrent files so a double-click opens the add flow.
            // The card reads the live state, so it cannot claim to be the
            // default after the user picked another app in Finder.
            DefaultHandlerCard(
                label: t(.torrentMakeDefault),
                isDefault: { Self.hopOpensTorrents },
                claim: { makeHopDefaultForTorrent() },
                doneLabel: t(.defaultHandlerDone))
        }
    }

    /// Whether Hop currently opens BOTH .torrent files and magnet links, read
    /// from Launch Services and never from a flag of our own.
    static var hopOpensTorrents: Bool {
        let ours = Bundle.storageIdentifier
        let file = LSCopyDefaultRoleHandlerForContentType(
            "org.bittorrent.torrent" as CFString, .all)?.takeRetainedValue() as String?
        // NSWorkspace is the non-deprecated way to ask who owns a URL scheme
        let scheme = URL(string: "magnet:?xt=urn:btih:0")
            .flatMap { NSWorkspace.shared.urlForApplication(toOpen: $0) }
            .flatMap { Bundle(url: $0)?.bundleIdentifier }
        return file?.caseInsensitiveCompare(ours) == .orderedSame
            && scheme?.caseInsensitiveCompare(ours) == .orderedSame
    }

    private func makeHopDefaultForTorrent() {
        let bundleID = Bundle.storageIdentifier
        LSSetDefaultRoleHandlerForContentType(
            "org.bittorrent.torrent" as CFString, .all, bundleID as CFString)
        LSSetDefaultHandlerForURLScheme("magnet" as CFString, bundleID as CFString)
    }

    private func chooseTorrentFolder() {
        if let url = FilePicker.open(.folders).first { torrentDownloadDir = url.path }
    }

    /// SPEC: docs/spec.md — a section heading inside a page.
    private func settingsSectionHeader(_ title: String) -> some View {
        HStack {
            Text(title)
                .font(Theme.font(.title, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)
            Spacer()
        }
    }

    private var awakeSettings: some View {
        VStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 12) {
                    Text(t(.awakeKeepDisplay))
                        .font(Theme.font(.body))
                        .foregroundStyle(Theme.textPrimary)
                    Spacer(minLength: 12)
                    Theme.MiniSwitch(isOn: $awakeKeepDisplay)
                        .onChange(of: awakeKeepDisplay) { _, _ in
                            model.keepAwake.refreshForSettingsChange()
                        }
                }
                SettingsNote(text: t(.awakeKeepDisplayNote))
                    .padding(.trailing, SettingsNoteLayout.controlReserve)
            }

        }
    }

    private var clipboardSettings: some View {
        VStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 12) {
                    Text(t(.clipboardLimit))
                        .font(Theme.font(.body))
                        .foregroundStyle(Theme.textPrimary)
                    Spacer(minLength: 12)
                    NumericField(value: $clipboardMax, range: 5...300)
                }
                SettingsNote(text: t(.clipboardLimitNote))
            }
            HStack {
                Text(t(.clipVisibleRows))
                    .font(Theme.font(.body))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                NumericField(value: $clipboardVisibleRows, range: 1...10)
            }
            switchSetting(t(.settingsClipToFile), isOn: $clipboardToFile)
            // The format and the place are only questions once saving exists.
            if clipboardToFile {
                HStack {
                    Text(t(.settingsClipToFileFormat))
                        .font(Theme.font(.body))
                        .foregroundStyle(Theme.textPrimary)
                    Spacer()
                    // Extensions as their own labels — the converter's chips do
                    // the same, and "pdf" needs no translation.
                    ForEach(ClipboardDocument.Format.allCases) { format in
                        settingChip(format.label, active: clipboardToFileFormat == format.rawValue) {
                            clipboardToFileFormat = format.rawValue
                        }
                    }
                }
                VStack(alignment: .leading, spacing: 6) {
                    switchSetting(t(.settingsClipToFileAsk), isOn: $clipboardToFileAsk)
                    // Where an unasked save lands, said out loud: without this the
                    // switch reads as "choose a place" versus "choose nothing".
                    SettingsNote(text: t(.settingsClipToFileNote))
                        .padding(.trailing, SettingsNoteLayout.controlReserve)
                }
            }
        }
    }

    /// Adds a grid of apps and places it on the first space, so it shows up
    /// where the user just asked for it rather than in the inactive column.
    private func addShelf() {
        let key = model.appShelves.addShelf()
        var tabs = tabsModel
        tabs.ensure(modules: [key])
        panelTabsRaw = tabs.encoded()
    }

    /// Deletes a grid and forgets its module key. Hiding is not enough here: the
    /// module itself is gone, and a key left on a space would draw nothing.
    ///
    /// The key is found by the shelf it NAMES, not by its text: `moduleKey`
    /// builds an uppercase uuid while a key stored in lowercase names the same
    /// shelf, so matching as strings leaves the chip behind as a ghost nobody
    /// can remove. The shelf itself may already be gone, and this still clears
    /// the key.
    private func removeShelf(_ id: UUID) {
        var tabs = tabsModel
        let keys = AppShelves.moduleKeys(for: id, in: tabs.tabs.flatMap(\.moduleKeys) + tabs.inactive)
        for key in keys { tabs.remove(module: key) }
        panelTabsRaw = tabs.encoded()
        model.appShelves.removeShelf(id)
    }

    /// Drops keys that name a grid which no longer exists. Runs when the panel
    /// appears, so a ghost left by an older build clears itself instead of
    /// sitting in the module table forever.
    private func dropOrphanedShelfKeys() {
        let tabs = tabsModel
        let orphans = model.appShelves.shelves
            .orphanedModuleKeys(in: tabs.tabs.flatMap(\.moduleKeys) + tabs.inactive)
        guard !orphans.isEmpty else { return }
        mutateTabs { model in
            for key in orphans { model.remove(module: key) }
        }
    }

    /// Which day the reminder's weekday row starts on. Defaults to the system's
    /// region — the US counts a week from Sunday, most of Europe from Monday —
    /// and can be overridden, because people move and their habits do not.
    private var firstWeekdaySetting: some View {
        HStack {
            Text(t(.settingsFirstWeekday))
                .font(Theme.font(.body))
                .foregroundStyle(Theme.textPrimary)
            Spacer()
            Menu {
                Button(t(.settingsAuto)) { firstWeekday = .auto }
                Divider()
                Button(FirstWeekday.name(for: 2)) { firstWeekday = .monday }
                Button(FirstWeekday.name(for: 1)) { firstWeekday = .sunday }
            } label: {
                Text(firstWeekday == .auto
                     ? "\(t(.settingsAuto)) · \(FirstWeekday.name(for: FirstWeekday.auto.weekdayNumber))"
                     : firstWeekday.label)
                    .font(Theme.font(.callout))
                    .foregroundStyle(Theme.textSecondary)
                    .lineLimit(1)
            }
            .menuStyle(.borderlessButton)
            .fixedSize()
        }
    }

    /// A labelled switch in the settings rhythm — the house MiniSwitch, since the
    /// system Toggle does not render in ImageRenderer and clashes with the theme.
    private func switchSetting(_ title: String, isOn: Binding<Bool>) -> some View {
        HStack {
            Text(title)
                .font(Theme.font(.body))
                .foregroundStyle(Theme.textPrimary)
            Spacer()
            Theme.MiniSwitch(isOn: isOn)
        }
        // Every switch answers on hover, including the ones whose label is right
        // there: a long label truncates, and the tooltip is where the whole
        // sentence lives.
        .help(title)
    }

    /// The shared "visible rows" row for the tracker and to-do modules: a numeric
    /// cap of 3…15 rows (default 10), above which the module list scrolls inside a
    /// fixed height (`RowCap`).
    private func visibleRowsSetting(stored: Binding<Int>) -> some View {
        HStack {
            Text(t(.visibleRowsLabel))
                .font(Theme.font(.body))
                .foregroundStyle(Theme.textPrimary)
            Spacer()
            VisibleRowsField(stored: stored)
        }
    }

    private var hotkeysSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SettingsCard {
                switchSetting(t(.hotkeysMasterLabel), isOn: $hotkeysMasterOn)
            }
            .onChange(of: hotkeysMasterOn) { _, _ in
                HotkeyManager.shared.refreshModuleHotkeys()
            }
            Text(t(.hotkeysMasterBody))
                .font(Theme.font(.caption))
                .foregroundStyle(Theme.textTertiary)
                .fixedSize(horizontal: false, vertical: true)
            hotkeysRows
                .opacity(hotkeysMasterOn ? 1 : 0.4)
                .allowsHitTesting(hotkeysMasterOn)
        }
    }

    private var hotkeysRows: some View {
        VStack(alignment: .leading, spacing: 10) {
            SettingsCard {
                hotkeyRow(ModuleCatalog.panelAction, label: t(.hkPanel))
                SettingsRule()
                ForEach(hotkeyModules, id: \.self) { key in
                    moduleHotkeyRow(key, label: hotkeyRowLabel(key))
                }
            }
            resetGroupButton([ModuleCatalog.panelAction] + moduleActions)

            // the zones are the windows module's keys and go with it
            if moduleIsActive("windows") {
                windowZonesSection(title: t(.windowsLabel))
            }
        }
    }

    /// The zone keys with their switch — on the hotkeys page and, the same
    /// card, on the window module's own page.
    /// SPEC: docs/spec.md — "Hotkeys (settings window)", the zones on both pages.
    @ViewBuilder
    private func windowZonesSection(title: String) -> some View {
        SettingsGroupLabel(title: title)
            .padding(.top, 8)
        SettingsCard {
            switchSetting(t(.windowsHotkeysLabel), isOn: $windowsHotkeysOn)
            if windowsHotkeysOn {
                SettingsRule()
                // eighteen zones in one column is a page of scrolling; two
                // columns keep the whole set in view
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 20, alignment: .leading),
                                         count: 2),
                          alignment: .leading, spacing: 10) {
                    ForEach(ModuleCatalog.zoneActions, id: \.self) { action in
                        zoneHotkeyRow(action)
                    }
                }
            }
        }
        .onChange(of: windowsHotkeysOn) { _, _ in
            HotkeyManager.shared.refreshModuleHotkeys()
        }
        resetGroupButton(ModuleCatalog.zoneActions)
    }

    /// SPEC: docs/spec.md — "Hotkeys (settings window)", the per-group reset.
    private var moduleActions: [ModuleAction] {
        ModuleCatalog.modules.flatMap(\.actions).filter { !$0.isWindowZone }
    }

    private func resetGroupButton(_ actions: [ModuleAction]) -> some View {
        let changed = actions.contains { !hotkeys.isDefault($0) }
        return Button {
            hotkeys.reset(actions)
        } label: {
            Text(t(.resetDefaults))
                .font(Theme.font(.caption))
                .foregroundStyle(changed ? Theme.textSecondary : Theme.textTertiary)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .overlay(RoundedRectangle(cornerRadius: 5).stroke(Theme.divider, lineWidth: 1))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(t(.resetDefaults))
        .hoverHighlight(5)
        .disabled(!changed)
        .padding(.top, 2)
    }

    /// One window zone: the shape it puts a window in, then its combination.
    private func zoneHotkeyRow(_ action: ModuleAction) -> some View {
        HStack(spacing: 10) {
            if let name = action.zoneName,
               let position = WindowSnapController.Position(rawValue: name) {
                snapGlyph(position)
                    .frame(width: 22, height: 14)
            }
            hotkeyRecorder(action)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// Only what a key can actually reach — SPEC: "Which combination may be claimed".
    private var hotkeyModules: [String] {
        ModuleCatalog.modules
            .filter { $0.openAction.map { hotkeys.hasHandler($0) } ?? false }
            .filter { moduleIsActive($0.id) }
            .map(\.id)
    }

    private func hotkeyRowLabel(_ module: String) -> String {
        switch module {
        case "timer": return t(.hkTimer)
        case "awake": return t(.hkAwake)
        default: return moduleTitle(module)
        }
    }

    /// A one-line hint under a module's name in the what's-new list, when the
    /// name does not say enough on its own.
    private func moduleDetail(_ key: String) -> L10nKey? {
        switch key {
        case "archive": return .featureArchiveFormats
        // "apps" alone does not say what the module is; the others are their
        // own explanation.
        case Self.appsChoice: return .featureAppsDetail
        // "uninstall" says it removes something; it does not say that it takes
        // the data and caches with it, nor that it also cleans up without
        // removing anything.
        case "uninstall": return .featureUninstallDetail
        default: return nil
        }
    }

    /// The icon a module is recognized by, for lists that name modules.
    private func moduleGlyph(_ key: String) -> String {
        switch key {
        case Self.appsChoice: return "square.grid.3x3"
        case "archive": return "archivebox"
        case "uninstall": return "trash"
        case "keyboard": return "keyboard"
        case "color": return "paintpalette"
        case "ocr": return "text.viewfinder"
        case "shot": return "camera.viewfinder"
        case "annotate": return "pencil.tip"
        case "prompter": return "text.alignleft"
        case "vpn": return "lock.shield"
        case "network": return "network.badge.shield.half.filled"
        case let key where AppShelves.shelfID(fromModuleKey: key) != nil: return "square.grid.3x3"
        case "torrent": return "arrow.down.circle"
        default: return "square.grid.2x2"
        }
    }

    /// Whether the panel draws `key` right now.
    private func moduleIsActive(_ key: String) -> Bool {
        tabsModel.tabID(containing: key) != nil && !tabsModel.isHidden(key)
    }

    /// Every key a module answers to, not only the one that opens it: the
    /// screenshot's window/screen/repeat and the drawing layer's mode key ship
    /// with no combination of their own and this page is where they are given
    /// one. SPEC: docs/spec.md — hotkeys.
    @ViewBuilder
    private func moduleHotkeyRow(_ module: String, label: String) -> some View {
        ForEach(moduleHotkeyActions(module), id: \.self) { action in
            hotkeyRow(action, label: action.id == "open" ? label : actionLabel(action))
        }
    }

    private func moduleHotkeyActions(_ module: String) -> [ModuleAction] {
        (ModuleCatalog.module(module)?.actions ?? [])
            .filter { !$0.isWindowZone && hotkeys.hasHandler($0) }
    }

    /// What a module's second key does, in its own words.
    private func actionLabel(_ action: ModuleAction) -> String {
        switch action.id {
        case "window": return t(.hkShotWindow)
        case "screen": return t(.hkShotScreen)
        case "repeat": return t(.hkShotRepeat)
        case "muteMic": return t(.soundMicMuteKey)
        case "pass": return t(.hkAnnotatePass)
        case "play": return PrompterCopy.text(.keyPlay, lang)
        case "faster": return PrompterCopy.text(.keyFaster, lang)
        case "slower": return PrompterCopy.text(.keySlower, lang)
        default: return action.id
        }
    }

    private func hotkeyRow(_ action: ModuleAction, label: String) -> some View {
        HStack {
            Text(label)
                .font(Theme.font(.body))
                .foregroundStyle(Theme.textPrimary)
            Spacer()
            hotkeyRecorder(action, comboLast: true)
        }
    }

    /// The combination itself: click to record a new one, and — while it is not
    /// the one the action shipped with — a ↺ that hands the default back.
    /// `comboLast` puts the combination on the trailing edge, with the ↺ and the
    /// clash note ahead of it: in a right-aligned row the ↺ slot is reserved
    /// whether or not it is shown, so holding it AFTER the combination would
    /// push every hotkey chip 20pt off the edge the switches below them sit on.
    /// The zone grid is left-aligned and keeps the plain order, where the same
    /// slot costs the edge nothing.
    @ViewBuilder
    private func hotkeyRecorder(_ action: ModuleAction, comboLast: Bool = false) -> some View {
        HStack(spacing: 6) {
            if comboLast {
                hotkeyClash(action)
                hotkeyReset(action)
                hotkeyDisable(action)
                hotkeyCombo(action)
            } else {
                hotkeyCombo(action)
                hotkeyReset(action)
                hotkeyDisable(action)
                hotkeyClash(action)
            }
        }
    }

    private func hotkeyCombo(_ action: ModuleAction) -> some View {
        comboChip(recordingHotkey == action ? t(.hkRecord) : (hotkeys.combo(for: action)?.display ?? "—"),
                  recording: recordingHotkey == action) {
            startRecording(action)
        }
        .help(t(.hotkeysLabel))
    }

    @ViewBuilder
    private func hotkeyDisable(_ action: ModuleAction) -> some View {
        if action.storageKey == "hotkey_clipboard" || action == ModuleCatalog.panelAction {
            HotkeyClearButton(label: t(.hkDisable), id: action.storageKey) {
                if recordingHotkey == action {
                    if let monitor = hotkeyMonitor { NSEvent.removeMonitor(monitor); hotkeyMonitor = nil }
                    recordingHotkey = nil
                }
                hotkeys.disable(action)
            }
            .frame(width: 18, height: 18)
            .disabled(hotkeys.combo(for: action) == nil)
            .opacity(hotkeys.combo(for: action) == nil ? 0 : 1)
            .accessibilityHidden(hotkeys.combo(for: action) == nil)
        }
    }

    private func hotkeyReset(_ action: ModuleAction) -> some View {
        comboResetButton(isDefault: hotkeys.isDefault(action)) { hotkeys.reset(action) }
    }

    private func comboChip(_ text: String, recording: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(text)
                .font(Theme.font(.callout, weight: .semibold))
                .foregroundStyle(recording ? Theme.editing : Theme.textPrimary)
                .frame(minWidth: 64)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Theme.fieldBg, in: RoundedRectangle(cornerRadius: 5))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .hoverHighlight(5)
    }

    private func comboResetButton(isDefault: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: "arrow.counterclockwise")
                .font(.system(size: 9))
                .foregroundStyle(Theme.textTertiary)
                .frame(width: 14, height: 14)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(t(.resetDefaults))
        .hoverDim()
        .opacity(isDefault ? 0 : 1)
        .allowsHitTesting(!isDefault)
    }

    @ViewBuilder
    private func hotkeyClash(_ action: ModuleAction) -> some View {
        if hotkeys.conflicts.contains(action) {
            Text(t(.hkTaken))
                .font(Theme.font(.micro))
                .foregroundStyle(Theme.accentRed)
                .lineLimit(1)
        }
    }

    /// Recorder: the next keypress with modifiers becomes the combo.
    private func startRecording(_ action: ModuleAction) {
        if let monitor = hotkeyMonitor {
            NSEvent.removeMonitor(monitor)
            hotkeyMonitor = nil
        }
        recordingHotkey = action
        hotkeyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            defer {
                if let monitor = hotkeyMonitor {
                    NSEvent.removeMonitor(monitor)
                    hotkeyMonitor = nil
                }
                recordingHotkey = nil
            }
            if event.keyCode == UInt16(kVK_Escape) {
                return nil // cancel recording
            }
            if let combo = HotkeyManager.Combo(event: event) {
                hotkeys.setCombo(combo, for: action)
                return nil
            }
            return nil
        }
    }

    private var soundsSettings: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 12) {
                Text(t(.muteAllLabel))
                    .font(Theme.font(.body))
                    .foregroundStyle(Theme.textPrimary)
                Spacer(minLength: 12)
                Theme.MiniSwitch(isOn: $appSoundsOn)
            }
            SettingsNote(text: t(.muteAllNote))
                .padding(.trailing, SettingsNoteLayout.controlReserve)
        }
    }

    // MARK: - Time presets

    private var presetsEditor: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(t(.presetsLabel))
                    .font(Theme.font(.body))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                Theme.MiniSwitch(isOn: $showPresetsRow)
            }
            HStack(spacing: 6) {
                NumericField(value: $newPresetMinutes, range: 1...999)
                Button {
                    addPreset(newPresetMinutes)
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(Theme.textSecondary)
                        .frame(width: 22, height: 22)
                        .overlay(RoundedRectangle(cornerRadius: 4).stroke(Theme.divider, lineWidth: 1))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help(t(.presetsLabel))
                .hoverHighlight(4)
                Spacer()
            }
            // chips wrap onto new lines — digits never get squeezed
            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: 56), spacing: 6, alignment: .leading)],
                alignment: .leading, spacing: 6
            ) {
                ForEach(presets, id: \.self) { minutes in
                    Button {
                        removePreset(minutes)
                    } label: {
                        HStack(spacing: 4) {
                            Text("\(minutes)")
                                .font(Theme.font(.callout, weight: .semibold))
                                .foregroundStyle(Theme.textSecondary)
                                .lineLimit(1)
                                .fixedSize()
                            Image(systemName: "xmark")
                                .font(.system(size: 7, weight: .bold))
                                .foregroundStyle(Theme.textTertiary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 5)
                        .overlay(RoundedRectangle(cornerRadius: 4).stroke(Theme.divider, lineWidth: 1))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .hoverHighlight(4)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var cyclesEditor: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(t(.cycleTemplatesLabel))
                    .font(Theme.font(.body))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                Theme.MiniSwitch(isOn: $showCyclesRow)
            }
            HStack(spacing: 6) {
                Text(t(.workLabel))
                    .font(Theme.font(.micro))
                    .foregroundStyle(Theme.textTertiary)
                NumericField(value: $newCycleWork, range: 1...180)
                Text(t(.restLabel))
                    .font(Theme.font(.micro))
                    .foregroundStyle(Theme.textTertiary)
                NumericField(value: $newCycleRest, range: 0...60)
                Text("×")
                    .font(Theme.font(.micro))
                    .foregroundStyle(Theme.textTertiary)
                NumericField(value: $newCycleRounds, range: 1...12)
                Button {
                    addCycleTemplate()
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(Theme.textSecondary)
                        .frame(width: 22, height: 22)
                        .overlay(RoundedRectangle(cornerRadius: 4).stroke(Theme.divider, lineWidth: 1))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help(t(.restLabel))
                .hoverHighlight(4)
            }
            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: 84), spacing: 6, alignment: .leading)],
                alignment: .leading, spacing: 6
            ) {
                ForEach(Array(cycleTemplates.enumerated()), id: \.offset) { index, template in
                    Button {
                        removeCycleTemplate(at: index)
                    } label: {
                        HStack(spacing: 4) {
                            Text("\(template.work)/\(template.rest)×\(template.rounds)")
                                .font(Theme.font(.callout, weight: .semibold))
                                .foregroundStyle(Theme.textSecondary)
                                .lineLimit(1)
                                .fixedSize()
                            Image(systemName: "xmark")
                                .font(.system(size: 7, weight: .bold))
                                .foregroundStyle(Theme.textTertiary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 5)
                        .overlay(RoundedRectangle(cornerRadius: 4).stroke(Theme.divider, lineWidth: 1))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .hoverHighlight(4)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func addCycleTemplate() {
        guard cycleTemplates.count < 6 else { return }
        var list = cycleTemplates
        list.append((newCycleWork, newCycleRest, newCycleRounds))
        // ascending by work duration — the usual sort for such presets
        list.sort { ($0.work, $0.rest, $0.rounds) < ($1.work, $1.rest, $1.rounds) }
        cycleTemplatesRaw = list.map { "\($0.work)/\($0.rest)x\($0.rounds)" }.joined(separator: ",")
    }

    private func removeCycleTemplate(at index: Int) {
        var list = cycleTemplates
        guard list.indices.contains(index) else { return }
        list.remove(at: index)
        cycleTemplatesRaw = list.map { "\($0.work)/\($0.rest)x\($0.rounds)" }.joined(separator: ",")
    }

    private func removePreset(_ minutes: Int) {
        presetsRaw = presets.filter { $0 != minutes }
            .map(String.init).joined(separator: ",")
    }

    private func addPreset(_ minutes: Int) {
        guard presets.count < 8 else { return }
        presetsRaw = Array(Set(presets + [minutes])).sorted()
            .map(String.init).joined(separator: ",")
    }

    // MARK: - Updates

    /// SPEC: docs/spec.md — "Updates (settings window)".
    private var updatesSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            updateControls
            VStack(alignment: .leading, spacing: 10) {
                settingsSectionHeader(t(.aboutTabNews))
                DocView(text: t(.docNews))
                FooterLink(url: "https://github.com/antonyshakirov/hop/releases",
                           label: t(.newsAllReleases))
            }
        }
    }

    private var updateControls: some View {
        SettingsCard(spacing: 12) {
            HStack {
                Text(t(.autoUpdateLabel))
                    .font(Theme.font(.body))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                Theme.MiniSwitch(isOn: $autoUpdateOn)
            }
            // version next to the update button: it is clear WHAT you are updating
            HStack(spacing: 8) {
                Button {
                    Task { await model.updater.check(manual: true) }
                } label: {
                    Text(t(.checkUpdates))
                        .font(Theme.font(.caption))
                        .foregroundStyle(Theme.textSecondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .overlay(RoundedRectangle(cornerRadius: 5).stroke(Theme.divider, lineWidth: 1))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help(t(.checkUpdates))
                .hoverHighlight(5)
                Text("\(t(.versionLabel)) \(model.updater.currentVersion)")
                    .font(Theme.font(.caption))
                    .foregroundStyle(Theme.textSecondary)
                Spacer()
                Text(updateStatusText).help(updateStatusText)
                    .font(Theme.font(.micro))
                    .foregroundStyle(Theme.textTertiary)
                    .lineLimit(1)
            }
        }
    }

    private var updateStatusText: String {
        switch model.updater.status {
        case .idle: return ""
        case .checking: return "…"
        case .upToDate: return t(.upToDate)
        case .downloading: return t(.updDownloading)
        case .installing: return t(.updInstalling)
        case .failed: return t(.updFailed)
        case .deferred: return t(.updDeferred)
        }
    }


    // MARK: - System highlight thresholds

    private var thresholdsSection: some View {
        VStack(spacing: 12) {

            HStack {
                CoolingSettingsLink(title: t(.coolingTitle), action: { model.openCoolingWindow?() })
                    .fixedSize()
                Spacer()
                Theme.MiniSwitch(isOn: $monitorCoolingVisible)
            }

            HStack {
                Text(t(.monitorColorLabel))
                    .font(Theme.font(.body))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                Theme.MiniSwitch(isOn: $monitorColorful)
            }
            HStack {
                Text(t(.monitorDetailedLabel))
                    .font(Theme.font(.body))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                Theme.MiniSwitch(isOn: $monitorDetailed)
            }
            HStack {
                Text(t(.monitorWindowLabel))
                    .font(Theme.font(.body))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                // one hour is the ceiling: the buffer holds 61 minutes, memory cost is trivial
                ForEach([5, 10, 30, 60], id: \.self) { minutes in
                    settingChip(
                        minutes == 60 ? "1\(t(.unitHour))" : "\(minutes)\(t(.unitMin))",
                        active: monitorWindowMin == minutes
                    ) {
                        monitorWindowMin = minutes
                    }
                }
                .onAppear {
                    // migration from the old 1-minute option
                    if monitorWindowMin == 1 { monitorWindowMin = 5 }
                }
            }
            HStack {
                Text(t(.redAlertLabel))
                    .font(Theme.font(.body))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                Theme.MiniSwitch(isOn: $menuBarRedAlert)
            }
            if menuBarRedAlert {
                // opt-in: macOS already shows the charge and warns about it
                HStack {
                    Text(t(.redAlertBatteryLabel))
                        .font(Theme.font(.body))
                        .foregroundStyle(Theme.textSecondary)
                    Spacer()
                    Theme.MiniSwitch(isOn: $menuBarRedAlertBattery)
                }
                .padding(.leading, 12)
            }

            HStack {
                Text(t(.tempUnitLabel))
                    .font(Theme.font(.body))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                unitChip("auto", label: t(.languageAuto))
                unitChip("c", label: "°C")
                unitChip("f", label: "°F")
            }
            HStack {
                Text(t(.diskSpaceLabel))
                    .font(Theme.font(.body))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                SettingChip(t(.legendMemShare), active: diskDisplay == .used) { diskDisplay = .used }
                SettingChip(t(.statFree), active: diskDisplay == .free) { diskDisplay = .free }
            }

            // free input, digits only; red is always stricter than yellow
            HStack {
                SettingsNote(text: t(.thGeneralNote))
                Spacer()
            }
            .padding(.top, 2)
            ThresholdRow(label: t(.thLoad), yellow: $loadYellow, red: $loadRed, maxValue: 100)
            ThresholdRow(label: t(.thGpu), yellow: $gpuYellow, red: $gpuRed, maxValue: 100)
            ThresholdRow(label: t(.thDisk), yellow: $diskYellow, red: $diskRed, maxValue: 100)
            VStack(alignment: .leading, spacing: 6) {
                // battery is inverted: lower = worse, hence red < yellow
                ThresholdRow(label: t(.thBatt), yellow: $battYellow, red: $battRed,
                             maxValue: 100, inverted: true)
                SettingsNote(text: t(.thBattNote))
            }

            VStack(alignment: .leading, spacing: 6) {
                // memory is the one row with TWO signals: macOS's pressure
                // verdict always applies, and this threshold catches what that
                // verdict is blind to — memory quietly parked on disk
                ThresholdRow(label: t(.thSwap), yellow: $swapYellow, red: $swapRed,
                             maxValue: 100)
                SettingsNote(text: t(.memPressureNote))
            }

            // temperature has no threshold row on purpose: its color comes from
            // macOS's own verdict, and the caption says so
            HStack {
                SettingsNote(text: t(.thermalNote))
                Spacer()
            }

            HStack {
                Spacer()
                Button {
                    loadYellow = Thresholds.loadYellowDefault
                    loadRed = Thresholds.loadRedDefault
                    gpuYellow = Thresholds.gpuYellowDefault
                    gpuRed = Thresholds.gpuRedDefault
                    diskYellow = Thresholds.diskYellowDefault
                    diskRed = Thresholds.diskRedDefault
                    battYellow = Thresholds.battYellowDefault
                    battRed = Thresholds.battRedDefault
                    swapYellow = Thresholds.swapYellowDefault
                    swapRed = Thresholds.swapRedDefault
                } label: {
                    Text(t(.resetThresholds))
                        .font(Theme.font(.caption))
                        .foregroundStyle(Theme.textSecondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .overlay(
                            RoundedRectangle(cornerRadius: 5)
                                .stroke(Theme.divider, lineWidth: 1)
                        )
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help(t(.resetThresholds))
                .hoverHighlight(5)
            }
        }
    }

    // MARK: - About

    /// SPEC: docs/spec.md — "The handbook page (settings window)".
    @State private var guideQuery = ""

    /// A section shows while the query is empty or matches its title or body,
    /// case- and diacritic-insensitively — the handbook exists in many
    /// languages and a search that demands exact accents is a search that fails.
    private func guideShows(_ body: String, title: String?) -> Bool {
        let query = guideQuery.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return true }
        if body.range(of: query, options: [.caseInsensitive, .diacriticInsensitive]) != nil { return true }
        if let title, title.range(of: query, options: [.caseInsensitive, .diacriticInsensitive]) != nil { return true }
        return false
    }

    /// How many sections the query keeps, for the empty state.
    private var guideMatches: Int {
        var count = 0
        if guideShows(t(.docGeneral), title: nil) { count += 1 }
        for entry in ModuleCatalog.modules {
            let how = ModulePresentation.howKeys(entry.id)
            if !how.isEmpty, guideShows(how.map { t($0) }.joined(separator: "\n\n"), title: moduleTitle(entry.id)) { count += 1 }
        }
        if guideShows(t(.docAppsFull), title: t(.appsLabel)) { count += 1 }
        return count
    }

    private var guidePage: some View {
        VStack(alignment: .leading, spacing: 22) {
            // The handbook is a wall of text by design — every module's full
            // instructions — so it is unfindable without a query. The field
            // filters sections rather than lines: a section either answers
            // the query whole or steps out of the way.
            HStack(spacing: 7) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.textTertiary)
                TextField(t(.guideSearchPlaceholder), text: $guideQuery)
                    .textFieldStyle(.plain)
                    .font(Theme.font(.body))
                    .foregroundStyle(Theme.textPrimary)
                if !guideQuery.isEmpty {
                    Button {
                        guideQuery = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 11))
                            .foregroundStyle(Theme.textTertiary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(Theme.fieldBg, in: RoundedRectangle(cornerRadius: 8))

            if !guideQuery.isEmpty && guideMatches == 0 {
                Text(t(.guideSearchEmpty))
                    .font(Theme.font(.callout))
                    .foregroundStyle(Theme.textTertiary)
            }

            if guideShows(t(.docGeneral), title: nil) {
                DocView(text: t(.docGeneral))
            }
            ForEach(ModuleCatalog.modules, id: \.id) { entry in
                let how = ModulePresentation.howKeys(entry.id)
                if !how.isEmpty {
                    let body = how.map { t($0) }.joined(separator: "\n\n")
                    if guideShows(body, title: moduleTitle(entry.id)) {
                        VStack(alignment: .leading, spacing: 12) {
                            Rectangle().fill(Theme.divider).frame(height: 1)
                            settingsSectionHeader(moduleTitle(entry.id))
                            DocView(text: body)
                                .padding(.top, 2)
                        }
                    }
                }
            }
            if guideShows(t(.docAppsFull), title: t(.appsLabel)) {
            VStack(alignment: .leading, spacing: 12) {
                Rectangle().fill(Theme.divider).frame(height: 1)
                settingsSectionHeader(t(.appsLabel))
                DocView(text: t(.docAppsFull))
            }
            }
            Link(destination: URL(string: guideURL())!) {
                HStack(spacing: 5) {
                    Text(t(.guideLink))
                    Image(systemName: "arrow.up.forward")
                        .font(.system(size: 8, weight: .semibold))
                }
                .font(Theme.font(.caption))
                .foregroundStyle(Theme.textTertiary)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .hoverDim()
        }
    }

    /// SPEC: docs/spec.md — "The about page (settings window)".
    private var aboutPage: some View {
        VStack(alignment: .leading, spacing: 18) {
            donateCard
            ShareHopCard(lang: lang)
            supportCard
            socialCard

            VStack(alignment: .leading, spacing: 10) {
                settingsSectionHeader(t(.aboutHowTitle))
                DocView(text: t(.aboutHowBody))
            }

            Rectangle().fill(Theme.divider).frame(height: 1)

            aboutFooterLinks
        }
    }

    private var supportCard: some View {
        SettingsCard(spacing: 6) {
            Text(t(.aboutSupport))
                .font(Theme.font(.body, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)
            HStack(spacing: 6) {
                FooterLink(url: "mailto:support@hop.tools", label: "support@hop.tools")
                Text("·")
                    .foregroundStyle(Theme.textSecondary)
                FooterLink(url: "https://t.me/HopSupportBot", label: "telegram-\(t(.supportBotWord))")
            }
            .font(Theme.font(.callout))
        }
    }

    /// SPEC: docs/spec.md — "The about page", Hop's Instagram and X; none in Russian.
    @ViewBuilder private var socialCard: some View {
        let social = HopSocial.links(forLanguage: lang.rawValue)
        if !social.isEmpty {
            SettingsCard(spacing: 8) {
                Text(t(.aboutSocial))
                    .font(Theme.font(.body, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                HStack(spacing: 18) {
                    ForEach(social, id: \.url) { link in
                        if let url = URL(string: link.url) {
                            Link(destination: url) {
                                HStack(spacing: 7) {
                                    SocialGlyph(label: link.label)
                                    Text(link.label)
                                        .font(Theme.font(.callout))
                                        .foregroundStyle(Theme.textSecondary)
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .hoverDim()
                            .handCursor()
                        }
                    }
                }
            }
        }
    }

    private var aboutFooterLinks: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: "chevron.left.forwardslash.chevron.right")
                    .font(.system(size: 10))
                    .foregroundStyle(Theme.textTertiary)
                Text("open source · \(t(.versionLabel)) \(model.updater.currentVersion) ·")
                    .foregroundStyle(Theme.textSecondary)
                FooterLink(url: "https://github.com/antonyshakirov/hop", label: "GitHub")
            }
            HStack(spacing: 6) {
                FooterLink(url: lang == .ru
                    ? "https://antonshakirov.com"
                    : "https://antonshakirov.com/en",
                    label: t(.aboutFooter))
                Text("·")
                    .foregroundStyle(Theme.textSecondary)
                FooterLink(url: productPageURL, label: t(.aboutProductPage))
            }
        }
        .font(Theme.font(.callout))
    }

    /// The donation card, FIRST on the general page so the module list cannot
    /// push it below the fold. The only donation surface in the product: the
    /// landing and the READMEs deliberately have none, and no perks are promised
    /// anywhere.
    private var donateCard: some View {
        // The WHOLE card is one button to the donation link, with the house
        // whole-row hover (background lift + pointing-hand cursor) and an
        // external-page glyph on the right. Russian routes to the ru card,
        // every other locale to the neutral one, the same rule the localized
        // READMEs follow.
        Button {
            if let link = URL(string: DonationBanner.pageURL(russian: lang == .ru)) { NSWorkspace.shared.open(link) }
        } label: {
            // Top-aligned so the external-page glyph rides the TITLE row
            // (top-right), not the card's vertical centre.
            HStack(alignment: .top, spacing: 10) {
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        // leading donation glyph — the house health-heart
                        // red, tuned for both themes
                        Image(systemName: "heart.fill")
                            .font(.system(size: 11))
                            .foregroundStyle(Theme.iconHealth)
                        Text(t(.donateTitle))
                            .font(Theme.font(.title, weight: .semibold))
                            // Slight negative tracking: the semibold mono
                            // space reads wide at 13pt, so the word gap in
                            // titles like "support hop" looked like more
                            // than one space. -0.5pt closes it just enough;
                            // too mild to cramp CJK/Thai (checked in both
                            // themes across the wide scripts).
                            .tracking(-0.5)
                            .foregroundStyle(Theme.textPrimary)
                    }
                    Text(t(.donateBody))
                        .font(Theme.font(.callout))
                        .foregroundStyle(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                // external-page hint, aligned with the title row
                Image(systemName: "arrow.up.forward.app")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textTertiary)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(t(.donateBody))
        .background(Theme.chipBg, in: RoundedRectangle(cornerRadius: 8))
        .hoverHighlight(8)
        .padding(.top, 4)
    }

    /// Chip sized like the "timer size" one — for paired toggle settings.
    private func bigToggleChip(_ label: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(Theme.font(.caption))
                .foregroundStyle(active ? Theme.textPrimary : Theme.textTertiary)
                .padding(.horizontal, 9)
                .frame(height: 28)
                .background(
                    active ? Theme.chipBg : .clear,
                    in: RoundedRectangle(cornerRadius: 5)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 5)
                        .stroke(active ? Theme.controlStroke : Theme.divider, lineWidth: 1)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .hoverDim()
    }

    private func styleChip(_ label: String, compact: Bool) -> some View {
        let active = timerCompact == compact
        return Button {
            timerCompact = compact
        } label: {
            Text(label)
                .font(Theme.font(.caption))
                .foregroundStyle(active ? Theme.textPrimary : Theme.textTertiary)
                .padding(.horizontal, 9)
                .frame(height: 28)
                .background(
                    active ? Theme.chipBg : .clear,
                    in: RoundedRectangle(cornerRadius: 5)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 5)
                        .stroke(active ? Theme.controlStroke : Theme.divider, lineWidth: 1)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Mini display-format card: a live sample inside, the label as a tooltip.
    private func displayStyleCard(_ raw: String, _ label: String) -> some View {
        SettingChip(active: displayStyle == raw, action: { displayStyle = raw }) {
            Group {
                // visual digit height roughly equal across all three samples
                switch raw {
                case "text":
                    Text("12:34")
                        .font(Theme.mono(17, weight: .semibold))
                        .monospacedDigit()
                case "units":
                    Text("12\(t(.unitMin)) 34\(t(.unitSec))")
                        .font(Theme.mono(17, weight: .semibold))
                        .monospacedDigit()
                default:
                    DotMatrixDisplay(text: "12:34", dimCount: 0, blinkOff: false, cell: 2.0)
                }
            }
            .frame(height: 18)
        }
        .help(label)
    }

    /// Theme — three icons: auto (half circle), moon, sun.
    private func themeIcon(_ raw: String, _ symbol: String, _ label: String) -> some View {
        SettingChip(active: themeRaw == raw, action: {
            themeRaw = raw
            model.refreshTheme?()
        }) {
            Image(systemName: symbol)
                .font(.system(size: 13, weight: .medium))
                .frame(minWidth: 15)
        }
        .help(label)
    }

    private func unitChip(_ raw: String, label: String) -> some View {
        SettingChip(label, active: tempUnitRaw == raw) { tempUnitRaw = raw }
    }

    /// Language picker: native dropdown menu, no background plate;
    /// the arrow stays on the right and never moves.
    private var languageDropdown: some View {
        LanguagePicker(selection: $languageRaw)
    }

    private func appIconChip(dark: Bool) -> some View {
        let active = (appIconStyle == "dark") == dark
        return Button {
            appIconStyle = dark ? "dark" : "light"
            AppIcon.apply()
        } label: {
            // the two REAL icons as the choices — clearer than words
            Image(nsImage: AppIcon.preview(dark: dark))
                .padding(3)
                .overlay(
                    RoundedRectangle(cornerRadius: 9)
                        .stroke(active ? Theme.textPrimary : Theme.divider, lineWidth: active ? 1.5 : 1)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .hoverDim()
    }

    private func alertModeButton(_ mode: AlertMode) -> some View {
        SettingChip(active: alertModeRaw == mode.rawValue, action: {
            alertModeRaw = mode.rawValue
            if mode == .soundAndBanner {
                Alerts.requestPermissionIfPossible()
            }
        }) {
            Image(systemName: mode.icon)
                .font(.system(size: 13))
                .frame(minWidth: 15)
        }
    }

    private func setLaunchAtLogin(_ on: Bool) {
        Task {
            // failed — show the actual state
            if let actual = await LaunchAtLogin.shared.set(on), actual != on { launchAtLogin = actual }
        }
    }

}

/// The two marks, drawn rather than shipped: no brand glyph is in SF Symbols.
private struct SocialGlyph: View {
    let label: String

    var body: some View {
        if label == "Instagram" {
            ZStack {
                RoundedRectangle(cornerRadius: 4.5).stroke(lineWidth: 1.5)
                Circle().stroke(lineWidth: 1.5).frame(width: 6.5, height: 6.5)
                Circle().frame(width: 2, height: 2).offset(x: 3.8, y: -3.8)
            }
            .frame(width: 15, height: 15)
            .foregroundStyle(Theme.textSecondary)
        } else {
            Text("𝕏")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Theme.textSecondary)
                .frame(width: 15, height: 15)
        }
    }
}
