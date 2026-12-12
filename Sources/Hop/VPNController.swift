import AppKit
import Combine
import HopCore
import os
import SystemConfiguration

/// The VPN module: every configuration macOS knows about, with a switch and a
/// light, and — on request — the vendor's own window.
///
/// It reads and drives the system's configurations through `scutil`, the same
/// door the system's menu-bar switch uses, so ANY VPN that registers itself in
/// network settings works without support for that particular vendor and without
/// the user adding anything by hand.
///
/// The window trick: a VPN client normally sits in the Dock and the menu bar
/// all day for a switch you touch twice a week. Here the app is not running at
/// all — the tunnel is held by the system — and Hop launches it only when you
/// ask for its window, then quits it once the window is closed.
@MainActor
final class VPNController: ObservableObject {
    // nonisolated: both are read from the detached task that runs the command
    private nonisolated static let log = Logger(subsystem: "com.antonshakirov.hop", category: "VPN")
    private nonisolated static let scutil = "/usr/sbin/scutil"
    private nonisolated static let networksetup = "/usr/sbin/networksetup"
    /// How many rows are shown before the list scrolls. Three by default: most
    /// Macs have one or two configurations, and a rare fifth one should not push
    /// the modules under it off the panel.
    static let visibleRowsKey = "vpnVisibleRows"
    static let defaultVisibleRows = 3

    /// How long a reading may be in flight before another is allowed to start. A
    /// module that has stopped reading is worse than two readings at once, and
    /// `scutil` can wedge along with the daemon behind it.
    private static let readTimeout: TimeInterval = 10

    @Published private(set) var configurations: [VPNConfiguration] = []
    /// SPEC: docs/spec.md — VPN, "The switch follows the click".
    @Published private(set) var targets: [String: Bool] = [:]
    var pending: Set<String> { Set(targets.keys) }
    private var tokens: [String: Int] = [:]
    private var commandChains: [String: Task<Void, Never>] = [:]
    private var commandDoneAt: [String: Date] = [:]
    private static let confirmTimeout: TimeInterval = 20
    typealias Runner = @Sendable ([String]) -> (output: String, ok: Bool)
    private let runner: Runner
    /// The app Hop launched for its window, and is therefore responsible for
    /// closing again.
    @Published private(set) var openedApp: String?
    /// Configurations the system calls connected while nothing comes back through
    /// them.
    @Published private(set) var stalled: Set<String> = []

    private var tick: Timer?
    private var tickInterval: TimeInterval = 0
    private var windowWatch: Timer?
    /// Whether the module's own list is on screen, which is the only thing that
    /// justifies the fast cadence and a process launch per tick.
    private var panelOpen = false
    private var menuBarPreferenceObserver: NSObjectProtocol?
    private var previousWatchDemand = false
    private var lastListRead = Date.distantPast
    /// When a reading was started, while one is in flight.
    private var readStartedAt: Date?
    /// When the system last said the network moved. Everything about how long
    /// that keeps the module looking quickly is `VPNWatchCadence`.
    private var lastChange: Date?
    private var watcher: NetworkChangeWatcher?
    /// Connected configuration → the interface its tunnel is on. Cached: the name
    /// cannot change without the tunnel going down first, and looking it up costs
    /// a process launch.
    private var interfaces: [String: String] = [:]
    private var liveness: [String: TunnelLiveness] = [:]

    /// Any tunnel up right now.
    var isAnyConnected: Bool { configurations.contains { $0.state.isOn } }

    /// What the menu-bar light should say, or nil while nothing is up.
    ///
    /// One stalled tunnel is enough to turn it orange even with a healthy one
    /// beside it: a tunnel is only ever called stalled while something is actively
    /// pushing bytes into it and getting nothing back, and that is broken
    /// whichever of them it is. Which one the panel says.
    var mark: VPNMark? {
        if !stalled.isEmpty { return .stalled }
        return isAnyConnected ? .up : nil
    }

