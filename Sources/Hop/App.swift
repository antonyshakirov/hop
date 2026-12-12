import AppKit
import Combine
import SwiftUI
import HopCore
import HopPluginAPI
import OSLog

/// What asked Hop to quit, for the line `applicationShouldTerminate` logs.
@MainActor
enum QuitCause {
    static var current = "not from Hop"
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private static let launchLog = Logger(subsystem: "com.antonshakirov.hop", category: "Launch")
    // lazy: model initialization must not run before the crash-loop check —
    // in safe mode the model (and everything that could crash) is never created at all
    lazy var model = AppModel()
    private let reminders = ReminderScheduler()
    /// Command and state files an outside agent reads and writes.
    private var agent: AgentBridge?
    /// Picks up to-do edits made outside the app, so a task an agent appends to
    /// todos.json shows up instead of being overwritten by the next save.
    private var todosWatcher: FileWatcher?
    /// Drives reminder firing independently of the notification centre, so a
    /// reminder still lands with banners switched off. 15s with a wide tolerance:
    /// the comparison is two dates, and the banner itself is second-accurate.
    private var reminderTicker: Timer?
    private var safeStatusItem: NSStatusItem?
    private var safeUpdater: UpdateChecker?
    private var safeStatusSink: AnyCancellable?
    private var statusController: StatusItemController?
    private var onboardingWindow: NSWindow?
    private var settingsWindow: NSWindow?
    private var palette: CommandPaletteController?
    private var paletteKeyMonitor: Any?
    private var converterWindow: ConverterWindow?
    private let shotWindows = ShotEditorWindows()
    private var archiveWindow: ConverterWindow?
    private var uninstallWindow: NSWindow?
    private var prompterScriptsWindow: NSWindow?
    private var prompterScriptsModel: PrompterScriptsModel?
    private var prompterWindow: PrompterWindowController?
    private var prompterMenuBarItems: PrompterMenuBarItems?
    private var prompterActivationObserver: NSObjectProtocol?
    private var networkWindow: NSWindow?
    private var soundWindow: NSWindow?
    private var clipboardPicker: ClipboardPickerWindow?
    private var coolingWindow: CoolingWindow?
    private var soundContentHeight: CGFloat = 0
    private var soundExpectedHeight: CGFloat = 320
    private var soundUserResized = false
    private var soundNeedsCenter = true
    private var soundActivationObserver: NSObjectProtocol?
    private var uninstallUserResized = false
    private var uninstallExpectedHeight: CGFloat = 0
    private var uninstallHeightSink: AnyCancellable?
    private var finderArchiveWindows: [UUID: FinderArchiveProgressWindowController] = [:]
    private var screenTextWindow: ConverterWindow?
    /// Taken off the screen for the crosshair, to come back when the frame is read.
    private var screenTextWindowAside = false
    private var torrentAddWindow: NSWindow?
    private var quitWindow: NSWindow?
    private var converterUserResized = false
    /// Content height we set on the window ourselves; a resize to any other
    /// height is a user action. A temporary flag cannot do this job: didResize
    /// arrives asynchronously (queue .main + Task), by which time the flag is
    /// already reset and auto-fit stays off for good.
    private var converterExpectedHeight: CGFloat = -1
    private var contentHeightSink: AnyCancellable?
    private var archiveHeightSink: AnyCancellable?
    private var archiveUserResized = false
    private var archiveExpectedHeight: CGFloat = -1
    private var screenTextHeightSink: AnyCancellable?
    private var screenTextUserResized = false
    private var screenTextExpectedHeight: CGFloat = -1
    private var converterPasteMonitor: Any?
    private var dockWindowSink: Any?

    // MARK: - Dock presence

    /// The windows that earn Hop a Dock icon while they are open. The panel is
    /// deliberately absent: it hangs off the status item and closes on any
    /// outside click, so it is part of the menu bar rather than a window
    /// someone would look for in the Dock. The quit confirmation is absent for
    /// the same reason — it lives for a second and answers one question.
    private var dockWindows: [NSWindow] {
        var list = [settingsWindow, torrentAddWindow, converterWindow,
                    archiveWindow, uninstallWindow, screenTextWindow, prompterScriptsWindow,
                    networkWindow, soundWindow, coolingWindow, onboardingWindow].compactMap { $0 }
        list.append(contentsOf: finderArchiveWindows.values.map(\.window))
        list.append(contentsOf: shotWindows.windows)
        return list
    }

    private var wantsDockIcon: Bool {
        UserDefaults.standard.object(forKey: SettingsKey.showWindowsInDock) as? Bool ?? true
    }

    /// Hop is a menu-bar app with no Dock icon, which is right until it opens a
    /// window of its own. A window that cannot be reached from the Dock has to
    /// be found through the panel every time, and the panel is the whole app
    /// when all the user wanted was the converter.
    ///
    /// Called BEFORE the window is ordered in: switching policy after it is on
    /// screen makes the app blink out of focus and the window drop behind
    /// whatever was in front.
    private func enterDockMode() {
        guard !Snapshot.active, wantsDockIcon,
              NSApp.activationPolicy() != .regular else { return }
        NSApp.setActivationPolicy(.regular)
    }

    /// Back to a plain menu-bar app once the last of those windows has gone —
    /// an icon in the Dock for an app with nothing open is the thing people
    /// pick a menu-bar utility to avoid.
    private func leaveDockModeIfIdle() {
        guard !Snapshot.active, NSApp.activationPolicy() != .accessory,
              !dockWindows.contains(where: \.isVisible) else { return }
        NSApp.setActivationPolicy(.accessory)
    }

    /// A click on the Dock icon must land on the window the icon is there for,
    /// including when that window is only minimized.
    func applicationShouldHandleReopen(_ sender: NSApplication,
                                       hasVisibleWindows: Bool) -> Bool {
        guard let window = dockWindows.first(where: \.isMiniaturized)
                ?? dockWindows.first(where: \.isVisible)
                ?? dockWindows.first else { return false }
        if window === soundWindow {
            window.deminiaturize(nil)
            showSoundWindow()
            return false
        }
        window.deminiaturize(nil)
        enterDockMode()
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
        return false
    }

