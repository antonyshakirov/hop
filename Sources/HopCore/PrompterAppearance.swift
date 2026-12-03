import Foundation

public enum PrompterStyle: String, CaseIterable, Sendable {
    case island, glass

    public var sitsUnderMenuBar: Bool { self == .glass }

    /// Haze and Reading Line were styles until 2026-12-02; Haze became Glass, Reading Line the
    /// `readingLine` switch. SPEC: docs/spec.md — "Prompter", styles.
    static func stored(_ raw: String) -> (style: PrompterStyle, readingLine: Bool)? {
        switch raw {
        case "haze": (.glass, false)
        case "readingLine": (.glass, true)
        default: PrompterStyle(rawValue: raw).map { ($0, false) }
        }
    }
}

public enum PrompterTone: String, CaseIterable, Sendable {
    case dark, light
}

/// Where a floating card rests: one of nine points of the screen's free area.
public enum PrompterAnchor: String, CaseIterable, Sendable {
    case topLeading, top, topTrailing, leading, center, trailing, bottomLeading, bottom, bottomTrailing

    /// 0, 0.5 or 1 along each axis, with y going up from the bottom.
    public var unit: (x: Double, y: Double) {
        let index = Self.allCases.firstIndex(of: self)!
        return (Double(index % 3) / 2, 1 - Double(index / 3) / 2)
    }

    /// The card's origin when it rests here; `area` is the screen without the menu bar and the Dock.
    public func origin(size: (width: Double, height: Double), area: (x: Double, y: Double, width: Double, height: Double),
                       margin: Double) -> (x: Double, y: Double) {
        let (ux, uy) = unit
        let x = area.x + margin + (area.width - margin * 2 - size.width) * ux
        let y = area.y + margin + (area.height - margin * 2 - size.height) * uy
        return (x.rounded(), y.rounded())
    }

    /// The anchor whose resting place is closest to where a dragged card was let go.
    public static func nearest(origin: (x: Double, y: Double), size: (width: Double, height: Double),
                               area: (x: Double, y: Double, width: Double, height: Double), margin: Double) -> PrompterAnchor {
        allCases.min { a, b in
            let pa = a.origin(size: size, area: area, margin: margin), pb = b.origin(size: size, area: area, margin: margin)
            return hypot(pa.x - origin.x, pa.y - origin.y) < hypot(pb.x - origin.x, pb.y - origin.y)
        }!
    }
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
    public static let dimRange = 0...100
    public static let blurRange = 0...100
    public static let brightnessRange = 50...100
    public static let sizeRange = 8...48
    public static let weightRange = 300...800
    public static let widthRange = 75...125
    public static let spacingRange = 12...18
    /// Wide enough for any screen; the panel is also held to the screen it stands on.
    public static let panelWidthRange = 280...2560
    public static let panelHeightRange = 80...1000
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
    public var panelWidth = 700 { didSet { panelWidth = Self.clamp(panelWidth, Self.panelWidthRange) } }
    public var panelHeight = 200 { didSet { panelHeight = Self.clamp(panelHeight, Self.panelHeightRange) } }
    /// A thin bar at the card's side: where the reading is and how much text is left.
    public var sideProgress = true
    /// Lights each line as it reaches the reading level and shows marks there, in any style.
    public var readingLine = false
    /// Opacity of the reading-line marks, 0 hides them.
    public var marks = 50 { didSet { marks = Self.clamp(marks, Self.marksRange) } }
    /// How much the screen behind the glass is blurred, 0 leaves it sharp.
    public var blur = 30 { didSet { blur = Self.clamp(blur, Self.blurRange) } }
    public var tone: PrompterTone = .dark
    /// Glass only: the Island always hangs from the notch.
    public var anchor: PrompterAnchor = .top

    public init() {}

    public static func clamp(_ value: Int, _ range: ClosedRange<Int>) -> Int {
        min(range.upperBound, max(range.lowerBound, value))
    }

    public func widthAdjustable(autoUsesSystemFont: Bool) -> Bool {
        fontFamily.isEmpty && font.hasWidthAxis(autoUsesSystemFont: autoUsesSystemFont)
    }

    public var dimAlpha: Double { Double(dim) / 100 }
    public static let maxBlurRadius = 16.0
    public var blurRadius: Double { Self.maxBlurRadius * Double(blur) / 100 }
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
        /// Read once to carry an old material choice over to `blur`.
        public static let material = "prompterMaterial"
        public static let blur = "prompterBlur"
        public static let tone = "prompterTone"
        public static let anchor = "prompterAnchor"
        public static let readingLine = "prompterReadingLine"
        public static let all = [style, dim, brightness, font, fontFamily, size, weight, letterWidth, lineSpacing, panelWidth, panelHeight,
                                 sideProgress, marks, material, blur, tone, anchor, readingLine]
    }

    public static func load(from defaults: UserDefaults) -> PrompterAppearance {
        var look = PrompterAppearance()
        if let raw = defaults.string(forKey: Key.style), let stored = PrompterStyle.stored(raw) {
            look.style = stored.style
            look.readingLine = stored.readingLine
        }
        if let value = defaults.object(forKey: Key.readingLine) as? Bool { look.readingLine = value }
        if let raw = defaults.string(forKey: Key.font), let font = PrompterFontChoice(rawValue: raw) { look.font = font }
        if let family = defaults.string(forKey: Key.fontFamily) { look.fontFamily = family }
        if let raw = defaults.string(forKey: Key.material), let value = ["blur": 60, "frosted": 30, "clear": 10][raw] { look.blur = value }
        if let raw = defaults.string(forKey: Key.tone), let value = PrompterTone(rawValue: raw) { look.tone = value }
        if let raw = defaults.string(forKey: Key.anchor), let value = PrompterAnchor(rawValue: raw) { look.anchor = value }
        func number(_ key: String) -> Int? { defaults.object(forKey: key) as? Int }
        if let value = number(Key.dim) { look.dim = value }
        if let value = number(Key.blur) { look.blur = value }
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
        defaults.set(readingLine, forKey: Key.readingLine)
        defaults.set(blur, forKey: Key.blur)
        defaults.removeObject(forKey: Key.material)
        defaults.set(tone.rawValue, forKey: Key.tone)
        defaults.set(anchor.rawValue, forKey: Key.anchor)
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
}