    /// Whether anyone can currently see what the module has to say. With the panel
    /// closed the menu-bar dot is the only consumer, so a module that is on no
    /// space, or whose dot has been switched off, is not worth measuring — the
    /// same two conditions the icon itself is drawn under.
    var isWatched: Bool {
        if panelOpen { return true }
        let defaults = UserDefaults.standard
        let reading = !defaults.bool(forKey: SettingsKey.menuBarIconOnly)
            && MenuBarReadings.decode(defaults.string(forKey: SettingsKey.menuBarReadings) ?? "").enabled.contains(.vpn)
        return (defaults.bool(forKey: SettingsKey.vpnMenuBarMark) || reading)
            && !PanelView.storedModuleIsInactive("vpn")
    }

    /// SPEC: docs/spec.md — "Onboarding", the module preview.
    private let demo: Bool

    /// A screenshot of an empty list says nothing about the module.
    private static let staged = [
        VPNConfiguration(id: "demo-1", name: "VPN Client (Netherlands)",
                         bundleIdentifier: nil, appName: "VPN Client", state: .connected),
        VPNConfiguration(id: "demo-2", name: "Office IKEv2",
                         bundleIdentifier: nil, appName: nil, state: .disconnected),
    ]
    /// SPEC: docs/spec.md — "Onboarding", the module preview.
    private static let demoRows = 2

    /// `runner` is a test seam: when given, no system observation starts.
    init(demo: Bool = false, runner: Runner? = nil) {
        self.demo = demo
        self.runner = runner ?? { Self.execute($0) }
        configurations = (Snapshot.active || demo) ? Self.staged : []
        if Snapshot.active || runner != nil { return }
        if demo {
            refresh()   // once: the user's own list makes the better picture
            return
        }
        applyActivation()
        previousWatchDemand = isWatched
        menuBarPreferenceObserver = NotificationCenter.default.addObserver(
            forName: UserDefaults.didChangeNotification, object: nil, queue: .main
        ) { [weak self] _ in
            Task { @MainActor in self?.menuBarPreferencesChanged() }
        }
        NotificationCenter.default.addObserver(
            forName: ModuleActivation.didChange, object: nil, queue: .main
        ) { [weak self] _ in
            Task { @MainActor in self?.applyActivation() }
        }
    }

    deinit {
        if let menuBarPreferenceObserver { NotificationCenter.default.removeObserver(menuBarPreferenceObserver) }
    }

    private func menuBarPreferencesChanged() {
        let demand = isWatched
        guard demand != previousWatchDemand else { return }
        previousWatchDemand = demand
        guard ModuleActivation.isOn("vpn"), !Snapshot.active, !demo else { return }
        if demand { refresh() }
        retune()
    }

    /// Stops the `scutil` reads while the module is off; no tunnel is touched.
    /// SPEC: docs/spec.md — "A module that is off is off everywhere".
    func applyActivation() {
        guard ModuleActivation.isOn("vpn") else {
            tick?.invalidate()
            tick = nil
            tickInterval = 0
            watcher = nil
            configurations = []
            targets = [:]
            commandDoneAt = [:]
            return
        }
        guard watcher == nil else { return }
        watcher = NetworkChangeWatcher { [weak self] in
            Task { @MainActor in self?.networkChanged() }
        }
        refresh()
        retune()
    }

    // MARK: - Reading

    /// Re-reads the list, off the main thread and never twice at once.
    ///
    /// Off the main thread because the command blocks: it used to run inline
    /// here, which was survivable at one launch per tick and is not once a
    /// network change can ask for a reading of its own. Never twice at once
    /// because a reading that overlaps its predecessor only spends a process to
    /// learn the same thing.
    func refresh() {
        guard !Snapshot.active else { return }
        if let started = readStartedAt, Date().timeIntervalSince(started) < Self.readTimeout { return }
        let started = Date()
        readStartedAt = started
        lastListRead = started
        Task { [weak self] in
            await self?.reload(startedAt: started)
            guard let self, readStartedAt == started else { return }
            readStartedAt = nil
        }
    }