    /// Reminders: reconcile at launch, on every tick and on wake, and keep the
    /// system's pending requests in step with the list. A snapshot render skips
    /// the lot — it never loaded the real list in the first place.
    private func startReminders() {
        guard !Snapshot.active else { return }
        let todos = model.todos
        todos.onRemindersChanged = { [weak self] list in self?.reminders.reschedule(list) }
        reminders.install(todos: todos)
        todos.reconcile()

        // A safety net only: the precise per-reminder timer in TodosController is
        // what makes a reminder land on time. This catches a machine that slept
        // through one, or a clock that jumped.
        let ticker = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { _ in
            Task { @MainActor in todos.reconcile() }
        }
        ticker.tolerance = 10
        reminderTicker = ticker

        // Sleeping through a firing is the normal case for a laptop: the ticker
        // does not run while asleep, so catch up the moment the Mac is back.
        NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didWakeNotification, object: nil, queue: .main
        ) { _ in
            Task { @MainActor in todos.reconcile() }
        }
    }

    /// The file surface an agent talks to, plus the watcher that makes a hand
    /// edit of todos.json visible while the app is running.
    private func startAgentBridge() {
        guard !Snapshot.active else { return }
        let todos = model.todos
        let bridge = AgentBridge(directory: todos.storeDirectory)
        bridge.onOpenPanel = { [weak self] in self?.statusController?.togglePanel() }
        bridge.start(model: model)
        agent = bridge

        let watcher = FileWatcher(url: todos.storeDirectory.appendingPathComponent("todos.json")) {
            Task { @MainActor in todos.reloadFromDisk() }
        }
        watcher.start()
        todosWatcher = watcher
    }

    /// The Dock icon leaves with the last window. `willClose` arrives while the
    /// window still reports itself visible, so the check waits one turn of the
    /// run loop — otherwise the app would keep its icon until the next window.
    private func observeDockWindowClosing() {
        dockWindowSink = NotificationCenter.default.addObserver(
            forName: NSWindow.willCloseNotification, object: nil, queue: .main
        ) { [weak self] note in
            guard let closing = note.object as? NSWindow else { return }
            MainActor.assumeIsolated {
                guard let self, self.dockWindows.contains(where: { $0 === closing }) else { return }
                DispatchQueue.main.async { [weak self] in self?.leaveDockModeIfIdle() }
            }
        }
    }

    /// Throws away what the URL cache left before Hop switched it off. Runs once
    /// per machine, on the first launch of a build that carries this: the files
    /// are ours, in our own cache folder, so nothing is asked of the user and
    /// nothing of theirs is touched: only `Cache.db` and the fetched-file folder
    /// the URL loading system writes. Deleting them is what "we keep no cache"
    /// means for someone updating rather than installing fresh.
    private static func dropOwnHTTPCache() {
        let done = "httpCacheDropped"
        guard !UserDefaults.standard.bool(forKey: done) else { return }
        UserDefaults.standard.set(true, forKey: done)
        let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first
        guard let ours = caches?.appendingPathComponent(Bundle.storageIdentifier) else { return }
        for name in ["Cache.db", "Cache.db-shm", "Cache.db-wal", "fsCachedData"] {
            try? FileManager.default.removeItem(at: ours.appendingPathComponent(name))
        }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        // BEFORE anything writes: the marks an older version left are the only
        // way to tell a fresh install from an update, and this launch is about
        // to leave marks of its own.
        // SPEC: docs/spec.md — "Onboarding", who the wizard is for.
        let wizardPending = FirstRun.needsWizard(
            domain: UserDefaults.standard.persistentDomain(forName: Bundle.storageIdentifier) ?? [:])

        // Agent without a Dock icon — including dev runs via `swift run`.
        NSApp.setActivationPolicy(.accessory)

        // SPEC: docs/spec.md — "A permission that goes missing says so", the 1.10.0 reset.
        PermissionRepair.resetEverythingOnce()

        // So the first launch after an update that took the permission away
        // already knows it is gone.
        AccessibilityWatch.shared.refresh()

        // Tooltips after a second: the system's lazy couple of seconds arrives
        // after the pointer has moved on, and a third of a second fires while
        // the pointer is only passing through, which reads as twitchy.
        UserDefaults.standard.register(defaults: ["NSInitialToolTipDelay": 1000])

        URLCache.shared = URLCache(memoryCapacity: 0, diskCapacity: 0, diskPath: nil)
        Self.dropOwnHTTPCache()

        // Hop keeps no HTTP cache on disk. macOS gives every app a URL cache,
        // and Hop's few downloads (the update check, the speed test, the 7-Zip
        // helper) fill ~/Library/Caches/…/Cache.db with megabytes of
        // write-ahead log that nothing here ever reads again. A one-shot
        // download has nothing to gain from being cached, and a speed test
        // served from a cache would measure the wrong thing.

        // crash-loop guard — BEFORE any modules: three unfinished launches in a row =
        // safe mode, where only the updater lives. Even a bug that crashes
        // startup cannot cut off the path to an update carrying the fix
        SoleInstance.claim()

        let crashLoop = LaunchGuard.registerLaunch()
        DispatchQueue.main.asyncAfter(deadline: .now() + LaunchGuard.stableAfter) {
            LaunchGuard.markStable()
        }
        if crashLoop || CommandLine.arguments.contains("--safe-mode") {
            enterSafeMode()
            return
        }

        // Registered defaults. "display stays on" defaults ON: keep-awake keeps
        // the MONITOR awake, not just the system. Registered rather than
        // written, so a user who explicitly turns it off still wins and BOTH
        // readers agree: the settings toggle (@AppStorage) and the controller
        // (UserDefaults.bool(forKey:)), which reads a never-set key as false and
        // would otherwise assert PreventUserIdleSystemSleep alone.
        UserDefaults.standard.register(defaults: [
            KeepAwakeController.keepDisplayKey: true,
        ])
        // The reminder signal ships fully on: a reminder nobody hears is not a
        // reminder. Registered rather than written, so an explicit OFF wins.
        UserDefaults.standard.register(defaults: SettingsKey.registeredDefaults)

        syncSystemTheme()
        DistributedNotificationCenter.default().addObserver(
            forName: NSNotification.Name("AppleInterfaceThemeChangedNotification"),
            object: nil, queue: .main
        ) { [weak self] _ in
            // NOT via NSApp.delegate: with @NSApplicationDelegateAdaptor it
            // holds a SwiftUI wrapper, so a cast to AppDelegate fails and the
            // "auto" theme stops following the system one
            Task { @MainActor in self?.syncSystemTheme() }
        }

        observeDockWindowClosing()

        if Bundle.main.bundleIdentifier == "com.antonshakirov.minimo.dev",
           CommandLine.arguments.contains("--show-release-card") {
            PanelView.prepareLatestReleasePreview()
        }
        statusController = StatusItemController(model: model)
        // the controllers were built before the launch migrations wrote the layout
        ModuleActivation.announceChange()
        startReminders()
        startAgentBridge()

        let hotkeys = HotkeyManager.shared
        hotkeys.setHandler(ModuleCatalog.panelAction) { [weak self] in
            self?.statusController?.togglePanel()
        }
        for (module, handler) in moduleHotkeyHandlers() {
            guard let action = ModuleCatalog.open(module) else { continue }
            hotkeys.setHandler(action, handler)
        }
        if let action = ModuleCatalog.module("sound")?.actions.first(where: { $0.id == "muteMic" }) {
            hotkeys.setHandler(action) { [weak self] in
                guard let self else { return }
                self.model.activity.note()
                self.model.sound.toggleMute(.input)
                if self.model.sound.failure != nil { self.showMicrophoneWindow() }
            }
        }
        if let shot = ModuleCatalog.module("shot") {
            let modes: [String: CaptureController.Mode] = [
                "window": .window, "screen": .screen, "repeat": .repeatLast,
            ]
            for action in shot.actions {
                guard let mode = modes[action.id] else { continue }
                hotkeys.setHandler(action) { [weak self] in
                    self?.model.activity.note()
                    self?.model.shot.capture(mode)
                }
            }
        }
        hotkeys.setHandler(ModuleCatalog.annotatePassAction) { [weak self] in
            self?.model.annotate.togglePassing()
        }
        hotkeys.setHandler(ModuleCatalog.prompterPlayAction) { [weak self] in
            self?.model.prompter.playKey()
        }
        hotkeys.setHandler(ModuleCatalog.prompterFasterAction) { [weak self] in
            self?.model.prompter.fasterKey()
        }
        hotkeys.setHandler(ModuleCatalog.prompterSlowerAction) { [weak self] in
            self?.model.prompter.slowerKey()
        }
        for action in ModuleCatalog.zoneActions {
            guard let name = action.zoneName,
                  let position = WindowSnapController.Position(rawValue: name) else { continue }
            hotkeys.setHandler(action) { WindowSnapController.shared.apply(position) }
        }

        // ⌘K is the palette's key, but only while a Hop window is key: the
        // monitor is local, so it never steals the chord from other apps.
        // Inside the palette the window's own monitor answers ⌘K first and
        // dismisses, so the two never fight over one press.
        palette = CommandPaletteController { [weak self] action in
            guard let self else { return }
            switch action {
            case .settings(let section):
                self.model.settingsSectionRequest = section
                self.showSettingsWindow()
            case .handbook:
                self.model.settingsSectionRequest = SettingsSelection.guide.id
                self.showSettingsWindow()
            case .replayOnboarding:
                NotificationCenter.default.post(name: .init("hop.continueOnboarding"), object: nil)
            }
        }
        paletteKeyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self,
                  event.keyCode == 40, event.modifierFlags.contains(.command),
                  !event.modifierFlags.contains(.option),
                  !event.modifierFlags.contains(.control),
                  !event.modifierFlags.contains(.shift) else { return event }
            if let editor = event.window?.firstResponder as? NSTextView, editor.hasMarkedText() {
                return event
            }
            self.palette?.toggle()
            return nil
        }

        let model = self.model
        model.updater.installationAllowed = { !model.hasActiveUpdateWork }
        model.updater.prepareRelaunch = { try model.keepAwake.stashForRelaunch() }
        model.updater.cancelRelaunch = { model.keepAwake.cancelRelaunch() }
        model.updater.relaunchReady = { model.keepAwake.validateRelaunch() }
        model.updater.prepareHardwareUpdate = { try await CoolingController.shared.prepareUpdate() }
        model.updater.cancelHardwareUpdate = { await CoolingController.shared.resumeRegistration() }
        model.updater.startAutoChecks { critical in
            // a set timer (running or paused) is never interrupted; otherwise a
            // release installs only when the user isn't actively using Hop —
            // see UpdateInstallPolicy for the full rule
            let timerBusy = !(model.engine.state == .idle || model.engine.state == .finished)
            return UpdateInstallPolicy.canInstall(
                critical: critical,
                timerBusy: timerBusy,
                keepAwakeActive: model.keepAwake.isActive,
                panelOpen: model.isPanelOpen?() ?? false,
                converterBusy: model.converter.busy,
                secondsSinceInteraction: model.activity.secondsSinceInteraction(),
                operationsBusy: model.hasActiveUpdateWork,
                keepAwakeEndless: model.keepAwake.isActive && model.keepAwake.until == nil
            )
        }

        model.openSettingsWindow = { [weak self] in
            self?.showSettingsWindow()
        }
        // SPEC: docs/spec.md — "Screen recording is asked for before a module that
        // reads the screen opens"; and "Onboarding", where the wizard is the only
        // thing on screen.
        PermissionRepair.openPermissionsPage = { [weak self] in
            guard let self, UserDefaults.standard.bool(forKey: "onboardingDone") else { return }
            self.model.settingsSectionRequest = SettingsSelection.permissions.id
            self.showSettingsWindow()
        }
        model.openSoundWindow = { [weak self] in self?.showSoundWindow() }
        model.openCoolingWindow = { [weak self] in self?.showCoolingWindow() }
        Task {
            await CoolingController.shared.resumeRegistration()
            CoolingController.shared.checkPermissions()
        }
        model.soundMixer.resumeIfEnabled()
        model.soundStatus.setEnabled(ModuleActivation.isOn("sound"))
        soundActivationObserver = NotificationCenter.default.addObserver(
            forName: ModuleActivation.didChange, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                let enabled = ModuleActivation.isOn("sound")
                self.model.soundStatus.setEnabled(enabled)
                if enabled { self.model.soundMixer.resumeIfEnabled(); return }
                self.model.soundCallMix.close()
                self.model.sound.close()
                self.model.soundMixer.suspend(); self.model.soundMixer.close()
                self.soundWindow?.close()
            }
        }
        model.openConverterWindow = { [weak self] in
            self?.showConverterWindow()
        }
        shotWindows.willShow = { [weak self] in self?.enterDockMode() }
        model.openShotEditor = { [weak self] image, rect in
            self?.model.activity.note() // opening a window counts as active use
            self?.shotWindows.present(image: image, rect: rect, lang: L10n.current)
        }
        model.openArchiveWindow = { [weak self] in
            self?.showArchiveWindow()
        }
        model.openUninstallWindow = { [weak self] in
            self?.showUninstallWindow()
        }
        let prompterWindow = PrompterWindowController(controller: model.prompter)
        self.prompterWindow = prompterWindow
        model.prompter.windowing = prompterWindow
        let menuBarItems = PrompterMenuBarItems(controller: model.prompter) { [weak self] in self?.statusController?.accessory = $0 }
        prompterMenuBarItems = menuBarItems
        statusController?.accessoryPress = { [weak menuBarItems] in menuBarItems?.notePress(at: $0) }
        statusController?.accessoryClick = { [weak menuBarItems] in menuBarItems?.handleButtonClick(at: $0, timestamp: $1) ?? false }
        model.prompter.openModuleSettings = { [weak self] in
            self?.model.settingsSectionRequest = SettingsSelection.module(PrompterController.moduleID).id
            self?.showSettingsWindow()
        }
        model.prompter.openScriptsWindow = { [weak self] in
            self?.showPrompterScriptsWindow()
        }
        model.openPrompterScriptsWindow = model.prompter.openScriptsWindow
        prompterActivationObserver = NotificationCenter.default.addObserver(
            forName: ModuleActivation.didChange, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.model.prompter.moduleActivationChanged() }
        }
        model.openNetworkWindow = { [weak self] in
            self?.showNetworkWindow()
        }
        model.openScreenTextWindow = { [weak self] in
            self?.showScreenTextWindow()
        }
        model.screenText.onSelection = { [weak self] selecting in
            self?.setScreenTextWindowAside(selecting)
        }
        model.screenText.watchWarmUp()
        #if DEBUG
        // `Hop --netfilter-selftest` (a dev build from /Applications): installs the
        // filter with one rule, curl → example.com denied, to check the path end to end.
        if CommandLine.arguments.contains("--netfilter-selftest") {
            model.networkFilter.setRules([NetworkRule(app: "com.apple.curl", host: "example.com", action: .deny)])
            model.networkFilter.switchOn()
        }
        if CommandLine.arguments.contains("--netfilter-off") {
            model.networkFilter.switchOff()
        }
        // `Hop --netfilter-set-rules <file>` replaces the rules, to test them end to end.
        if let i = CommandLine.arguments.firstIndex(of: "--netfilter-set-rules"),
           CommandLine.arguments.count > i + 1,
           let text = try? String(contentsOfFile: CommandLine.arguments[i + 1], encoding: .utf8) {
            model.networkFilter.setRules(NetworkRuleFile.parse(text))
        }
        #endif
        model.openTorrentAddSheet = { [weak self] source in
            self?.showTorrentAddWindow(source)
        }
        model.requestQuit = { [weak self] in
            self?.requestQuit()
        }
        model.raiseOpenWindows = { [weak self] in
            guard let self else { return }
            // miniaturized windows are not "visible": a deliberate minimize
            // stays in the Dock and is not yanked back.
            // orderFrontRegardless: plain orderFront only reorders within the
            // app's own layer while another app is active — the window came
            // back UNDER the frontmost app instead of on top with the panel.
            let ours = Set([converterWindow, settingsWindow, torrentAddWindow,
                            archiveWindow, uninstallWindow, prompterScriptsWindow,
                            screenTextWindow].compactMap { $0 }
                + finderArchiveWindows.values.map(\.presentedWindow))
            // Raise them WITHOUT reshuffling: walk the current front-to-back
            // order in reverse (back first) so each orderFrontRegardless lands
            // the windows on top in the SAME relative order the user arranged;
            // a fixed array order here would reshuffle them on every panel
            // summon. orderedWindows already excludes miniaturized windows, so
            // a minimized window stays in the Dock.
            for window in NSApp.orderedWindows.reversed()
            where ours.contains(window) && window.isVisible {
                window.orderFrontRegardless()
            }
        }
        AppIcon.apply() // Finder icon per the selected style
        model.refreshTheme = { [weak self] in
            self?.applyAppTheme()
        }
        WindowSnapController.shared.startTracking()

        // auto-height of the converter window from its content, until the user
        // resizes it. No removeDuplicates: on reopen the content height is the
        // same, so deduplication would mute the fit and leave the window at its
        // initial height. adjustConverterHeight is idempotent (guard abs>2).
        contentHeightSink = model.$converterContentHeight
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in self?.adjustConverterHeight() }
        // the archive window follows the same rule: empty module = drop plate only
        archiveHeightSink = model.$archiveContentHeight
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in self?.adjustArchiveHeight() }
        // and so does the recognition window: plate only until there is a result
        screenTextHeightSink = model.$screenTextContentHeight
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in self?.adjustScreenTextHeight() }
        // and the uninstaller: plate only until an app is dropped, then a list
        uninstallHeightSink = model.$uninstallContentHeight
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in self?.adjustUninstallHeight() }
        NotificationCenter.default.addObserver(
            forName: NSWindow.didResizeNotification, object: nil, queue: .main
        ) { [weak self] note in
            Task { @MainActor in
                guard let self, let resized = note.object as? NSWindow else { return }
                if resized === self.converterWindow {
                    let height = resized.contentRect(forFrameRect: resized.frame).height
                    if abs(height - self.converterExpectedHeight) > 1 {
                        self.converterUserResized = true
                    }
                } else if resized === self.archiveWindow {
                    let height = resized.contentRect(forFrameRect: resized.frame).height
                    if abs(height - self.archiveExpectedHeight) > 1 {
                        self.archiveUserResized = true
                    }
                } else if resized === self.uninstallWindow {
                    let height = resized.contentRect(forFrameRect: resized.frame).height
                    if abs(height - self.uninstallExpectedHeight) > 1 {
                        self.uninstallUserResized = true
                    }
                } else if resized === self.soundWindow {
                    let height = resized.contentRect(forFrameRect: resized.frame).height
                    if SoundWindowLayout.isUserResize(contentHeight: height, expectedHeight: self.soundExpectedHeight) {
                        self.soundUserResized = true
                    }
                } else if resized === self.screenTextWindow {
                    let height = resized.contentRect(forFrameRect: resized.frame).height
                    if abs(height - self.screenTextExpectedHeight) > 1 {
                        self.screenTextUserResized = true
                    }
                }
            }
        }
        NotificationCenter.default.addObserver(
            forName: NSWindow.willCloseNotification, object: nil, queue: .main
        ) { [weak self] note in
            Task { @MainActor in
                guard let self, let closing = note.object as? NSWindow else { return }
                // next open — auto-fit again
                if closing === self.converterWindow { self.converterUserResized = false }
                if closing === self.archiveWindow { self.archiveUserResized = false }
                if closing === self.uninstallWindow { self.uninstallUserResized = false }
                if closing === self.soundWindow { self.soundUserResized = false }
                if closing === self.coolingWindow { CoolingController.shared.close() }
                if closing === self.screenTextWindow { self.screenTextUserResized = false }
            }
        }

        // Diagnostics: open a window straight from a launch flag (no UI click) and
        // log its frame to the system log. Dev/snapshot builds only — the
        // Bundle.isDevBuild gate (the same one the updater and dev-badge share)
        // keeps both the flags and the HOP-DIAG logging out of the shipped
        // release app, which is compiled -c release like the dev app, so #if DEBUG
        // would not tell them apart.
        if Bundle.isDevBuild {
            if Bundle.main.bundleIdentifier == "com.antonshakirov.minimo.dev",
               CommandLine.arguments.contains("--show-release-card") {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                    self?.statusController?.togglePanel()
                    NSLog("HOP-DIAG release card panel visible=%d", self?.model.isPanelOpen?() == true ? 1 : 0)
                }
            }
            if CommandLine.arguments.contains("--open-cooling") {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in self?.showCoolingWindow() }
            }
            if CommandLine.arguments.contains("--open-sound")
                || (Bundle.main.object(forInfoDictionaryKey: "HopOpenSoundAtLaunch") as? Bool == true) {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in self?.showSoundWindow() }
            }
            if CommandLine.arguments.contains("--open-converter") {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                    self?.showConverterWindow()
                    if let f = self?.converterWindow?.frame {
                        NSLog("HOP-DIAG converter frame=%@ visible=%d",
                              NSStringFromRect(f), (self?.converterWindow?.isVisible ?? false) ? 1 : 0)
                    }
                }
            }
        }

        // The zones ship as one row. Somebody who has been using the grid keeps
        // it: the default only applies where the app
        // has never run, so a Mac that already finished onboarding is written
        // the old value once.
        let defaults = UserDefaults.standard
        // An update is not a first run. Somebody who has been using Hop has an
        // arrangement, and the wizard would both stand in front of it with no
        // way out and switch every module back on.
        if !wizardPending {
            defaults.set(true, forKey: "onboardingDone")
        }

        if defaults.bool(forKey: "onboardingDone"), defaults.string(forKey: "windowsLayout") == nil {
            defaults.set("grid", forKey: "windowsLayout")
        }

        // An update keeps the combinations it already had; a fresh install is
        // left alone and chooses on the wizard's hotkeys screen. SPEC:
        // docs/spec.md — "Which combination may be claimed".
        if HotkeyDefaultSeed.run(defaults: defaults, freshInstall: wizardPending,
                                 actions: ModuleCatalog.allActions) > 0 {
            HotkeyManager.shared.refreshModuleHotkeys()
        }

        // SPEC: docs/spec.md — "The donation banner": an updater's is due at once;
        // a fresh install's date is written when its wizard finishes.
        DonationBanner.stampForUpdater(defaults, onboardingDone: defaults.bool(forKey: "onboardingDone"), now: Date())

        if !defaults.bool(forKey: "onboardingDone") {
            showOnboarding()
        }
        NotificationCenter.default.addObserver(
            forName: .init("hop.continueOnboarding"), object: nil, queue: .main
        ) { [weak self] _ in
            // No onboardingDone guard: the settings replay button is an explicit
            // request to walk through the wizard again, and the wizard is
            // non-destructive, so reopening it costs nothing.
            MainActor.assumeIsolated {
                guard let self, self.onboardingWindow == nil else { return }
                self.showOnboarding()
            }
        }

        // SPEC: docs/spec.md — "A permission that goes missing says so", the
        // restart; and "Onboarding", where the wizard is the only thing on screen.
        if let section = AppRelaunch.pendingSettingsSection(),
           defaults.bool(forKey: "onboardingDone") {
            model.settingsSectionRequest = section
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in
                self?.showSettingsWindow()
            }
        }

        // An offer to switch on modules that are already on reads as if the app
        // had forgotten the user; it is retired before the panel can draw it.
        PanelView.undoPrompterSeed()
        PanelView.retireSatisfiedAnnouncements()

        // Launch finished: the model is built, the crash-loop guard has passed and
        // the add sheet is wired. Only now flush any .torrent/magnet URLs that
        // arrived during a cold launch (see `application(_:open:)`). Not reached in
        // safe mode — that path returns above, so buffered opens stay dropped.
        model.plugins.start()
        flushPendingOpens()

        // Repopulate the torrent list from the engine's persisted session, so a
        // relaunch (or a dev reinstall) doesn't leave active torrents invisible in
        // the panel while they keep running in the engine. No-op when nothing
        // was saved or the engine isn't installed.
        Task {
            // First reap any engine orphaned by a previous instance: a reinstall's
            // SIGKILL bypasses applicationWillTerminate, leaving rqbit holding the
            // DHT/peer ports — which then blocks OUR engine from starting and the
            // panel comes up empty. Explicit here as a backstop to the reap inside
            // start(), so a lingering orphan can never wedge launch.
            if let bin = model.torrent.installer.installedBinaryURL() {
                await TorrentEngineProcess.reapOrphanedEngines(binary: bin)
            }
            await model.torrent.restore()
        }
    }

    /// What a module's "open" hotkey does, keyed by the catalog's module id. A
    /// module missing here answers no key: nothing is registered without a handler.
    private func moduleHotkeyHandlers() -> [String: () -> Void] {
        [
            "timer": { [weak self] in
                self?.model.activity.note()
                self?.model.engine.toggle()
            },
            "awake": { [weak self] in
                guard let awake = self?.model.keepAwake else { return }
                self?.model.activity.note()
                if awake.isActive {
                    awake.deactivate()
                } else if let longest = KeepAwakeController.options.last {
                    awake.activate(longest)
                }
            },
            "color": { [weak self] in
                self?.model.activity.note()
                self?.model.colorPicker.pick()
            },
            "ocr": { [weak self] in
                self?.model.activity.note()
                self?.model.screenText.capture()
            },
            "shot": { [weak self] in
                self?.model.activity.note()
                self?.model.shot.capture(.area)
            },
            "annotate": { [weak self] in
                self?.model.activity.note()
                self?.model.annotate.toggle()
            },
            "keyboard": { [weak self] in
                self?.model.activity.note()
                self?.model.keyboardLock.lock()
            },
            "sound": { [weak self] in self?.showSoundWindow() },
            "clipboard": { [weak self] in self?.showClipboardPicker() },
            "convert": { [weak self] in self?.showConverterWindow() },
            "archive": { [weak self] in self?.showArchiveWindow() },
            "uninstall": { [weak self] in self?.showUninstallWindow() },
            "prompter": { [weak self] in self?.model.prompter.openKey() },
        ]
    }

    private func showClipboardPicker() {
        guard ModuleActivation.isOn("clipboard") else { return }
        model.activity.note()
        if clipboardPicker == nil { clipboardPicker = ClipboardPickerWindow(clipboard: model.clipboard) }
        clipboardPicker?.toggle()
    }

    private func showCoolingWindow() {
        guard ModuleActivation.isOn("system") || ModuleActivation.isOn("awake") else { return }
        model.activity.note()
        if coolingWindow == nil {
            let window = CoolingWindow(controller: .shared)
            window.center()
            coolingWindow = window
        }
        guard let window = coolingWindow else { return }
        window.fitToContent()
        CoolingController.shared.open()
        window.appearance = NSAppearance(named: Theme.isDark ? .darkAqua : .aqua)
        window.backgroundColor = NSColor(Theme.background)
        enterDockMode()
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
    }

    private func showSettingsWindow() {
        model.activity.note() // opening a window counts as active use
        if settingsWindow == nil {
            let window = NSWindow(
                // 940 wide: the 220pt sidebar plus a page that still reads the
                // spaces table across one row
                contentRect: NSRect(x: 0, y: 0, width: 940, height: 640),
                // miniaturizable like the converter: settings can be sent to
                // the Dock instead of only closed. WITHOUT fullSizeContentView,
                // like the about window: content must not slide under the
                // translucent title bar (rows showed through it while scrolling)
                styleMask: [.titled, .closable, .miniaturizable, .resizable],
                backing: .buffered, defer: false
            )
            window.titlebarAppearsTransparent = true
            window.titleVisibility = .hidden
            // the window drags only by the title bar: background dragging
            // caught clicks on tabs and chips — the window moved when switching
            window.isMovableByWindowBackground = false
            window.isReleasedWhenClosed = false
            let host = NSHostingController(
                rootView: PanelView(standaloneSettings: true)
                    .environmentObject(model)
                    .hopLayoutDirection()
            )
            // same reliable path as about/converter: explicit size +
            // sizingOptions=[] so the hosting controller doesn't break AutoLayout with constraints
            host.sizingOptions = []
            window.contentViewController = host
            window.contentMinSize = NSSize(width: 820, height: 480)
            // Past ~1100pt the settings columns stretch into unreadable line
            // lengths; the window stops growing rather than the type shrinking.
            window.contentMaxSize = NSSize(width: 1100, height: 100_000)
            // "latest version installed" must not survive the settings window:
            // an update may ship while it's closed and the note would lie
            NotificationCenter.default.addObserver(
                forName: NSWindow.willCloseNotification, object: window, queue: .main
            ) { [weak self] _ in
                Task { @MainActor in
                    self?.model.updater.clearTransientStatus()
                    // SPEC: docs/spec.md — "What a running clock costs".
                    self?.model.setPanelVisible(false, surface: "settings")
                }
            }
            settingsWindow = window
        }
        guard let window = settingsWindow else { return }
        model.setPanelVisible(true, surface: "settings")
        window.appearance = NSAppearance(named: Theme.isDark ? .darkAqua : .aqua)
        if !window.isVisible {
            let screenH = (window.screen ?? NSScreen.main)?.visibleFrame.height ?? 800
            window.setContentSize(NSSize(width: 940, height: min(640, screenH * 0.85)))
            window.center()
        }
        enterDockMode()
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
    }

    func appMenuOpenSettings(at section: SettingsSelection? = nil) {
        guard safeUpdater == nil else { return }
        if let section { model.settingsSectionRequest = section.id }
        showSettingsWindow()
    }

    /// ⌘Q from the app menu. SPEC: docs/spec.md — "Dock presence", ⌘Q with a window open.
    func appMenuCloseWindows() {
        guard safeUpdater == nil else { return NSApp.terminate(nil) }
        let open = dockWindows.filter { $0.isVisible || $0.isMiniaturized }
        guard !open.isEmpty else { return requestQuit() }
        open.forEach { $0.performClose(nil) }
    }

    func appMenuQuit() {
        guard safeUpdater == nil else { return NSApp.terminate(nil) }
        requestQuit()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { false }

    /// SPEC: docs/spec.md — "Dock presence", every quit says why in the system log.
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        let event = NSAppleEventManager.shared().currentAppleEvent
        let sender = event?.attributeDescriptor(forKeyword: keySenderPIDAttr)?.int32Value ?? 0
        let senderName = NSRunningApplication(processIdentifier: sender)?.localizedName ?? "-"
        let reason = event?.attributeDescriptor(forKeyword: kAEQuitReason)?.typeCodeValue ?? 0
        let reply = terminationReply(event: event, senderBundleIdentifier:
            NSRunningApplication(processIdentifier: sender)?.bundleIdentifier, windows: dockWindows)
        if reply == .terminateCancel {
            Self.launchLog.notice("Dock requested window close; Hop stays running")
            return reply
        }
        Self.launchLog.notice("""
            quitting: \(QuitCause.current, privacy: .public), apple event from \(senderName, privacy: .public) \
            (pid \(sender, privacy: .public)), reason \(reason, privacy: .public), windows open \
            \(self.dockWindows.filter(\.isVisible).count, privacy: .public)
            """)
        return reply
    }

    func terminationReply(event: NSAppleEventDescriptor?,
                          senderBundleIdentifier: String?,
                          windows: [NSWindow] = []) -> NSApplication.TerminateReply {
        let reason = event?.attributeDescriptor(forKeyword: kAEQuitReason)?.typeCodeValue
            ?? event?.paramDescriptor(forKeyword: kAEQuitReason)?.typeCodeValue ?? 0
        guard safeUpdater == nil, senderBundleIdentifier == "com.apple.dock",
              event?.eventClass == AEEventClass(kCoreEventClass),
              event?.eventID == AEEventID(kAEQuitApplication), reason == 0 else {
            return .terminateNow
        }
        windows.filter { $0.isVisible || $0.isMiniaturized }.forEach { $0.performClose(nil) }
        return .terminateCancel
    }

    /// Quit: with a running timer or active no sleep (keep-awake) — a branded
    /// confirmation centered on screen instead of silently killing the work.
    private func requestQuit() {
        let busy = model.engine.state == .running
            || model.engine.state == .paused
            || model.keepAwake.isActive
            || model.keepAwake.lidShown
        guard busy else {
            QuitCause.current = "quit in Hop"
            NSApp.terminate(nil)
            return
        }
        if quitWindow == nil {
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 320, height: 160),
                styleMask: [.titled, .fullSizeContentView],
                backing: .buffered, defer: false
            )
            window.titlebarAppearsTransparent = true
            window.titleVisibility = .hidden
            window.isReleasedWhenClosed = false
            let host = NSHostingController(
                rootView: QuitConfirmView(
                    onQuit: {
                        QuitCause.current = "quit in Hop, confirmed"
                        NSApp.terminate(nil)
                    },
                    onCancel: { [weak self] in self?.quitWindow?.close() }
                )
                .hopLayoutDirection()
            )
            host.sizingOptions = []
            window.contentViewController = host
            window.contentMinSize = NSSize(width: 300, height: 140)
            window.contentMaxSize = NSSize(width: 300, height: 400)
            quitWindow = window
        }
        guard let window = quitWindow else { return }
        window.appearance = NSAppearance(named: Theme.isDark ? .darkAqua : .aqua)
        if !window.isVisible {
            window.setContentSize(NSSize(width: 300, height: 160))
            window.center()
        }
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
    }

    /// The torrent add sheet (file selection + destination). A window, like the
    /// converter: the popover collapses on any outside click. Each call rebuilds
    /// the content for the new source; the sheet fetches its own file list.
    private func showTorrentAddWindow(_ source: TorrentController.AddSource) {
        if torrentAddWindow == nil {
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 440, height: 480),
                // no fullSizeContentView: rows must not slide under the
                // translucent title bar (same reason as settings/about).
                // miniaturizable like the converter/settings so the window is a
                // real, minimizable window that survives the popover closing.
                styleMask: [.titled, .closable, .miniaturizable],
                backing: .buffered, defer: false
            )
            window.titlebarAppearsTransparent = true
            window.titleVisibility = .hidden
            window.isMovableByWindowBackground = false
            window.isReleasedWhenClosed = false
            window.contentMinSize = NSSize(width: 440, height: 220)
            window.contentMaxSize = NSSize(width: 440, height: 100_000)
            torrentAddWindow = window
        }
        guard let window = torrentAddWindow else { return }
        let host = NSHostingController(
            rootView: TorrentAddSheet(source: source, torrent: model.torrent) { [weak self] in
                self?.torrentAddWindow?.close()
            }
            .environmentObject(model)
            .hopLayoutDirection()
        )
        // preferredContentSize: the window tracks the sheet's own fitting height
        // (now that the view dropped its maxHeight:.infinity frame). It opens snug
        // around the "fetching…"/error state and grows when the file list resolves,
        // instead of a fixed height with a hole below. The list scrolls inside its
        // own 300pt cap, so the window height stays bounded; contentMaxSize keeps
        // it on-screen as a backstop.
        host.sizingOptions = [.preferredContentSize]
        window.contentViewController = host
        window.appearance = NSAppearance(named: Theme.isDark ? .darkAqua : .aqua)
        let screenH = (window.screen ?? NSScreen.main)?.visibleFrame.height ?? 800
        window.contentMaxSize = NSSize(width: 440, height: screenH * 0.85)
        window.center()
        enterDockMode()
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
    }

    func syncSystemTheme() {
        Theme.systemDark = UserDefaults.standard.string(forKey: "AppleInterfaceStyle") == "Dark"
        applyAppTheme()
    }

    /// Repaint everything at once: popover, windows, menu bar icon.
    /// `refreshIcon: false` leaves the Dock icon alone. Rewriting it goes through
    /// `NSWorkspace.setIcon`, which writes into the bundle and waits on the
    /// Finder: seconds on the main thread, for a theme chip that should answer
    /// at once. The onboarding passes false and the icon is written once at the
    /// end.
    func applyAppTheme(refreshIcon: Bool = true) {
        statusController?.applyTheme()
        settingsWindow?.appearance = NSAppearance(named: Theme.isDark ? .darkAqua : .aqua)
        for window in [soundWindow, coolingWindow].compactMap({ $0 }) {
            window.appearance = NSAppearance(named: Theme.isDark ? .darkAqua : .aqua)
            window.backgroundColor = NSColor(Theme.background)
        }
        onboardingWindow?.appearance = NSAppearance(named: Theme.isDark ? .darkAqua : .aqua)
        onboardingWindow?.backgroundColor = NSColor(Theme.background)
        converterWindow?.appearance = NSAppearance(named: Theme.isDark ? .darkAqua : .aqua)
        archiveWindow?.appearance = NSAppearance(named: Theme.isDark ? .darkAqua : .aqua)
        finderArchiveWindows.values.forEach { $0.applyTheme() }
        screenTextWindow?.appearance = NSAppearance(named: Theme.isDark ? .darkAqua : .aqua)
        torrentAddWindow?.appearance = NSAppearance(named: Theme.isDark ? .darkAqua : .aqua)
        quitWindow?.appearance = NSAppearance(named: Theme.isDark ? .darkAqua : .aqua)
        shotWindows.windows.forEach { $0.appearance = NSAppearance(named: Theme.isDark ? .darkAqua : .aqua) }
        model.themeVersion &+= 1 // redraw everything, including views with unchanged inputs
        guard refreshIcon else { return }
        // Debounced: clicking through the three chips would otherwise write the
        // icon three times.
        iconRefresh?.cancel()
        let work = DispatchWorkItem { AppIcon.apply() } // the "auto" icon follows the system theme
        iconRefresh = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: work)
    }

    private var iconRefresh: DispatchWorkItem?

    /// Window height = content (up to 70% of the screen) until the user
    /// drags an edge themselves — then their choice is respected until close.
    private func adjustConverterHeight() {
        guard let window = converterWindow, window.isVisible,
              !converterUserResized else { return }
        let content = model.converterContentHeight
        guard content > 120 else { return }
        // fullSizeContentView: the scroll view gets a top inset under the title bar —
        // without it the window falls short of the content by that amount and the bottom looks like a "hole"
        let topInset = window.contentView?.safeAreaInsets.top ?? 0
        let screenHeight = (window.screen ?? NSScreen.main)?.visibleFrame.height ?? 800
        let target = min(content + topInset, screenHeight * 0.75)
        var frame = window.frame
        let currentContent = window.contentRect(forFrameRect: frame).height
        let newHeight = frame.height + (target - currentContent)
        guard abs(newHeight - frame.height) > 2 else { return }
        // center the growth: both down and up — the window doesn't "creep" toward a screen edge
        frame.origin.y += (frame.height - newHeight) / 2
        frame.size.height = newHeight
        converterExpectedHeight = window.contentRect(forFrameRect: frame).height
        window.setFrame(frame, display: true)
    }

    private func showConverterWindow() {
        model.activity.note() // opening a window counts as active use
        if converterWindow == nil {
            let window = ConverterWindow(
                contentRect: NSRect(x: 0, y: 0, width: 540, height: 540),
                styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
                backing: .buffered, defer: false
            )
            // Hop is an accessory app with no Edit menu, so ⌘V has no Paste
            // key-equivalent to drive SwiftUI's onPasteCommand. The window
            // catches ⌘V itself (performKeyEquivalent), so paste works whenever
            // the window is key regardless of which subview holds focus.
            window.onPaste = { [weak self] in self?.model.converter.addFromPasteboard() }
            // performKeyEquivalent is only offered to NSApp.keyWindow. Opening
            // the converter from a background state (the user copied in Finder,
            // then triggered Hop) activates the app asynchronously — on macOS
            // 14+ cooperative activation it can lag or be denied — so keyWindow
            // is nil when ⌘V is pressed and the key-equivalent reaches no window,
            // silently dropping the paste. A local keyDown monitor fires before
            // that routing, so paste no longer depends on the window being key.
            converterPasteMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self, weak window] event in
                // Match the PHYSICAL V key (keyCode 9), not the produced character:
                // a non-Latin layout maps ⌘V to a different character (a Cyrillic
                // letter on a Russian layout, not "v"), so a character check
                // silently dropped the paste. ⌘V and ⌘⇧V both count.
                guard let self, let window,
                      KeyChord.isPasteChord(
                        keyCode: event.keyCode,
                        modifierFlags: event.modifierFlags.rawValue),
                      // another Hop window can be key and want ⌘V for itself
                      // (the recognition window pastes a picture, the archive
                      // window queues the copied files)
                      self.screenTextWindow?.isKeyWindow != true,
                      self.archiveWindow?.isKeyWindow != true,
                      ConverterPaste.shouldIngest(
                        windowVisible: window.isVisible,
                        windowIsKey: window.isKeyWindow,
                        hasKeyWindow: NSApp.keyWindow != nil,
                        // the caret is in the quality dial: ⌘V is the field's
                        fieldEditing: window.firstResponder is NSTextView)
                else { return event }
                self.model.converter.addFromPasteboard()
                return nil // consumed — never double-fires with performKeyEquivalent
            }
            window.titlebarAppearsTransparent = true
            window.titleVisibility = .hidden
            // the window drags only by the title bar: background dragging
            // caught clicks on tabs and chips — the window moved when switching
            window.isMovableByWindowBackground = false
            window.isReleasedWhenClosed = false
            let host = NSHostingController(
                rootView: ConvertWindowView().environmentObject(model)
                    .hopLayoutDirection()
            )
            // the window resizes only vertically (content sits in a ScrollView);
            // auto-fitting the window size to content is disabled, otherwise
            // the hosting controller would reset the user's height at every hiccup
            host.sizingOptions = []
            window.contentViewController = host
            // width is fixed — only the height stretches
            window.contentMinSize = NSSize(width: 540, height: 200)
            window.contentMaxSize = NSSize(width: 540, height: 100_000)
            converterWindow = window
        }
        guard let window = converterWindow else { return }
        window.appearance = NSAppearance(named: Theme.isDark ? .darkAqua : .aqua)
        // CUSTOM presentation without fittingSize: the window has auto-sizing
        // off and maxHeight:.infinity, so fittingSize degenerates to 0 and the
        // window opens at 1x1, invisible. Set an explicit size, centre, show;
        // adjustConverterHeight then fits the height to the content
        if !window.isVisible {
            // fresh open: auto-height to content again, recording the initial
            // size as programmatic. Otherwise didResize flags it as "user
            // resized" and auto-fit turns off for good.
            converterUserResized = false
            converterExpectedHeight = 380
            window.setContentSize(NSSize(width: 540, height: 380))
            window.center()
        }
        enterDockMode()
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
        // fit to content — after the PreferenceKey reports the height
        DispatchQueue.main.async { [weak self] in
            self?.adjustConverterHeight()
        }
    }

    /// Height of the archive window from its content, exactly like the
    /// converter's: an empty module is a drop plate and nothing else, and the
    /// window grows only once there are jobs under it.
    private func adjustArchiveHeight() {
        guard let window = archiveWindow, window.isVisible,
              !archiveUserResized else { return }
        let content = model.archiveContentHeight
        guard content > 120 else { return }
        // fullSizeContentView puts the content under the title bar, so the inset
        // has to be added or the window falls short by exactly that much
        let topInset = window.contentView?.safeAreaInsets.top ?? 0
        let screenHeight = (window.screen ?? NSScreen.main)?.visibleFrame.height ?? 800
        let target = min(content + topInset, screenHeight * 0.75)
        var frame = window.frame
        let currentContent = window.contentRect(forFrameRect: frame).height
        let newHeight = frame.height + (target - currentContent)
        guard abs(newHeight - frame.height) > 2 else { return }
        frame.origin.y += (frame.height - newHeight) / 2   // grow around the centre
        frame.size.height = newHeight
        archiveExpectedHeight = window.contentRect(forFrameRect: frame).height
        window.setFrame(frame, display: true)
    }

    /// The archive window: a drop target that stays put while a file is being
    /// dragged onto it: the panel's popover closes the moment a drag starts, so
    /// the module's row only opens this.
    private func showArchiveWindow() {
        model.activity.note()
        if archiveWindow == nil {
            // ConverterWindow only for its ⌘V handling: Hop has no Edit menu, so
            // paste needs a window that catches the key equivalent itself.
            let window = ConverterWindow(
                contentRect: NSRect(x: 0, y: 0, width: 480, height: 260),
                styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
                backing: .buffered, defer: false
            )
            window.onPaste = { [weak self] in self?.model.archive.addFromPasteboard() }
            window.titlebarAppearsTransparent = true
            window.titleVisibility = .hidden
            window.isMovableByWindowBackground = false
            window.isReleasedWhenClosed = false
            let host = NSHostingController(
                rootView: ArchiveWindowView().environmentObject(model)
                    .hopLayoutDirection()
            )
            host.sizingOptions = []
            window.contentViewController = host
            // as short as the drop plate plus the format row: the auto-fit takes
            // it from here, and a taller floor would reintroduce the empty gap
            window.contentMinSize = NSSize(width: 420, height: 200)
            archiveWindow = window
        }
        guard let window = archiveWindow else { return }
        window.appearance = NSAppearance(named: Theme.isDark ? .darkAqua : .aqua)
        if !window.isVisible {
            window.setContentSize(NSSize(width: 480, height: 260))
            window.center()
        }
        enterDockMode()
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
        adjustArchiveHeight()
    }

    /// SPEC: docs/spec.md — "Sound", shared device controls and persistent app routing.
    private func showSoundWindow() {
        guard ModuleActivation.isOn("sound") else { return }
        model.activity.note()
        if soundWindow == nil {
            let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 520, height: 320),
                styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
            window.title = L10n.t(.soundLabel, L10n.current).capitalizedFirst
            window.titlebarAppearsTransparent = true
            window.titleVisibility = .hidden
            window.isReleasedWhenClosed = false
            window.isMovableByWindowBackground = false
            let host = NSHostingController(rootView: SoundWindowView(sound: model.sound, onHeightChange: { [weak self] height in
                self?.soundContentHeight = height
                self?.adjustSoundHeight()
            })
                .environmentObject(model).hopLayoutDirection())
            host.sizingOptions = []
            window.contentViewController = host
            window.contentMinSize = NSSize(width: 480, height: 240)
            window.setContentSize(NSSize(width: 520, height: 320))
            NotificationCenter.default.addObserver(forName: NSWindow.willCloseNotification,
                object: window, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated {
                    guard let self else { return }
                    self.model.soundCallMix.close()
                    self.model.soundMixer.close()
                    self.model.sound.close()
                }
            }
            soundWindow = window
        }
        guard let window = soundWindow else { return }
        window.appearance = NSAppearance(named: Theme.isDark ? .darkAqua : .aqua)
        window.backgroundColor = NSColor(Theme.background)
        model.sound.open()
        model.soundMixer.open()
        model.soundCallMix.open()
        if !window.isVisible {
            soundNeedsCenter = true
            window.contentViewController?.view.layoutSubtreeIfNeeded()
        }
        enterDockMode()
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
        adjustSoundHeight()
    }

    private func adjustSoundHeight() {
        guard let window = soundWindow, !soundUserResized, soundContentHeight > 80,
              let visible = (window.screen ?? NSScreen.main)?.visibleFrame else { return }
        let current = window.frame
        let content = window.contentRect(forFrameRect: current)
        let topInset = window.contentView?.safeAreaInsets.top ?? 0
        let frame = SoundWindowLayout.frame(current: current, contentHeight: soundContentHeight + topInset,
                                           chromeHeight: current.height - content.height,
                                           visible: visible, centered: soundNeedsCenter)
        soundNeedsCenter = false
        soundExpectedHeight = window.contentRect(forFrameRect: frame).height
        if abs(frame.height - current.height) > 2 || frame.origin != current.origin {
            window.setFrame(frame, display: true)
        }
    }

    private func showMicrophoneWindow() {
        showSoundWindow()
    }

    /// SPEC: docs/spec.md — "Network access", the window.
    private func showNetworkWindow() {
        model.activity.note()
        if networkWindow == nil {
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 740, height: 600),
                styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
                backing: .buffered, defer: false
            )
            window.titlebarAppearsTransparent = true
            window.titleVisibility = .hidden
            window.isReleasedWhenClosed = false
            let host = NSHostingController(
                rootView: NetworkWindowView(network: model.networkFilter, lang: L10n.current)
                    .environmentObject(model)
                    .hopLayoutDirection()
            )
            host.sizingOptions = []
            window.contentViewController = host
            window.contentMinSize = NSSize(width: 660, height: 360)
            NotificationCenter.default.addObserver(
                forName: NSWindow.willCloseNotification, object: window, queue: .main
            ) { [weak self] _ in
                MainActor.assumeIsolated { self?.model.networkFilter.unwatch() }
            }
            networkWindow = window
        }
        guard let window = networkWindow else { return }
        window.appearance = NSAppearance(named: Theme.isDark ? .darkAqua : .aqua)
        if !window.isVisible {
            window.setContentSize(NSSize(width: 740, height: 600))
            window.center()
        }
        model.networkFilter.watch()
        enterDockMode()
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
    }

    /// The uninstaller window: an app goes in (dropped or picked), everything it
    /// left behind comes out as a list with sizes, and what the user ticks moves
    /// to the trash. A plain window — no paste handling, since an app is not
    /// something anybody copies to the clipboard.
    private func showUninstallWindow() {
        model.activity.note()
        if uninstallWindow == nil {
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 560, height: 460),
                styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
                backing: .buffered, defer: false
            )
            window.titlebarAppearsTransparent = true
            window.titleVisibility = .hidden
            window.isMovableByWindowBackground = false
            window.isReleasedWhenClosed = false
            let host = NSHostingController(
                rootView: UninstallWindowView(uninstall: model.uninstall,
                                              lang: L10n.current)
                    .environmentObject(model)
                    .hopLayoutDirection()
            )
            host.sizingOptions = []
            window.contentViewController = host
            // as short as the drop plate: the fit takes it from here
            window.contentMinSize = NSSize(width: 460, height: 180)
            uninstallWindow = window
        }
        guard let window = uninstallWindow else { return }
        window.appearance = NSAppearance(named: Theme.isDark ? .darkAqua : .aqua)
        if !window.isVisible {
            // Both jobs open TALL: one is five lists, the other is every app on
            // the Mac, and a short window puts their content below the fold
            // where a button might as well not exist.
            let clean = model.uninstall.mode == .clean
            let screen = (NSScreen.main?.visibleFrame.height ?? 900)
            window.setContentSize(NSSize(width: clean ? 620 : 560,
                                         height: min(clean ? 760 : 700, screen * 0.8)))
            window.center()
        }
        enterDockMode()
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
        adjustUninstallHeight()
    }

    /// Scripts: a plain window beside the panel, where text is written and picked.
    private func showPrompterScriptsWindow() {
        guard ModuleActivation.isOn("prompter") else { return }
        model.activity.note()
        if prompterScriptsWindow == nil {
            let scriptsModel = PrompterScriptsModel(prompter: model.prompter)
            prompterScriptsModel = scriptsModel
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 760, height: 480),
                styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
                backing: .buffered, defer: false
            )
            window.titlebarAppearsTransparent = true
            window.titleVisibility = .hidden
            window.isReleasedWhenClosed = false
            window.title = PrompterCopy.text(.windowTitle)
            let host = NSHostingController(
                rootView: PrompterScriptsView(model: scriptsModel, prompter: model.prompter, lang: L10n.current)
                    .environmentObject(model)
                    .hopLayoutDirection()
            )
            host.sizingOptions = []
            window.contentViewController = host
            window.contentMinSize = NSSize(width: 560, height: 320)
            // Assigning the controller shrinks the window to the view's zero fitting size.
            window.setContentSize(PrompterScriptsPlacement.contentSize)
            window.center()
            prompterScriptsWindow = window
            NotificationCenter.default.addObserver(forName: NSWindow.willCloseNotification, object: window, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.prompterScriptsModel?.flush() }
            }
        }
        guard let window = prompterScriptsWindow else { return }
        if !window.isVisible { PrompterScriptsPlacement.place(window) }
        window.appearance = NSAppearance(named: Theme.isDark ? .darkAqua : .aqua)
        prompterScriptsModel?.select(prompterScriptsModel?.selectedID ?? model.prompter.scripts.first?.id)
        enterDockMode()
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
    }

    /// The uninstaller window follows its content: with only the drop plate on
    /// screen a fixed height leaves a dark void under it. Same shape as the
    /// archive window's fit, including "stop once the user has resized it".
    private func adjustUninstallHeight() {
        guard let window = uninstallWindow, window.isVisible,
              !uninstallUserResized,
              model.uninstall.mode != .clean,
              // the picker scrolls as one screen; fitting the window to a list of
              // every installed app would make it as tall as the display
              model.uninstall.target != nil else { return }
        let content = model.uninstallContentHeight
        guard content > 80 else { return }
        let topInset = window.contentView?.safeAreaInsets.top ?? 0
        let screenHeight = (window.screen ?? NSScreen.main)?.visibleFrame.height ?? 800
        let target = min(content + topInset, screenHeight * 0.8)
        var frame = window.frame
        let currentContent = window.contentRect(forFrameRect: frame).height
        let newHeight = frame.height + (target - currentContent)
        guard abs(newHeight - frame.height) > 2 else { return }
        frame.origin.y += (frame.height - newHeight) / 2   // grow around the centre
        frame.size.height = newHeight
        uninstallExpectedHeight = window.contentRect(forFrameRect: frame).height
        window.setFrame(frame, display: true)
    }

    /// The recognition window: a picture goes in (dropped or pasted), the text
    /// comes out where it can be read and copied. It reuses ConverterWindow only
    /// for its ⌘V handling — Hop has no Edit menu, so paste needs a window that
    /// catches the key equivalent itself.
    private func showScreenTextWindow() {
        model.activity.note()
        if screenTextWindow == nil {
            let window = ConverterWindow(
                contentRect: NSRect(x: 0, y: 0, width: 560, height: 420),
                styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
                backing: .buffered, defer: false
            )
            window.onPaste = { [weak self] in self?.model.screenText.recognizeFromPasteboard() }
            window.titlebarAppearsTransparent = true
            window.titleVisibility = .hidden
            window.isMovableByWindowBackground = false
            window.isReleasedWhenClosed = false
            let host = NSHostingController(
                rootView: ScreenTextWindowView().environmentObject(model)
                    .hopLayoutDirection()
            )
            host.sizingOptions = []
            window.contentViewController = host
            // the plate alone is shorter than the old floor, and a floor above
            // the content is exactly what left the gap
            window.contentMinSize = NSSize(width: 520, height: 200)
            screenTextWindow = window
        }
        guard let window = screenTextWindow else { return }
        window.appearance = NSAppearance(named: Theme.isDark ? .darkAqua : .aqua)
        // The window is as tall as what it shows: just the drop plate until a
        // result exists, then room for the text as well. A fixed pair of heights
        // leaves a gap under the plate, so the real content height decides and
        // adjustScreenTextHeight takes it from here.
        if !window.isVisible {
            window.setContentSize(NSSize(width: 480, height: 240))
            window.center()
        }
        enterDockMode()
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
        adjustScreenTextHeight()
    }

    /// The recognition window would cover what the crosshair frames. It goes
    /// without the Dock animation, which would still be on screen when the
    /// crosshair comes up, and returns where it was before the result lands.
    /// SPEC: docs/spec.md, "Text recognition".
    private func setScreenTextWindowAside(_ aside: Bool) {
        guard let window = screenTextWindow else { return }
        if aside {
            guard window.isVisible else { return }
            screenTextWindowAside = true
            window.orderOut(nil)
        } else if screenTextWindowAside {
            screenTextWindowAside = false
            NSApp.activate(ignoringOtherApps: true)
            window.makeKeyAndOrderFront(nil)
        }
    }

    /// Height of the recognition window from its content, like the converter's
    /// and the archive window's.
    private func adjustScreenTextHeight() {
        guard let window = screenTextWindow, window.isVisible,
              !screenTextUserResized else { return }
        let content = model.screenTextContentHeight
        guard content > 120 else { return }
        let topInset = window.contentView?.safeAreaInsets.top ?? 0
        let screenHeight = (window.screen ?? NSScreen.main)?.visibleFrame.height ?? 800
        let target = min(content + topInset, screenHeight * 0.75)
        var frame = window.frame
        let currentContent = window.contentRect(forFrameRect: frame).height
        let newHeight = frame.height + (target - currentContent)
        guard abs(newHeight - frame.height) > 2 else { return }
        frame.origin.y += (frame.height - newHeight) / 2   // grow around the centre
        frame.size.height = newHeight
        screenTextExpectedHeight = window.contentRect(forFrameRect: frame).height
        window.setFrame(frame, display: true)
    }

    private func showOnboarding() {
        // No close button and no .closable: onboarding is finished, not
        // dismissed, and quitting only means it reopens on the same step.
        // SPEC: docs/spec.md — "Onboarding", the window's frame before it shows.
        let size = NSSize(width: 880, height: 700)
        let visible = (NSScreen.main ?? NSScreen.screens.first)?.visibleFrame
            ?? NSRect(x: 0, y: 0, width: size.width, height: size.height)
        let window = NSWindow(
            contentRect: NSRect(x: visible.midX - size.width / 2,
                                y: visible.midY - size.height / 2,
                                width: size.width, height: size.height),
            styleMask: [.titled, .fullSizeContentView],
            backing: .buffered, defer: false
        )
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        // The title bar shows the window's own colour, which is white in the
        // light theme and reads as a strip above the wizard.
        window.backgroundColor = NSColor(Theme.background)
        // AppKit remembers where a titled window was and cascades new ones from
        // the last one it opened. Either would put the wizard somewhere other
        // than the middle of the screen.
        window.isRestorable = false
        // Draggable by its title bar, not by its background: a drag started on a
        // chip would otherwise move the window instead of pressing the chip.
        window.isMovableByWindowBackground = false
        window.isMovable = true
        window.isReleasedWhenClosed = false
        window.contentViewController = NSHostingController(rootView: OnboardingView(
            updater: model.updater, shelves: model.appShelves,
            applyTheme: { [weak self] in self?.applyAppTheme(refreshIcon: false) }
        ) { [weak self] in
            self?.onboardingWindow?.close()
            self?.onboardingWindow = nil
            self?.applyAppTheme() // theme picked in onboarding applies everywhere, icon included
            // onboarding is where most modules are first switched off
            ModuleActivation.announceChange()
            // Torrents kept active in onboarding = fetch the engine right away,
            // in the background — the module is ready before its first download.
            if !PanelView.storedModuleIsInactive("torrent") {
                self?.model.torrent.prefetchEngineIfNeeded()
            }
        }.hopLayoutDirection())
        // Handing a window an NSHostingController collapses its frame to the
        // SwiftUI view's not-yet-measured size, zero, so the window would be
        // ordered in at 0×0 and grow into place a frame later. The size is put
        // back before anyone can see it.
        window.setContentSize(size)
        window.layoutIfNeeded()
        window.appearance = NSAppearance(named: Theme.isDark ? .darkAqua : .aqua)
        onboardingWindow = window
        enterDockMode()
        NSApp.activate(ignoringOtherApps: true)
        centreOnboarding()
        window.makeKeyAndOrderFront(nil)
        // Again on the next turn of the run loop: the activation policy change
        // and AppKit's own cascade both land after this call.
        DispatchQueue.main.async { [weak self] in self?.centreOnboarding() }
    }

    /// Dead centre of the screen it opens on. AppKit's `center()` sits a window
    /// a little above the middle, and centring before the hosting controller has
    /// sized the window measures the wrong height.
    private func centreOnboarding() {
        guard let window = onboardingWindow,
              let visible = (window.screen ?? NSScreen.main ?? NSScreen.screens.first)?.visibleFrame
        else { return }
        let frame = window.frame
        window.setFrameOrigin(NSPoint(x: visible.midX - frame.width / 2,
                                      y: visible.midY - frame.height / 2))
    }

    func applicationWillTerminate(_ notification: Notification) {
        prompterScriptsModel?.flush()
        if statusController != nil { model.prompter.rememberPlaceOnQuit() }
        if appDidFinishLaunching { model.plugins.shutdown() }
        LaunchGuard.markStable()
        // Kill the torrent engine on a clean quit: rqbit is a child process that
        // would otherwise be reparented to launchd and keep holding its fixed
        // DHT/peer ports, so the NEXT launch could not start its own engine.
        // Guard on statusController (set only on a normal launch) so we never
        // force-create the lazy model in safe mode. A crash/SIGKILL still orphans
        // the engine — TorrentEngineProcess reaps those on the next start.
        model.soundCallMix.shutdown()
        if statusController != nil { model.tracker.flushWrites(); model.soundStatus.setEnabled(false); model.sound.close(); model.soundMixer.suspend(); model.torrent.stopEngine() }
    }

    // MARK: - Opening archives, .torrent files and magnet: links (Launch Services)

    /// URL batches that Launch Services handed us before the app finished launching
    /// — the common case, since a cold double-click of an archive, `.torrent`, or
    /// magnet delivers
    /// `application(_:open:)` BEFORE `applicationDidFinishLaunching`. They wait here
    /// and are flushed by `flushPendingOpens()` at the end of launch, so the
    /// crash-loop guard and the model build always run first.
    private var pendingOpenBatches: [[URL]] = []
    /// Flipped true at the very end of `applicationDidFinishLaunching` (never in
    /// safe mode). Until then the open handler must not touch the model or show UI.
    private var appDidFinishLaunching = false

    /// Finder-opened archives, a double-clicked `.torrent` file, or a clicked
    /// `magnet:` link, delivered here by Launch Services. On a COLD launch this
    /// runs BEFORE
    /// `applicationDidFinishLaunching`: the model does not exist yet and the
    /// crash-loop guard has not run, so such URLs are buffered and flushed once
    /// launch finishes. A warm open (app already up, not in safe mode) is processed
    /// immediately. The handler itself never touches the model, shows an alert, or
    /// builds anything — that would defeat the safe-mode invariant.
    func application(_ application: NSApplication, open urls: [URL]) {
        if appDidFinishLaunching && safeStatusItem == nil {
            processOpenBatch(urls)
        } else {
            pendingOpenBatches.append(urls)
        }
    }

    /// Process the URLs that arrived during a cold launch. Called at the very end of
    /// `applicationDidFinishLaunching`, so the model is built, the crash-loop
    /// guard has passed and the window callbacks are wired. Never called in safe
    /// mode.
    private func flushPendingOpens() {
        appDidFinishLaunching = true
        let batches = pendingOpenBatches
        pendingOpenBatches = []
        processOpenBatch(batches.flatMap { $0 })
    }

    /// One Finder event can contain several selected archives. They share one
    /// compact progress window, while non-archive URLs keep their existing
    /// torrent/magnet route.
    private func processOpenBatch(_ urls: [URL]) {
        let plugins = urls.filter { $0.isFileURL && $0.pathExtension.lowercased() == "hopplugin" }
        for url in plugins {
            do {
                let size = try url.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? Int.max
                guard size <= 1_048_576 else { throw PluginError.invalidPackage }
                model.plugins.install(try Data(contentsOf: url), origin: "local")
            } catch { model.plugins.error = PluginError.invalidPackage.rawValue }
        }
        if !plugins.isEmpty { model.settingsSectionRequest = "plugins"; showSettingsWindow() }
        // hop:// links come from Shortcuts, scripts, or anything that can run
        // `open`. Same command vocabulary as the command file, one parser for both.
        let hopLinks = urls.filter { AgentCommandParser.urlSchemes.contains($0.scheme?.lowercased() ?? "") }
        for link in hopLinks {
            guard let command = AgentCommandParser.parse(url: link) else { continue }
            agent?.perform(command)
        }

        let archives = urls.filter {
            $0.isFileURL
                && ((try? $0.resourceValues(
                    forKeys: [.isRegularFileKey]))?.isRegularFile ?? false)
                && ArchiveRules.format(ofFileNamed: $0.lastPathComponent) != nil
        }
        if !archives.isEmpty {
            showFinderArchiveProgress(for: archives)
        }
        for url in urls where !archives.contains(url) && !hopLinks.contains(url) {
            processOpen(url)
        }
    }

    private func showFinderArchiveProgress(for archives: [URL]) {
        let files = archives.map {
            (id: UUID(), fileName: $0.lastPathComponent)
        }
        let controller = FinderArchiveProgressWindowController(
            files: files
        ) { [weak self] id in
            self?.finderArchiveWindows[id] = nil
        }
        finderArchiveWindows[controller.id] = controller
        controller.show()

        for (archive, file) in zip(archives, files) {
            model.archive.openFromFinder(archive) { [weak controller] event in
                controller?.receive(event, for: file.id)
            }
        }
    }

    /// Turn an incoming `.torrent` file or `magnet:` URL into an `AddSource` and
    /// hand it to the add sheet, but only once the engine is installed. With no
    /// engine the sheet would sit on "fetching…" for ever, so instead we make the
    /// torrent module visible and point the user at the enable-torrents step.
    /// Never hangs, never crashes.
    /// Only ever called past launch and outside safe mode, so touching the model
    /// and showing UI here is safe.
    private func processOpen(_ url: URL) {
        let source: TorrentController.AddSource
        if url.isFileURL {
            guard url.pathExtension.lowercased() == "torrent" else { return }
            guard let data = try? Data(contentsOf: url) else {
                // moved / deleted / no permission: tell the user instead of a
                // silent return. Safe to alert here — we are always past launch.
                let lang = L10n.current
                let alert = NSAlert()
                alert.messageText = L10n.t(.torrentReadFailed, lang).capitalizedFirst
                alert.alertStyle = .warning
                alert.runModal()
                return
            }
            source = .file(data, url: url)
        } else if url.scheme?.lowercased() == "magnet" {
            source = .link(url.absoluteString)
        } else {
            return
        }

        // make the torrent module visible so its CTA sits where the user
        // expects: lift it out of the inactive bucket onto the first space.
        // `placeModule` is the in-panel choke point that pairs activation with
        // `prefetchEngineIfNeeded`; this out-of-panel path is not routed through
        // it, so it must honour the same rule — NO activation path may skip the
        // prefetch — and fetch the engine here too, only when we actually just
        // lifted it out of inactive (matching `placeModule`'s `wasInactive`).
        let torrentWasInactive = PanelView.storedModuleIsInactive("torrent")
        PanelView.activateStoredModule("torrent")
        if torrentWasInactive { model.torrent.prefetchEngineIfNeeded() }
        NSApp.activate(ignoringOtherApps: true)

        guard model.torrent.installer.installedBinaryURL() != nil else {
            let lang = L10n.current
            let alert = NSAlert()
            alert.messageText = L10n.t(.torrentLabel, lang).capitalizedFirst
            alert.informativeText = L10n.t(.torrentEnable, lang).capitalizedFirst
            alert.alertStyle = .informational
            alert.runModal()
            return
        }

        model.openTorrentAddSheet?(source)
    }

    /// Safe mode: only an AppKit menu and the updater, no model,
    /// no SwiftUI — a minimal surface with nothing left to crash.
    private func enterSafeMode() {
        // Dev/snapshot builds only — no HOP-DIAG in the shipped release app.
        if Bundle.isDevBuild { NSLog("HOP-DIAG safe mode entered") }
        let lang = L10n.current
        let updater = UpdateChecker()
        safeUpdater = updater

        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        item.button?.image = NSImage(
            systemSymbolName: "exclamationmark.triangle",
            accessibilityDescription: "Hop"
        )

        let menu = NSMenu()
        menu.applyHopLayoutDirection()
        let title = NSMenuItem(
            title: "Hop — " + L10n.t(.safeModeTitle, lang),
            action: nil, keyEquivalent: ""
        )
        title.isEnabled = false
        menu.addItem(title)
        let hint = NSMenuItem(
            title: L10n.t(.safeModeHint, lang).capitalizedFirst,
            action: nil, keyEquivalent: ""
        )
        hint.isEnabled = false
        menu.addItem(hint)
        menu.addItem(.separator())

        let status = NSMenuItem(title: "", action: nil, keyEquivalent: "")
        status.isEnabled = false
        status.isHidden = true
        menu.addItem(status)

        let check = NSMenuItem(
            title: L10n.t(.checkUpdates, lang).capitalizedFirst,
            action: #selector(safeModeCheckUpdates), keyEquivalent: ""
        )
        check.target = self
        menu.addItem(check)
        menu.addItem(.separator())
        let quit = NSMenuItem(
            title: L10n.t(.menuQuit, lang).capitalizedFirst,
            action: #selector(safeModeQuit), keyEquivalent: "q"
        )
        quit.target = self
        menu.addItem(quit)

        menu.autoenablesItems = false
        item.menu = menu
        safeStatusItem = item

        // check status shown right in a menu item
        safeStatusSink = updater.$status
            .receive(on: RunLoop.main)
            .sink { [weak status, weak check] state in
                let key: L10nKey?
                switch state {
                case .idle: key = nil
                case .checking: key = .updDownloading
                case .upToDate: key = .upToDate
                case .downloading: key = .updDownloading
                case .installing: key = .updInstalling
                case .failed: key = .updFailed
                case .deferred: key = .updDeferred
                }
                status?.isHidden = (key == nil)
                status?.title = key.map { L10n.t($0, L10n.current).capitalizedFirst } ?? ""
                check?.isEnabled = (state != .downloading && state != .installing)
            }

        // try updating right away: the crash is most likely already fixed in a newer version
        Task { @MainActor [weak updater] in
            await updater?.check(manual: true)
        }
    }

    @objc private func safeModeCheckUpdates() {
        Task { @MainActor [weak self] in
            await self?.safeUpdater?.check(manual: true)
        }
    }

    @objc private func safeModeQuit() {
        QuitCause.current = "safe mode quit"
        NSApp.terminate(nil)
    }
}

