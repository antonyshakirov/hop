import Foundation

/// SPEC: docs/spec.md — "Prompter".
public enum PrompterSpeed {
    public static let minimum = 4
    public static let maximum = 80
    public static let step = 2
    /// Above this the step doubles, so the top of the range is a few presses away.
    public static let coarseFrom = 40
    public static let standard = 14

    public static func clamped(_ value: Int) -> Int {
        min(maximum, max(minimum, value))
    }

    public static func faster(_ value: Int) -> Int { clamped(value + (value >= coarseFrom ? step * 2 : step)) }
    public static func slower(_ value: Int) -> Int { clamped(value - (value > coarseFrom ? step * 2 : step)) }
}

/// Where the text stands in the panel. Offset 0 puts the first line at the top
/// of the text area; the end is reached when the last line's middle sits on the
/// reading level, so the last words are read where every other line was.
/// SPEC: docs/spec.md — "Prompter".
public struct PrompterScroll: Equatable, Sendable {
    /// Share of the text area's height, from its top, where a line is read.
    public static let readingLevel = 0.47

    public var offset: Double
    public var contentHeight: Double
    public var viewportHeight: Double
    public var lineHeight: Double
    /// Set once the text has been played or moved by hand; cleared by `rewind()`.
    public private(set) var started = false

    public init(offset: Double = 0, contentHeight: Double, viewportHeight: Double, lineHeight: Double) {
        self.offset = offset
        self.contentHeight = contentHeight
        self.viewportHeight = viewportHeight
        self.lineHeight = lineHeight
        self.offset = min(maxOffset, max(0, offset))
    }

    public var maxOffset: Double {
        max(0, contentHeight - lineHeight / 2 - viewportHeight * Self.readingLevel)
    }

    public var atEnd: Bool { offset >= maxOffset - 0.5 }

    /// 0 at the start, 1 at the end; a text that fits whole reads as finished
    /// only once it has been started, so a fresh short script shows 0.
    public var progress: Double {
        maxOffset > 0 ? min(1, offset / maxOffset) : (started ? 1 : 0)
    }

    public static func pointsPerSecond(speed: Int, lineHeight: Double) -> Double {
        Double(speed) * lineHeight / 60
    }

    @discardableResult
    public mutating func advance(seconds: Double, speed: Int) -> Bool {
        guard seconds > 0 else { return atEnd }
        started = true
        offset = min(maxOffset, offset + Self.pointsPerSecond(speed: speed, lineHeight: lineHeight) * seconds)
        // Stop exactly on the end so progress reads 1 and the next play restarts.
        if atEnd { offset = maxOffset }
        return atEnd
    }

    public mutating func rewind() {
        offset = 0
        started = false
    }

    public mutating func scroll(by delta: Double) {
        offset = min(maxOffset, max(0, offset - delta))
    }

    public mutating func relayout(contentHeight: Double, viewportHeight: Double, lineHeight: Double) {
        self.contentHeight = contentHeight
        self.viewportHeight = viewportHeight
        self.lineHeight = lineHeight
        offset = min(maxOffset, max(0, offset))
    }

    public func remainingSeconds(speed: Int) -> Double {
        let pps = Self.pointsPerSecond(speed: speed, lineHeight: lineHeight)
        return pps > 0 ? (maxOffset - offset) / pps : 0
    }
}

/// SPEC: docs/spec.md — "Prompter", fonts.
public enum PrompterFont {
    public static func autoFamily(languageCode: String, traditionalChinese: Bool = false) -> String? {
        switch languageCode {
        case "zh": return traditionalChinese ? "PingFang TC" : "PingFang SC"
        case "ja": return "Hiragino Sans"
        case "ko": return "Apple SD Gothic Neo"
        case "th": return "Thonburi"
        case "hi": return "Kohinoor Devanagari"
        case "ur": return "Noto Nastaliq Urdu"
        default: return nil
        }
    }

    /// Nastaliq's tall ascenders and descenders need more room than the line spacing gives.
    public static func lineSpacingFactor(languageCode: String) -> Double {
        languageCode == "ur" ? 1.3 : 1
    }

    public static func isRightToLeft(languageCode: String) -> Bool {
        ["ar", "fa", "he", "ur"].contains(languageCode)
    }
}