    private func reload(startedAt: Date) async {
        let runner = runner
        let output = await Task.detached { runner([Self.scutil, "--nc", "list"]).output }.value
        let fresh = VPNConfigurations.parseList(output).map(Self.named)
        if demo {
            configurations = fresh.isEmpty ? Self.staged : Array(fresh.prefix(Self.demoRows))
            return
        }
        configurations = fresh
        settleTargets(against: fresh, readingStartedAt: startedAt)
        await trackInterfaces()
    }

    private func settleTargets(against fresh: [VPNConfiguration], readingStartedAt: Date) {
        for (id, target) in targets {
            guard let doneAt = commandDoneAt[id] else { continue }
            let row = fresh.first { $0.id == id }
            let timedOut = Date().timeIntervalSince(doneAt) > Self.confirmTimeout
            var settled = row == nil || timedOut
            if let row, readingStartedAt >= doneAt, !row.state.isBusy { settled = true }
            else if let row, row.state.isOn == target, !row.state.isBusy { settled = true }
            if settled { clearTarget(id) }
        }
    }

    private func clearTarget(_ id: String) {
        targets[id] = nil
        commandDoneAt[id] = nil
    }

    func shownOn(_ configuration: VPNConfiguration) -> Bool {
        targets[configuration.id] ?? configuration.state.isOn
    }

    /// Ties every connected configuration to the interface its tunnel is on, and
    /// forgets the ones that have gone down along with whatever was known about
    /// them.
    private func trackInterfaces() async {
        let up = Set(configurations.filter { $0.state.isOn }.map(\.id))
        for id in interfaces.keys where !up.contains(id) {
            interfaces[id] = nil
            liveness[id] = nil
        }
        if !stalled.isEmpty { stalled.formIntersection(up) }
        for id in up where interfaces[id] == nil {
            let status = await Self.runOffMain([Self.scutil, "--nc", "status", id])
            interfaces[id] = VPNConfigurations.interfaceName(in: status)
        }
    }

    // MARK: - Measuring

    /// Reads the counters of every tracked tunnel and updates the verdicts.
    /// Returns whether an interface has gone missing, which means the list is out
    /// of date and worth re-reading ahead of its cadence.
    @discardableResult
    private func sampleTunnels() -> Bool {
        guard !interfaces.isEmpty else { return false }
        let now = Date()
        var vanished = false
        var fresh: Set<String> = []
        for (id, interface) in interfaces {
            guard let counters = InterfaceCounters.read(interface) else {
                // the tunnel took its interface down; the list will say so
                vanished = true
                liveness[id] = nil
                continue
            }
            var watch = liveness[id] ?? TunnelLiveness()
            if watch.observe(.init(inPackets: counters.inPackets,
                                   outPackets: counters.outPackets, at: now)) {
                fresh.insert(id)
            }
            liveness[id] = watch
        }
        if stalled != fresh { stalled = fresh }
        return vanished
    }

    // MARK: - The tick

    /// The module watches on its own, not only while its list is on screen: the
    /// menu-bar dot is the whole point of the light, and a dot that only updates
    /// while the panel is open says whatever was true when it last closed.
    ///
    /// The timer is the floor rather than the mechanism: what usually moves the
    /// light is `networkChanged`, and this is what catches the configurations the
    /// system never announces under a key worth watching.
    private func fire() {
        guard isWatched else {
            // nobody can see it — drop what was being tracked and coast
            if !interfaces.isEmpty {
                interfaces.removeAll()
                liveness.removeAll()
                stalled.removeAll()
            }
            lastChange = nil
            retune()
            return
        }
        let vanished = sampleTunnels()
        if cadence(vanished: vanished).readsList { refresh() }
        retune()
    }

    /// The system moved something about the network. Nothing else says so: a
    /// tunnel that comes up outside Hop, and one the system drops while its `utun`
    /// stays standing, both look exactly like the previous moment until the list
    /// is read again.
    private func networkChanged() {
        guard !Snapshot.active, isWatched else { return }
        let now = Date()
        lastChange = now
        if VPNWatchCadence.worthReading(lastListRead: lastListRead, now: now) { refresh() }
        retune()
    }