/// Headless self-test for the clipboard's long bodies:
/// `Hop --clipboard-selftest <file>` copies the file's text, then reads the
/// entry back the way a click on its row does and compares. The menu bar app is
/// never launched, and the history it writes is the dev build's own.
@MainActor
enum ClipboardSelfTest {
    static func runIfRequested() {
        let args = CommandLine.arguments
        guard let i = args.firstIndex(of: "--clipboard-selftest"), args.count > i + 1 else { return }
        guard let body = try? String(contentsOf: URL(fileURLWithPath: args[i + 1]), encoding: .utf8) else {
            print("SELFTEST FAIL: cannot read \(args[i + 1])")
            exit(1)
        }
        let wanted = body.trimmingCharacters(in: .whitespacesAndNewlines)

        Task { @MainActor in
            let clipboard = ClipboardController()
            let before = clipboard.items.count
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(wanted, forType: .string)
            // the module's own second-long tick is not running here: ask directly
            clipboard.rememberForSelfTest(wanted)

            guard let entry = clipboard.items.first, clipboard.items.count == before + 1 else {
                print("SELFTEST FAIL: the copy did not become an entry")
                exit(1)
            }
            let spilled = entry.textFile != nil
            print("entry head=\(entry.text.count) chars, file=\(entry.textFile ?? "-"), "
                + "bytes=\(entry.textBytes.map(String.init) ?? "-")")

            // what a click on the row puts on the clipboard
            NSPasteboard.general.clearContents()
            clipboard.copy(entry)
            let back = NSPasteboard.general.string(forType: .string) ?? ""
            guard back == wanted else {
                print("SELFTEST FAIL: pasted back \(back.count) of \(wanted.count) characters")
                exit(1)
            }
            print("pasted back \(back.count) characters, whole")

            // and the file goes when the entry does
            let file = entry.textFile
            clipboard.clear()
            if let file, FileManager.default.fileExists(
                atPath: ClipboardController.textsDir.appendingPathComponent(file).path) {
                print("SELFTEST FAIL: the body outlived its entry")
                exit(1)
            }
            print("SELFTEST OK\(spilled ? "" : " (body short enough to be carried in the history)")")
            exit(0)
        }
        RunLoop.main.run()
    }
}

