import Foundation

public enum PrompterStyle: String, CaseIterable, Sendable {
    case island, glass, haze, readingLine

    public var sitsUnderMenuBar: Bool { self == .glass || self == .readingLine }
}

public enum PrompterFontChoice: String, CaseIterable, Sendable {
    case auto, sfPro, sfRounded, newYork, helveticaNeue, avenirNext, sfMono

    public func hasWidthAxis(autoUsesSystemFont: Bool) -> Bool {
        self == .sfPro || (self == .auto && autoUsesSystemFont)
    }
}

/// The look of the panel: every value is clamped on the way in, so a stale or
/// hand-edited preference cannot produce an unreadable panel.
/// SPEC: docs/spec.md — "Prompter", appearance.
public struct PrompterAppearance: Equatable, Sendable {
    public static let dimRange = 20...100
    public static let brightnessRange = 50...100
    public static let sizeRange = 16...48
    public static let weightRange = 300...800
    public static let widthRange = 75...125
    public static let spacingRange = 12...18
    public static let panelWidthRange = 480...900
    public static let panelHeightRange = 120...320
    public static let marksRange = 0...100

    public var style: PrompterStyle = .island
    public var dim = 62 { didSet { dim = Self.clamp(dim, Self.dimRange) } }
    public var brightness = 88 { didSet { brightness = Self.clamp(brightness, Self.brightnessRange) } }
    public var font: PrompterFontChoice = .auto
    /// An installed family picked by name; empty means the `font` preset is in use.
    public var fontFamily = ""
    public var size = 24 { didSet { size = Self.clamp(size, Self.sizeRange) } }
    public var weight = 500 { didSet { weight = Self.clamp(weight, Self.weightRange) } }
    public var letterWidth = 100 { didSet { letterWidth = Self.clamp(letterWidth, Self.widthRange) } }
    public var lineSpacing = 14 { didSet { lineSpacing = Self.clamp(lineSpacing, Self.spacingRange) } }
    public var panelWidth = 620 { didSet { panelWidth = Self.clamp(panelWidth, Self.panelWidthRange) } }
    public var panelHeight = 200 { didSet { panelHeight = Self.clamp(panelHeight, Self.panelHeightRange) } }
    /// A thin bar at the card's side: where the reading is and how much text is left.
    public var sideProgress = true
    /// Reading Line: opacity of the marks at the reading level, 0 hides them.
    public var marks = 50 { didSet { marks = Self.clamp(marks, Self.marksRange) } }

    public init() {}

    public static func clamp(_ value: Int, _ range: ClosedRange<Int>) -> Int {
        min(range.upperBound, max(range.lowerBound, value))
    }

    public func widthAdjustable(autoUsesSystemFont: Bool) -> Bool {
        fontFamily.isEmpty && font.hasWidthAxis(autoUsesSystemFont: autoUsesSystemFont)
    }

    public var dimAlpha: Double { Double(dim) / 100 }
    public var marksAlpha: Double { Double(marks) / 100 }
    public var textAlpha: Double { Double(brightness) / 100 }
    public var aheadAlpha: Double { textAlpha * 0.36 }
    public var lineSpacingFactor: Double { Double(lineSpacing) / 10 }

    public var weightScale: Double {
        let anchors: [(Int, Double)] = [(300, -0.4), (400, 0), (500, 0.23), (600, 0.3), (700, 0.4), (800, 0.56)]
        for (lower, upper) in zip(anchors, anchors.dropFirst()) where weight <= upper.0 {
            let t = Double(weight - lower.0) / Double(upper.0 - lower.0)
            return lower.1 + (upper.1 - lower.1) * t
        }
        return anchors.last!.1
    }

    public enum Key {
        public static let style = "prompterStyle"
        public static let dim = "prompterDim"
        public static let brightness = "prompterBrightness"
        public static let font = "prompterFont"
        public static let size = "prompterSize"
        public static let weight = "prompterWeight"
        public static let letterWidth = "prompterLetterWidth"
        public static let lineSpacing = "prompterLineSpacing"
        public static let panelWidth = "prompterPanelWidth"
        public static let panelHeight = "prompterPanelHeight"
        public static let sideProgress = "prompterSideProgress"
        public static let marks = "prompterMarks"
        public static let fontFamily = "prompterFontFamily"
        public static let all = [style, dim, brightness, font, fontFamily, size, weight, letterWidth, lineSpacing, panelWidth, panelHeight,
                                 sideProgress, marks]
    }

    public static func load(from defaults: UserDefaults) -> PrompterAppearance {
        var look = PrompterAppearance()
        if let raw = defaults.string(forKey: Key.style), let style = PrompterStyle(rawValue: raw) { look.style = style }
        if let raw = defaults.string(forKey: Key.font), let font = PrompterFontChoice(rawValue: raw) { look.font = font }
        if let family = defaults.string(forKey: Key.fontFamily) { look.fontFamily = family }
        func number(_ key: String) -> Int? { defaults.object(forKey: key) as? Int }
        if let value = number(Key.dim) { look.dim = value }
        if let value = number(Key.brightness) { look.brightness = value }
        if let value = number(Key.size) { look.size = value }
        if let value = number(Key.weight) { look.weight = value }
        if let value = number(Key.letterWidth) { look.letterWidth = value }
        if let value = number(Key.lineSpacing) { look.lineSpacing = value }
        if let value = number(Key.panelWidth) { look.panelWidth = value }
        if let value = number(Key.panelHeight) { look.panelHeight = value }
        if let value = defaults.object(forKey: Key.sideProgress) as? Bool { look.sideProgress = value }
        if let value = number(Key.marks) { look.marks = value }
        return look
    }

    public func save(to defaults: UserDefaults) {
        defaults.set(style.rawValue, forKey: Key.style)
        defaults.set(font.rawValue, forKey: Key.font)
        defaults.set(fontFamily, forKey: Key.fontFamily)
        defaults.set(dim, forKey: Key.dim)
        defaults.set(brightness, forKey: Key.brightness)
        defaults.set(size, forKey: Key.size)
        defaults.set(weight, forKey: Key.weight)
        defaults.set(letterWidth, forKey: Key.letterWidth)
        defaults.set(lineSpacing, forKey: Key.lineSpacing)
        defaults.set(panelWidth, forKey: Key.panelWidth)
        defaults.set(panelHeight, forKey: Key.panelHeight)
        defaults.set(sideProgress, forKey: Key.sideProgress)
        defaults.set(marks, forKey: Key.marks)
    }

    public static func reset(in defaults: UserDefaults) {
        Key.all.forEach(defaults.removeObject(forKey:))
    }
}

/// SPEC: docs/spec.md — "Prompter", styles.
public enum PrompterReadingLine {
    /// `lead`: how far ahead of the marks a line lights; the canvas passes half a line,
    /// so a line is lit by the time the eye gets there.
    public static func readCount(middles: [Double], offset: Double, viewportHeight: Double, lead: Double = 0) -> Int {
        let mark = offset + viewportHeight * PrompterScroll.readingLevel + lead
        var low = 0, high = middles.count
        while low < high {
            let mid = (low + high) / 2
            if middles[mid] <= mark { low = mid + 1 } else { high = mid }
        }
        return low
    }

    public static func clock(seconds: Double) -> String {
        let total = max(0, Int(seconds.rounded(.up)))
        let (h, m, s) = (total / 3600, total % 3600 / 60, total % 60)
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%d:%02d", m, s)
    }
}