    private func cadence(vanished: Bool = false) -> VPNWatchCadence {
        VPNWatchCadence.decide(panelOpen: panelOpen, tracking: !interfaces.isEmpty,
                               vanished: vanished, lastChange: lastChange,
                               lastListRead: lastListRead, now: Date())
    }

    /// Picks the cadence the current state deserves and reschedules only when it
    /// actually changes.
    private func retune() {
        guard !Snapshot.active, !demo else { return }
        let interval = cadence().interval
        guard interval != tickInterval || tick == nil else { return }
        tick?.invalidate()
        tickInterval = interval
        let timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { _ in
            Task { @MainActor in self.fire() }
        }
        timer.tolerance = interval / 4
        tick = timer
    }

    func panelAppeared() {
        panelOpen = true
        refresh()
        retune()
    }

    func panelDisappeared() {
        panelOpen = false
        retune()
    }

    // MARK: - Switching

    /// Flips one configuration. `scutil` answers immediately and the tunnel comes
    /// up a moment later, so the row is marked pending until the system reports a
    /// settled state.
    func toggle(_ configuration: VPNConfiguration) {
        guard !Snapshot.active, !demo else { return }
        let turningOffNow = targets[configuration.id].map { $0 }
            ?? (configuration.state.isOn || configuration.state.isBusy)
        let id = configuration.id
        let token = (tokens[id] ?? 0) + 1
        tokens[id] = token
        targets[id] = !turningOffNow
        commandDoneAt[id] = nil
        lastChange = Date()
        let name = configuration.name
        let wasEnabled = configuration.isEnabled
        let holdOff = UserDefaults.standard.object(forKey: SettingsKey.vpnHoldOff) as? Bool ?? true
        let runner = runner
        let previous = commandChains[id]
        // WORKAROUND: scutil start/stop for one service are not ordered by the system; run them in click order.
        commandChains[id] = Task { [weak self] in
            await previous?.value
            let ok = await Task.detached { () -> Bool in
                if turningOffNow {
                    let stopped = runner([Self.scutil, "--nc", "stop", id]).ok
                    if holdOff {
                        _ = runner([Self.networksetup, "-setnetworkserviceenabled", name, "off"])
                    }
                    return stopped
                }
                if !wasEnabled {
                    _ = runner([Self.networksetup, "-setnetworkserviceenabled", name, "on"])
                }
                return runner([Self.scutil, "--nc", "start", id]).ok
            }.value
            guard let self else { return }
            if self.tokens[id] == token {
                if ok { self.commandDoneAt[id] = Date() } else { self.clearTarget(id) }
            }
            self.refresh()
        }
    }

    /// Switches a service on or off in the network set. `networksetup` takes the
    /// name the user sees, which is the quoted name `scutil --nc list` prints.
    private nonisolated static func setService(_ name: String, enabled: Bool) {
        _ = run([networksetup, "-setnetworkserviceenabled", name, enabled ? "on" : "off"])
    }

    // MARK: - The vendor's window