/// Headless self-test for the torrent hub, mirroring `Snapshot.runIfRequested()`:
/// `Hop --torrent-selftest <binaryPath> <source>` spins up a real engine against
/// a local rqbit binary, adds a torrent, polls progress, and exits — the menu bar
/// app is never launched.
@MainActor
enum TorrentSelfTest {
    static func runIfRequested() {
        let args = CommandLine.arguments
        guard let i = args.firstIndex(of: "--torrent-selftest"), args.count > i + 2 else { return }
        let binaryPath = args[i + 1]
        let rawSource = args[i + 2]

        // A magnet or http(s) URL is a link; anything else that names an existing
        // file is a `.torrent` read as raw bytes — this exercises the byte path.
        let source: TorrentController.AddSource
        let lower = rawSource.lowercased()
        if lower.hasPrefix("magnet:") || lower.hasPrefix("http") {
            source = .link(rawSource)
        } else if let data = try? Data(contentsOf: URL(fileURLWithPath: rawSource)) {
            source = .file(data)
        } else {
            print("SELFTEST FAIL: source is neither a magnet/http link nor a readable file: \(rawSource)")
            exit(1)
        }

        // Run the async flow on the main actor and exit when it completes. The
        // run loop below keeps the process alive so continuations can progress —
        // same "pump the main run loop" approach the snapshot path already uses
        // (RunLoop.main.run(until:)), no MainActor-blocking semaphore.
        Task { @MainActor in
            let controller = TorrentController()
            do {
                let pending = try await controller.fetchFiles(
                    source: source, binaryOverride: URL(fileURLWithPath: binaryPath))
                print("files=\(pending.files.count) name=\(pending.name)")
                try await controller.confirmAdd(pending, selectedIndices: Set(pending.files.map { $0.index }))
                for _ in 0..<10 {
                    await controller.pollOnce()
                    if let s = controller.torrents.first?.stats {
                        let pct = String(format: "%.2f", s.fraction * 100)
                        print("progress=\(pct)% down=\(s.downloadBps)B/s up=\(s.uploadBps)B/s "
                            + "peers=\(s.peersLive)/\(s.peersSeen) finished=\(s.finished ? "yes" : "no")")
                    }
                    try await Task.sleep(nanoseconds: 1_500_000_000)
                }
                controller.stopEngine()
                print("SELFTEST OK")
                exit(0)
            } catch {
                controller.stopEngine()
                print("SELFTEST FAIL: \(error)")
                exit(1)
            }
        }
        RunLoop.main.run()
    }
}

