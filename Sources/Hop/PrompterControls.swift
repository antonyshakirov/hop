import AppKit
import HopCore
import NaturalLanguage

enum PrompterLanguage {
    static func code(of text: String) -> (code: String, traditional: Bool) {
        guard let language = NLLanguageRecognizer.dominantLanguage(for: String(text.prefix(500))) else {
            return (Self.interfaceCode, false)
        }
        let raw = language.rawValue
        return (String(raw.prefix { $0 != "-" }), raw == "zh-Hant")
    }

    /// The text did not say what it is written in: take the language Hop speaks.
    private static var interfaceCode: String { L10n.current.rawValue }
}

/// Builds the reading font for the look and the script's language.
/// SPEC: docs/spec.md — "Prompter", fonts.
enum PrompterFontFactory {
    /// The `wdth` axis tag as the font descriptor wants it.
    private static let widthAxis = 2_003_072_104

    static func make(_ look: PrompterAppearance, languageCode: String, traditional: Bool) -> NSFont {
        let size = CGFloat(look.size)
        let weight = NSFont.Weight(CGFloat(look.weightScale))
        if !look.fontFamily.isEmpty, isInstalled(look.fontFamily), let picked = named(look.fontFamily, size: size, weight: weight) {
            return picked
        }
        switch look.font {
        case .auto:
            if let family = PrompterFont.autoFamily(languageCode: languageCode, traditionalChinese: traditional),
               let custom = named(family, size: size, weight: weight) {
                return custom
            }
            return system(look, size: size, weight: weight, design: nil)
        case .sfPro: return system(look, size: size, weight: weight, design: nil)
        case .sfRounded: return system(look, size: size, weight: weight, design: .rounded)
        case .newYork: return system(look, size: size, weight: weight, design: .serif)
        case .sfMono: return .monospacedSystemFont(ofSize: size, weight: weight)
        case .helveticaNeue: return named("Helvetica Neue", size: size, weight: weight) ?? .systemFont(ofSize: size, weight: weight)
        case .avenirNext: return named("Avenir Next", size: size, weight: weight) ?? .systemFont(ofSize: size, weight: weight)
        }
    }

    private static func system(_ look: PrompterAppearance, size: CGFloat, weight: NSFont.Weight,
                              design: NSFontDescriptor.SystemDesign?) -> NSFont {
        let base = NSFont.systemFont(ofSize: size, weight: weight)
        var descriptor = base.fontDescriptor
        if let design, let designed = descriptor.withDesign(design) { descriptor = designed }
        if design == nil, look.letterWidth != 100 {
            descriptor = descriptor.addingAttributes([.variation: [widthAxis: look.letterWidth]])
        }
        return NSFont(descriptor: descriptor, size: size) ?? base
    }

    static func isInstalled(_ family: String) -> Bool {
        NSFontManager.shared.availableMembers(ofFontFamily: family) != nil
    }

    /// The look as it is drawn: a picked family that is no longer installed counts as no pick.
    static func effective(_ look: PrompterAppearance) -> PrompterAppearance {
        var drawn = look
        if !look.fontFamily.isEmpty, !isInstalled(look.fontFamily) { drawn.fontFamily = "" }
        return drawn
    }

    private static func named(_ family: String, size: CGFloat, weight: NSFont.Weight) -> NSFont? {
        NSFont(descriptor: NSFontDescriptor(fontAttributes: [
            .family: family, .traits: [NSFontDescriptor.TraitKey.weight: weight.rawValue],
        ]), size: size)
    }
}

final class PrompterButton: NSButton {
    static let side: CGFloat = 30
    private let handler: (PrompterButton) -> Void
    private var hoverArea: NSTrackingArea?
    private var symbolImage: NSImage?
    private var hovered = false { didSet { needsDisplay = true } }
    private(set) var label = ""
    /// The panel never becomes key, so AppKit tool tips stay silent; the owner shows its own.
    var onHover: ((PrompterButton, Bool) -> Void)?

    init(symbol: String, label: String, action: @escaping (PrompterButton) -> Void) {
        handler = action
        super.init(frame: .zero)
        target = self
        self.action = #selector(fire)
        translatesAutoresizingMaskIntoConstraints = false
        isBordered = false
        title = ""
        widthAnchor.constraint(equalToConstant: Self.side).isActive = true
        heightAnchor.constraint(equalToConstant: Self.side).isActive = true
        setSymbol(symbol, label: label)
    }

    convenience init(symbol: String, label: String, action: @escaping () -> Void) {
        self.init(symbol: symbol, label: label) { _ in action() }
    }

    required init?(coder: NSCoder) { fatalError() }

    @objc private func fire() { handler(self) }

