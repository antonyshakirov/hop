import AppKit
import HopCore

/// The text, drawn a few lines at a time: a long script as one tall layer would
/// outgrow what a view can back, so only the lines near the viewport are ever painted.
/// They are painted once into a strip two viewports tall and the scroll moves the strip as a layer, by a
/// fractional amount the compositor resamples, so a frame costs no text drawing (Anton, 2026-12-03).
/// The strip is painted again only when the view has moved a quarter of its height off its centre.
/// In Reading Line mode every line has its own brightness.
final class PrompterTextCanvas: NSView {
    override var isFlipped: Bool { true }

    /// Paints what the canvas asks for into a view that is only ever moved.
    final class Strip: NSView {
        var painter: ((NSRect) -> Void)?
        override var isFlipped: Bool { true }
        override var isOpaque: Bool { false }
        override func draw(_ dirtyRect: NSRect) { painter?(dirtyRect) }
        override func hitTest(_ point: NSPoint) -> NSView? { nil }
    }

    let strip = Strip()
    /// Text-space y of the strip's top edge.
    private(set) var stripOrigin: Double = 0
    private var stripValid = false

    private struct Line {
        var middle: Double
        var glyphs: NSRange
    }

    private let storage = NSTextStorage()
    private let layoutManager = NSLayoutManager()
    private let container = NSTextContainer()
    private var lines: [Line] = []
    private(set) var contentHeight: Double = 0
    private var textHeight: Double = 0

    /// Empty room above the first line; every y this view reports includes it.
    var leadIn: Double = 0 {
        didSet {
            guard leadIn != oldValue else { return }
            contentHeight = textHeight + leadIn
            collectLines()
            resetReadLines()
            invalidate()
        }
    }

    var offset: Double = 0 {
        didSet {
            guard offset != oldValue else { return }
            refreshReadLines()
            syncStrip()
        }
    }

    /// The reading line: lines ahead are dimmer until their middle reaches the marks.
    var readingLine = false {
        didSet { if readingLine != oldValue { resetReadLines(); invalidate() } }
    }
    var ink = NSColor.white {
        didSet {
            guard ink != oldValue else { return }
            storage.addAttribute(.foregroundColor, value: ink, range: NSRange(location: 0, length: storage.length))
            invalidate()
        }
    }
    /// The brightness setting; applied as the drawing alpha so a slider drag never lays the text out again.
    var textAlpha = 0.88 { didSet { if textAlpha != oldValue { invalidate() } } }
    var animatesColour = true
    var aheadFactor: Double = 0.36

