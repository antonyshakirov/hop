import AppKit
import Combine

/// Play/pause and click-through next to the Hop icon while the prompter is open.
/// They live inside Hop's own menu bar item: separate items were placed by the system far from it.
/// SPEC: docs/spec.md — "Prompter", menu bar controls.
@MainActor
final class PrompterMenuBarItems: NSObject {
    private let controller: PrompterController
    private let place: (NSView?) -> Void
    let view = PrompterMenuBarRow(frame: NSRect(x: 0, y: 0, width: PrompterMenuBarRow.slotWidth * CGFloat(PrompterMenuBarRow.Slot.allCases.count),
                                                height: 22))
    private var observers: Set<AnyCancellable> = []
    private var language = L10n.current

    private(set) var isShown = false
    private(set) var playSymbol = "play.fill"

    private var lastActivation: (slot: PrompterMenuBarRow.Slot, time: TimeInterval)?
    private var pressedSlot: PrompterMenuBarRow.Slot?

    init(controller: PrompterController, place: @escaping (NSView?) -> Void) {
        self.controller = controller
        self.place = place
        super.init()
        view.onActivate = { [weak self] slot, time in self?.activate(slot, timestamp: time) }
        view.onPress = { [weak self] slot in self?.pressedSlot = slot }
        controller.$state.combineLatest(controller.$isPlaying, controller.$clickThrough)
            .sink { [weak self] state, playing, through in
                self?.update(open: state == .expanded, playing: playing, clickThrough: through)
            }
            .store(in: &observers)
        NotificationCenter.default.publisher(for: UserDefaults.didChangeNotification)
            .sink { [weak self] _ in
                MainActor.assumeIsolated {
                    guard let self, L10n.current != self.language else { return }
                    self.update(open: self.controller.state == .expanded, playing: self.controller.isPlaying,
                                clickThrough: self.controller.clickThrough)
                }
            }
            .store(in: &observers)
    }

    private func update(open: Bool, playing: Bool, clickThrough through: Bool) {
        if open != isShown { place(open ? view : nil) }
        isShown = open
        language = L10n.current
        playSymbol = playing ? "pause.fill" : "play.fill"
        let playLabel = PrompterCopy.text(playing ? .pause : .play, language)
        view.set(.play, image: NSImage(systemSymbolName: playSymbol, accessibilityDescription: playLabel), label: playLabel)
        let throughLabel = PrompterCopy.text(.clickThrough, language)
        view.set(.clickThrough, image: Self.clickThroughImage(on: through, label: throughLabel), label: throughLabel)
        view.setValue(.clickThrough, through)
    }

    /// One click reaches here from the row itself and, when the system button swallows the press, from the
    /// status item's own action; slot plus event time keeps the second path from toggling twice.
    func activate(_ slot: PrompterMenuBarRow.Slot, timestamp: TimeInterval) {
        pressedSlot = nil
        guard lastActivation?.slot != slot || lastActivation?.time != timestamp else { return }
        lastActivation = (slot, timestamp)
        switch slot {
        case .play: controller.togglePlay()
        case .clickThrough: controller.toggleClickThrough()
        }
    }

    func notePress(at point: NSPoint) {
        pressedSlot = isShown ? PrompterMenuBarRow.slot(atX: point.x, width: view.bounds.width) : nil
    }

    @discardableResult
    func handleButtonClick(at point: NSPoint, timestamp: TimeInterval) -> Bool {
        guard isShown, let slot = PrompterMenuBarRow.slot(atX: point.x, width: view.bounds.width) else { return false }
        if pressedSlot == slot { activate(slot, timestamp: timestamp) }
        pressedSlot = nil
        return true
    }

    /// On: the glyph cut out of a filled rounded plate, so the state reads without a highlight.
    static func clickThroughImage(on: Bool, label: String) -> NSImage? {
        guard let symbol = NSImage(systemSymbolName: "cursorarrow.rays", accessibilityDescription: label) else { return nil }
        guard on else { return symbol }
        let side: CGFloat = 18
        let image = NSImage(size: NSSize(width: side, height: side), flipped: false) { rect in
            NSColor.black.setFill()
            NSBezierPath(roundedRect: rect, xRadius: 4, yRadius: 4).fill()
            let glyph = symbol.withSymbolConfiguration(.init(pointSize: 11, weight: .semibold)) ?? symbol
            let size = glyph.size
            glyph.draw(in: NSRect(x: rect.midX - size.width / 2, y: rect.midY - size.height / 2,
                                  width: size.width, height: size.height),
                       from: .zero, operation: .destinationOut, fraction: 1)
            return true
        }
        image.accessibilityDescription = label
        return image
    }

}