    /// Brings up the app that owns this configuration. Nothing else in Hop needs
    /// the app — this is for the times you want the vendor's own screen, to pick
    /// a country or change a setting.
    func openApp(for configuration: VPNConfiguration) {
        guard !Snapshot.active, !demo, let bundle = configuration.bundleIdentifier,
              let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundle) else { return }
        // Going to the vendor's own screen means the switch there has to work, so
        // a configuration Hop is holding out of the network set goes back in
        // first: a client that cannot connect from its own window would look
        // broken, and Hop would be the reason.
        if !configuration.isEnabled {
            let name = configuration.name
            Task { await Task.detached { Self.setService(name, enabled: true) }.value }
        }
        let options = NSWorkspace.OpenConfiguration()
        options.activates = true
        NSWorkspace.shared.openApplication(at: url, configuration: options) { [weak self] _, _ in
            Task { @MainActor in
                self?.openedApp = bundle
                self?.watchForWindowClose(bundle)
            }
        }
    }

    /// Quits the app once its last window is gone.
    ///
    /// The window list comes from the window server (no permission needed — the
    /// titles and contents are never read, only the count), because an app with
    /// no windows is still a running app and there is no notification for
    /// "the user closed the last one".
    private func watchForWindowClose(_ bundle: String) {
        windowWatch?.invalidate()
        var sawAWindow = false
        var emptyTicks = 0
        var seenAt: Date?
        let timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            Task { @MainActor in
                guard let app = NSRunningApplication
                    .runningApplications(withBundleIdentifier: bundle).first else {
                    self.finishWatching()   // the user quit it themselves
                    return
                }
                if Self.normalWindowCount(pid: app.processIdentifier) > 0 {
                    if !sawAWindow { seenAt = Date() }
                    sawAWindow = true
                    emptyTicks = 0
                    return
                }
                // A window can blink out of the list for a tick — during a
                // resize, a sheet, the app's own startup animation — and
                // quitting on the first empty frame closed the app right after
                // it opened. Wait for three quiet ticks, and never within two
                // seconds of the window first appearing.
                guard sawAWindow, let seenAt, Date().timeIntervalSince(seenAt) > 2 else { return }
                emptyTicks += 1
                guard emptyTicks >= 3 else { return }
                app.terminate()
                self.finishWatching()
            }
        }
        timer.tolerance = 0.3
        windowWatch = timer
    }

    private func finishWatching() {
        windowWatch?.invalidate()
        windowWatch = nil
        openedApp = nil
    }

    /// Ordinary windows only: a menu-bar item and a status popover live on higher
    /// layers and must not count as "the window is still open".
    private nonisolated static func normalWindowCount(pid: pid_t) -> Int {
        let listed = CGWindowListCopyWindowInfo(
            [.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] ?? []
        return listed.filter { window in
            (window[kCGWindowOwnerPID as String] as? pid_t) == pid
                && (window[kCGWindowLayer as String] as? Int) == 0
        }.count
    }

    /// Looks up what the owning app is called on this Mac — the localized name
    /// the user sees in Finder, not the bundle's internal one.
    private nonisolated static func named(_ configuration: VPNConfiguration) -> VPNConfiguration {
        guard let bundle = configuration.bundleIdentifier,
              let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundle) else {
            return configuration
        }
        var out = configuration
        out.appName = FileManager.default.displayName(atPath: url.path)
        return out
    }

    // MARK: - Running the tool

    /// The same command, off whatever actor asked for it. Every caller in the
    /// module goes through this: the process blocks, and the main thread is
    /// drawing a panel.
    private nonisolated static func runOffMain(_ arguments: [String]) async -> String {
        await Task.detached { run(arguments) }.value
    }

    private nonisolated static func run(_ arguments: [String]) -> String {
        runChecked(arguments).output
    }

    // WORKAROUND: `scutil --nc start` leaves an L2TP/IPSec session without its shared secret ("The IPSec Shared Secret is missing"); the same start through SystemConfiguration reads it from the keychain.
    nonisolated static func execute(_ arguments: [String], start: (String) -> Bool = startConnection,
                                    run: ([String]) -> (output: String, ok: Bool) = runChecked) -> (output: String, ok: Bool) {
        if arguments.count == 4, Array(arguments.prefix(3)) == [scutil, "--nc", "start"] { return ("", start(arguments[3])) }
        return run(arguments)
    }

    private nonisolated static func startConnection(_ serviceID: String) -> Bool {
        guard let connection = SCNetworkConnectionCreateWithServiceID(nil, serviceID as CFString, nil, nil) else { return false }
        return SCNetworkConnectionStart(connection, nil, true)
    }

    private nonisolated static func runChecked(_ arguments: [String]) -> (output: String, ok: Bool) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: arguments[0])
        process.arguments = Array(arguments.dropFirst())
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = Pipe()
        do {
            try process.run()
        } catch {
            log.error("scutil failed: \(error.localizedDescription, privacy: .public)")
            return ("", false)
        }
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        return (String(data: data, encoding: .utf8) ?? "", process.terminationStatus == 0)
    }
}
