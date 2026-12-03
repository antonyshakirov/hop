import AppKit
import HopCore

/// The collapsed plate, one per style: a notch with a text icon and the percent
/// read (Island), or a glass plate with the name and a progress bar.
/// SPEC: docs/spec.md — "Prompter", collapsed.
@MainActor
final class PrompterPillView: NSView {
    private let controller: PrompterController
    private var plate: PrompterPlate?
    private let percent = NSTextField(labelWithString: "0 %")
    private let icon = NSImageView()
    private let title = NSTextField(labelWithString: "")
    private let barTrack = CALayer()
    private let barFill = CALayer()
    private let notchShape = CAShapeLayer()
    /// Holds the drawn parts, so they sit above the plate whichever was added last.
    private let decor = NSView()
    private var style: PrompterStyle = .island
    private var plateLook: PrompterAppearance?
    private var rightToLeft = false

    init(controller: PrompterController) {
        self.controller = controller
        super.init(frame: .zero)
        wantsLayer = true
        icon.image = NSImage(systemSymbolName: "text.alignleft", accessibilityDescription: nil)?
            .withSymbolConfiguration(.init(pointSize: 12, weight: .semibold))
        icon.contentTintColor = NSColor.white.withAlphaComponent(0.85)
        percent.font = .monospacedDigitSystemFont(ofSize: 12, weight: .medium)
        percent.textColor = NSColor.white.withAlphaComponent(0.7)
        title.font = .systemFont(ofSize: 12, weight: .medium)
        title.textColor = NSColor.white.withAlphaComponent(0.85)
        barTrack.backgroundColor = NSColor.white.withAlphaComponent(0.18).cgColor
        barTrack.cornerRadius = 2
        barFill.backgroundColor = NSColor.white.withAlphaComponent(0.7).cgColor
        barFill.cornerRadius = 2
        notchShape.fillColor = NSColor.black.cgColor
        layer?.addSublayer(notchShape)
        decor.wantsLayer = true
        addSubview(decor)
        [icon, percent, title].forEach(addSubview)
        [barTrack, barFill].forEach { decor.layer?.addSublayer($0) }
        setAccessibilityRole(.button)
    }

    required init?(coder: NSCoder) { fatalError() }

    /// How wide the plate wants to be, for the styles that size to their content.
    var fittingWidth: CGFloat {
        refresh()
        return style == .glass ? 14 + title.frame.width + 8 + 46 + 14 : 0
    }

    func refresh() {
        style = controller.appearance.style
        rightToLeft = L10n.current.isRTL
        let progress = controller.progress
        percent.stringValue = "\(Int((progress * 100).rounded())) %"
        let name = PrompterCopy.text(.title, L10n.current)
        title.stringValue = name.prefix(1).uppercased() + name.dropFirst()
        setAccessibilityLabel(name)
        [title, percent].forEach { $0.sizeToFit() }
        if plateLook != controller.appearance { rebuildPlate() }
        icon.isHidden = style != .island
        percent.isHidden = style != .island
        title.isHidden = style != .glass
        barTrack.isHidden = style != .glass
        barFill.isHidden = style != .glass
        notchShape.isHidden = style != .island
        needsLayout = true
    }

    private func rebuildPlate() {
        let look = controller.appearance
        plateLook = look
        plate?.removeFromSuperview()
        plate = nil
        let ink = PrompterPanelView.ink(look)
        notchShape.fillColor = (look.tone == .light ? NSColor(white: 0.97, alpha: 1) : NSColor.black).cgColor
        icon.contentTintColor = ink.withAlphaComponent(0.85)
        percent.textColor = ink.withAlphaComponent(0.7)
        guard style == .glass else { return }
        let edge = PrompterPanelView.glassEdge(look)
        let made = PrompterPlate(tint: PrompterPanelView.glassTint(look), radius: 15, blur: CGFloat(look.blurRadius),
                                 hairline: edge.hairline, sheen: edge.sheen)
        title.textColor = ink.withAlphaComponent(0.85)
        barTrack.backgroundColor = ink.withAlphaComponent(0.18).cgColor
        barFill.backgroundColor = ink.withAlphaComponent(0.7).cgColor
        addSubview(made, positioned: .below, relativeTo: nil)
        plate = made
    }

    override func layout() {
        super.layout()
        plate?.frame = bounds
        decor.frame = bounds
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        let mid = bounds.height / 2
        switch style {
        case .island:
            notchShape.frame = bounds
            notchShape.path = PrompterGeometry.notchPath(in: bounds, bottomRadius: 16)
            let inset = PrompterGeometry.shoulder + 18
            let iconFrame = NSRect(x: inset, y: mid - 7, width: 14, height: 14)
            let percentFrame = NSRect(x: bounds.width - inset - percent.frame.width, y: mid - percent.frame.height / 2,
                                      width: percent.frame.width, height: percent.frame.height)
            icon.frame = rightToLeft ? iconFrame.offsetBy(dx: bounds.width - inset * 2 - 14, dy: 0) : iconFrame
            percent.frame = rightToLeft
                ? percentFrame.offsetBy(dx: -(bounds.width - inset * 2 - percent.frame.width), dy: 0) : percentFrame
        case .glass:
            title.frame.origin = NSPoint(x: 14, y: mid - title.frame.height / 2)
            let track = CGRect(x: bounds.width - 14 - 46, y: mid - 2, width: 46, height: 4)
            barTrack.frame = track
            barFill.frame = CGRect(x: track.minX, y: track.minY, width: track.width * CGFloat(controller.progress), height: 4)
        }
        CATransaction.commit()
    }

    override func mouseDown(with event: NSEvent) { controller.expand() }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}
