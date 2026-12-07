import Combine
import Foundation
import CoreGraphics
import HopCore
import HopPluginAPI
import HopToolKit

@MainActor
final class AppModel: ObservableObject {
    /// For emergency cleanup of awake on app exit.
    static var sharedKeepAwake: KeepAwakeController?
    /// The live model, for the code that has no reference to it: the module
    /// activation sync reaches for it when a module is switched on or off.
    static var sharedModel: AppModel?

    let engine = TimerEngine()
    lazy var plugins = PluginManager(engine: engine,
        directory: FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(Bundle.storageIdentifier).appendingPathComponent("Plugins", isDirectory: true),
        transport: PluginRuntimeClient(), system: { [weak self] in
            guard let self, ModuleActivation.isOn("system") else { return .object(["cpu": .null, "memory": .null]) }
            let sample = self.stats.sample
            let cpu = sample.cpuLoad.flatMap { $0.isFinite && (0...1).contains($0) ? $0 : nil }
            var memory: Double?
            if let used = sample.memUsed, let total = sample.memTotal, total > 0 {
                let fraction = used / total
                if fraction.isFinite && (0...1).contains(fraction) { memory = fraction }
            }
            return .object(["cpu": cpu.map(PluginValue.number) ?? .null, "memory": memory.map(PluginValue.number) ?? .null])
        }, changed: { [weak self] themeChanged in
            guard let self else { return }
            if themeChanged { self.themeVersion += 1; self.refreshTheme?() }
            self.objectWillChange.send()
        })
    let keepAwake: KeepAwakeController
    let stats: SystemStatsController
    let clipboard: ClipboardController
    let updater = UpdateChecker()
    let converter = FileConverter()
    let speedTest: SpeedTestController
    let torrent = TorrentController()
    let tracker: TrackerController
    let todos: TodosController
    let soundStatus: SoundMuteStatus
    let sound: SoundController
    let soundCallMix: SoundCallMixController
    let soundMixer: SoundMixerController
    let soundInput: SoundInputCoordinator
    /// Modules that PRODUCE clipboard entries; they take the clipboard
    /// controller, so they are built in `init` after it exists.
    let colorPicker: ColorPickerController
    let screenText: ScreenTextController
    let networkFilter = NetworkFilterController()
    let shot = CaptureController()
    let annotate = ScreenAnnotateController()
    let prompter = PrompterController()
    /// Built for the live model only: a preview's second tap would draw twice.
    let holdDraw: HoldDrawController?
    let archive = ArchiveController()
    let keyboardLock = KeyboardLockController()
    let vpn: VPNController
    let uninstall = UninstallController()
    let appShelves: AppShelvesController

    /// The unified tool registry: every module of the panel is registered
    /// here as a tool, so the app has ONE place that knows which modules
    /// exist, which are on, and which are busy. Additive: the model still
    /// owns the controllers, and the tools wrap them.
    let toolHost = ToolHost()
    /// Whether the registration has finished. Until it has, the registry
    /// knows nothing and must not be read as "no tools are busy".
    private(set) var toolHostReady = false
    /// The registry's own answer, mirrored: the registry is an actor and
    /// `hasActiveUpdateWork` is read synchronously.
    private var toolUpdateWork = false

    var hasActiveUpdateWork: Bool {
        let timerBusy = engine.state != .idle && engine.state != .finished
        let archiveBusy = archive.operationsInFlight > 0
        let captureBusy: Bool
        switch shot.state { case .framing, .counting: captureBusy = true; default: captureBusy = false }
        let uninstallBusy = uninstall.state == .scanning || uninstall.state == .working
        return timerBusy || (keepAwake.isActive && keepAwake.until != nil) || tracker.isTracking || converter.busy || archiveBusy
            || speedTest.isRunning || screenText.isBusy || captureBusy || annotate.isUp || keyboardLock.isLocked
            || uninstallBusy || torrent.busyForUpdate || CoolingController.shared.blocksUpdates
            || sound.checking || sound.requestingAccess || sound.playing || sound.hasRecording
            || soundCallMix.running || soundCallMix.starting || soundCallMix.requestingMicrophone
            || (soundMixer.running && soundMixer.apps.contains { $0.sourceRunning })
            || toolUpdateWork
    }

    /// Last time the user actively touched Hop. The updater installs a found
    /// release only after a long enough quiet gap (see UpdateInstallPolicy),
    /// so we stamp it on panel opens, hotkeys, window opens and conversions.
    let activity = ActivityTracker()

    /// Whether the panel popover is showing right now (wired by StatusItemController).
    /// The updater treats an open panel as active use and won't relaunch under it.
    var isPanelOpen: (() -> Bool)?

