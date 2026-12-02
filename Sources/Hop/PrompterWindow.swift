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
    static let glassPlateGap: CGFloat = 10
    static let glassPlateHeight: CGFloat = 38
    static let linePlateGap: CGFloat = 8
    static let linePlateHeight: CGFloat = 36
    static let hazeExtraWidth: CGFloat = 200
    static let hazeExtraHeight: CGFloat = 60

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

    /// The whole window of an open panel: the card and, for the styles that have one, the room for its control plate.
    static func expandedSize(_ look: PrompterAppearance) -> NSSize {
        let width = CGFloat(look.panelWidth), height = CGFloat(look.panelHeight)
        switch look.style {
        case .island: return NSSize(width: width + shoulder * 2, height: height)
        case .glass: return NSSize(width: width, height: height + glassPlateGap + glassPlateHeight)
        case .haze: return NSSize(width: width + hazeExtraWidth, height: height + hazeExtraHeight)
        case .readingLine: return NSSize(width: width, height: height + linePlateGap + linePlateHeight)
        }
    }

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
            let size = look.style == .haze ? NSSize(width: 196, height: 14)
                : NSSize(width: pillWidth, height: look.style == .glass ? 30 : 28)
            return anchoredFrame(look.anchor, size: size, on: screen)
        }
        switch look.style {
        case .island:
            let width = (notch(on: screen)?.width ?? capsuleSize.width) + (pillSideExtra + shoulder) * 2
            return NSRect(x: screen.frame.midX - width / 2, y: screen.frame.maxY - black, width: width, height: black)
        case .haze:
            let size = NSSize(width: 196, height: 14)
            return NSRect(x: screen.frame.midX - size.width / 2, y: screen.frame.maxY - black - 4 - size.height,
                          width: size.width, height: size.height)
        case .glass, .readingLine:
            let height: CGFloat = look.style == .glass ? 30 : 28
            return NSRect(x: screen.frame.midX - pillWidth / 2, y: underMenuBarTop(on: screen) - height,
                          width: pillWidth, height: height)
        }
    }
}

/// WORKAROUND: system materials turn solid with Reduce Transparency on; the window server's own blur does not.
/// SPEC: docs/spec.md — "Prompter", glass material.
enum PrompterBackdropBlur {
    private typealias ConnectionFn = @convention(c) () -> Int32
    private typealias SetRadiusFn = @convention(c) (Int32, Int, Int32) -> Int32

    private static let calls: (ConnectionFn, SetRadiusFn)? = {
        guard let handle = dlopen(nil, RTLD_NOW),
              let connection = dlsym(handle, "_CGSDefaultConnection"),
              let set = dlsym(handle, "CGSSetWindowBackgroundBlurRadius") else { return nil }
        return (unsafeBitCast(connection, to: ConnectionFn.self), unsafeBitCast(set, to: SetRadiusFn.self))
    }()

    @MainActor
    static func set(_ window: NSWindow, radius: Int) {
        guard let (connection, set) = calls, window.windowNumber > 0 else { return }
        _ = set(connection(), window.windowNumber, Int32(radius))
    }

    static func radius(for look: PrompterAppearance, expanded: Bool) -> Int {
        switch look.style {
        case .island: 0
        case .glass: look.material.blurRadius
        case .haze, .readingLine: expanded ? look.material.blurRadius : 0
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

    func render() {
        guard controller.state != .closed, let screen = PrompterGeometry.targetScreen() else {
            expanded.apply(active: false, screen: nil)
            expanded.setHover(false)
            expanded.closeLookMenu()
            panel?.orderOut(nil)
            return
        }
        let panel = self.panel ?? PrompterPanel()
        self.panel = panel
        let look = controller.appearance
        let animate = panel.isVisible && !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
        // The window server draws the shadow of the Island and the glass card from what is painted, so it never
        // takes clicks the way a drawn one does in the empty window around the card. Set before the resize animates.
        panel.hasShadow = look.style == .island || (controller.state == .expanded && look.style == .glass)
        switch controller.state {
        case .expanded:
            expanded.apply(active: true, screen: screen)
            expanded.onDrop = { [weak self] frame in self?.settle(droppedAt: frame) }
            if controller.clickThrough { expanded.setHover(false) }
            place(panel, content: expanded, frame: PrompterGeometry.expandedFrame(on: screen, look: look), animate: animate)
            expanded.layoutSubtreeIfNeeded()
            expanded.followLookMenu()
        case .collapsed:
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
        PrompterBackdropBlur.set(panel, radius: PrompterBackdropBlur.radius(for: look, expanded: controller.state == .expanded))
        panel.invalidateShadow()
    }

    private func settle(droppedAt frame: NSRect) {
        guard let screen = PrompterGeometry.targetScreen() else { return }
        let anchor = PrompterGeometry.anchor(droppedAt: frame, on: screen)
        controller.updateAppearance { $0.anchor = anchor }
        render()
    }

    private func place(_ panel: PrompterPanel, content: NSView, frame: NSRect, animate: Bool) {
        if panel.contentView !== content { panel.contentView = content }
        if panel.frame != frame { panel.setFrame(frame, display: true, animate: animate) }
    }
}