    override var intrinsicContentSize: NSSize { NSSize(width: Self.side, height: Self.side) }

    var ink = NSColor.white {
        didSet { if ink != oldValue, let symbol { setSymbol(symbol, label: label) } }
    }
    private var symbol: String?

    func setSymbol(_ symbol: String, label: String) {
        self.symbol = symbol
        let config = NSImage.SymbolConfiguration(pointSize: 13, weight: .semibold)
            .applying(.init(paletteColors: [ink.withAlphaComponent(0.92)]))
        symbolImage = NSImage(systemSymbolName: symbol, accessibilityDescription: label)?.withSymbolConfiguration(config)
        let changed = self.label != label
        self.label = label
        setAccessibilityLabel(label)
        needsDisplay = true
        // A hint already up for this button would name what it did before.
        if changed, hovered { onHover?(self, false); onHover?(self, true) }
    }

    func clearHover() { hovered = false }

    // Every button gets the same square plate and a centred glyph, whatever the symbol's own size.
    override func draw(_ dirtyRect: NSRect) {
        if hovered || isHighlighted {
            ink.withAlphaComponent(isHighlighted ? 0.22 : 0.14).setFill()
            NSBezierPath(roundedRect: bounds, xRadius: 8, yRadius: 8).fill()
        }
        guard let symbolImage else { return }
        let size = symbolImage.size
        let origin = NSPoint(x: ((bounds.width - size.width) / 2).rounded(), y: ((bounds.height - size.height) / 2).rounded())
        symbolImage.draw(in: NSRect(origin: origin, size: size))
    }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let hoverArea { removeTrackingArea(hoverArea) }
        let area = NSTrackingArea(rect: bounds, options: [.mouseEnteredAndExited, .activeAlways], owner: self)
        addTrackingArea(area)
        hoverArea = area
    }

    override func mouseEntered(with event: NSEvent) {
        hovered = true
        onHover?(self, true)
    }

    override func mouseExited(with event: NSEvent) {
        hovered = false
        onHover?(self, false)
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if window == nil, hovered { hovered = false; onHover?(self, false) }
    }
}

/// The panel never becomes key, so a plain button would spend its first click on focus.
final class FirstClickButton: NSButton {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}

/// A rounded plate: a blur of what is behind it, a colour, optionally a sheen and a hairline.
final class PrompterPlate: NSView {
    private let tint = NSView()
    private let sheen = CAGradientLayer()
    private let feather: CGFloat
    private let tintMask = CALayer()
    private let backdrop: CALayer?
    private let backdropMask = CALayer()

    /// `blur` is the radius of the blur behind the plate; `feather` softens the edge over that many
    /// points, for a pane with no visible border.
    init(tint colour: NSColor, radius: CGFloat, blur: CGFloat = 0, hairline: CGFloat = 0, sheen sheenAlpha: CGFloat = 0,
         feather: CGFloat = 0) {
        self.feather = feather
        backdrop = blur > 0 ? PrompterBackdrop.make() : nil
        super.init(frame: .zero)
        wantsLayer = true
        if feather > 0 {
            let mask = Self.featheredMask(radius, feather: feather)
            let side = mask.size.width, inset = (radius + feather * 2) / side
            for layer in [tintMask, backdropMask] {
                layer.contents = mask
                layer.contentsCenter = CGRect(x: inset, y: inset, width: 1 - inset * 2, height: 1 - inset * 2)
                layer.contentsScale = 2
            }
        }
        if let backdrop {
            PrompterBackdrop.blur(backdrop, radius: blur)
            backdrop.cornerRadius = feather > 0 ? 0 : radius
            backdrop.masksToBounds = true
            if feather > 0 { backdrop.mask = backdropMask }
            layer?.addSublayer(backdrop)
        }
        tint.wantsLayer = true
        tint.layer?.cornerRadius = feather > 0 ? 0 : radius
        tint.layer?.masksToBounds = true
        if feather > 0 { tint.layer?.mask = tintMask }
        update(tint: colour)
        if hairline > 0 {
            tint.layer?.borderWidth = 0.5
            tint.layer?.borderColor = NSColor.white.withAlphaComponent(hairline).cgColor
        }
        if sheenAlpha > 0 {
            sheen.colors = [NSColor.white.withAlphaComponent(sheenAlpha).cgColor, NSColor.white.withAlphaComponent(0).cgColor]
            sheen.startPoint = CGPoint(x: 0, y: 1)
            sheen.endPoint = CGPoint(x: 0.6, y: 0.2)
            tint.layer?.addSublayer(sheen)
        }
        addSubview(tint)
    }

    required init?(coder: NSCoder) { fatalError() }

