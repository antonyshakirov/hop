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

    private static func named(_ family: String, size: CGFloat, weight: NSFont.Weight) -> NSFont? {
        NSFont(descriptor: NSFontDescriptor(fontAttributes: [
            .family: family, .traits: [NSFontDescriptor.TraitKey.weight: weight.rawValue],
        ]), size: size)
    }
}

final class PrompterButton: NSButton {
    private let handler: (PrompterButton) -> Void
    private var hoverArea: NSTrackingArea?

    init(symbol: String, label: String, mirrors: Bool = false, action: @escaping (PrompterButton) -> Void) {
        handler = action
        super.init(frame: .zero)
        target = self
        self.action = #selector(fire)
        translatesAutoresizingMaskIntoConstraints = false
        isBordered = false
        imagePosition = .imageOnly
        wantsLayer = true
        layer?.cornerRadius = 8
        contentTintColor = NSColor.white.withAlphaComponent(0.92)
        widthAnchor.constraint(equalToConstant: 30).isActive = true
        heightAnchor.constraint(equalToConstant: 30).isActive = true
        setSymbol(symbol, label: label)
    }

    convenience init(symbol: String, label: String, action: @escaping () -> Void) {
        self.init(symbol: symbol, label: label) { _ in action() }
    }

    required init?(coder: NSCoder) { fatalError() }

    @objc private func fire() { handler(self) }

    func setSymbol(_ symbol: String, label: String) {
        image = NSImage(systemSymbolName: symbol, accessibilityDescription: label)?
            .withSymbolConfiguration(.init(pointSize: 13, weight: .semibold))
        toolTip = label
        setAccessibilityLabel(label)
    }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let hoverArea { removeTrackingArea(hoverArea) }
        let area = NSTrackingArea(rect: bounds, options: [.mouseEnteredAndExited, .activeAlways], owner: self)
        addTrackingArea(area)
        hoverArea = area
    }

    override func mouseEntered(with event: NSEvent) { layer?.backgroundColor = NSColor.white.withAlphaComponent(0.14).cgColor }
    override func mouseExited(with event: NSEvent) { layer?.backgroundColor = nil }
}

/// The panel never becomes key, so a plain button would spend its first click on focus.
final class FirstClickButton: NSButton {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}

/// A rounded plate: blurred background, a colour over it, optionally a hairline and a shadow.
final class PrompterBlurPlate: NSView {
    private let blur = NSVisualEffectView()
    private let tint = NSView()

    init(tint colour: NSColor, radius: CGFloat, blurred: Bool = true, hairline: Bool = false, shadow: Bool = false) {
        super.init(frame: .zero)
        wantsLayer = true
        blur.material = .hudWindow
        blur.blendingMode = .behindWindow
        blur.state = .active
        blur.appearance = NSAppearance(named: .darkAqua)
        blur.wantsLayer = true
        blur.layer?.cornerRadius = radius
        blur.layer?.masksToBounds = true
        blur.isHidden = !blurred
        tint.wantsLayer = true
        tint.layer?.cornerRadius = radius
        update(tint: colour)
        if hairline {
            tint.layer?.borderWidth = 0.5
            tint.layer?.borderColor = NSColor.white.withAlphaComponent(0.16).cgColor
        }
        if shadow, let layer {
            layer.shadowColor = NSColor.black.cgColor
            layer.shadowOpacity = 0.35
            layer.shadowRadius = 25
            layer.shadowOffset = CGSize(width: 0, height: -18)
        }
        addSubview(blur)
        addSubview(tint)
    }

    required init?(coder: NSCoder) { fatalError() }

    func update(tint colour: NSColor) {
        tint.layer?.backgroundColor = colour.cgColor
    }

    /// Only the corners an Island rounds, for a card that is flush with the top.
    func round(corners: CACornerMask) {
        blur.layer?.maskedCorners = corners
        tint.layer?.maskedCorners = corners
    }

    override func layout() {
        super.layout()
        blur.frame = bounds
        tint.frame = bounds
        if layer?.shadowOpacity ?? 0 > 0 {
            layer?.shadowPath = CGPath(roundedRect: bounds, cornerWidth: tint.layer?.cornerRadius ?? 0,
                                       cornerHeight: tint.layer?.cornerRadius ?? 0, transform: nil)
        }
    }
}

/// A menu row with a live slider: the label and its value on top, the track under.
final class PrompterMenuSlider: NSView {
    private let slider: NSSlider
    private let value = NSTextField(labelWithString: "")
    private let format: (Int) -> String
    private let change: (Int) -> Void

    init(title: String, range: ClosedRange<Int>, current: Int, format: @escaping (Int) -> String,
         change: @escaping (Int) -> Void) {
        slider = NSSlider(value: Double(current), minValue: Double(range.lowerBound), maxValue: Double(range.upperBound),
                          target: nil, action: nil)
        self.format = format
        self.change = change
        super.init(frame: NSRect(x: 0, y: 0, width: 220, height: 46))
        let label = NSTextField(labelWithString: title)
        label.font = .menuFont(ofSize: 13)
        value.font = .monospacedDigitSystemFont(ofSize: 12, weight: .regular)
        value.textColor = .secondaryLabelColor
        value.alignment = .right
        value.stringValue = format(current)
        slider.target = self
        slider.action = #selector(moved)
        slider.isContinuous = true
        for view in [label, value, slider] as [NSView] {
            view.translatesAutoresizingMaskIntoConstraints = false
            addSubview(view)
        }
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            label.topAnchor.constraint(equalTo: topAnchor, constant: 5),
            value.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
            value.firstBaselineAnchor.constraint(equalTo: label.firstBaselineAnchor),
            slider.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            slider.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
            slider.topAnchor.constraint(equalTo: label.bottomAnchor, constant: 4),
        ])
    }

    required init?(coder: NSCoder) { fatalError() }

    @objc private func moved() {
        let current = Int(slider.doubleValue.rounded())
        value.stringValue = format(current)
        change(current)
    }
}
