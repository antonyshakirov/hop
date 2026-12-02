import AppKit
import HopCore

/// The collapsed plate, one per style: a notch with a text icon and the percent
/// read (Island), a glass plate with a progress bar, a thin light line (Haze),
/// or a plate with a progress ring and the time left (Reading Line).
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
    private let ring = CAShapeLayer()
    private let ringTrack = CAShapeLayer()
    private let hazeLine = CALayer()
    private let notchShape = CAShapeLayer()
    /// Holds the drawn parts, so they sit above the plate whichever was added last.
    private let decor = NSView()
    private let remaining = NSTextField(labelWithString: "")
    private var style: PrompterStyle = .island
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
        remaining.font = .monospacedDigitSystemFont(ofSize: 12, weight: .medium)
        remaining.textColor = NSColor.white.withAlphaComponent(0.85)
        barTrack.backgroundColor = NSColor.white.withAlphaComponent(0.18).cgColor
        barTrack.cornerRadius = 2
        barFill.backgroundColor = NSColor.white.withAlphaComponent(0.7).cgColor
        barFill.cornerRadius = 2
        hazeLine.backgroundColor = NSColor.white.withAlphaComponent(0.55).cgColor
        hazeLine.cornerRadius = 1.5
        hazeLine.shadowColor = NSColor.white.cgColor
        hazeLine.shadowOpacity = 0.35
        hazeLine.shadowRadius = 5
        hazeLine.shadowOffset = .zero
        for shape in [ringTrack, ring] {
            shape.fillColor = nil
            shape.lineWidth = 2
            shape.lineCap = .round
        }
        ringTrack.strokeColor = NSColor.white.withAlphaComponent(0.18).cgColor
        ring.strokeColor = NSColor.white.withAlphaComponent(0.7).cgColor
        notchShape.fillColor = NSColor.black.cgColor
        layer?.addSublayer(notchShape)
        decor.wantsLayer = true
        addSubview(decor)
        [icon, percent, title, remaining].forEach(addSubview)
        [barTrack, barFill, hazeLine, ringTrack, ring].forEach { decor.layer?.addSublayer($0) }
        setAccessibilityRole(.button)
    }

    required init?(coder: NSCoder) { fatalError() }

    /// How wide the plate wants to be, for the styles that size to their content.
    var fittingWidth: CGFloat {
        refresh()
        switch style {
        case .glass: return 14 + title.frame.width + 8 + 46 + 14
        case .readingLine: return 8 + 16 + 8 + remaining.frame.width + 12
        case .island, .haze: return 0
        }
    }

    func refresh() {
        style = controller.appearance.style
        rightToLeft = L10n.current.isRTL
        let progress = controller.progress
        percent.stringValue = "\(Int((progress * 100).rounded())) %"
        let name = PrompterCopy.text(.title, L10n.current)
        title.stringValue = name.prefix(1).uppercased() + name.dropFirst()
        remaining.stringValue = PrompterReadingLine.clock(seconds: controller.remainingSeconds)
        setAccessibilityLabel(name)
        [title, remaining, percent].forEach { $0.sizeToFit() }
        rebuildPlate()
        icon.isHidden = style != .island
        percent.isHidden = style != .island
        title.isHidden = style != .glass
        remaining.isHidden = style != .readingLine
        barTrack.isHidden = style != .glass
        barFill.isHidden = style != .glass
        hazeLine.isHidden = style != .haze
        ringTrack.isHidden = style != .readingLine
        ring.isHidden = style != .readingLine
        notchShape.isHidden = style != .island
        needsLayout = true
    }

    private func rebuildPlate() {
        plate?.removeFromSuperview()
        plate = nil
        let made: PrompterPlate?
        switch style {
        case .glass:
            let look = controller.appearance, edge = PrompterPanelView.glassEdge(look.material)
            made = PrompterPlate(tint: PrompterPanelView.glassTint(look), radius: 15, blur: CGFloat(look.material.blurRadius),
                                 hairline: max(0.16, edge.hairline), sheen: edge.sheen)
            let ink = PrompterPanelView.ink(look)
            title.textColor = ink.withAlphaComponent(0.85)
            barTrack.backgroundColor = ink.withAlphaComponent(0.18).cgColor
            barFill.backgroundColor = ink.withAlphaComponent(0.7).cgColor
        case .readingLine:
            made = PrompterPlate(tint: NSColor(red: 10 / 255, green: 10 / 255, blue: 12 / 255, alpha: 0.82), radius: 14, blur: 20)
        case .island, .haze:
            made = nil
        }
        if let made {
            addSubview(made, positioned: .below, relativeTo: nil)
            plate = made
        }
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
        case .haze:
            hazeLine.frame = CGRect(x: (bounds.width - 120) / 2, y: mid - 1.5, width: 120, height: 3)
        case .readingLine:
            let center = CGPoint(x: 8 + 8, y: mid)
            let path = CGMutablePath()
            path.addArc(center: .zero, radius: 7, startAngle: .pi / 2, endAngle: .pi / 2 - 2 * .pi, clockwise: true)
            for shape in [ringTrack, ring] {
                shape.path = path
                shape.frame = CGRect(x: center.x, y: center.y, width: 0, height: 0)
            }
            ring.strokeEnd = CGFloat(controller.progress)
            remaining.frame.origin = NSPoint(x: 8 + 16 + 8, y: mid - remaining.frame.height / 2)
        }
        CATransaction.commit()
    }

    override func mouseDown(with event: NSEvent) { controller.expand() }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}