    private static func roundedMask(_ radius: CGFloat) -> NSImage {
        let side = radius * 2 + 1
        let image = NSImage(size: NSSize(width: side, height: side), flipped: false) { rect in
            NSColor.black.setFill()
            NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius).fill()
            return true
        }
        image.capInsets = NSEdgeInsets(top: radius, left: radius, bottom: radius, right: radius)
        image.resizingMode = .stretch
        return image
    }

    /// Computed per pixel rather than drawn with a shadow: a shadow's offset and blur ignore the
    /// drawing scale, so on a Retina screen the shape landed outside the image.
    static func featheredMask(_ radius: CGFloat, feather: CGFloat, scale: Int = 2) -> NSImage {
        let edge = radius + feather * 2
        let side = edge * 2 + 1
        let pixels = Int(side) * scale
        var bytes = [UInt8](repeating: 0, count: pixels * pixels * 4)
        let half = side / 2, inner = half - feather - radius
        for row in 0..<pixels {
            for column in 0..<pixels {
                let x = abs((CGFloat(column) + 0.5) / CGFloat(scale) - half) - inner
                let y = abs((CGFloat(row) + 0.5) / CGFloat(scale) - half) - inner
                let distance = hypot(max(x, 0), max(y, 0)) + min(max(x, y), 0) - radius
                let t = min(1, max(0, (feather - distance) / (feather * 2)))
                bytes[(row * pixels + column) * 4 + 3] = UInt8((t * t * (3 - 2 * t) * 255).rounded())
            }
        }
        let image = bytes.withUnsafeMutableBytes { buffer -> CGImage? in
            CGContext(data: buffer.baseAddress, width: pixels, height: pixels, bitsPerComponent: 8,
                      bytesPerRow: pixels * 4, space: CGColorSpaceCreateDeviceRGB(),
                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)?.makeImage()
        }
        let mask = image.map { NSImage(cgImage: $0, size: NSSize(width: side, height: side)) } ?? roundedMask(radius)
        mask.capInsets = NSEdgeInsets(top: edge, left: edge, bottom: edge, right: edge)
        mask.resizingMode = .stretch
        return mask
    }

    func update(tint colour: NSColor) {
        tint.layer?.backgroundColor = colour.cgColor
    }

    /// Only the corners an Island rounds, for a card that is flush with the top.
    func round(corners: CACornerMask) {
        tint.layer?.maskedCorners = corners
        backdrop?.maskedCorners = corners
    }

    override func layout() {
        super.layout()
        tint.frame = bounds
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        tintMask.frame = tint.bounds
        sheen.frame = tint.bounds
        backdrop?.frame = bounds
        backdropMask.frame = bounds
        CATransaction.commit()
    }
}

/// WORKAROUND: NSVisualEffectView turns into a solid fill with Reduce Transparency on. The backdrop layer it is
/// built on keeps blurring, and unlike a window-wide blur it takes a mask, so corners and feathered edges stay soft.
/// Looked up at run time: without the private classes a plate is only its tint.
enum PrompterBackdrop {
    static func make() -> CALayer? {
        guard let type = NSClassFromString("CABackdropLayer") as? CALayer.Type else { return nil }
        let layer = type.init()
        layer.setValue(true, forKey: "windowServerAware")
        layer.setValue(UUID().uuidString, forKey: "groupName")
        return layer
    }

    static func blur(_ layer: CALayer, radius: CGFloat) {
        guard let type = NSClassFromString("CAFilter") as? NSObject.Type,
              let filter = type.perform(NSSelectorFromString("filterWithType:"), with: "gaussianBlur")?
                .takeUnretainedValue() as? NSObject else { return }
        filter.setValue(radius, forKey: "inputRadius")
        filter.setValue(true, forKey: "inputNormalizeEdges")
        layer.filters = [filter]
    }
}

/// The hint over a control button.
final class PrompterTip: NSView {
    private let text = NSTextField(labelWithString: "")

    init() {
        super.init(frame: .zero)
        wantsLayer = true
        layer?.cornerRadius = 6
        layer?.backgroundColor = NSColor(white: 0.08, alpha: 0.92).cgColor
        text.font = .systemFont(ofSize: 11, weight: .medium)
        text.textColor = NSColor.white.withAlphaComponent(0.92)
        addSubview(text)
        isHidden = true
    }

    required init?(coder: NSCoder) { fatalError() }

    func show(_ string: String) {
        text.stringValue = string
        text.sizeToFit()
        text.frame.origin = NSPoint(x: 8, y: 4)
        setFrameSize(NSSize(width: text.frame.width + 16, height: text.frame.height + 8))
        isHidden = false
    }
}
