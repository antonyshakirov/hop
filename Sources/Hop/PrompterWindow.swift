import AppKit
import HopCore
import NaturalLanguage

/// Where the panel stands. SPEC: docs/spec.md — "Prompter", position and size.
enum PrompterGeometry {
    /// The black capsule an Island draws on a display without a notch.
    static let capsuleSize = NSSize(width: 200, height: 32)
    static let pillSideExtra: CGFloat = 64
    static let cornerRadius: CGFloat = 26
    static let shoulder: CGFloat = 12
    /// Gap between the menu bar and a card that hangs under it.
    static let menuBarGap: CGFloat = 8
    /// The control plate hangs under the card of either style, outside it, in the window's bottom strip.
    static let plateGap: CGFloat = 10
    static let plateHeight: CGFloat = 38
    static let plateRoom = plateGap + plateHeight
    /// The window is never narrower than the control plate, so a narrow card keeps every button: the card stands in the middle.
    static let minimumWindowWidth: CGFloat = 640

    static func targetScreen() -> NSScreen? {
        let builtIn = NSScreen.screens.first { screen in
            let id = (screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value ?? 0
            return CGDisplayIsBuiltin(id) != 0
        }
        return builtIn ?? NSScreen.main ?? NSScreen.screens.first
    }

    /// The notch in screen coordinates, or nil on a display without one.
    static func notch(on screen: NSScreen) -> NSRect? {
        let height = screen.safeAreaInsets.top
        guard height > 0, let left = screen.auxiliaryTopLeftArea, let right = screen.auxiliaryTopRightArea else { return nil }
        return NSRect(x: left.maxX, y: screen.frame.maxY - height, width: right.minX - left.maxX, height: height)
    }

    /// Height of the black top part: the notch, or, where macOS reports none (an external display, or a
    /// camera cut-out it does not describe as a notch), the menu bar, so the camera stays inside the black.
    static func topBlack(on screen: NSScreen) -> CGFloat {
        notch(on: screen)?.height ?? max(capsuleSize.height, screen.frame.maxY - screen.visibleFrame.maxY)
    }

    /// The y (top edge) where a card under the menu bar starts.
    static func underMenuBarTop(on screen: NSScreen) -> CGFloat {
        let bar = max(screen.frame.maxY - screen.visibleFrame.maxY, screen.safeAreaInsets.top, 24)
        return screen.frame.maxY - bar - menuBarGap
    }

    /// The whole window of an open panel: the card, the room for its control plate and Island's shoulders.
    static func expandedSize(_ look: PrompterAppearance) -> NSSize {
        let width = CGFloat(look.panelWidth), height = CGFloat(look.panelHeight)
        return NSSize(width: max(minimumWindowWidth, width + sides(look.style)), height: height + plateRoom)
    }

    /// Island's shoulders on both sides of the card.
    static func sides(_ style: PrompterStyle) -> CGFloat { style == .island ? shoulder * 2 : 0 }

    /// The largest card that fits the screen's free area where the card stands, with its plate and shoulders.
    static func maximumCard(on screen: NSScreen, look: PrompterAppearance) -> CGSize {
        let area = screen.visibleFrame, sides = sides(look.style)
        if floats(look) {
            return CGSize(width: area.width - floatMargin * 2 - sides, height: area.height - floatMargin * 2 - plateRoom)
        }
        let top = look.style.sitsUnderMenuBar ? underMenuBarTop(on: screen) : screen.frame.maxY
        return CGSize(width: area.width - sides, height: top - area.minY - plateRoom)
    }

    /// Where a card narrower than its window stands: on the side of its anchor, in the middle when it hangs from the top.
    static func cardAlign(_ look: PrompterAppearance) -> CGFloat { floats(look) ? CGFloat(look.anchor.unit.x) : 0.5 }

    static let floatMargin: CGFloat = 16

    static func floats(_ look: PrompterAppearance) -> Bool { look.style != .island && look.anchor != .top }

    private static func area(_ screen: NSScreen) -> (x: Double, y: Double, width: Double, height: Double) {
        let free = screen.visibleFrame
        return (free.minX, free.minY, free.width, free.height)
    }

    static func anchoredFrame(_ anchor: PrompterAnchor, size: NSSize, on screen: NSScreen) -> NSRect {
        let origin = anchor.origin(size: (size.width, size.height), area: area(screen), margin: floatMargin)
        return NSRect(x: origin.x, y: origin.y, width: size.width, height: size.height)
    }

    static func anchor(droppedAt frame: NSRect, on screen: NSScreen) -> PrompterAnchor {
        PrompterAnchor.nearest(origin: (frame.minX, frame.minY), size: (frame.width, frame.height), area: area(screen),
                               margin: floatMargin)
    }

    static func expandedFrame(on screen: NSScreen, look: PrompterAppearance) -> NSRect {
        let size = expandedSize(look)
        if floats(look) { return anchoredFrame(look.anchor, size: size, on: screen) }
        let top = look.style.sitsUnderMenuBar ? underMenuBarTop(on: screen) : screen.frame.maxY
        return NSRect(x: screen.frame.midX - size.width / 2, y: top - size.height, width: size.width, height: size.height)
    }

    static func notchPath(in rect: CGRect, bottomRadius: CGFloat) -> CGPath {
        let s = min(shoulder, rect.width / 4, rect.height / 2)
        let r = min(bottomRadius, (rect.width - s * 2) / 2, rect.height - s)
        let left = rect.minX + s, right = rect.maxX - s, top = rect.maxY, bottom = rect.minY
        let path = CGMutablePath()
        path.move(to: CGPoint(x: rect.minX, y: top))
        path.addQuadCurve(to: CGPoint(x: left, y: top - s), control: CGPoint(x: left, y: top))
        path.addLine(to: CGPoint(x: left, y: bottom + r))
        path.addArc(tangent1End: CGPoint(x: left, y: bottom), tangent2End: CGPoint(x: left + r, y: bottom), radius: r)
        path.addLine(to: CGPoint(x: right - r, y: bottom))
        path.addArc(tangent1End: CGPoint(x: right, y: bottom), tangent2End: CGPoint(x: right, y: bottom + r), radius: r)
        path.addLine(to: CGPoint(x: right, y: top - s))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: top), control: CGPoint(x: right, y: top))
        path.closeSubpath()
        return path
    }

    static func collapsedFrame(on screen: NSScreen, look: PrompterAppearance, pillWidth: CGFloat) -> NSRect {
        let black = topBlack(on: screen)
        if floats(look) {
            return anchoredFrame(look.anchor, size: NSSize(width: pillWidth, height: 30), on: screen)
        }
        switch look.style {
        case .island:
            let width = (notch(on: screen)?.width ?? capsuleSize.width) + (pillSideExtra + shoulder) * 2
            return NSRect(x: screen.frame.midX - width / 2, y: screen.frame.maxY - black, width: width, height: black)
        case .glass:
            return NSRect(x: screen.frame.midX - pillWidth / 2, y: underMenuBarTop(on: screen) - 30,
                          width: pillWidth, height: 30)
        }
    }
}