/// The standalone converter window handles ⌘V itself. Hop is an accessory
/// (menu-bar) app whose only scene is an empty `Settings` scene, so there is
/// no Edit → Paste menu item and thus no ⌘V key-equivalent to trigger the
/// `paste:` action SwiftUI's `onPasteCommand` listens for — pressing ⌘V would
/// otherwise just beep. Catching it at the window level makes paste reliable
/// whenever the window is key, no matter which subview (if any) has focus.
final class ConverterWindow: NSWindow {
    var onPaste: (() -> Void)?

    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        // Give the responder chain first refusal: with the caret in the quality
        // dial the field claims ⌘V, and only an unclaimed one falls back to the
        // window-level paste.
        if super.performKeyEquivalent(with: event) { return true }
        // Match the PHYSICAL V key (keyCode 9), not the produced character: a
        // non-Latin layout maps ⌘V to a different character (Cyrillic on a
        // Russian layout, not "v"), which a character check would miss. ⌘V and
        // ⌘⇧V both paste.
        if KeyChord.isPasteChord(keyCode: event.keyCode, modifierFlags: event.modifierFlags.rawValue) {
            onPaste?()
            return true
        }
        return false
    }
}

/// Headless document-conversion check, in the spirit of the torrent self-test:
/// `Hop --doc-selftest <source> <pdf|md|docx> <outDir>` converts one file and
/// prints where it landed. Debug builds only, like every other dev entry point.
@MainActor
enum DocumentSelfTest {
    static func runIfRequested() {
        let args = CommandLine.arguments
        guard let i = args.firstIndex(of: "--doc-selftest"), args.count > i + 3 else { return }
        let source = URL(fileURLWithPath: args[i + 1])
        guard let target = DocumentConversion.Target(rawValue: args[i + 2] == "md"
            ? "markdown" : args[i + 2]) else {
            print("SELFTEST FAIL: unknown target \(args[i + 2])")
            exit(1)
        }
        let outDir = URL(fileURLWithPath: args[i + 3])
        let name = source.deletingPathExtension().lastPathComponent
        let outURL = outDir.appendingPathComponent("\(name).\(target.fileExtension)")

        let ok: Bool
        switch target {
        case .markdown:
            let text = source.pathExtension.lowercased() == "pdf"
                ? DocumentConversion.markdown(fromPDF: source)
                : DocumentConversion.read(source).map { DocumentConversion.markdown(from: $0) }
            ok = text.flatMap { try? $0.write(to: outURL, atomically: true, encoding: .utf8) } != nil
        case .pdf:
            ok = DocumentConversion.read(source).map {
                DocumentConversion.writePDF($0, to: outURL)
            } ?? false
        case .docx:
            let attributed = source.pathExtension.lowercased() == "pdf"
                ? DocumentConversion.markdown(fromPDF: source)
                    .map { DocumentConversion.attributed(markdown: $0) }
                : DocumentConversion.read(source)
            ok = attributed.map { DocumentConversion.writeDocx($0, to: outURL) } ?? false
        case .rtf:
            ok = DocumentConversion.read(source).map {
                DocumentConversion.writeRTF($0, to: outURL)
            } ?? false
        case .txt:
            ok = DocumentConversion.read(source).map {
                DocumentConversion.writeText($0, to: outURL)
            } ?? false
        }
        print(ok ? "SELFTEST OK: \(outURL.path)" : "SELFTEST FAIL")
        exit(ok ? 0 : 1)
    }
}