    /// SPEC: docs/spec.md - "What a running clock costs".
    let barChanged = PassthroughSubject<Void, Never>()
    private var redraw = PanelRedraw()
    private var lastClockSignature: TimerEngine.Signature?

    /// Incremented on every theme change: .id(themeVersion) recreates views
    /// that SwiftUI would otherwise not redraw (their inputs did not change).
    @Published var themeVersion = 0

    /// Desired content height of the converter window (from the view's PreferenceKey).
    @Published var converterContentHeight: CGFloat = 0

    /// Desired content height of the archive window — it opens as tall as the
    /// drop plate and grows only when there are jobs to show.
    @Published var archiveContentHeight: CGFloat = 0
    @Published var uninstallContentHeight: CGFloat = 0

    /// Desired content height of the recognition window — the plate alone until
    /// a result exists, then room for the text as well.
    @Published var screenTextContentHeight: CGFloat = 0

    /// Request to open a specific screen (from the right-click menu).
    @Published var openTab: PanelView.InitialScreen?
    /// Close the popover (for "copy and paste").
    var closePanel: (() -> Void)?
    var pasteIntoPreviousApp: (() -> Void)?
    /// Bring the panel back on a module's own terms — the eyedropper closes it
    /// to get out of the way of the loupe and owes the user the result.
    var reopenPanel: ((PanelView.InitialScreen?) -> Void)?
    /// The panel needs the keyboard right now (digit entry into the display).
    /// Everything else is mouse-only: keystrokes belong to the app underneath.
    var panelKeyboardCaptured = false
    /// The tab strip in hosting-view coordinates; mouse-only tab clicks should
    /// leave the key window in the app underneath the popover.
    var panelTabHitRect: CGRect?
    var panelTabButtonRects: [UUID: CGRect] = [:]
    var panelTabGeometryChanged: (() -> Void)?
    /// Ping after panel clicks / edit-state changes: the status item controller
    /// decides whether to hand focus back to the app under the panel.
    var panelFocusChanged: (() -> Void)?
    var panelContentSizeChanged: ((CGSize) -> Void)?
    // SPEC: docs/spec.md — invariant #1, the screen the panel opens on.
    var panelScreenVisibleHeight: CGFloat?
    var panelContentSizeWillChange: ((CGSize) -> Void)?
    /// Open the standalone settings window.
    var openSettingsWindow: (() -> Void)?
    var openSoundWindow: (() -> Void)?
    var openCoolingWindow: (() -> Void)?

    /// Removing and re-adding the module must not revive a previous capture.
    func stopSoundMixers() {
        soundCallMix.close()
        sound.close()
        soundMixer.stop()
    }
    @Published var soundPageRequest: SoundDirection?
    /// Open the standalone converter window.
    var openConverterWindow: (() -> Void)?
    /// Open the standalone archive window — a drop target that survives a drag,
    /// which the panel's popover cannot be.
    var openArchiveWindow: (() -> Void)?
    /// Open the uninstaller window: an app is dropped there, and the window is
    /// the only drop target that survives a drag.
    var openUninstallWindow: (() -> Void)?
    /// Open the prompter's scripts window.
    var openPrompterScriptsWindow: (() -> Void)?
    var openNetworkWindow: (() -> Void)?
    /// Open the recognition window: where a picture is dropped or pasted, and
    /// where the recognized text is shown.
    var openScreenTextWindow: (() -> Void)?
    var openShotEditor: ((CGImage, CaptureRect) -> Void)?
    /// A page the settings window should jump to on its next open, consumed once
    /// by the window itself. The window remembers the page it was left on, so a
    /// caller that needs a particular one has to say which.
    @Published var settingsSectionRequest: String?
    /// Open the torrent add sheet (file selection + destination) for a source.
    /// The sheet fetches the file list itself and shows a "fetching…" state, so
    /// the window appears instantly on a magnet paste. Presented as a window,
    /// like the converter — the popover collapses on any outside click and
    /// cannot host a multi-step choice.
    var openTorrentAddSheet: ((TorrentController.AddSource) -> Void)?
    /// Quit with confirmation if the timer is running or sleep prevention is active.
    var requestQuit: (() -> Void)?
    /// Bring already-open auxiliary windows (converter/settings/about) back
    /// to the front — they sink behind other apps' windows on deactivate.
    var raiseOpenWindows: (() -> Void)?
    /// Instantly apply a theme change to all windows and the popup.
    var refreshTheme: (() -> Void)?

    private var forwarders: [AnyCancellable] = []

    func startQuickInput() {
        soundInput.startQuickInput()
    }