/// Never takes focus and never shows in screen sharing or recordings.
final class PrompterPanel: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }

    init() {
        super.init(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        level = NSWindow.Level(rawValue: NSWindow.Level.statusBar.rawValue + 1)
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        hidesOnDeactivate = false
        isMovable = false
        isReleasedWhenClosed = false
        sharingType = .none
    }

    override func animationResizeTime(_ newFrame: NSRect) -> TimeInterval { 0.2 }
}

/// Puts the controller's state on the screen.
@MainActor
final class PrompterWindowController: NSObject, PrompterWindowing {
    private let controller: PrompterController
    private var panel: PrompterPanel?
    private lazy var expanded = PrompterPanelView(controller: controller)
    private lazy var pill = PrompterPillView(controller: controller)
    private lazy var escape = PrompterEscapeWindow(controller: controller)
    private var screenObserver: NSObjectProtocol?

    init(controller: PrompterController) {
        self.controller = controller
        super.init()
        screenObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.render() }
        }
    }

    isolated deinit {
        if let screenObserver { NotificationCenter.default.removeObserver(screenObserver) }
    }

    func reportPlace() { expanded.reportPlace() }

    func render() {
        guard controller.state != .closed, let screen = PrompterGeometry.targetScreen() else {
            expanded.apply(active: false, screen: nil)
            expanded.setHover(false)
            expanded.closeLookMenu()
            panel?.orderOut(nil)
            escape.orderOut(nil)
            return
        }
        let panel = self.panel ?? PrompterPanel()
        self.panel = panel
        // A size chosen on a bigger screen is held to this one without being saved, so it comes back there.
        var look = controller.appearance
        let fits = PrompterGeometry.maximumCard(on: screen, look: look)
        look.panelWidth = min(look.panelWidth, Int(fits.width))
        look.panelHeight = min(look.panelHeight, Int(fits.height))
        let animate = panel.isVisible && !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
        // Set before the resize animates.
        panel.hasShadow = PrompterPanelView.castsShadow(look)
        switch controller.state {
        case .expanded:
            expanded.apply(active: true, screen: screen)
            expanded.onDrop = { [weak self] frame in self?.settle(droppedAt: frame) }
            expanded.onResize = { [weak self] width, height in self?.settle(width: width, height: height) }
            if controller.clickThrough { expanded.setHover(false) }
            place(panel, content: expanded, frame: PrompterGeometry.expandedFrame(on: screen, look: look), animate: animate)
            expanded.layoutSubtreeIfNeeded()
            expanded.followLookMenu()
            showEscape(controller.clickThrough ? PrompterGeometry.expandedFrame(on: screen, look: look) : nil, on: screen)
        case .collapsed:
            showEscape(nil, on: screen)
            expanded.closeLookMenu()
            expanded.apply(active: false, screen: screen)
            expanded.setHover(false)
            pill.refresh()
            place(panel, content: pill, frame: PrompterGeometry.collapsedFrame(on: screen, look: look, pillWidth: pill.fittingWidth),
                  animate: animate)
        case .closed:
            break
        }
        panel.ignoresMouseEvents = controller.state == .expanded && controller.clickThrough
        panel.orderFrontRegardless()
        panel.invalidateShadow()
    }

    /// `frame` is the panel's window while it lets clicks through; nil hides the pair.
    private func showEscape(_ frame: NSRect?, on screen: NSScreen) {
        guard let frame else { escape.orderOut(nil); return }
        let card = PrompterResize.card(inWindow: frame, look: controller.appearance)
        escape.refresh()
        escape.setFrame(PrompterEscapeWindow.frame(card: card, area: screen.visibleFrame), display: true)
        escape.orderFrontRegardless()
    }

    private func settle(droppedAt frame: NSRect) {
        guard let screen = PrompterGeometry.targetScreen() else { return }
        let anchor = PrompterGeometry.anchor(droppedAt: frame, on: screen)
        controller.updateAppearance { $0.anchor = anchor }
        render()
    }

    private func settle(width: Int, height: Int) {
        controller.updateAppearance {
            $0.panelWidth = width
            $0.panelHeight = height
        }
        render()
    }

    private func place(_ panel: PrompterPanel, content: NSView, frame: NSRect, animate: Bool) {
        if panel.contentView !== content { panel.contentView = content }
        if panel.frame != frame { panel.setFrame(frame, display: true, animate: animate) }
    }
}