    private var readCount = 0
    private var lineHeight: Double = 0
    private var transitions: [Int: (from: Double, to: Double, start: CFTimeInterval)] = [:]
    private var settled: [Int: Double] = [:]
    private var tick: Timer?
    static let colourSeconds = 0.3

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        layer?.masksToBounds = true
        strip.wantsLayer = true
        strip.layerContentsRedrawPolicy = .onSetNeedsDisplay
        strip.painter = { [weak self] rect in self?.paint(rect) }
        addSubview(strip)
        container.lineFragmentPadding = 0
        layoutManager.allowsNonContiguousLayout = true
        storage.addLayoutManager(layoutManager)
        layoutManager.addTextContainer(container)
    }

    required init?(coder: NSCoder) { fatalError() }

    isolated deinit { tick?.invalidate() }

    var middles: [Double] { lines.map(\.middle) }

    /// Lays the text out at `width` and returns its height.
    @discardableResult
    func configure(text: String, font: NSFont, lineHeight: CGFloat, paragraphSpacing: CGFloat,
                   rightToLeft: Bool, width: CGFloat) -> Double {
        let paragraph = NSMutableParagraphStyle()
        // size × spacing as a fixed line box; a multiple would scale the font's own taller one
        self.lineHeight = Double(lineHeight)
        paragraph.minimumLineHeight = lineHeight
        paragraph.maximumLineHeight = lineHeight
        paragraph.paragraphSpacing = paragraphSpacing
        paragraph.baseWritingDirection = rightToLeft ? .rightToLeft : .leftToRight
        paragraph.alignment = .natural
        storage.setAttributedString(NSAttributedString(string: text, attributes: [
            .font: font, .foregroundColor: ink, .paragraphStyle: paragraph,
        ]))
        container.size = NSSize(width: max(1, width), height: .greatestFiniteMagnitude)
        layoutManager.ensureLayout(for: container)
        textHeight = ceil(layoutManager.usedRect(for: container).height)
        contentHeight = textHeight + leadIn
        collectLines()
        resetReadLines()
        invalidate()
        return contentHeight
    }

    private func collectLines() {
        lines = []
        guard storage.length > 0 else { return }
        let all = layoutManager.glyphRange(for: container)
        layoutManager.enumerateLineFragments(forGlyphRange: all) { [self] _, used, _, glyphs, _ in
            lines.append(Line(middle: used.midY + leadIn, glyphs: glyphs))
        }
    }

    /// The character under a y position in the text, to find the same place after a reflow.
    func characterIndex(atY y: Double) -> Int? {
        guard storage.length > 0 else { return nil }
        let glyph = layoutManager.glyphIndex(for: NSPoint(x: container.size.width / 2, y: y - leadIn), in: container)
        return min(storage.length - 1, layoutManager.characterIndexForGlyph(at: glyph))
    }

    func middle(ofCharacter index: Int) -> Double? {
        guard storage.length > 0 else { return nil }
        let glyph = layoutManager.glyphIndexForCharacter(at: min(index, storage.length - 1))
        return layoutManager.lineFragmentUsedRect(forGlyphAt: glyph, effectiveRange: nil).midY + leadIn
    }

    // MARK: Reading line

    private var markY: Double { offset + Double(bounds.height) * PrompterScroll.readingLevel }

    private func resetReadLines() {
        tick?.invalidate()
        tick = nil
        transitions = [:]
        settled = [:]
        readCount = PrompterReadingLine.readCount(middles: middles, offset: offset, viewportHeight: Double(bounds.height),
                                                  lead: lineHeight / 2)
    }

    private func refreshReadLines() {
        guard readingLine, !lines.isEmpty else { return }
        let count = PrompterReadingLine.readCount(middles: middles, offset: offset, viewportHeight: Double(bounds.height),
                                                  lead: lineHeight / 2)
        guard count != readCount else { return }
        let now = CACurrentMediaTime()
        let readCount0 = readCount
        for index in min(count, readCount)..<max(count, readCount) {
            let from = amount(of: index, at: now)
            let to: Double = index < count ? 1 : 0
            if animatesColour {
                transitions[index] = (from, to, now)
            } else {
                settled[index] = to
            }
        }
        readCount = count
        invalidateLines(min(count, readCount0)..<max(count, readCount0))
        if !transitions.isEmpty, tick == nil {
            tick = Timer.scheduledTimer(withTimeInterval: 1 / 60, repeats: true) { [weak self] _ in
                MainActor.assumeIsolated { self?.advanceTransitions() }
            }
        }
    }

    private func advanceTransitions() {
        let now = CACurrentMediaTime()
        for index in transitions.keys { invalidateLines(index..<(index + 1)) }
        for (index, move) in transitions where now - move.start >= Self.colourSeconds {
            transitions[index] = nil
            settled[index] = move.to
        }
        if transitions.isEmpty { tick?.invalidate(); tick = nil }
    }

    /// Repaints only these lines' rows of the strip, so the text itself stays put while a line changes colour.
    private func invalidateLines(_ range: Range<Int>) {
        guard stripValid, !lines.isEmpty else { return }
        let pad = lineHeight / 2
        for index in range where index >= 0 && index < lines.count {
            let top = lines[index].middle - lineHeight / 2 - pad - stripOrigin
            let rect = NSRect(x: 0, y: top, width: strip.bounds.width, height: lineHeight + pad * 2)
            if rect.intersects(strip.bounds) { strip.setNeedsDisplay(rect.intersection(strip.bounds)) }
        }
    }

    /// 0 = still ahead, 1 = read.
    private func amount(of index: Int, at now: CFTimeInterval) -> Double {
        if let move = transitions[index] {
            let t = min(1, (now - move.start) / Self.colourSeconds)
            return move.from + (move.to - move.from) * t
        }
        return settled[index] ?? (index < readCount ? 1 : 0)
    }

    // MARK: Drawing

    override func setFrameSize(_ newSize: NSSize) {
        super.setFrameSize(newSize)
        syncStrip()
    }

    private func invalidate() {
        stripValid = false
        syncStrip()
    }

    /// Puts the strip where the offset says; paints it again only if the view has left its middle part.
    private func syncStrip() {
        let viewport = bounds.height
        guard viewport > 0 else { return }
        let size = NSSize(width: bounds.width, height: viewport * 2)
        if !stripValid || strip.frame.size != size || abs(offset - (stripOrigin + viewport / 2)) > viewport / 4 {
            stripValid = true
            stripOrigin = (offset - viewport / 2).rounded()
            strip.setFrameSize(size)
            strip.needsDisplay = true
        }
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        strip.frame.origin = NSPoint(x: 0, y: stripOrigin - offset)
        CATransaction.commit()
        if strip.needsDisplay { strip.displayIfNeeded() }
    }

    private func paint(_ dirtyRect: NSRect) {
        guard storage.length > 0, let context = NSGraphicsContext.current?.cgContext else { return }
        let visible = NSRect(x: 0, y: stripOrigin - leadIn + dirtyRect.minY, width: bounds.width, height: dirtyRect.height)
        let glyphs = layoutManager.glyphRange(forBoundingRect: visible, in: container)
        context.saveGState()
        let origin = NSPoint(x: 0, y: leadIn - stripOrigin)
        if readingLine {
            // A partial repaint replaces its rows: wipe them, then draw only what touches them.
            context.clear(dirtyRect)
            context.clip(to: dirtyRect)
            let now = CACurrentMediaTime()
            let low = firstLine(endingAfter: glyphs.location)
            var index = low
            while index < lines.count, lines[index].glyphs.location < NSMaxRange(glyphs) {
                let line = lines[index]
                let level = aheadFactor + (1 - aheadFactor) * amount(of: index, at: now)
                context.setAlpha(CGFloat(level * textAlpha))
                layoutManager.drawGlyphs(forGlyphRange: line.glyphs, at: origin)
                index += 1
            }
        } else {
            context.setAlpha(CGFloat(textAlpha))
            layoutManager.drawGlyphs(forGlyphRange: glyphs, at: origin)
        }
        context.restoreGState()
    }

    private func firstLine(endingAfter glyph: Int) -> Int {
        var low = 0, high = lines.count
        while low < high {
            let mid = (low + high) / 2
            if NSMaxRange(lines[mid].glyphs) <= glyph { low = mid + 1 } else { high = mid }
        }
        return low
    }
}