    /// A preview model feeds the onboarding's live module pictures: the same
    /// controllers, with staged data, reading and writing nothing of the user's.
    /// SPEC: docs/spec.md — "Onboarding", the module preview.
    init(preview: Bool = false, soundController: SoundController? = nil,
         mixerController: SoundMixerController? = nil, callController: SoundCallMixController? = nil,
         soundEnabled: (() -> Bool)? = nil) {
        keepAwake = preview ? KeepAwakeController(demo: true) : KeepAwakeController()
        stats = SystemStatsController(demo: preview)
        clipboard = ClipboardController(demo: preview)
        tracker = TrackerController(demo: preview)
        todos = TodosController(demo: preview)
        vpn = VPNController(demo: preview)
        speedTest = preview ? SpeedTestController(demo: true) : SpeedTestController()
        appShelves = AppShelvesController(demo: preview)
        soundStatus = SoundMuteStatus()
        sound = soundController ?? SoundController(enabled: { preview || ModuleActivation.isOn("sound") }, status: soundStatus)
        soundMixer = mixerController ?? SoundMixerController(enabled: { !preview && ModuleActivation.isOn("sound") })
        soundCallMix = callController ?? SoundCallMixController(defaults: preview ? nil : .standard)
        soundInput = SoundInputCoordinator(sound: sound, mixer: soundMixer, call: soundCallMix,
            enabled: soundEnabled ?? { !preview && ModuleActivation.isOn("sound") })
        if preview {
            if soundController == nil { sound.stageDemo() }
            if mixerController == nil { soundMixer.stageDemo() }
        }
        colorPicker = ColorPickerController(clipboard: clipboard)
        screenText = ScreenTextController(clipboard: clipboard)
        holdDraw = preview ? nil : HoldDrawController(
            isFullLayerUp: { [annotate] in annotate.isUp },
            isKeyboardLocked: { [keyboardLock] in keyboardLock.isLocked })
        if preview {
            // Staged rows for the pictures: an empty tracker and an empty list
            // show a heading and nothing else. The sample names are translated
            // like any other string.
            let lang = L10n.current
            let a = L10n.t(.onbSampleTaskA, lang)
            let b = L10n.t(.onbSampleTaskB, lang)
            todos.add(text: a)
            todos.add(text: b)
            let track = tracker.engine.addTask(name: L10n.t(.onbSampleTrackA, lang))
            _ = tracker.engine.addSession(taskID: track, seconds: 42 * 60)
            let second = tracker.engine.addTask(name: L10n.t(.onbSampleTrackB, lang))
            _ = tracker.engine.addSession(taskID: second, seconds: 15 * 60)
            screenText.loadDemo(L10n.t(.onbSampleOcr, lang))
            converter.loadDemo()
            archive.loadDemo()
            torrent.loadDemo()
            keyboardLock.loadDemo()
            uninstall.loadDemo()
            engine.setDuration(25 * 60)
        }
        // a finished recognition brings its window forward: the text has to be
        // visible, not just quietly filed away
        screenText.onResult = { [weak self] in self?.openScreenTextWindow?() }
        shot.onCaptured = { [weak self] image, rect in
            guard let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else { return }
            self?.openShotEditor?(cgImage, rect)
        }
        Self.sharedKeepAwake = keepAwake
        forwarders.append(engine.objectWillChange.sink { [weak self] in
            self?.barChanged.send()
        })
        // objectWillChange fires BEFORE the value moves, so the signature is read
        // a turn later, once the engine actually holds the new state.
        forwarders.append(engine.objectWillChange
            .receive(on: RunLoop.main)
            .sink { [weak self] in self?.clockStateChanged() })
        forwarders.append(keepAwake.objectWillChange.sink { [weak self] in
            self?.panelModuleChanged()
        })
        forwarders.append(soundMixer.objectWillChange.sink { [weak self] in
            self?.panelModuleChanged()
        })
        forwarders.append(soundCallMix.objectWillChange.sink { [weak self] in
            self?.windowModuleChanged()
        })
        forwarders.append(updater.objectWillChange.sink { [weak self] in
            self?.panelModuleChanged()
        })
        forwarders.append(speedTest.objectWillChange.sink { [weak self] in
            self?.panelModuleChanged()
        })
        forwarders.append(torrent.objectWillChange.sink { [weak self] in
            self?.panelModuleChanged()
        })
        forwarders.append(tracker.objectWillChange.sink { [weak self] in
            self?.panelModuleChanged()
        })
        forwarders.append(todos.objectWillChange.sink { [weak self] in
            self?.panelModuleChanged()
        })
        forwarders.append(colorPicker.objectWillChange.sink { [weak self] in
            self?.panelModuleChanged()
        })
        forwarders.append(keyboardLock.objectWillChange.sink { [weak self] in
            self?.panelModuleChanged()
        })
        forwarders.append(converter.objectWillChange.sink { [weak self] in
            self?.windowModuleChanged()
        })
        forwarders.append(shot.objectWillChange.sink { [weak self] in self?.objectWillChange.send() })
        forwarders.append(annotate.objectWillChange.sink { [weak self] in self?.objectWillChange.send() })
        forwarders.append(annotate.$isUp.dropFirst().receive(on: DispatchQueue.main).sink { [weak self] _ in
            self?.holdDraw?.reconcile()
        })
        forwarders.append(keyboardLock.$isLocked.dropFirst().receive(on: DispatchQueue.main).sink { [weak self] _ in
            self?.holdDraw?.reconcile()
        })
        forwarders.append(screenText.objectWillChange.sink { [weak self] in
            self?.windowModuleChanged()
        })
        forwarders.append(archive.objectWillChange.sink { [weak self] in
            self?.windowModuleChanged()
        })
        forwarders.append(archive.helper.objectWillChange.sink { [weak self] in
            self?.windowModuleChanged()
        })
        // a conversion starting or finishing counts as active use ("copy-paste"):
        // dropFirst skips the value the subscription replays at init, so launch
        // itself doesn't look like an interaction
        forwarders.append(converter.$busy.dropFirst().sink { [weak self] _ in
            self?.activity.note()
        })
        engine.onFinish = { [weak self] in
            MediaPauser.pauseIfEnabled() // silence first, then our alert
            // the finish sound plays EXACTLY ONCE — no repeat timer. The blink
            // (bell + digits) carries the "still finished" cue until the panel
            // is opened (acknowledged), reset, or a new start.
            Alerts.fire(mode: AlertMode.current)
            self?.plugins.timerFinished()
        }
        engine.onPhaseChange = { nextIsWork in
            let lang = L10n.current
            Alerts.fire(
                mode: AlertMode.current,
                title: L10n.t(nextIsWork ? .workLabel : .restLabel, lang)
            )
        }
        Self.sharedModel = self
        registerTools()
    }