/// The two glyphs as one view that owns every click inside it, so each glyph has its own target and its
/// own pressed plate instead of sharing the status button's single highlight.
@MainActor
final class PrompterMenuBarRow: NSView {
    enum Slot: Int, CaseIterable { case play, clickThrough }

    static let slotWidth: CGFloat = 24

    var onActivate: ((Slot, TimeInterval) -> Void)?
    var onPress: ((Slot?) -> Void)?
    private var pressed: Slot?
    private var images: [Slot: NSImage] = [:]
    private(set) var labels: [Slot: String] = [:]
    private var values: [Slot: Bool] = [:]
    private var elements: [Slot: PrompterMenuBarElement] = [:]

    static func slot(atX x: CGFloat, width: CGFloat) -> Slot? {
        guard x >= 0, x < width else { return nil }
        return Slot(rawValue: min(Int(x / slotWidth), Slot.allCases.count - 1))
    }

    static func frame(of slot: Slot) -> NSRect {
        NSRect(x: CGFloat(slot.rawValue) * slotWidth, y: 0, width: slotWidth, height: 22)
    }

    private func slot(at point: NSPoint) -> Slot? { Self.slot(atX: point.x, width: bounds.width) }

    func set(_ slot: Slot, image: NSImage?, label: String) {
        image?.isTemplate = true
        images[slot] = image
        labels[slot] = label
        element(slot).setAccessibilityLabel(label)
        needsDisplay = true
    }

    func setValue(_ slot: Slot, _ on: Bool) {
        values[slot] = on
        element(slot).setAccessibilityValue(NSNumber(value: on ? 1 : 0))
        needsDisplay = true
    }

    func element(_ slot: Slot) -> PrompterMenuBarElement {
        if let existing = elements[slot] { return existing }
        let element = PrompterMenuBarElement()
        element.setAccessibilityRole(.button)
        element.setAccessibilityParent(self)
        element.setAccessibilityFrameInParentSpace(Self.frame(of: slot))
        element.press = { [weak self] in self?.onActivate?(slot, ProcessInfo.processInfo.systemUptime) }
        elements[slot] = element
        return element
    }

    override func isAccessibilityElement() -> Bool { false }

    override func accessibilityChildren() -> [Any]? { Slot.allCases.map { element($0) } }

    override func hitTest(_ point: NSPoint) -> NSView? {
        let local = superview.map { convert(point, from: $0) } ?? point
        return bounds.contains(local) ? self : nil
    }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func mouseDown(with event: NSEvent) {
        pressed = slot(at: convert(event.locationInWindow, from: nil))
        onPress?(pressed)
        needsDisplay = true
    }

    override func mouseUp(with event: NSEvent) {
        defer { pressed = nil; needsDisplay = true }
        let released = slot(at: convert(event.locationInWindow, from: nil))
        if let released, released == pressed { onActivate?(released, event.timestamp) }
    }

    override func rightMouseDown(with event: NSEvent) { nextResponder?.rightMouseDown(with: event) }
    override func rightMouseUp(with event: NSEvent) { nextResponder?.rightMouseUp(with: event) }

    override init(frame: NSRect) {
        super.init(frame: frame)
        for slot in Slot.allCases { addToolTip(Self.frame(of: slot), owner: self, userData: nil) }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    override func draw(_ dirtyRect: NSRect) {
        for slot in Slot.allCases {
            let frame = Self.frame(of: slot)
            if pressed == slot {
                NSColor.labelColor.withAlphaComponent(0.18).setFill()
                NSBezierPath(roundedRect: frame.insetBy(dx: 1, dy: 2), xRadius: 5, yRadius: 5).fill()
            }
            guard let image = images[slot] else { continue }
            let size = image.size
            let rect = NSRect(x: (frame.midX - size.width / 2).rounded(), y: (frame.midY - size.height / 2).rounded(),
                              width: size.width, height: size.height)
            let cell = NSImageCell(imageCell: image)
            cell.imageScaling = .scaleNone
            cell.isHighlighted = pressed == slot
            cell.draw(withFrame: rect, in: self)
        }
    }
}

final class PrompterMenuBarElement: NSAccessibilityElement {
    var press: (@MainActor () -> Void)?

    override func accessibilityPerformPress() -> Bool {
        MainActor.assumeIsolated { press?() }
        return true
    }
}

extension PrompterMenuBarRow: NSViewToolTipOwner {
    nonisolated func view(_ view: NSView, stringForToolTip tag: NSView.ToolTipTag, point: NSPoint, userData data: UnsafeMutableRawPointer?) -> String {
        MainActor.assumeIsolated {
            guard let row = view as? PrompterMenuBarRow, let slot = row.slot(at: point) else { return "" }
            return row.labels[slot] ?? ""
        }
    }
}
