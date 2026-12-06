import AppKit
import Combine
import OSLog
import SwiftUI
import HopCore

/// Rounds the preferred size up to whole points: fractional SwiftUI text
/// heights otherwise land the popover frame on a half pixel and the whole
/// panel (most visibly the header icons) jiggles 1px between tabs.
@MainActor
private final class FirstMousePanelView: NSHostingView<AnyView> {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}

@MainActor
private final class NonactivatingTabView: NSView {
    var buttonAtPoint: ((NSPoint) -> (UUID, NSRect)?)?
    var onClick: ((UUID) -> Void)?
    private var pressedButton: UUID?
    private var hoveredRect: NSRect?
    private var trackingArea: NSTrackingArea?

    override var isFlipped: Bool { true }
    override var needsPanelToBecomeKey: Bool { false }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let trackingArea { removeTrackingArea(trackingArea) }
        let area = NSTrackingArea(
            rect: bounds,
            options: [.mouseEnteredAndExited, .mouseMoved, .activeAlways, .inVisibleRect],
            owner: self, userInfo: nil)
        addTrackingArea(area)
        trackingArea = area
    }

    override func draw(_ dirtyRect: NSRect) {
        guard let hoveredRect else { return }
        NSColor(Theme.hoverBg).setFill()
        NSBezierPath(roundedRect: hoveredRect, xRadius: 6, yRadius: 6).fill()
    }

    override func mouseMoved(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        let rect = buttonAtPoint?(point)?.1
        if hoveredRect != rect {
            hoveredRect = rect
            needsDisplay = true
        }
        (rect == nil ? NSCursor.arrow : NSCursor.pointingHand).set()
    }

    override func mouseExited(with event: NSEvent) {
        hoveredRect = nil
        pressedButton = nil
        needsDisplay = true
        NSCursor.arrow.set()
    }

    override func mouseDown(with event: NSEvent) {
        pressedButton = buttonAtPoint?(convert(event.locationInWindow, from: nil))?.0
    }

    override func mouseUp(with event: NSEvent) {
        defer { pressedButton = nil }
        let releasedButton = buttonAtPoint?(convert(event.locationInWindow, from: nil))?.0
        if releasedButton == pressedButton, let releasedButton {
            onClick?(releasedButton)
        }
    }
}

@MainActor
private final class NonactivatingTabPanel: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

@MainActor
final class IntegralSizeHostingController: NSHostingController<AnyView> {
    func configureForPopover() {
        enableExplicitPopoverSizing()
        enableFirstMouse()
    }

    func enableFirstMouse() {
        view = FirstMousePanelView(rootView: rootView)
    }

    func enableExplicitPopoverSizing() {
        sizingOptions = []
    }

    override var preferredContentSize: NSSize {
        get { super.preferredContentSize }
        set {
            super.preferredContentSize = NSSize(
                width: newValue.width.rounded(.up),
                height: newValue.height.rounded(.up)
            )
        }
    }
}

@MainActor
final class PasteActivationGate {
    let targetPID: pid_t
    private(set) var pending = true

    init(targetPID: pid_t) { self.targetPID = targetPID }

    func consume(activatedPID: pid_t) -> Bool {
        guard pending, activatedPID == targetPID else { return false }
        pending = false
        return true
    }

    func cancel() { pending = false }
}

/// Native status item: left click shows the popover with the panel,
/// right click shows the context menu (open / about / settings / quit).
@MainActor
final class StatusItemController: NSObject, NSPopoverDelegate {
    private let model: AppModel
    private let statusItem: NSStatusItem
    private let popover = NSPopover()
    private var explicitPopoverClose = false
    private var outsideClickProbe: Any?
    private var diagnosticMouseProbe: Any?
    private var diagnosticDragObserved = false
    private var pasteActivationObserver: NSObjectProtocol?
    private var pasteActivationGate: PasteActivationGate?
    private var popoverResizeScheduled = false
    private var pendingPanelSize: NSSize?
    private var focusYieldPending = false
    private var tabPanel: NonactivatingTabPanel?
    private var cancellable: AnyCancellable?
    private var clockCancellable: AnyCancellable?
    /// Redraws the icon when the menu bar's appearance changes under it.
    private var appearanceObserver: NSKeyValueObservation?
    private var statsCancellable: AnyCancellable?
    /// Runs only across a handover between two clocks sharing the bar.
    private var fadeTicker: Timer?
    private var readingTicker: Timer?
    private var vpnCancellable: AnyCancellable?
    private var cachedReadingsRaw = ""
    private var cachedReadings = MenuBarReadings()
    private var readingWidth: CGFloat = 0
    private var frozenReadingWidth: CGFloat?
    private var frozenReadingLayout: MenuBarReadings?
    private var frozenReadingRotation: Bool?

    private var readingSettings: MenuBarReadings {
        let raw = UserDefaults.standard.string(forKey: SettingsKey.menuBarReadings) ?? ""
        if raw != cachedReadingsRaw {
            cachedReadingsRaw = raw
            cachedReadings = MenuBarReadings.decode(raw)
        }
        return cachedReadings
    }