    /// Registers every module of the panel as a tool and switches on the ones
    /// the user has on. The registry is an actor, so this is the one async
    /// corner of the model's launch: it settles on its own, and the model
    /// keeps working exactly as it did before the tools existed.
    private func registerTools() {
        let providers: [any ToolProvider] = [
            TimerToolProvider(engine: engine),
            TodosToolProvider(controller: todos),
            TrackerToolProvider(controller: tracker),
            PrompterToolProvider(controller: prompter),
            ConvertToolProvider(converter: converter),
            SecretToolProvider(),
        ] + AppToolModules.passive.map { PassiveToolProvider(moduleID: $0) }

        Task { [weak self] in
            guard let self else { return }
            do {
                for provider in providers {
                    try await toolHost.register(provider)
                }
                // The modules that are on at launch are the tools that run.
                for module in ModuleCatalog.allIDs where ModuleActivation.isOn(module) {
                    try await toolHost.enableTool(ToolID.forModule(module))
                }
            } catch {
                print("Tool registration failed: \(error)")
            }
            toolUpdateWork = await toolHost.registry.hasActiveUpdateWork
            toolHostReady = true
        }
    }

    /// Switches the registry's tools on and off to match the modules the
    /// user has switched on and off. Called when the activation changes.
    func syncToolsWithActivation() async {
        guard toolHostReady else { return }
        for module in ModuleCatalog.allIDs {
            let id = ToolID.forModule(module)
            do {
                if ModuleActivation.isOn(module) {
                    try await toolHost.enableTool(id)
                } else {
                    try await toolHost.disableTool(id)
                }
            } catch {
                // A tool that cannot be switched is not a reason to stop the
                // others: the panel's own state stays the truth.
            }
        }
        toolUpdateWork = await toolHost.registry.hasActiveUpdateWork
    }

    private func panelModuleChanged() {
        barChanged.send()
        if redraw.ticks() { objectWillChange.send() }
    }

    private func windowModuleChanged() {
        barChanged.send()
        objectWillChange.send()
    }

    /// SPEC: docs/spec.md — "What a running clock costs".
    private func clockStateChanged() {
        let now = engine.signature
        guard now != lastClockSignature else { return }
        lastClockSignature = now
        if redraw.ticks() { objectWillChange.send() }
    }

    func setPanelVisible(_ visible: Bool, surface: String) {
        if redraw.setVisible(visible, surface: surface) { objectWillChange.send() }
    }
}