@main
struct HopApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    init() {
        AwakeUpdateHandoff.runIfRequested()
        DevRemoval.runIfRequested()
        HardwareDiagnostics.runIfRequested()
        PluginDiagnostics.runIfRequested()
        // SPEC: docs/spec.md — "Versioning": packaging reads metadata without launching the app.
        if CommandLine.arguments.contains("--preparing-version") {
            guard let version = ReleaseNews.preparing(notes: L10n.t(.docNews, .en),
                                                      cards: PanelView.releaseCardIDs) else {
                print("version: the release notes and the release cards disagree")
                exit(1)
            }
            print(version)
            exit(0)
        }
        // Dev-only entry points, gated out of release:
        //  • --torrent-selftest runs an ARBITRARY binary path (skipping the engine
        //    signature check) — a launch-arbitrary-binary gadget if shipped.
        //  • --snapshot / --menubar-icons write PNGs to arbitrary caller-supplied
        //    paths, and --demo overwrites the user's real clipboard history.
        // None of these are reachable in the shipped, notarized Hop.
        #if DEBUG
        TorrentSelfTest.runIfRequested()
        TorrentRemovalSelfTest.runIfRequested()
        DocumentSelfTest.runIfRequested()
        PageSelfTest.runIfRequested()
        VideoSelfTest.runIfRequested()
        IWorkSelfTest.runIfRequested()
        ClipboardSelfTest.runIfRequested()
        MenuBarLoadSelfTest.runIfRequested()
        Snapshot.runIfRequested()
        #endif
        DevRemoval.noteLaunch()
    }

    var body: some Scene {
        // the entire UI lives in NSStatusItem + NSPopover (StatusItemController);
        // SwiftUI just formally requires a scene.
        // WORKAROUND: a `Settings` placeholder is shown by SwiftUI itself at
        // launch as an empty "Hop Settings" window; a never-inserted menu bar
        // extra is a scene with nothing to show.
        MenuBarExtra("Hop", isInserted: .constant(false)) {
            EmptyView()
        }
        // SPEC: docs/spec.md — "The app menu opens Hop's own windows".
        .commands {
            CommandGroup(replacing: .appInfo) {
                Button(L10n.t(.aboutTitle, L10n.current).capitalizedFirst) {
                    appDelegate.appMenuOpenSettings(at: .about)
                }
            }
            CommandGroup(replacing: .appSettings) {
                Button(L10n.t(.settingsTitle, L10n.current).capitalizedFirst) {
                    appDelegate.appMenuOpenSettings()
                }
                .keyboardShortcut(",")
            }
            CommandGroup(replacing: .appTermination) {
                Button(L10n.t(.menuCloseWindows, L10n.current).capitalizedFirst) {
                    appDelegate.appMenuCloseWindows()
                }
                .keyboardShortcut("q")
                Button(L10n.t(.menuQuit, L10n.current).capitalizedFirst) {
                    appDelegate.appMenuQuit()
                }
            }
        }
    }
}