    init(model: AppModel, statusItem injectedItem: NSStatusItem? = nil) {
        self.model = model
        statusItem = injectedItem ?? NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        super.init()

        popover.behavior = .transient
        popover.delegate = self
        popover.animates = false
        // top alignment: with the height rounded up, the sub-point leftover
        // goes to the bottom edge instead of re-centering the content
        let host = IntegralSizeHostingController(rootView: AnyView(
            PanelView().environmentObject(model)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .hopLayoutDirection()
        ))
        // SPEC: docs/spec.md, panel height is driven by the measured chrome and content.
        // macOS 27 can restore the old height after an explicit popover resize if
        // the hosting controller still publishes its own ideal-size constraint.
        host.configureForPopover()
        // no size animation: switching tabs doesn't "slide" from bottom to top
        popover.animates = false
        host.view.layoutSubtreeIfNeeded()
        popover.contentViewController = host
        popover.contentSize = Self.integral(host.view.fittingSize)

        if let button = statusItem.button {
            button.target = self
            button.action = #selector(handleClick)
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
            installAccessoryPressMonitor()
            // A decorated icon is a bitmap, so it has to be redrawn when the bar
            // changes colour under it — switching to a full-screen window with
            // the other appearance, or the system flipping at sunset.
            appearanceObserver = button.observe(\.effectiveAppearance, options: [.new]) {
                [weak self] _, _ in
                Task { @MainActor in self?.appearanceChanged() }
            }
        }

        cancellable = model.objectWillChange
            .receive(on: RunLoop.main)
            .sink { [weak self] in self?.setNeedsRefresh() }
        // SPEC: docs/spec.md — "What a running clock costs", the bar's own stream.
        clockCancellable = model.barChanged
            .receive(on: RunLoop.main)
            .sink { [weak self] in self?.setNeedsRefresh() }
        vpnCancellable = model.vpn.objectWillChange
            .receive(on: RunLoop.main)
            .sink { [weak self] in self?.setNeedsRefresh() }
        // the monitor's red zone is refreshed by the background stats tick
        statsCancellable = model.stats.objectWillChange
            .receive(on: RunLoop.main)
            .sink { [weak self] in self?.setNeedsRefresh() }
        NotificationCenter.default.addObserver(
            forName: UserDefaults.didChangeNotification, object: nil, queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.setNeedsRefresh()
                self?.applyTheme()
            }
        }
        model.closePanel = { [weak self] in self?.closePopover() }
        model.pasteIntoPreviousApp = { [weak self] in self?.pasteIntoPreviousApp() }
        model.reopenPanel = { [weak self] screen in
            guard let self, !self.popover.isShown else { return }
            self.togglePopover(opening: screen)
        }
        // the updater treats an open panel as active use and won't relaunch under it
        model.isPanelOpen = { [weak self] in self?.popover.isShown ?? false }
        model.panelFocusChanged = { [weak self] in self?.maybeReturnFocus() }
        model.panelContentSizeChanged = { [weak self] size in self?.schedulePopoverResize(to: size) }
        model.panelContentSizeWillChange = { [weak self] size in self?.resizePopoverNow(to: size) }
        model.panelTabGeometryChanged = { [weak self] in self?.syncTabPanelFrame() }
        // belt and suspenders: click pings cover most paths, but ANY way Hop
        // becomes the active app while the panel is open (tab switches,
        // scrolls, AppKit quirks) must also hand the keyboard back — voice
        // tools and dictation target whichever app is frontmost
        NotificationCenter.default.addObserver(
            forName: NSApplication.didBecomeActiveNotification, object: nil, queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                guard let self, self.popover.isShown else { return }
                self.focusYieldPending = false
                PanelFrameLog.write("becameActive", "keyPanel=\(NSApp.keyWindow === self.popover.contentViewController?.view.window)")
                // let the click that activated us finish first: focus fields
                // and editUnit update on the same runloop turn
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                    // The app was re-activated by clicking one of its OWN real
                    // windows (settings/about/converter/…) — that window is now
                    // key. The panel is a transient popover: it must not stay
                    // glued on its elevated level above the clicked window, or
                    // it resurfaces there on the next activation. Close it,
                    // just as an outside click does. A genuine summon yields
                    // activation back to the previous app first, so the key
                    // window is nil (or the panel itself) here and the panel is
                    // kept.
                    let panelWindow = self.popover.contentViewController?.view.window
                    if let key = NSApp.keyWindow, key !== panelWindow {
                        self.closePopover()
                        return
                    }
                    self.maybeReturnFocus()
                }
            }
        }
        NotificationCenter.default.addObserver(
            forName: NSApplication.didResignActiveNotification, object: nil, queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                guard self?.popover.isShown == true else { return }
                self?.focusYieldPending = false
                PanelFrameLog.write("resignedActive", "panelShown=true")
            }
        }
        // once the panel closes, put the countdown back into the menu bar
        NotificationCenter.default.addObserver(
            forName: NSPopover.willCloseNotification, object: popover, queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                if let outsideClickProbe = self?.outsideClickProbe {
                    NSEvent.removeMonitor(outsideClickProbe)
                    self?.outsideClickProbe = nil
                }
                if let diagnosticMouseProbe = self?.diagnosticMouseProbe {
                    NSEvent.removeMonitor(diagnosticMouseProbe)
                    self?.diagnosticMouseProbe = nil
                }
                self?.diagnosticDragObserved = false
                PanelFrameLog.write("willClose", "active=\(NSApp.isActive)")
                // closing the panel starts the idle countdown for the updater
                self?.model.activity.note()
                self?.frozenTitleLength = nil
                self?.thawMenuBarReadings()
                self?.panelOriginX = nil
                self?.popoverAnchor?.close()
                self?.popoverAnchor = nil
                self?.previousApp = nil
                self?.model.panelKeyboardCaptured = false
                self?.model.panelTabHitRect = nil
                self?.model.panelTabButtonRects.removeAll()
                self?.tabPanel?.orderOut(nil)
                self?.model.setPanelVisible(false, surface: "popover")
                self?.refreshButton()
            }
        }
        // growing content (expanded clipboard) → AppKit recalculates the popover and
        // may lose the custom positioningRect, re-centering the arrow
        // on the whole button — the panel drifts sideways. Re-attach the anchor ONLY
        // on a real horizontal drift: unconditionally re-anchoring on every
        // resize made the panel jitter vertically during normal downward growth
        NotificationCenter.default.addObserver(
            forName: NSWindow.didResizeNotification, object: nil, queue: .main
        ) { [weak self] note in
            Task { @MainActor in
                guard let self, self.popover.isShown,
                      let panelWindow = self.popover.contentViewController?.view.window,
                      (note.object as? NSWindow) === panelWindow else { return }
                let x = panelWindow.frame.origin.x
                if let known = self.panelOriginX {
                    if abs(known - x) > 0.5 {
                        self.realignPopover(reason: "realign-h")
                        self.panelOriginX = panelWindow.frame.origin.x
                    }
                } else {
                    self.panelOriginX = x
                }
                self.restorePopoverTop()
                self.syncTabPanelFrame()
            }
        }
        // WORKAROUND: on macOS 27 this move observer is what keeps the tab strip's
        // panel on the popover; the frame log beside it is the diagnostic part.
        NotificationCenter.default.addObserver(
            forName: NSWindow.didMoveNotification, object: nil, queue: .main
        ) { [weak self] note in
            Task { @MainActor in
                guard let self,
                      let panelWindow = self.popover.contentViewController?.view.window,
                      (note.object as? NSWindow) === panelWindow else { return }
                self.debugLogPanelAnchor("move-before-restore")
                self.restorePopoverTop()
                self.debugLogPanelFrame("move", frame: panelWindow.frame)
                self.syncTabPanelFrame()
            }
        }
        NotificationCenter.default.addObserver(
            forName: NSWindow.didResizeNotification, object: nil, queue: .main
        ) { [weak self] note in
            Task { @MainActor in
                guard let self,
                      let panelWindow = self.popover.contentViewController?.view.window,
                      (note.object as? NSWindow) === panelWindow else { return }
                self.debugLogPanelFrame("resize", frame: panelWindow.frame)
            }
        }
        applyTheme()
        refreshButton()
    }

    /// Menu bar title length, frozen while the panel is open
    /// (nil — panel closed, width is free to change).
    private var frozenTitleLength: Int?

    /// Which clocks the bar was showing when the panel opened (nil — closed).
    /// The SET is frozen, not just the width: a reading appearing mid-session
    /// would resize the button and drag the attached panel with it, and a
    /// reading VANISHING would leave the space it was padded to standing empty.
    /// A stopped timer keeps its slot and shows what it stopped at until the
    /// panel is closed.
    private var frozenSlots: [BarSlot]?

    /// A clock with something to say in the bar. The tracked task carries its
    /// identity, so its figure survives the task being stopped.
    private enum BarSlot: Equatable {
        case engine
        case tracker(UUID)
        case metric(MenuBarMetric)
    }

    /// Whole-point size: a fractional SwiftUI height lands the popover
    /// frame on a half pixel and the panel content jiggles 1px between tabs.
    private static func integral(_ size: NSSize) -> NSSize {
        NSSize(width: size.width.rounded(.up), height: size.height.rounded(.up))
    }

    private func clampedToPanelScreen(_ size: NSSize) -> NSSize {
        PanelHeightLimit.clamp(size, screenVisibleHeight: model.panelScreenVisibleHeight)
    }

    /// Reference X of the panel window: a change during resize = lost anchor.
    private var panelOriginX: CGFloat?
    private var panelTopY: CGFloat?

    /// The app that was frontmost when the panel opened: the panel is
    /// keyboard-transparent, so focus keeps going back to that app.
    private var previousApp: NSRunningApplication?

    /// Give the keyboard back to the app under the panel — unless the panel
    /// is actually typing (digit entry, the clipboard search field) or focus
    /// has legitimately moved to another Hop window (settings, converter).
    func maybeReturnFocus() {
        guard popover.isShown else { return }
        PanelFrameLog.write("focusPing", "active=\(NSApp.isActive) captured=\(model.panelKeyboardCaptured)")
        guard !model.panelKeyboardCaptured else { return }
        let panelWindow = popover.contentViewController?.view.window
        // a focused text field (field editor) means real typing — keep it
        if let responder = panelWindow?.firstResponder, responder is NSText { return }
        if let panelWindow { panelPreventsActivation = Self.preventActivation(of: panelWindow) }
        guard NSApp.isActive, !focusYieldPending else { return }
        if let key = NSApp.keyWindow, key !== panelWindow { return }
        guard let previousApp, !previousApp.isTerminated,
              previousApp.processIdentifier != ProcessInfo.processInfo.processIdentifier
        else { return }
        PanelFrameLog.write("focusYield", "active=\(NSApp.isActive) prevents=\(panelPreventsActivation)")
        focusYieldPending = true
        if panelPreventsActivation {
            NSApp.deactivate()
            return
        }
        NSApp.yieldActivation(to: previousApp)
        previousApp.activate()
    }

    private var panelPreventsActivation = false

    // WORKAROUND: macOS 27 activates Hop on any popover click, and NSPopover drops
    // the nonactivating flag. SPEC: docs/spec.md — "Hard invariants of the panel".
    static func preventActivation(of window: NSWindow, prevented: Bool = true) -> Bool {
        guard #available(macOS 27.0, *) else { return false }
        let selector = Selector(("_setPreventsActivation:"))
        guard window.responds(to: selector) else { return false }
        typealias Setter = @convention(c) (AnyObject, Selector, Bool) -> Void
        unsafeBitCast(window.method(for: selector), to: Setter.self)(window, selector, prevented)
        return true
    }

    private func pasteIntoPreviousApp() {
        guard let target = previousApp, !target.isTerminated,
              target.processIdentifier != ProcessInfo.processInfo.processIdentifier else {
            PanelFrameLog.write("paste", "missing previous app")
            return
        }
        cancelPendingPaste()
        let gate = PasteActivationGate(targetPID: target.processIdentifier)
        pasteActivationGate = gate
        closePopover()
        PanelFrameLog.write("paste", "waiting for app pid=\(target.processIdentifier) active=\(target.isActive)")

        if target.isActive {
            DispatchQueue.main.async { [weak self] in
                self?.finishPasteActivation(pid: target.processIdentifier)
            }
            return
        }
        pasteActivationObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main
        ) { [weak self] note in
            guard let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
            else { return }
            Task { @MainActor in
                guard let self, self.pasteActivationGate === gate else { return }
                if app.processIdentifier == gate.targetPID {
                    self.finishPasteActivation(pid: app.processIdentifier)
                } else {
                    PanelFrameLog.write("paste", "another app activated; cancelled")
                    self.cancelPendingPaste()
                }
            }
        }
        NSApp.yieldActivation(to: target)
        if !target.activate() && !target.isActive {
            PanelFrameLog.write("paste", "activation refused pid=\(target.processIdentifier)")
            cancelPendingPaste()
        } else if target.isActive {
            DispatchQueue.main.async { [weak self] in
                self?.finishPasteActivation(pid: target.processIdentifier)
            }
        }
    }

    private func finishPasteActivation(pid: pid_t) {
        guard let gate = pasteActivationGate, gate.consume(activatedPID: pid) else { return }
        guard NSWorkspace.shared.frontmostApplication?.processIdentifier == pid else {
            PanelFrameLog.write("paste", "target lost focus pid=\(pid)")
            cancelPendingPaste()
            return
        }
        cancelPendingPaste()
        let source = CGEventSource(stateID: .combinedSessionState)
        let down = CGEvent(keyboardEventSource: source, virtualKey: 9, keyDown: true)
        let up = CGEvent(keyboardEventSource: source, virtualKey: 9, keyDown: false)
        down?.flags = .maskCommand
        up?.flags = .maskCommand
        down?.post(tap: .cghidEventTap)
        up?.post(tap: .cghidEventTap)
        PanelFrameLog.write("paste", "posted pid=\(pid) down=\(down != nil) up=\(up != nil)")
    }

    private func cancelPendingPaste() {
        pasteActivationGate?.cancel()
        pasteActivationGate = nil
        if let pasteActivationObserver {
            NSWorkspace.shared.notificationCenter.removeObserver(pasteActivationObserver)
            self.pasteActivationObserver = nil
        }
    }

    private func realignPopover(reason: String) {
        debugLogPanelAnchor("realign-before-\(reason)")
        if let panelWindow = popover.contentViewController?.view.window {
            debugLogPanelFrame(reason, frame: panelWindow.frame)
        }
        popoverAnchor?.realign(popover)
        debugLogPanelAnchor("realign-after-\(reason)")
    }

    /// Icon zone within the status item button: the popover arrow always points at the star.
    static func iconAnchor(_ button: NSStatusBarButton) -> NSRect {
        // the exact image frame from the cell — dead-center at any padding
        // and title width; fixed 28pt drifted when the insets changed
        if let cell = button.cell as? NSButtonCell {
            let rect = cell.imageRect(forBounds: button.bounds)
            if rect.width > 0 {
                return NSRect(x: rect.minX, y: rect.minY,
                              width: min(rect.width, MenuBarIcon.canvasSize.width), height: rect.height)
            }
        }
        return NSRect(x: 0, y: 0, width: MenuBarIcon.canvasSize.width, height: button.bounds.height)
    }

    /// true when the status item is actually visible in the menu bar.
    /// Menu bar managers (Ice, Bartender, Hidden Bar) hide items by
    /// collapsing them to zero width or moving their window off-screen.
    private static func buttonIsVisible(_ button: NSStatusBarButton) -> Bool {
        guard let window = button.window, window.frame.width > 1 else { return false }
        return NSScreen.screens.contains { $0.frame.intersects(window.frame) }
    }

    private var popoverAnchor: PanelPopoverAnchor?

    /// The popover theme follows the settings / system choice.
    func applyTheme() {
        let wanted: NSAppearance.Name = Theme.isDark ? .darkAqua : .aqua
        guard popover.appearance?.name != wanted else { return }
        popover.appearance = NSAppearance(named: wanted)
    }

    // MARK: - Clicks

    /// Set with the accessory: takes a click the button received over the accessory and says whether it used it.
    var accessoryClick: ((NSPoint, TimeInterval) -> Bool)?

    /// Set with the accessory: told where a left press landed, in the accessory's coordinates.
    var accessoryPress: ((NSPoint) -> Void)?
    private var accessoryPressMonitor: Any?

    private func accessoryPoint(for event: NSEvent) -> NSPoint? {
        guard let button = statusItem.button, let accessory = shownAccessory, event.window === button.window else { return nil }
        let point = accessory.convert(button.convert(event.locationInWindow, from: nil), from: button)
        return accessory.bounds.contains(point) ? point : nil
    }

    private func installAccessoryPressMonitor() {
        accessoryPressMonitor = NSEvent.addLocalMonitorForEvents(matching: .leftMouseDown) { [weak self] event in
            MainActor.assumeIsolated {
                // Outside the accessory counts as a press on the Hop icon.
                guard let self else { return }
                self.accessoryPress?(self.accessoryPoint(for: event) ?? NSPoint(x: -1, y: -1))
            }
            return event
        }
    }

    @objc private func handleClick() {
        let event = NSApp.currentEvent
        // Only a left click can belong to a glyph; a right click opens the context menu anywhere on the item.
        if let event, event.type == .leftMouseUp, let button = statusItem.button,
           let point = accessoryPoint(for: event), accessoryClick?(point, event.timestamp) == true {
            button.highlight(false)
            return
        }
        if event?.type == .rightMouseUp {
            showContextMenu()
        } else {
            togglePopover()
        }
    }

    /// For the global hotkey.
    func togglePanel() {
        togglePopover()
    }

    static func shouldClosePopover(pointer: NSPoint, panelFrame: NSRect?, explicit: Bool,
                                   keyboardEvent: Bool = false,
                                   statusButtonFrame: NSRect? = nil) -> Bool {
        explicit || keyboardEvent || (!(panelFrame?.contains(pointer) ?? false)
            && !(statusButtonFrame?.contains(pointer) ?? false))
    }

    private var statusButtonScreenFrame: NSRect? {
        guard let button = statusItem.button, Self.buttonIsVisible(button),
              let window = button.window else { return nil }
        return window.convertToScreen(button.convert(button.bounds, to: nil))
    }

    func popoverShouldClose(_ popover: NSPopover) -> Bool {
        let pointer = NSEvent.mouseLocation
        let frame = popover.contentViewController?.view.window?.frame
        let keyboardEvent = NSApp.currentEvent?.type == .keyDown
        let result = Self.shouldClosePopover(pointer: pointer, panelFrame: frame,
                                             explicit: explicitPopoverClose,
                                             keyboardEvent: keyboardEvent,
                                             statusButtonFrame: statusButtonScreenFrame)
        PanelFrameLog.write("shouldClose", "pointer=\(pointer) frame=\(String(describing: frame)) explicit=\(explicitPopoverClose) key=\(keyboardEvent) active=\(NSApp.isActive) result=\(result)")
        return result
    }

    func popoverDidClose(_ notification: Notification) { syncAccessory() }

    private func closePopover() {
        explicitPopoverClose = true
        defer { explicitPopoverClose = false }
        popover.close()
    }

    private func togglePopover(opening screen: PanelView.InitialScreen? = nil) {
        // Reaching for Hop while the keyboard is locked IS the way out: the
        // mark in the menu bar says why the keys do nothing, and opening the
        // panel lets go of them. The unlock plays its own cue.
        if model.keyboardLock.isLocked {
            model.keyboardLock.unlock()
        }
        if let screen {
            model.openTab = screen
        }
        if popover.isShown {
            if screen == nil { closePopover() }
            return
        }
        guard let button = statusItem.button else { return }
        // freeze the button width while the panel is open: the countdown keeps
        // ticking (monospaced font), and on state changes the string is
        // padded with spaces to the same length — geometry stays constant,
        // so there is simply nothing to make the panel drift
        frozenTitleLength = button.attributedTitle.string.count
        // Whether the TIMER time was showing — decided from the timer state, NOT
        // from "is the title non-empty": the torrent glance arrow (↓/↑) also fills
        // the title, and treating that as "time visible" wrongly surfaced the
        // countdown while the timer was off, which shifted the panel on open.
        freezeMenuBarReadings()
        // windows left open (converter mid-batch etc.) come back with the panel:
        // they sink behind other apps and clicking the star is how users return
        model.raiseOpenWindows?()
        presentPopover()
        refreshButton() // freeze the width immediately, without waiting for a tick
    }

    private func presentPopover() {
        guard !popover.isShown, let button = statusItem.button else { return }
        panelTopY = nil
        model.panelScreenVisibleHeight = PanelHeightLimit.screenVisibleHeight(
            iconVisible: Self.buttonIsVisible(button),
            iconScreen: button.window?.screen?.visibleFrame.height,
            primaryScreen: NSScreen.screens.first?.visibleFrame.height)
        PanelFrameLog.write("screen", "panel=\(String(describing: model.panelScreenVisibleHeight)) main=\(String(describing: NSScreen.main?.visibleFrame.height))")
        model.setPanelVisible(true, surface: "popover") // before the size is measured
        model.activity.note() // opening the panel is active use
        // opening the panel acknowledges a finished timer: the bar bell and the
        // digits stop blinking and settle steady (the state stays finished).
        model.engine.acknowledgeFinish()

        // the app that was frontmost before the icon click: we give focus back
        // to it so system dictation/paste go there, not into the panel
        previousApp = NSWorkspace.shared.frontmostApplication
        // pin the content size BEFORE showing: if NSPopover refines the size
        // after appearing, it re-centers itself — the panel jerks sideways
        if let view = popover.contentViewController?.view {
            view.layoutSubtreeIfNeeded()
            popover.contentSize = clampedToPanelScreen(Self.integral(view.fittingSize))
        }
        let anchorRect: NSRect
        if Self.buttonIsVisible(button), let window = button.window {
            anchorRect = window.convertToScreen(button.convert(Self.iconAnchor(button), to: nil))
        } else if let screen = NSScreen.screens.first {
            let frame = screen.visibleFrame
            anchorRect = NSRect(x: frame.maxX - 44, y: frame.maxY - 2, width: 2, height: 2)
        } else { return }
        popoverAnchor = PanelPopoverAnchor(screenRect: anchorRect)
        popoverAnchor?.show(popover)
        if let panelWindow = popover.contentViewController?.view.window {
            debugLogPanelFrame("shown", frame: panelWindow.frame)
            panelPreventsActivation = Self.preventActivation(of: panelWindow)
            debugLogPanelAnchor("shown-context")
            // SPEC: docs/spec.md — "Tooltips": the panel is hovered while another app is in front.
            panelWindow.allowsToolTipsWhenApplicationIsInactive = true
        }
        syncTabPanelFrame()
        if PanelFrameLog.enabled, diagnosticMouseProbe == nil {
            diagnosticMouseProbe = NSEvent.addLocalMonitorForEvents(
                matching: [.leftMouseDown, .leftMouseDragged, .leftMouseUp]
            ) { [weak self] event in
                guard let self, self.popover.isShown,
                      event.window === self.popover.contentViewController?.view.window else { return event }
                if event.type == .leftMouseDragged, self.diagnosticDragObserved { return event }
                self.diagnosticDragObserved = event.type == .leftMouseDragged
                PanelFrameLog.write("panelMouse", "type=\(event.type.rawValue) point=\(event.locationInWindow) active=\(NSApp.isActive) captured=\(self.model.panelKeyboardCaptured)")
                return event
            }
        }
        if outsideClickProbe == nil {
            outsideClickProbe = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] event in
                let pointer = NSEvent.mouseLocation
                Task { @MainActor in
                    guard let self else { return }
                    PanelFrameLog.write("globalClick", "type=\(event.type.rawValue) pointer=\(pointer) frame=\(String(describing: self.popover.contentViewController?.view.window?.frame)) shown=\(self.popover.isShown) active=\(NSApp.isActive)")
                    guard self.popover.isShown,
                          Self.shouldClosePopover(pointer: pointer,
                                                  panelFrame: self.popover.contentViewController?.view.window?.frame,
                                                  explicit: false,
                                                  statusButtonFrame: self.statusButtonScreenFrame) else { return }
                    self.closePopover()
                }
            }
            PanelFrameLog.write("globalMonitor", "installed=\(outsideClickProbe != nil)")
        }
        // return focus to the previous app: the panel stays visible
        // (transient doesn't close on programmatic activation), and the keyboard
        // is back with that app. Clicking inside the panel refocuses it — digit input still works
        if let previousApp,
           previousApp.processIdentifier != ProcessInfo.processInfo.processIdentifier {
            NSApp.yieldActivation(to: previousApp)
            previousApp.activate()
        }
        // do NOT grab the keyboard on open: dictation and Cmd+V must keep
        // flowing into the app underneath. The panel becomes key on its own
        // when the user clicks its input field/display
        panelOriginX = popover.contentViewController?.view.window?.frame.origin.x
        panelTopY = popover.contentViewController?.view.window?.frame.maxY
        restorePopoverTop()
    }

    private func restorePopoverTop() {
        guard popover.isShown, let top = panelTopY,
              let window = popover.contentViewController?.view.window else { return }
        let screen = popoverAnchor?.screen
        guard let visibleFrame = (screen ?? NSScreen.screens.first)?.visibleFrame else { return }
        let corrected = PanelPopoverGeometry.anchoredFrame(window.frame, top: top,
                                                           visibleFrame: visibleFrame)
        guard abs(corrected.origin.y - window.frame.origin.y) > 0.5 else { return }
        window.setFrameOrigin(corrected.origin)
    }

    private func schedulePopoverResize(to size: NSSize) {
        guard popover.isShown else { return }
        pendingPanelSize = clampedToPanelScreen(Self.integral(size))
        guard !popoverResizeScheduled else { return }
        popoverResizeScheduled = true
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.popoverResizeScheduled = false
            guard self.popover.isShown, let desired = self.pendingPanelSize else { return }
            self.pendingPanelSize = nil
            let previous = self.popover.contentSize
            PanelFrameLog.write("resizePreferred", "desired=\(desired) previous=\(previous) frame=\(String(describing: self.popover.contentViewController?.view.window?.frame))")
            guard desired.width > 0, desired.height > 0,
                  PanelPopoverSizing.apply(desired, to: self.popover) else { return }
            self.restorePopoverTop()
            PanelFrameLog.write("resizeApplied", "content=\(self.popover.contentSize) frame=\(String(describing: self.popover.contentViewController?.view.window?.frame))")
        }
    }

    private func resizePopoverNow(to size: NSSize) {
        guard popover.isShown else { return }
        let desired = clampedToPanelScreen(Self.integral(size))
        guard desired.width > 0, desired.height > 0 else { return }
        pendingPanelSize = nil
        PanelPopoverSizing.apply(desired, to: popover)
        restorePopoverTop()
        PanelFrameLog.write("preResize", "content=\(popover.contentSize) frame=\(String(describing: popover.contentViewController?.view.window?.frame))")
    }

    // WORKAROUND: macOS 27 activates an NSPopover on tab clicks even when its
    // window declines key status; a nonactivating panel handles only the tabs.
    private func syncTabPanelFrame() {
        guard #available(macOS 27.0, *), popover.isShown,
              let host = popover.contentViewController?.view,
              let window = host.window,
              let rect = model.panelTabHitRect,
              rect.width > 0, rect.height > 0,
              rect.minX >= 0, rect.minY >= 0,
              rect.maxX <= host.bounds.maxX,
              rect.maxY <= host.bounds.maxY else {
            tabPanel?.orderOut(nil)
            return
        }
        let frame = Self.tabPanelFrame(in: window.frame, for: rect)
        if tabPanel == nil {
            let panel = NonactivatingTabPanel(
                contentRect: frame, styleMask: [.borderless, .nonactivatingPanel],
                backing: .buffered, defer: false)
            panel.isOpaque = false
            // WORKAROUND: WindowServer passes clicks through a fully transparent
            // window; a one-percent tint receives them without a visible overlay.
            panel.backgroundColor = NSColor.black.withAlphaComponent(0.01)
            panel.ignoresMouseEvents = false
            panel.hasShadow = false
            panel.hidesOnDeactivate = false
            panel.becomesKeyOnlyIfNeeded = true
            panel.isReleasedWhenClosed = false
            let view = NonactivatingTabView(frame: NSRect(origin: .zero, size: frame.size))
            view.buttonAtPoint = { [weak self] point in self?.tabButton(at: point) }
            view.onClick = { [weak self] id in self?.handleTabPanelClick(id) }
            panel.contentView = view
            panel.acceptsMouseMovedEvents = true
            tabPanel = panel
        }
        guard let tabPanel else { return }
        tabPanel.level = NSWindow.Level(rawValue: window.level.rawValue + 1)
        tabPanel.collectionBehavior = window.collectionBehavior
        if tabPanel.frame != frame { tabPanel.setFrame(frame, display: false) }
        if !tabPanel.isVisible { tabPanel.orderFrontRegardless() }
        PanelFrameLog.write("tabPanel", "frame=\(frame) active=\(NSApp.isActive)")
    }

    static func tabPanelFrame(in windowFrame: NSRect, for tabRect: CGRect) -> NSRect {
        NSRect(x: windowFrame.minX + tabRect.minX,
               y: windowFrame.maxY - tabRect.maxY,
               width: tabRect.width, height: tabRect.height)
    }

    private func tabButton(at localPoint: NSPoint) -> (UUID, NSRect)? {
        guard let strip = model.panelTabHitRect else { return nil }
        let point = NSPoint(x: strip.minX + localPoint.x, y: strip.minY + localPoint.y)
        guard let button = model.panelTabButtonRects.first(where: { $0.value.contains(point) }) else { return nil }
        let rect = button.value.offsetBy(dx: -strip.minX, dy: -strip.minY)
        return (button.key, rect)
    }

    private func handleTabPanelClick(_ id: UUID) {
        PanelFrameLog.write("tabPanelClick", "space=\(id.uuidString) active=\(NSApp.isActive)")
        model.activity.note()
        model.openTab = .space(id)
    }

    private func showContextMenu() {
        let lang = L10n.current
        let menu = NSMenu()
        menu.applyHopLayoutDirection()
        // system menu uses capitalized items: lowercase here reads as
        // a mistake, not a style (the signature lowercase lives inside the panel)

        // everything "dynamic" can be stopped right from the menu: a running
        // timer/stopwatch and keep-awake — without opening the panel
        let engineState = model.engine.state
        if engineState == .running || engineState == .paused {
            let key: L10nKey = model.engine.isStopwatch ? .menuStopStopwatch : .menuStopTimer
            menu.addItem(item(L10n.t(key, lang).capitalizedFirst, #selector(menuStopEngine)))
        }
        if model.keepAwake.isActive {
            menu.addItem(item(L10n.t(.menuDisableAwake, lang).capitalizedFirst, #selector(menuDisableAwake)))
        }
        if !menu.items.isEmpty {
            menu.addItem(.separator())
        }

        // The wizard can be closed now; while it is unfinished the menu offers
        // the way back in — closing is a pause, not an escape.
        if !UserDefaults.standard.bool(forKey: "onboardingDone") {
            menu.addItem(item(L10n.t(.onbContinueSetup, lang).capitalizedFirst, #selector(menuContinueSetup)))
        }
        menu.addItem(item(L10n.t(.menuOpen, lang).capitalizedFirst, #selector(menuOpenPanel)))
        menu.addItem(item(L10n.t(.settingsTitle, lang).capitalizedFirst, #selector(menuOpenSettings)))
        menu.addItem(item(PluginCopy.text(.recovery, lang).capitalizedFirst, #selector(menuDisablePlugins)))
        // the same words the sidebar uses for those two pages: one screen, one name
        menu.addItem(item(L10n.t(.guideTab, lang).capitalizedFirst, #selector(menuOpenGuide)))
        menu.addItem(item(L10n.t(.menuShareHop, lang).capitalizedFirst, #selector(menuShareHop)))
        menu.addItem(item(L10n.t(.aboutTitle, lang).capitalizedFirst, #selector(menuOpenAbout)))
        menu.addItem(.separator())
        menu.addItem(item(L10n.t(.menuQuit, lang).capitalizedFirst, #selector(menuQuit)))

        // NSStatusItem trick: the menu is assigned only for the duration of the click,
        // otherwise it would intercept left clicks too
        statusItem.menu = menu
        statusItem.button?.performClick(nil)
        statusItem.menu = nil
    }

    private func item(_ title: String, _ action: Selector) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: "")
        item.target = self
        return item
    }

    @objc private func menuOpenPanel() { togglePopover(opening: .spaceContaining("timer")) }
    @objc private func menuOpenSettings() { model.openSettingsWindow?() }

    @objc private func menuContinueSetup() {
        NotificationCenter.default.post(name: .init("hop.continueOnboarding"), object: nil)
    }
    @objc private func menuDisablePlugins() { model.plugins.disableAll() }
    @objc private func menuOpenGuide() { openSettings(at: .guide) }
    @objc private func menuOpenAbout() { openSettings(at: .about) }

    /// The picker opens under the icon the menu came from. SPEC: docs/spec.md — "Sharing Hop".
    @objc private func menuShareHop() {
        guard let button = statusItem.button else { return }
        HopShare.present(from: button, L10n.current)
    }

    private func openSettings(at section: SettingsSelection) {
        model.settingsSectionRequest = section.id
        model.openSettingsWindow?()
    }
    @objc private func menuQuit() { model.requestQuit?() }
    @objc private func menuStopEngine() { model.engine.reset() }
    @objc private func menuDisableAwake() { model.keepAwake.deactivate() }

    // MARK: - Label

    /// WORKAROUND: the bar's colour is only observable through a property that
    /// AppKit re-resolves when the button is written to, so a hostile
    /// environment can make this observer answer itself. Past a rate no real
    /// appearance change reaches, it goes quiet for a minute; the colour is
    /// picked up by the next refresh the model asks for.
    /// SPEC: docs/spec.md — "What a running clock costs", the menu-bar button.
    private func appearanceChanged() {
        let (allowed, muted) = appearanceBurst.allowsAndReportsMuting(
            at: ProcessInfo.processInfo.systemUptime)
        if muted {
            Self.log.error("the menu bar appearance observer fired in a burst; quiet for a minute")
        }
        guard allowed else { return }
        setNeedsRefresh()
    }

    /// Eight in two seconds is far above any real change of the bar's colour.
    private var appearanceBurst = BurstGuard(limit: 8, window: 2, cooldown: 60)

    private static let log = Logger(subsystem: "com.antonshakirov.hop", category: "MenuBar")

    /// SPEC: docs/spec.md — "What a running clock costs", the menu-bar button.
    private func setNeedsRefresh() {
        guard !refreshScheduled else { return }
        refreshScheduled = true
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.refreshScheduled = false
            self.refreshButton()
        }
    }

    private var refreshScheduled = false

    /// SPEC: docs/spec.md — "What a running clock costs", the menu-bar button.
    private struct Look: Equatable {
        let iconOnly: Bool
        let composition: IconComposition
        let base: MenuBarIcon.Base?
        let dark: Bool
        let title: String
        let glyph: String?
        let opacity: Double
        var tooltip: String = ""
    }

    private var lastLook: Look?

    /// Extra buttons drawn to the right of the icon inside Hop's own item, so they sit next to it whatever
    /// order the system keeps the other items in. SPEC: docs/spec.md — "Prompter", menu bar controls.
    /// Waits while the Hop panel is open: a wider item would leave the popover pointing past the icon.
    var accessory: NSView? {
        didSet { if !popover.isShown { syncAccessory() } }
    }
    private var shownAccessory: NSView?

    private func syncAccessory() {
        guard accessory !== shownAccessory else { return }
        shownAccessory?.removeFromSuperview()
        shownAccessory = accessory
        if let accessory { statusItem.button?.addSubview(accessory) }
        lastLook = nil
        refreshButton()
    }

    func refreshButton() {
        guard let button = statusItem.button else { return }
        if UserDefaults.standard.bool(forKey: SettingsKey.menuBarIconOnly) {
            readingTicker?.invalidate()
            readingTicker = nil
            readingWidth = 0
            fadeTicker?.invalidate()
            fadeTicker = nil
            apply(Look(iconOnly: true, composition: IconComposition(), base: nil, dark: false,
                       title: "", glyph: nil, opacity: 1), to: button)
            return
        }
        // SPEC: docs/spec.md — "A module that is off is off everywhere".
        let off = ModuleActivation.inactiveModules()
        let timerOn = !off.contains("timer")

        let engine = model.engine
        let state = engine.state
        let finished = state == .finished && timerOn
        // the bell blinks only while the finish is unacknowledged; once the
        // panel is opened it settles to the steady lit bell (calm-down).
        let bellOn = !engine.isFinishBlinking
            || Int(engine.heartbeat.timeIntervalSinceReferenceDate * 2) % 2 == 0
        let bell = bellOn ? "bell.fill" : "bell"

        let showCountdown = UserDefaults.standard
            .object(forKey: SettingsKey.showMenuBarCountdown) as? Bool ?? true
        // engine → the single running/paused/idle slot; the digits, when shown,
        // carry the running value so the green wedge would only duplicate them
        let engineSlot: IconState.Engine = {
            guard timerOn else { return .idle }
            switch state {
            case .running: return .running
            case .paused: return .paused
            case .idle, .finished: return .idle
            }
        }()
        let engineTimeInTitle = timerOn && showCountdown && (state == .running || state == .paused)

        let tracking = model.tracker.isTracking && !off.contains("tracker")
        // the task's ticking "today" figure is in the TITLE whenever it is opted
        // in: a countdown beside it no longer takes the slot away, the two share
        // it in turns, so the badge stays out of the way either way
        let taskTimeInTitle = tracking
            && UserDefaults.standard.bool(forKey: SettingsKey.trackerTimeInBar)

        // steady "!" — the monitor red zone (opt-in). debugRedBadgeAlways forces
        // it on for polishing: defaults write com.antonshakirov.minimo debugRedBadgeAlways -bool true
        let alertSteady = (UserDefaults.standard.bool(forKey: SettingsKey.menuBarRedAlert)
            && model.stats.redZone
            && !off.contains("system"))
            || UserDefaults.standard.bool(forKey: "debugRedBadgeAlways")
        // blinking "!" — a task left running past 8h (the same episode logic as
        // the panel banner: respects THIS run's acknowledgment, stored by the
        // panel under this same UserDefaults key)
        let ackRaw = UserDefaults.standard.double(forKey: "trackerOverrunAckStart")
        let ack = ackRaw == 0 ? nil : Date(timeIntervalSinceReferenceDate: ackRaw)
        let alertBlinking = tracking && TrackerOverrun.isBannerVisible(
            activeStart: model.tracker.engine.activeIntervalStart,
            now: model.tracker.heartbeat, acknowledged: ack)
        // 1s-on / 1s-off blink driven by the tracker's per-second heartbeat
        let blinkOn = Int(model.tracker.heartbeat.timeIntervalSinceReferenceDate) % 2 == 0

        let transfer = off.contains("torrent") ? (down: false, up: false)
            : model.torrent.menuBarTransfer

        let colored = UserDefaults.standard
            .object(forKey: SettingsKey.coloredIndicators) as? Bool ?? true

        // A reminder that fired while nobody was looking. Unlike every other
        // badge this one has an off switch — it reports a user event rather than
        // an app state, so it belongs to the reminder signal settings.
        let reminderUnseen = model.todos.list.hasUnseenFiring
            && UserDefaults.standard.bool(forKey: SettingsKey.todoRemindMark)
            && !off.contains("todos")

        // The tunnel's own mark, which can be switched off: a VPN somebody
        // else's app holds up is not necessarily something the user wants
        // reported. A HIDDEN module carries its mark away with it — the badge
        // is the module's voice in the menu bar, and a module that is not on
        // any space has no business talking. Hiding does not touch the switch,
        // so bringing the module back brings the mark back with it.
        let vpnMark = UserDefaults.standard.bool(forKey: SettingsKey.vpnMenuBarMark)
            && !off.contains("vpn")

        let composition = IconBadges.compose(IconState(
            engine: engineSlot,
            engineTimeInTitle: engineTimeInTitle,
            tracking: tracking,
            taskTimeInTitle: taskTimeInTitle,
            noSleep: model.keepAwake.isActive && !off.contains("awake"),
            lid: model.keepAwake.lidShown && !off.contains("awake"),
            alertSteady: alertSteady,
            alertBlinking: alertBlinking,
            blinkOn: blinkOn,
            reminderUnseen: reminderUnseen,
            outputMix: SoundMenuBarIndicator.isVisible(running: model.soundMixer.running,
                moduleActive: !off.contains("sound")),
            inputMix: SoundMenuBarIndicator.isVisible(running: model.soundCallMix.running,
                moduleActive: !off.contains("sound")),
            vpn: vpnMark ? model.vpn.mark : nil,
            torrentDown: transfer.down,
            torrentUp: transfer.up,
            colored: colored
        ))

        // A locked keyboard REPLACES the star with a keyboard glyph: the keys
        // doing nothing needs an unmistakable explanation in the menu bar, and
        // a corner dot would be too quiet for a state that stops the whole
        // keyboard. It outranks the finished bell — the timer can wait, a
        // locked keyboard cannot.
        let keyboardLocked = model.keyboardLock.isLocked
        // The BUTTON's own appearance, not the app's: the menu bar can be dark
        // while the app is light — over a full-screen window, or the moment the
        // system switches — and a decorated icon is a bitmap with its colour
        // baked in. Reading NSApp meant the icon kept the colour of whatever
        // the bar looked like when it was last drawn, and went invisible on the
        // other one. The countdown next to it never had the problem: AppKit
        // colours a title itself.
        let barIsDark = button.effectiveAppearance
            .bestMatch(from: [.darkAqua, .aqua]) != .aqua
        // template fast path ONLY when the calm star carries no decoration at all
        let base: MenuBarIcon.Base?
        if keyboardLocked {
            base = .symbol("keyboard.fill")
        } else if !composition.isEmpty {
            base = finished ? .symbol(bell) : .dial
        } else if finished {
            base = .symbol(bell)
        } else {
            base = nil
        }

        // Every clock that has something to say. The engine's countdown and the
        // tracked task's running total used to compete for the one slot, and
        // the countdown always won, so a task tracked under a running timer was
        // invisible in the bar. They take turns now. While the panel is open
        // the SET of readings is whatever it was when the panel opened: a clock
        // started from the panel must not surface mid-session, and one stopped
        // from the panel must not disappear and leave its padded space empty.
        // The figures themselves stay live.
        let slots = frozenSlots ?? currentSlots()
        let readings = slots.map(reading(for:))
        let config = frozenReadingLayout ?? readingSettings
        let rotating = frozenReadingRotation ?? MenuBarReading.shouldRotate(readings.map(\.text), settings: config)
        retuneReadingTicker(rotating && readings.count > 1)
        let mono = MenuBarReading.barFont
        let texts = rotating ? readings.map(\.text) : [readings.map(\.text).joined(separator: "  ")]
        let width = texts.map { ($0 as NSString).size(withAttributes: [.font: mono]).width }.max() ?? 0
        readingWidth = min(MenuBarReading.maximumReadingWidth, width + (readings.count > 1 && rotating ? 22 : 8))
        let tooltip = slots.map { slot in
            switch slot {
            case .engine: return MenuBarReading.title(.timer, lang: L10n.current) + ": " + reading(for: slot).value
            case .tracker: return MenuBarReading.title(.tracker, lang: L10n.current) + ": " + reading(for: slot).value
            case .metric(let metric):
                return MenuBarReading.live(metric, model: model, detailed: false, lang: L10n.current,
                    temperatureUnit: UserDefaults.standard.string(forKey: "tempUnit") ?? "auto").tooltip(lang: L10n.current)
            }
        }.joined(separator: "\n")

        // monospaced font: the width doesn't jump as digits change
        var title = ""
        var glyph: String?
        var opacity: Double = 1
        if !rotating, !readings.isEmpty {
            title = " " + readings.map(\.text).joined(separator: "  ")
        } else if readings.count > 1 {
            // whose turn it is, and how far through a handover we are — both
            // read off the clock, so any redraw lands on the same answer
            let now = Date()
            let reading = readings[MenuBarCycle.index(count: readings.count, now: now)]
            title = " " + reading.text
            // While the panel is open the status item is HIGHLIGHTED, and AppKit
            // inverts a title it colours itself. Ours it would not, so the
            // rotation shows its bare digits for as long as the panel is up —
            // nobody is reading the menu bar while looking at the panel anyway.
            if !popover.isShown {
                glyph = reading.symbol
                // quantised: the fade is drawn from a bounded set of tints, which
                // is what lets the tinted glyphs be cached across a handover
                opacity = (MenuBarCycle.opacity(now: now) * 20).rounded() / 20
                scheduleFadeTick(from: now)
            }
        } else if let reading = readings.first {
            // one clock speaking needs no glyph: this is the bar as it has
            // always looked, and a lone number is not ambiguous
            title = " " + reading.text
        }
        // Torrent transfer moved OUT of the title into the icon's bottom-left
        // corner (↓/↑ arrows) — it no longer contributes any characters here, so
        // the title width is invariant to it and can never shift the panel. The
        // title now carries digits only (countdown or the opt-in tracker time).
        if let frozen = frozenTitleLength {
            let total = title.count
            if total > frozen {
                frozenTitleLength = total
            } else {
                title += String(repeating: " ", count: frozen - total)
            }
        }
        apply(Look(iconOnly: false, composition: composition, base: base, dark: barIsDark,
                   title: title, glyph: glyph, opacity: opacity, tooltip: tooltip), to: button)
    }

    private func apply(_ look: Look, to button: NSStatusBarButton) {
        // WORKAROUND: writing the button's image or title makes AppKit re-resolve
        // its appearance, which our own observer answers with another refresh.
        // Under a menu-bar manager that re-parents the item (Ice) that never
        // settled. SPEC: docs/spec.md — "What a running clock costs".
        let iconWidth = look.iconOnly ? MenuBarIcon.canvasSize.width : MenuBarIcon.canvasSize(for: look.composition).width
        let leadingGap = !look.title.isEmpty && (look.composition.inputMix || look.composition.outputMix)
            ? MenuBarReading.mixerLeadingGap : 0
        let baseWidth = frozenReadingWidth ?? contentWidth(for: look)
        let desiredWidth = baseWidth + (shownAccessory?.frame.width ?? 0)
        guard look != lastLook || button.image == nil || abs(statusItem.length - desiredWidth) > 0.5 else { return }
        // SPEC: docs/spec.md — "What a running clock costs": a tick changes the digits, not the icon.
        let iconChanged = button.image == nil || look.composition != lastLook?.composition
            || look.base != lastLook?.base || look.dark != lastLook?.dark || look.iconOnly != lastLook?.iconOnly
            || look.title.isEmpty != lastLook?.title.isEmpty
        lastLook = look
        button.toolTip = look.tooltip.isEmpty ? "HOP" : look.tooltip
        button.setAccessibilityLabel(button.toolTip)

        if iconChanged {
            let icon = look.iconOnly ? MenuBarIcon.plainDialTemplate : look.base.map {
                MenuBarIcon.compose(look.composition, base: $0, dark: look.dark)
            } ?? MenuBarIcon.dialTemplate
            // WORKAROUND: the status bar cell centres its content whatever `alignment` says, so with an
            // accessory an icon alone would sit under it. A full-width image keeps the icon in the left part.
            button.image = shownAccessory != nil && look.title.isEmpty
                ? Self.leadingPadded(icon, slot: baseWidth, totalWidth: desiredWidth) : icon
            button.imagePosition = .imageLeft
            button.imageScaling = .scaleNone
        }

        statusItem.length = desiredWidth
        button.alignment = shownAccessory == nil ? .center : .left
        if let accessory = shownAccessory {
            accessory.frame.origin = NSPoint(x: baseWidth, y: ((button.bounds.height - accessory.frame.height) / 2).rounded())
        }
        let mono = MenuBarReading.barFont
        if look.title.isEmpty {
            button.title = ""
        } else {
            button.attributedTitle = Self.barLabel(
                look.title, glyph: look.glyph, opacity: look.opacity,
                appearance: button.effectiveAppearance, font: mono, leadingGap: leadingGap)
            if shownAccessory != nil { padTitleTrailing(button, totalWidth: desiredWidth) }
        }
        #if DEBUG
        if PanelFrameLog.enabled {
            PanelFrameLog.write("menuBarLayout", "requested=\(statusItem.length) reading=\(readingWidth) icon=\(iconWidth) button=\(button.frame) window=\(String(describing: button.window?.frame)) characters=\(look.title.count) frozen=\(String(describing: frozenReadingWidth))")
        }
        #endif

    }

    /// The icon drawn in the left `slot` of a transparent canvas as wide as the item.
    static func leadingPadded(_ icon: NSImage?, slot: CGFloat, totalWidth: CGFloat) -> NSImage? {
        guard let icon else { return nil }
        let padded = NSImage(size: NSSize(width: totalWidth, height: icon.size.height), flipped: false) { _ in
            icon.draw(in: NSRect(x: ((slot - icon.size.width) / 2).rounded(), y: 0, width: icon.size.width, height: icon.size.height))
            return true
        }
        padded.isTemplate = icon.isTemplate
        return padded
    }

    /// Image and reading are centred as one group; trailing space as wide as the slack pushes the group to the left edge.
    private func padTitleTrailing(_ button: NSStatusBarButton, totalWidth: CGFloat) {
        guard let cell = button.cell, button.attributedTitle.length > 0 else { return }
        let slack = cell.imageRect(forBounds: NSRect(x: 0, y: 0, width: totalWidth, height: 22)).minX * 2
        guard slack > 0 else { return }
        let title = NSMutableAttributedString(attributedString: button.attributedTitle)
        title.addAttribute(.kern, value: slack, range: NSRange(location: title.length - 1, length: 1))
        button.attributedTitle = title
    }

    private func contentWidth(for look: Look) -> CGFloat {
        let iconWidth = look.iconOnly ? MenuBarIcon.canvasSize.width : MenuBarIcon.canvasSize(for: look.composition).width
        if look.title.isEmpty {
            return NSStatusBar.system.thickness + iconWidth - MenuBarIcon.canvasSize.width
        }
        let gap = look.composition.inputMix || look.composition.outputMix ? MenuBarReading.mixerLeadingGap : 0
        return iconWidth + 12 + readingWidth + gap
    }

    /// The clocks with something to say right now.
    private func currentSlots() -> [BarSlot] {
        let off = ModuleActivation.inactiveModules()
        let showCountdown = UserDefaults.standard.object(forKey: SettingsKey.showMenuBarCountdown) as? Bool ?? true
        let running = model.engine.state == .running || model.engine.state == .paused
        let metrics = readingSettings.visible(inactive: off,
            timer: showCountdown && running,
            tracker: model.tracker.isTracking && UserDefaults.standard.bool(forKey: SettingsKey.trackerTimeInBar))
        let slots: [BarSlot] = metrics.compactMap { metric in
            switch metric {
            case .timer: return .engine
            case .tracker: return model.tracker.engine.activeTaskID.map(BarSlot.tracker)
            default: return .metric(metric)
            }
        }
        return slots
    }

    /// What a slot reads at this instant. A stopped timer shows what it is set
    /// to, a stopped task the total it reached — never a blank.
    private func reading(for slot: BarSlot) -> (symbol: String, text: String, value: String) {
        func clockText(_ metric: MenuBarMetric, value: String) -> String {
            let detailed = (frozenReadingLayout ?? readingSettings).detailed
            return MenuBarReading(metric: metric, value: value,
                label: detailed ? MenuBarReading.title(metric, lang: L10n.current) : "").text
        }
        switch slot {
        case .engine:
            let engine = model.engine
            let running = engine.state == .running || engine.state == .paused
            let value: TimeInterval
            if engine.isStopwatch {
                value = engine.elapsed
            } else {
                value = running ? engine.remaining : engine.duration
            }
            let text = TimeFormatting.short(value)
            return (engine.isStopwatch ? "stopwatch" : "timer", clockText(.timer, value: text), text)
        case .tracker(let id):
            let text = TimeFormatting.short(model.tracker.engine.today(taskID: id))
            return ("record.circle", clockText(.tracker, value: text), text)
        case .metric(let metric):
            let config = frozenReadingLayout ?? readingSettings
            let reading = MenuBarReading.live(metric, model: model, detailed: config.detailed,
                lang: L10n.current, temperatureUnit: UserDefaults.standard.string(forKey: "tempUnit") ?? "auto")
            return (reading.symbol, reading.text, reading.value)
        }
    }

    func freezeMenuBarReadings() {
        frozenSlots = currentSlots()
        if let look = lastLook {
            frozenReadingWidth = contentWidth(for: look)
        }
        frozenReadingLayout = readingSettings
        frozenReadingRotation = MenuBarReading.shouldRotate((frozenSlots ?? []).map { reading(for: $0).text }, settings: readingSettings)
    }

    func thawMenuBarReadings() {
        frozenSlots = nil
        frozenReadingWidth = nil
        frozenReadingLayout = nil
        frozenReadingRotation = nil
    }

    private func retuneReadingTicker(_ enabled: Bool) {
        guard enabled else {
            readingTicker?.invalidate()
            readingTicker = nil
            return
        }
        guard readingTicker == nil else { return }
        let now = Date()
        let elapsed = now.timeIntervalSinceReferenceDate
        let delay = MenuBarCycle.interval - elapsed.truncatingRemainder(dividingBy: MenuBarCycle.interval)
        let timer = Timer(fire: now.addingTimeInterval(delay), interval: MenuBarCycle.interval, repeats: true) { [weak self] timer in
            Task { @MainActor in
                guard let self else { timer.invalidate(); return }
                self.refreshButton()
            }
        }
        timer.tolerance = 0.1
        RunLoop.main.add(timer, forMode: .common)
        readingTicker = timer
    }

    // MARK: - Taking turns

    /// A fine tick for the length of one handover, and not a moment longer. The
    /// label otherwise redraws once a second off the heartbeat, which would turn
    /// the fade into three frames; a menu-bar app that woke up twenty times a
    /// second all day to keep a fade smooth would be a worse trade.
    private func scheduleFadeTick(from now: Date) {
        guard fadeTicker == nil, MenuBarCycle.untilFade(now: now) <= 1 else { return }
        let ticker = Timer(timeInterval: 0.03, repeats: true) { [weak self] timer in
            Task { @MainActor in
                guard let self else { timer.invalidate(); return }
                // the handover is over once the digits are fully legible again
                if MenuBarCycle.opacity(now: Date()) >= 1, MenuBarCycle.untilFade(now: Date()) > 0.5 {
                    timer.invalidate()
                    self.fadeTicker = nil
                }
                self.refreshButton()
            }
        }
        ticker.tolerance = 0.01
        RunLoop.main.add(ticker, forMode: .common)
        fadeTicker = ticker
    }

    /// The digits, with the glyph of whichever clock is speaking right in front
    /// of them: the gap goes BEFORE the glyph, so the pair reads as one thing
    /// and it is obvious which clock the number belongs to.
    ///
    /// Colour is taken over for the whole rotation rather than only for the
    /// fading frames. Handing it back to AppKit at full opacity meant the ink
    /// changed hands mid-fade, and that hand-off is exactly what read as a
    /// flicker. The colour used IS AppKit's own — `labelColor` resolved in the
    /// bar's appearance — so a label at rest looks the way it always did.
    private static func barLabel(
        _ text: String, glyph: String?, opacity: Double, appearance: NSAppearance, font: NSFont,
        leadingGap: CGFloat = 0
    ) -> NSAttributedString {
        guard let glyph else {
            // one clock speaking: the label AppKit has always drawn, colour and all
            let label = NSMutableAttributedString(string: text, attributes: [.font: font])
            if leadingGap > 0, label.length > 0 { label.addAttribute(.kern, value: leadingGap, range: NSRange(location: 0, length: 1)) }
            return label
        }
        var ink = NSColor.labelColor
        appearance.performAsCurrentDrawingAppearance {
            ink = NSColor.labelColor.usingColorSpace(.sRGB) ?? ink
        }
        let faded = ink.withAlphaComponent(ink.alphaComponent * max(0, min(1, opacity)))
        let label = NSMutableAttributedString()
        label.append(NSAttributedString(string: " ", attributes: [.font: font, .kern: leadingGap]))
        if let image = symbolImage(glyph, color: faded, pointSize: font.pointSize - 1.5) {
            let attachment = NSTextAttachment()
            attachment.image = image
            // sit the glyph on the text's own baseline rather than the line box
            attachment.bounds = NSRect(x: 0, y: font.descender + 1,
                                       width: image.size.width, height: image.size.height)
            label.append(NSAttributedString(attachment: attachment))
        }
        // a hair space: the number belongs to the glyph, not to the bar
        let digits = String(text.drop(while: { $0 == " " }))
        label.append(NSAttributedString(string: "\u{2009}" + digits,
                                        attributes: [.font: font, .foregroundColor: faded]))
        return label
    }

    /// An SF Symbol painted in one colour, the same way the icon's own glyphs
    /// are painted: a template image inside an attributed title is not tinted
    /// for us. Tinting means a bitmap per frame, and a fade asks for one every
    /// 30 ms, so the results are kept — a handover reuses the same twenty.
    private static var symbolCache: [String: NSImage] = [:]

    private static func symbolImage(
        _ name: String, color: NSColor, pointSize: CGFloat
    ) -> NSImage? {
        let key = "\(name)|\(pointSize)|\(color.description)"
        if let cached = symbolCache[key] { return cached }
        guard let base = NSImage(systemSymbolName: name, accessibilityDescription: nil)?
            .withSymbolConfiguration(.init(pointSize: pointSize, weight: .regular))
        else { return nil }
        let tinted = NSImage(size: base.size)
        tinted.lockFocus()
        base.draw(in: NSRect(origin: .zero, size: base.size),
                  from: .zero, operation: .sourceOver, fraction: 1)
        color.set()
        NSRect(origin: .zero, size: base.size).fill(using: .sourceAtop)
        tinted.unlockFocus()
        // the cache is keyed by colour, and a fade walks a bounded set of them;
        // a lifetime of appearance flips could still grow it, so it is capped
        if symbolCache.count > 200 { symbolCache.removeAll() }
        symbolCache[key] = tinted
        return tinted
    }

    // MARK: - Debug: panel frame log

    /// Dev-only diagnostics for the "panel hops on space switch" investigation:
    /// every frame AppKit reports for the popover panel window (move/resize/
    /// realign/show). `topEdge` is what must stay constant across a space switch;
    /// `origin`/`size` are AppKit's bottom-left coordinates. Routed through the
    /// shared `PanelFrameLog` sink so these window events and the SwiftUI chrome
    /// reader (tag `chromeY`) land on one timeline.
    private func debugLogPanelFrame(_ tag: String, frame: NSRect) {
        let topEdge = frame.origin.y + frame.height
        PanelFrameLog.write(tag, String(
            format: "x=%.2f y=%.2f w=%.2f h=%.2f top=%.2f contentW=%.2f contentH=%.2f",
            frame.origin.x, frame.origin.y, frame.width, frame.height, topEdge,
            popover.contentSize.width, popover.contentSize.height
        ) + " activePlugins=\(model.plugins.active.sorted().joined(separator: ","))"
            + " visible=\(popover.contentViewController?.view.window?.occlusionState.contains(.visible) == true) hidden=\(NSApp.isHidden)")
    }

    private func debugLogPanelAnchor(_ tag: String) {
        guard PanelFrameLog.enabled else { return }
        let button = statusItem.button
        let buttonWindow = button?.window
        let screen = buttonWindow?.screen
        let anchor: NSRect? = button.flatMap { button in
            button.window.map { $0.convertToScreen(button.convert(Self.iconAnchor(button), to: nil)) }
        }
        PanelFrameLog.write(tag,
            "panel=\(String(describing: popover.contentViewController?.view.window?.frame)) " +
            "buttonWindow=\(String(describing: buttonWindow?.frame)) " +
            "windowVisible=\(String(describing: buttonWindow?.isVisible)) " +
            "buttonVisible=\(button.map(Self.buttonIsVisible) ?? false) " +
            "screen=\(String(describing: screen?.frame)) " +
            "visibleScreen=\(String(describing: screen?.visibleFrame)) " +
            "iconScreen=\(String(describing: anchor)) " +
            "savedX=\(String(describing: panelOriginX)) savedTop=\(String(describing: panelTopY)) " +
            "fixedAnchor=\(popoverAnchor != nil) " +
            "onActiveSpace=\(String(describing: popover.contentViewController?.view.window?.isOnActiveSpace)) " +
            "windowVisible=\(String(describing: popover.contentViewController?.view.window?.isVisible)) " +
            "frontmost=\(NSWorkspace.shared.frontmostApplication?.bundleIdentifier ?? "none")")
    }
}

/// Shared dev-only sink for the panel-hop diagnostics: enable with
/// `defaults write <bundle id> debugPanelFrameLog -bool true` (same live-read
/// pattern as debugRedBadgeAlways), read via `UserDefaults.standard` so no
/// relaunch is needed. When on, each tagged line is appended to
/// `<Application Support>/<bundle id>/panel-frames.log` — the one thing that
/// can't be watched from outside the app, since macOS privacy blocks external
/// window observation. Both the window-frame observers (StatusItemController)
/// and the chrome global-minY reader (PanelView) write here, so window motion
/// and in-content chrome motion share a single timeline. Not `@MainActor`: the
/// file write is thread-agnostic and callers already run on the main thread.
enum PanelFrameLog {
    /// Cheap gate so the flag being off costs a single bool read (the `fields`
    /// autoclosure below is never evaluated when disabled).
    static var enabled: Bool { UserDefaults.standard.bool(forKey: "debugPanelFrameLog") }

    static func write(_ tag: String, _ fields: @autoclosure () -> String) {
        guard enabled else { return }
        // systemUptime: monotonic seconds since boot, unaffected by clock changes
        let ms = ProcessInfo.processInfo.systemUptime * 1000
        let line = String(format: "%.3f %@ %@\n", ms, tag, fields())
        guard let data = line.data(using: .utf8) else { return }
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(Bundle.storageIdentifier, isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let file = dir.appendingPathComponent("panel-frames.log")
        if let handle = FileHandle(forWritingAtPath: file.path) {
            defer { handle.closeFile() }
            handle.seekToEndOfFile()
            handle.write(data)
        } else {
            // file doesn't exist yet: create it with this first line
            try? data.write(to: file)
        }
    }
}