#if DEBUG
/// Headless page-conversion check:
/// `Hop --page-selftest <file|address> <pdf|docx|md|rtf|txt|png> <outDir>`.
/// WORKAROUND: the run loop is turned by hand rather than through
/// `NSApplication.run()` — this runs inside `HopApp.init()`, and a second run
/// started before SwiftUI's own never returns. Debug builds only.
@MainActor
enum PageSelfTest {
    private static let deadline: TimeInterval = 120

    static func runIfRequested() {
        let args = CommandLine.arguments
        guard let i = args.firstIndex(of: "--page-selftest"), args.count > i + 3 else { return }
        let raw = args[i + 1]
        let source = HTMLConversion.address(fromPasted: raw) ?? URL(fileURLWithPath: raw)
        guard let target = HTMLConversion.Target(rawValue: args[i + 2] == "md"
            ? "markdown" : args[i + 2]) else {
            print("SELFTEST FAIL: unknown target \(args[i + 2])")
            exit(1)
        }
        let outDir = URL(fileURLWithPath: args[i + 3])

        // WebKit wants a launched application before it puts a web view in a window
        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)
        app.finishLaunching()

        var outcome: URL??
        Task { @MainActor in
            outcome = await FileConverter.convertPage(source, to: outDir, target: target)
        }
        let expiry = Date().addingTimeInterval(deadline)
        while outcome == nil, Date() < expiry {
            RunLoop.current.run(mode: .default, before: Date().addingTimeInterval(0.02))
        }
        guard let out = outcome ?? nil else {
            print(outcome == nil ? "SELFTEST FAIL: timed out" : "SELFTEST FAIL")
            exit(1)
        }
        print("SELFTEST OK: \(out.path)")
        exit(0)
    }
}

/// Headless video-reframing check, the same idea as the document one:
/// `Hop --video-selftest <source> <shape> <fit> <outDir>` converts one file
/// through the real pipeline and prints where it landed, so the shapes and the
/// three fits can be looked at without dragging files into a window.
/// Debug builds only.
@MainActor
/// `Hop --iwork-selftest <file> <out dir> [pdf|office]` runs one export through
/// the app's own path: the same script, the same missing-app check, the same
/// permission prompt. Dev builds only.
enum IWorkSelfTest {
    static func runIfRequested() {
        let args = CommandLine.arguments
        guard let i = args.firstIndex(of: "--iwork-selftest"), args.count > i + 2 else { return }
        let source = URL(fileURLWithPath: args[i + 1])
        let outDir = URL(fileURLWithPath: args[i + 2])
        let target = args.count > i + 3 ? args[i + 3] : "pdf"
        Task {
            let result = await FileConverter.exportIWorkForSelfTest(source, to: outDir,
                                                                   target: target)
            print(result.map { "SELFTEST OK: \($0.path)" } ?? "SELFTEST FAIL")
            exit(result == nil ? 1 : 0)
        }
    }
}

enum VideoSelfTest {
    static func runIfRequested() {
        let args = CommandLine.arguments
        guard let i = args.firstIndex(of: "--video-selftest"), args.count > i + 4 else { return }
        let source = URL(fileURLWithPath: args[i + 1])
        guard let shape = VideoFrame.Shape(rawValue: args[i + 2]),
              let fit = VideoFrame.Fit(rawValue: args[i + 3]) else {
            print("SELFTEST FAIL: unknown shape/fit")
            exit(1)
        }
        let outDir = URL(fileURLWithPath: args[i + 4])
        // optional 5th argument: the squeeze dial, 0…100, or "off" for no
        // compression at all — the settings themselves are not touched
        let dial = args.count > i + 5 ? args[i + 5] : nil
        Task {
            let quality = Double(dial ?? "").map { $0 / 100 }
            // an mkv/webm source needs the repacking helper before anything can
            // read it — the same one the converter itself uses
            let repacker = await MainActor.run { RemuxInstaller().installedBinaryURL() }
            if !RemuxRules.needsRepacking(source),
               let forecast = await FileConverter.estimateForSelfTest(
                source, shape: shape, fit: fit, compress: dial != "off",
                quality: quality ?? 0.55) {
                print("FORECAST: \(forecast) bytes")
            }
            let result = await FileConverter.reframeForSelfTest(
                source, to: outDir, shape: shape, fit: fit,
                compress: dial != "off", quality: quality, repacker: repacker)
            print(result.map { "SELFTEST OK: \($0.path)" } ?? "SELFTEST FAIL")
            exit(result == nil ? 1 : 0)
        }
    }
}
#endif

