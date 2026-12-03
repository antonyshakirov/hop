import AppKit
import HopCore

/// The open panel in all four styles. One view keeps the scroll, so a change of
/// style only repaints and re-lays it out around the same place in the text.
/// SPEC: docs/spec.md — "Prompter", styles.
@MainActor
final class PrompterPanelView: NSView {
    private struct TextKey: Equatable {
        var style: PrompterStyle
        var font: PrompterFontChoice
        var family: String
        var size, weight, width, spacing, panelWidth, panelHeight: Int
    }

    private let controller: PrompterController
    private var look: PrompterAppearance
    private let notchShape = CAShapeLayer()
    private var card: PrompterPlate
    private let viewport = NSView()
    private let textMask = CAGradientLayer()
    private let canvas = PrompterTextCanvas()
    private let marks = [CALayer(), CALayer()]
    private let decor = PrompterDecorView()
    private var progressTrack = CGRect.zero
    private let progressFill = CALayer()
    /// A mark in each corner that resizes; shown with the controls, so it never sits in a stream.
    private var grips: [PrompterResize.Handle: CAShapeLayer] = [:]
    private var plate: PrompterPlate
    private let controls = NSStackView()
    private let emptyLabel = NSTextField(labelWithString: "")
    private let emptyButton: FirstClickButton
    private let playButton: PrompterButton
    private let speedLabel = NSTextField(labelWithString: "")
    private let sizeLabel = NSTextField(labelWithString: "")
    /// Sized to the widest value, so the plate does not jump as the number changes.
    private lazy var speedWidth = speedLabel.widthAnchor.constraint(equalToConstant: 0)
    private lazy var sizeWidth = sizeLabel.widthAnchor.constraint(equalToConstant: 0)
    private let tip = PrompterTip()
    private var tipTimer: Timer?
    private var separators: [NSView] = []
    private var trackingArea: NSTrackingArea?
    /// One area per corner and edge: entering each sends `cursorUpdate`, which mouse-moved events alone do not guarantee.
    private var handleAreas: [NSTrackingArea] = []
    private var trackedRect = NSRect.zero
    private var trackedPinned: (x: CGFloat, y: CGFloat) = (-1, -1)
    private var link: CADisplayLink?
    private var lastTimestamp: CFTimeInterval = 0

    private var scroll = PrompterScroll(contentHeight: 0, viewportHeight: 0, lineHeight: 34)
    private var shownScriptKey: String?
    private var shownTextKey: TextKey?
    private var laidOutWidth: CGFloat = 0
    private var isHovering = false
    private var lookMenu: PrompterLookMenuWindow?
    private var menuOpen: Bool { lookMenu != nil }
    private var active = false
    private var topBlack: CGFloat = 37 { didSet { needsLayout = true } }
    private var language = L10n.current

    private var rightToLeft = false
    private var font = NSFont.systemFont(ofSize: 24, weight: .medium)
    private var lineHeight: CGFloat {
        (font.pointSize * CGFloat(look.lineSpacingFactor) * CGFloat(PrompterFont.lineSpacingFactor(languageCode: textLanguage))).rounded()
    }
    private var textLanguage = "en"
    private var textTraditional = false
    /// Where the place in the text is held while a reflow runs.
    private var anchor: (character: Int?, atStart: Bool, atEnd: Bool)?
    /// A remembered place, re-applied at every layout until the text moves by itself or by hand, so
    /// the sizes passed through while the panel opens cannot lose it.
    private var pendingPlace: Double?
    /// Playback may start while the window is still growing; the place is released only once the size holds still.
    private var placeHold = PrompterPlaceHold()

    init(controller: PrompterController) {
        self.controller = controller
        look = controller.appearance
        let lang = L10n.current
        card = PrompterPlate(tint: .clear, radius: 0)
        plate = PrompterPlate(tint: .clear, radius: 12)
        playButton = PrompterButton(symbol: "play.fill", label: PrompterCopy.text(.play, lang)) { [weak controller] in
            controller?.togglePlay()
        }
        emptyButton = FirstClickButton(title: PrompterCopy.text(.openScripts, lang), target: nil, action: nil)
        super.init(frame: .zero)
        wantsLayer = true
        layer?.addSublayer(notchShape)
        viewport.wantsLayer = true
        viewport.layer?.masksToBounds = true
        viewport.layer?.mask = textMask
        addSubview(viewport)
        viewport.addSubview(canvas)

        for mark in marks {
            mark.cornerRadius = Self.barThickness / 2
            decor.layer?.addSublayer(mark)
        }
        progressFill.backgroundColor = NSColor.white.withAlphaComponent(Self.sideProgressAlpha).cgColor
        progressFill.cornerRadius = Self.barThickness / 2
        decor.layer?.addSublayer(progressFill)
        for handle in PrompterResize.Handle.allCases where handle.isCorner {
            let grip = CAShapeLayer()
            grip.fillColor = nil
            grip.lineWidth = 1.5
            grip.lineCap = .round
            grip.opacity = 0
            grips[handle] = grip
            decor.layer?.addSublayer(grip)
        }
        addSubview(decor)

        emptyLabel.font = .systemFont(ofSize: 16, weight: .medium)
        emptyLabel.textColor = NSColor.white.withAlphaComponent(0.75)
        emptyLabel.alignment = .center
        emptyButton.target = self
        emptyButton.action = #selector(openScripts)
        emptyButton.bezelStyle = .rounded
        emptyButton.contentTintColor = .white
        viewport.addSubview(emptyLabel)
        viewport.addSubview(emptyButton)

        speedLabel.textColor = NSColor.white.withAlphaComponent(0.75)
        speedLabel.font = .monospacedDigitSystemFont(ofSize: 13, weight: .medium)
        speedLabel.lineBreakMode = .byClipping
        speedLabel.alignment = .center
        speedLabel.translatesAutoresizingMaskIntoConstraints = false
        speedWidth.isActive = true
        speedLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        sizeLabel.font = speedLabel.font
        sizeLabel.lineBreakMode = .byClipping
        sizeLabel.alignment = .center
        sizeLabel.translatesAutoresizingMaskIntoConstraints = false
        sizeWidth.isActive = true
        sizeLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        let items: [NSView] = [
            playButton, makeSeparator(),
            PrompterButton(symbol: "minus", label: PrompterCopy.text(.slower, lang)) { [weak controller] in controller?.slower() },
            speedLabel,
            PrompterButton(symbol: "plus", label: PrompterCopy.text(.faster, lang)) { [weak controller] in controller?.faster() },
            makeSeparator(),
            PrompterButton(symbol: "minus", label: PrompterCopy.text(.smaller, lang)) { [weak controller] in controller?.smallerText() },
            sizeLabel,
            PrompterButton(symbol: "plus", label: PrompterCopy.text(.larger, lang)) { [weak controller] in controller?.largerText() },
            makeSeparator(),
            PrompterButton(symbol: "arrow.counterclockwise", label: PrompterCopy.text(.toStart, lang)) { [weak controller] in controller?.restart() },
            PrompterButton(symbol: "doc.plaintext", label: PrompterCopy.text(.scripts, lang)) { [weak controller] in controller?.openScriptsWindow?() },
            PrompterButton(symbol: "textformat.size", label: PrompterCopy.text(.settings, lang)) { [weak self] button in self?.showGearMenu(from: button) },
            PrompterButton(symbol: "cursorarrow.rays", label: PrompterCopy.text(.clickThrough, lang)) { [weak controller] in controller?.toggleClickThrough() },
            makeSeparator(),
            PrompterButton(symbol: "chevron.up", label: PrompterCopy.text(.collapse, lang)) { [weak controller] in controller?.collapse() },
            PrompterButton(symbol: "xmark", label: PrompterCopy.text(.close, lang)) { [weak controller] in controller?.close() },
        ]
        items.forEach(controls.addArrangedSubview)
        // Minus and plus stay with their value rather than with the neighbouring buttons.
        for label in [speedLabel, sizeLabel] {
            if let index = items.firstIndex(of: label) { controls.setCustomSpacing(0, after: items[index - 1]) }
            controls.setCustomSpacing(0, after: label)
        }
        for case let button as PrompterButton in items {
            button.onHover = { [weak self] button, inside in self?.hoverTip(button, inside) }
        }
        controls.spacing = 4
        controls.alignment = .centerY
        controls.isHidden = true
        addSubview(controls)

        plate.alphaValue = 0
        plate.isHidden = true
        applyLook()
        addSubview(plate, positioned: .below, relativeTo: controls)
        addSubview(tip)
    }

    required init?(coder: NSCoder) { fatalError() }

    isolated deinit { link?.invalidate() }

    private static func textWidth(_ text: String, font: NSFont?) -> CGFloat {
        ceil((text as NSString).size(withAttributes: [.font: font ?? NSFont.systemFont(ofSize: 13)]).width)
    }

    private func makeSeparator() -> NSView {
        let line = NSView()
        line.wantsLayer = true
        line.layer?.backgroundColor = NSColor.white.withAlphaComponent(0.18).cgColor
        line.translatesAutoresizingMaskIntoConstraints = false
        line.widthAnchor.constraint(equalToConstant: 1).isActive = true
        line.heightAnchor.constraint(equalToConstant: 16).isActive = true
        separators.append(line)
        return line
    }

    // MARK: Driven by the controller

    func apply(active: Bool, screen: NSScreen?) {
        self.active = active
        if let screen { topBlack = PrompterGeometry.topBlack(on: screen) }
        language = L10n.current
        let direction: NSUserInterfaceLayoutDirection = language.isRTL ? .rightToLeft : .leftToRight
        controls.userInterfaceLayoutDirection = direction
        speedLabel.stringValue = "\u{2068}" + Self.speedText(controller.speed, language) + "\u{2069}"
        speedWidth.constant = speedLabelWidth(language)
        sizeWidth.constant = Self.textWidth("\(PrompterAppearance.sizeRange.upperBound) pt", font: sizeLabel.font) + 8
        sizeLabel.stringValue = "\u{2068}\(controller.appearance.size) pt\u{2069}"
        let playing = controller.isPlaying
        playButton.setSymbol(playing ? "pause.fill" : "play.fill",
                             label: PrompterCopy.text(playing ? .pause : .play, language))
        if controller.appearance != look {
            look = controller.appearance
            applyLook()
        }
        loadScriptIfNeeded()
        if active, let place = controller.takeRestoredProgress() { pendingPlace = place; placeHold = PrompterPlaceHold() }
        let empty = controller.current == nil
        canvas.isHidden = empty
        emptyLabel.isHidden = !empty
        emptyButton.isHidden = !empty
        emptyLabel.stringValue = PrompterCopy.text(.noScript, language)
        emptyButton.title = PrompterCopy.text(.openScripts, language)
        needsLayout = true
        updateLink()
    }

    private var reduceMotion: Bool { NSWorkspace.shared.accessibilityDisplayShouldReduceMotion }

    /// Colours and materials of the style; the geometry follows in `layout()`.
    private func applyLook() {
        let style = look.style
        let black = NSColor.black
        notchShape.isHidden = style != .island
        notchShape.fillColor = (look.tone == .light ? NSColor(white: 0.97, alpha: 1) : black).cgColor
        remakeSurfaces()
        needsLayout = true

        textMask.colors = Self.edgeFade.map { black.withAlphaComponent($0).cgColor }
            + Self.edgeFade.map { black.withAlphaComponent(1 - $0).cgColor }
        textMask.startPoint = CGPoint(x: 0.5, y: 1)
        textMask.endPoint = CGPoint(x: 0.5, y: 0)

        canvas.readingLine = look.readingLine
        canvas.ink = Self.ink(look)
        progressFill.backgroundColor = Self.ink(look).withAlphaComponent(Self.sideProgressAlpha).cgColor
        emptyLabel.textColor = Self.ink(look).withAlphaComponent(0.75)
        emptyButton.contentTintColor = Self.ink(look)
        for case let button as PrompterButton in controls.arrangedSubviews { button.ink = Self.controlsInk }
        speedLabel.textColor = Self.controlsInk.withAlphaComponent(0.8)
        sizeLabel.textColor = speedLabel.textColor
        separators.forEach { $0.layer?.backgroundColor = Self.controlsInk.withAlphaComponent(0.26).cgColor }
        canvas.textAlpha = look.textAlpha
        canvas.animatesColour = !reduceMotion
        canvas.aheadFactor = 0.36
        for mark in marks {
            mark.isHidden = !look.readingLine || look.marks == 0
            mark.backgroundColor = Self.ink(look).withAlphaComponent(look.marksAlpha).cgColor
        }
        grips.values.forEach { $0.strokeColor = Self.ink(look).withAlphaComponent(0.55).cgColor }
        invalidateTrackingRect()
    }

    static func glassTint(_ look: PrompterAppearance) -> NSColor {
        let amount = CGFloat(look.dimAlpha)
        switch look.tone {
        case .dark: return NSColor(red: 16 / 255, green: 16 / 255, blue: 20 / 255, alpha: amount)
        case .light: return NSColor(white: 0.97, alpha: amount * 0.8)
        }
    }

    static func ink(_ look: PrompterAppearance) -> NSColor {
        look.tone == .light ? NSColor(white: 0.07, alpha: 1) : .white
    }

    /// The edge fades with the fill, so an empty card has no outline.
    static func glassEdge(_ look: PrompterAppearance) -> (hairline: CGFloat, sheen: CGFloat) {
        let density = CGFloat(look.dimAlpha)
        return (0.14 * density, 0.10 * density)
    }

    /// The window server shapes a shadow from every painted pixel: around a glass card it is a dark rim that
    /// ignores the fill, and with no fill it outlines each letter. Glass keeps only its own hairline.
    static func castsShadow(_ look: PrompterAppearance) -> Bool { look.style == .island }

    /// The control bar is black in every look and theme: it sits under the card over whatever is behind, and a
    /// translucent grey one read as a different, weaker surface (Anton, 2026-12-03). Its glyphs are always light.
    static func controlsTint(_ look: PrompterAppearance) -> NSColor { NSColor.black.withAlphaComponent(0.94) }

    static let controlsInk = NSColor.white

    /// The same on every side, so a hovered button sits in the plate like in a frame.
    private let platePadding = NSSize(width: 4, height: 4)
    /// The plate with the speed label of `language`; `apply` sizes the other labels.
    func plateWidth(for language: AppLanguage) -> CGFloat {
        controls.fittingSize.width - speedWidth.constant + speedLabelWidth(language) + platePadding.width * 2
    }

    private static func speedText(_ value: Int, _ language: AppLanguage) -> String {
        PrompterCopy.text(.speed, language).replacingOccurrences(of: "%@", with: String(value))
    }

    /// Sized to the fastest speed, so the plate does not jump as the number changes.
    private func speedLabelWidth(_ language: AppLanguage) -> CGFloat {
        Self.textWidth(Self.speedText(PrompterSpeed.maximum, language), font: speedLabel.font) + 8
    }

    private func hoverTip(_ button: PrompterButton, _ inside: Bool) {
        tipTimer?.invalidate()
        guard inside else { tip.isHidden = true; window?.invalidateShadow(); return }
        tipTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: false) { [weak self, weak button] _ in
            MainActor.assumeIsolated {
                guard let self, let button, self.isHovering, button.window != nil else { return }
                self.showTip(for: button)
            }
        }
    }

    /// For `--prompter-shots`: the hint of the n-th control button, without waiting for a hover.
    func previewTip(button index: Int) {
        let buttons = controls.arrangedSubviews.compactMap { $0 as? PrompterButton }
        guard buttons.indices.contains(index) else { return }
        layoutSubtreeIfNeeded()
        showTip(for: buttons[index])
    }

    private func showTip(for button: PrompterButton) {
        tip.show(button.label)
        let anchor = convert(button.bounds, from: button)
        let size = tip.frame.size
        let x = min(max(4, anchor.midX - size.width / 2), bounds.width - size.width - 4)
        let above = plate.frame.maxY + 6
        let y = above + size.height <= bounds.height - 4 ? above : plate.frame.minY - 6 - size.height
        tip.frame.origin = NSPoint(x: x.rounded(), y: y.rounded())
        window?.invalidateShadow()
    }

    private func remakeSurfaces() {
        let tint = Self.glassTint(look)
        let edge = Self.glassEdge(look)
        card.removeFromSuperview()
        switch look.style {
        case .glass:
            card = PrompterPlate(tint: tint, radius: Self.glassRadius, blur: CGFloat(look.blurRadius), hairline: edge.hairline, sheen: edge.sheen)
        case .island:
            card = PrompterPlate(tint: .clear, radius: 0)
            card.isHidden = true
        }
        addSubview(card, positioned: .below, relativeTo: viewport)

        let wasHidden = plate.isHidden, alpha = plate.alphaValue
        plate.removeFromSuperview()
        plate = PrompterPlate(tint: Self.controlsTint(look), radius: 14, blur: 20, hairline: max(edge.hairline, 0.1))
        plate.isHidden = wasHidden
        plate.alphaValue = alpha
        addSubview(plate, positioned: .below, relativeTo: controls)
        addSubview(decor, positioned: .above, relativeTo: nil)
        addSubview(tip, positioned: .above, relativeTo: nil)
    }

    /// The text changed (another script, an edit) or its look did: set the font and lay it out again.
    private func loadScriptIfNeeded() {
        if controller.takeRewindRequest() {
            scroll.rewind()
            anchor = nil
            pendingPlace = nil
            publishScroll()
        }
        guard let script = controller.current else { shownScriptKey = nil; return }
        let key = script.id + "\u{0}" + String(script.text.hashValue)
        let textKey = TextKey(style: look.style, font: look.font, family: look.fontFamily, size: look.size, weight: look.weight,
                              width: look.letterWidth, spacing: look.lineSpacing,
                              panelWidth: look.panelWidth, panelHeight: look.panelHeight)
        guard key != shownScriptKey || textKey != shownTextKey else { return }
        let sameScript = shownScriptKey?.hasPrefix(script.id + "\u{0}") == true
        if sameScript { holdPlace() }
        shownScriptKey = key
        shownTextKey = textKey
        let code = PrompterLanguage.code(of: script.text)
        textLanguage = code.code
        textTraditional = code.traditional
        rightToLeft = PrompterFont.isRightToLeft(languageCode: code.code)
        font = PrompterFontFactory.make(look, languageCode: code.code, traditional: code.traditional)
        laidOutWidth = 0
        if !sameScript { scroll.offset = controller.offset }
        needsLayout = true
    }

    /// Remember which line sits at the reading level, so the reflow lands on it.
    private func holdPlace() {
        guard canvas.contentHeight > 0 else { return }
        pendingPlace = nil
        let atEnd = scroll.maxOffset > 0 && scroll.atEnd
        let level = scroll.offset + Double(viewport.bounds.height) * PrompterScroll.readingLevel
        anchor = (canvas.characterIndex(atY: level), scroll.offset <= 0.5, atEnd)
    }

    // MARK: Layout

    private var cardRect: NSRect {
        PrompterResize.card(inWindow: bounds, look: look)
    }

    static let edgeFadeHeight: Double = 40
    static func edgeFade(viewport height: Double) -> Double { min(edgeFadeHeight, max(0, height) / 4) }

    static let edgeFade: [CGFloat] = (0...6).map { step in
        let t = CGFloat(step) / 6
        return t * t * (3 - 2 * t)
    }

    static func textMaskLocations(height: Double) -> [NSNumber] {
        let band = edgeFade(viewport: height) / max(1, height)
        let steps = Double(edgeFade.count - 1)
        let top = edgeFade.indices.map { band * Double($0) / steps }
        let bottom = edgeFade.indices.map { 1 - band + band * Double($0) / steps }
        return (top + bottom).map { NSNumber(value: $0) }
    }

    private var viewportInsets: (top: CGFloat, bottom: CGFloat, side: CGFloat) {
        // Fixed whatever the hover: the controls lie over the text, which must not move.
        switch look.style {
        case .island: return (topBlack, 0, 28)
        case .glass: return (0, 0, 26)
        }
    }

    override func layout() {
        super.layout()
        let rect = cardRect
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        notchShape.frame = bounds
        let island = rect.insetBy(dx: -PrompterGeometry.shoulder, dy: 0)
        notchShape.path = PrompterGeometry.notchPath(in: island, bottomRadius: PrompterGeometry.cornerRadius)
        CATransaction.commit()
        card.frame = rect

        let inset = viewportInsets
        viewport.frame = NSRect(x: rect.minX + inset.side, y: rect.minY + inset.bottom,
                                width: rect.width - inset.side * 2,
                                height: rect.height - inset.top - inset.bottom)
        canvas.frame = viewport.bounds
        canvas.leadIn = Self.edgeFade(viewport: Double(viewport.bounds.height))
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        textMask.frame = viewport.bounds
        let height = max(1, Double(viewport.bounds.height))
        textMask.locations = Self.textMaskLocations(height: height)
        decor.frame = bounds
        layoutReadingLineParts(rect)
        layoutSideProgress(rect)
        layoutGrips(rect)
        CATransaction.commit()

        layoutText()
        layoutEmpty()
        layoutControls(rect)
        updateTrackingRect()
    }

    private func layoutReadingLineParts(_ rect: NSRect) {
        guard look.readingLine else { return }
        let top = viewport.frame.maxY - viewport.bounds.height * PrompterScroll.readingLevel
        let length: CGFloat = 10, thickness = Self.barThickness
        marks[0].frame = CGRect(x: rect.minX + 12, y: top - thickness / 2, width: length, height: thickness)
        marks[1].frame = CGRect(x: rect.maxX - 12 - length, y: top - thickness / 2, width: length, height: thickness)
    }

    static let barThickness: CGFloat = 2
    static let sideProgressAlpha: CGFloat = 0.75
    static let sideProgressInset: CGFloat = 8

    static let gripMargin: CGFloat = 6
    static let gripReach: CGFloat = 24

    private var gripHandles: [PrompterResize.Handle] {
        PrompterResize.handles(pinned: PrompterResize.pinned(anchor: look.anchor, hanging: hangs)).filter(\.isCorner)
    }

    private var rightBottomGrips: Bool { gripHandles.contains(.bottomRight) }

    /// One short arc that follows the corner's own rounding, inside the corner's grab square.
    private func layoutGrips(_ rect: NSRect) {
        let active = Set(gripHandles), m = Self.gripMargin
        for (handle, grip) in grips {
            grip.isHidden = !active.contains(handle)
            guard active.contains(handle) else { continue }
            let radius = min(gripRadius, rect.width / 2, rect.height / 2)
            let cx = handle.isRight ? rect.maxX : rect.minX, cy = handle.isTop ? rect.maxY : rect.minY
            let ix: CGFloat = handle.isRight ? -1 : 1, iy: CGFloat = handle.isTop ? -1 : 1
            let center = CGPoint(x: cx + ix * radius, y: cy + iy * radius)
            let middle = atan2(-iy, -ix), half = CGFloat.pi * Self.gripSweep / 2
            let path = CGMutablePath()
            path.addArc(center: center, radius: max(0, radius - m), startAngle: middle - half,
                        endAngle: middle + half, clockwise: false)
            grip.frame = decor.bounds
            grip.path = path
        }
    }

    static let gripSweep: CGFloat = 0.3
    static let glassRadius: CGFloat = 20

    private var gripRadius: CGFloat {
        switch look.style {
        case .glass: return Self.glassRadius
        case .island: return PrompterGeometry.cornerRadius
        }
    }

    private func layoutSideProgress(_ rect: NSRect) {
        let x = rect.maxX - 10
        let span = look.style == .island ? NSRect(x: rect.minX, y: rect.minY, width: rect.width, height: rect.height - topBlack) : rect
        let inset = Self.sideProgressInset
        let lift = Self.sideProgressReserve(gripped: rightBottomGrips, clearance: 0)
        let drop = Self.sideProgressReserve(gripped: gripHandles.contains(.topRight),
                                            clearance: look.style == .island ? topBlack : 0)
        progressTrack = CGRect(x: x, y: span.minY + inset + lift, width: Self.barThickness,
                               height: max(0, span.height - inset * 2 - lift - drop))
        updateProgress()
    }

    /// How much a right-hand corner grip shortens the side bar; `clearance` is room the card already leaves there.
    static func sideProgressReserve(gripped: Bool, clearance: CGFloat) -> CGFloat {
        gripped ? max(0, gripReach - sideProgressInset - clearance) : 0
    }

    /// Writes the current place to the controller at once, ahead of the next throttled report.
    func reportPlace() {
        controller.report(offset: scroll.offset, progress: scroll.progress)
    }

    private func updateProgress() {
        let track = progressTrack
        let thumb = Self.sideProgressThumb(track: Double(track.height), progress: scroll.progress,
                                           viewport: Double(viewport.bounds.height), range: scroll.maxOffset)
        let hidden = !look.sideProgress || thumb == nil || controller.current == nil
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        progressFill.isHidden = hidden
        if let thumb {
            progressFill.frame = CGRect(x: track.minX, y: track.maxY - thumb.top - thumb.height,
                                        width: track.width, height: thumb.height)
        }
        CATransaction.commit()
    }

    static func sideProgressThumb(track: Double, progress: Double, viewport: Double, range: Double)
        -> (top: Double, height: Double)? {
        guard track > 0, range > 0, viewport > 0 else { return nil }
        let height = min(track, max(12, track * viewport / (viewport + range)))
        return ((track - height) * min(1, max(0, progress)), height)
    }

    private func layoutText() {
        let width = viewport.bounds.width
        if controller.current != nil, width != laidOutWidth || shownScriptKey != nil && canvas.contentHeight == 0 {
            laidOutWidth = width
            let content = canvas.configure(text: controller.current?.text ?? "", font: font, lineHeight: lineHeight,
                                           paragraphSpacing: font.pointSize * 0.6, rightToLeft: rightToLeft,
                                           width: width)
            scroll.relayout(contentHeight: content, viewportHeight: viewport.bounds.height, lineHeight: lineHeight)
            restorePlace()
        } else {
            scroll.relayout(contentHeight: canvas.contentHeight, viewportHeight: viewport.bounds.height, lineHeight: lineHeight)
        }
        if let place = pendingPlace, controller.current != nil, canvas.contentHeight > 0 {
            scroll.offset = min(1, max(0, place)) * scroll.maxOffset
        }
        publishScroll()
    }

    private func restorePlace() {
        guard let held = anchor else { return }
        anchor = nil
        if held.atStart { scroll.offset = 0; return }
        if held.atEnd { scroll.offset = scroll.maxOffset; return }
        if let character = held.character, let middle = canvas.middle(ofCharacter: character) {
            scroll.offset = min(scroll.maxOffset, max(0, middle - Double(viewport.bounds.height) * PrompterScroll.readingLevel))
        }
    }

    private func layoutEmpty() {
        emptyLabel.sizeToFit()
        emptyButton.sizeToFit()
        let stackHeight = emptyLabel.frame.height + 10 + emptyButton.frame.height
        let top = max(0, (viewport.bounds.height - stackHeight) / 2)
        emptyButton.frame.origin = NSPoint(x: (viewport.bounds.width - emptyButton.frame.width) / 2, y: top)
        emptyLabel.frame.origin = NSPoint(x: (viewport.bounds.width - emptyLabel.frame.width) / 2,
                                          y: top + emptyButton.frame.height + 10)
    }

    private func layoutControls(_ rect: NSRect) {
        let fitting = controls.fittingSize
        let padding = platePadding
        let plateSize = NSSize(width: fitting.width + padding.width * 2, height: fitting.height + padding.height * 2)
        let x = min(max(0, rect.midX - plateSize.width / 2), bounds.width - plateSize.width)
        let y = rect.minY - PrompterGeometry.plateGap - plateSize.height
        plate.frame = NSRect(x: x, y: y, width: plateSize.width, height: plateSize.height)
        controls.frame = NSRect(x: x + padding.width, y: y + padding.height, width: fitting.width, height: fitting.height)
        controls.alphaValue = plate.alphaValue
    }

    // MARK: Scrolling

    /// `report` false while the link runs: the controller hears about the place a few times a second, not
    /// on every frame (`reportInterval`), and at once when the text stops or is moved by hand.
    private func publishScroll(report: Bool = true) {
        canvas.offset = scroll.offset
        if report { controller.report(offset: scroll.offset, progress: scroll.progress) }
        updateProgress()
    }

    static let reportInterval: CFTimeInterval = 0.25
    private var lastReport: CFTimeInterval = 0

    private func updateLink() {
        let shouldRun = active && controller.isPlaying && !isHovering && window != nil
        if shouldRun, link == nil {
            lastTimestamp = 0
            let newLink = displayLink(target: self, selector: #selector(step(_:)))
            newLink.add(to: .main, forMode: .common)
            link = newLink
        } else if !shouldRun, let link {
            link.invalidate()
            self.link = nil
            reportPlace()
        }
    }

    @objc private func step(_ link: CADisplayLink) {
        defer { lastTimestamp = link.timestamp }
        guard lastTimestamp > 0 else { return }
        let seconds = min(0.1, link.timestamp - lastTimestamp)
        if pendingPlace != nil {
            guard placeHold.settled(at: viewport.bounds.size) else { return }
            pendingPlace = nil
        }
        let atEnd = scroll.advance(seconds: seconds, speed: controller.speed)
        let due = atEnd || link.timestamp - lastReport >= Self.reportInterval
        if due { lastReport = link.timestamp }
        publishScroll(report: due)
        if atEnd { controller.reachedEnd() }
    }

    override func scrollWheel(with event: NSEvent) {
        guard controller.current != nil else { return }
        scroll(byPoints: event.hasPreciseScrollingDeltas ? event.scrollingDeltaY : event.scrollingDeltaY * 12)
    }

    /// A manual move: positive goes back up the text.
    func scroll(byPoints delta: Double) {
        pendingPlace = nil
        scroll.scroll(by: delta)
        publishScroll()
    }

    var scrollOffset: Double { scroll.offset }

    /// Glass moves with the mouse and settle at the nearest of nine places on drop.
    var onDrop: ((NSRect) -> Void)?

    /// Called when a corner or an edge is let go, with the new size.
    var onResize: ((Int, Int) -> Void)?

    private var hangs: Bool { !PrompterGeometry.floats(look) }
    private var cornerCursorShown = false

    private func handle(at event: NSEvent) -> PrompterResize.Handle? {
        PrompterResize.handle(at: convert(event.locationInWindow, from: nil), in: cardRect,
                              pinned: PrompterResize.pinned(anchor: look.anchor, hanging: hangs))
    }

    override func mouseDown(with event: NSEvent) {
        if let window, let handle = handle(at: event) {
            // The resize loop has taken the mouse-up even when nothing moved, so a drag must not start after it.
            if resized(window, handle: handle) {
                onResize?(look.panelWidth, look.panelHeight)
                followLookMenu()
            }
            return
        }
        if look.style != .island, let window, dragged(window) {
            onDrop?(window.frame)
            followLookMenu()
            return
        }
        if event.clickCount == 2, controller.current != nil { controller.restart() }
    }

    /// Follows the mouse until it is released; false for a click that did not move.
    private func dragged(_ window: NSWindow) -> Bool {
        let start = NSEvent.mouseLocation, origin = window.frame.origin
        var moved = false
        defer { refreshCursor() }
        while let next = window.nextEvent(matching: [.leftMouseDragged, .leftMouseUp]), next.type == .leftMouseDragged {
            let point = NSEvent.mouseLocation
            let shift = NSPoint(x: point.x - start.x, y: point.y - start.y)
            if !moved, hypot(shift.x, shift.y) < 4 { continue }
            moved = true
            NSCursor.closedHand.set()
            window.setFrameOrigin(NSPoint(x: origin.x + shift.x, y: origin.y + shift.y))
        }
        return moved
    }

    /// Follows the mouse by a corner or an edge until it is released, redrawing the panel as it goes; false for a click that did not move.
    private func resized(_ window: NSWindow, handle: PrompterResize.Handle) -> Bool {
        let start = NSEvent.mouseLocation, frame = window.frame
        let startCard = PrompterResize.card(inWindow: frame, look: look)
        let limit = (window.screen ?? NSScreen.main).map { PrompterGeometry.maximumCard(on: $0, look: look) }
            ?? CGSize(width: CGFloat.greatestFiniteMagnitude, height: .greatestFiniteMagnitude)
        var moved = false
        let cursor = PrompterResize.cursor(handle)
        cursor.set()
        // The window moves under the mouse as it grows, so AppKit would put the arrow back between events.
        defer { refreshCursor() }
        while let next = window.nextEvent(matching: [.leftMouseDragged, .leftMouseUp]), next.type == .leftMouseDragged {
            cursor.set()
            let point = NSEvent.mouseLocation
            let shift = CGSize(width: point.x - start.x, height: point.y - start.y)
            if !moved, hypot(shift.width, shift.height) < 2 { continue }
            moved = true
            let card = PrompterResize.resized(card: startCard, handle: handle, delta: shift,
                                              pinned: PrompterResize.pinned(anchor: look.anchor, hanging: hangs), limit: limit)
            look.panelWidth = Int(card.width)
            look.panelHeight = Int(card.height)
            window.setFrame(PrompterResize.windowFrame(card: card, look: look), display: true, animate: false)
            layoutSubtreeIfNeeded()
            window.invalidateShadow()
            cursor.set()
        }
        return moved
    }

    override func mouseMoved(with event: NSEvent) { updateCornerCursor(at: convert(event.locationInWindow, from: nil)) }
    override func cursorUpdate(with event: NSEvent) { updateCornerCursor(at: convert(event.locationInWindow, from: nil)) }

    private func refreshCursor() {
        guard let window else { return }
        updateCornerCursor(at: convert(window.mouseLocationOutsideOfEventStream, from: nil))
    }

    /// A resize cursor over an edge or a corner, an open hand over the part of a movable card that drags it.
    func cursor(at point: NSPoint) -> NSCursor? {
        guard !controller.clickThrough else { return nil }
        if let handle = PrompterResize.handle(at: point, in: cardRect, pinned: PrompterResize.pinned(anchor: look.anchor, hanging: hangs)) {
            return PrompterResize.cursor(handle)
        }
        guard look.style != .island, cardRect.contains(point),
              !(hitTest(superview.map { convert(point, to: $0) } ?? point) is NSControl) else { return nil }
        return .openHand
    }

    private func updateCornerCursor(at point: NSPoint) {
        if let cursor = cursor(at: point) {
            cursor.set()
            cornerCursorShown = true
        } else if cornerCursorShown {
            NSCursor.arrow.set()
            cornerCursorShown = false
        }
    }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    @objc private func openScripts() { controller.openScriptsWindow?() }

    // MARK: Hover

    private func hoverRect() -> NSRect {
        let rect = cardRect
        // The plate is wider than a narrow card, and its outer buttons must stay reachable.
        return isHovering ? NSRect(x: rect.minX, y: 0, width: rect.width, height: rect.maxY).union(plate.frame)
            : NSRect(x: rect.minX, y: rect.minY - PrompterGeometry.plateGap, width: rect.width,
                     height: rect.height + PrompterGeometry.plateGap)
    }

    private func invalidateTrackingRect() { trackedRect = .zero; needsLayout = true }

    private func updateTrackingRect() {
        let rect = hoverRect(), pinned = PrompterResize.pinned(anchor: look.anchor, hanging: hangs)
        guard rect != trackedRect || pinned != trackedPinned else { return }
        trackedRect = rect
        trackedPinned = pinned
        if let trackingArea { removeTrackingArea(trackingArea) }
        let area = NSTrackingArea(rect: rect, options: [.mouseEnteredAndExited, .mouseMoved, .cursorUpdate, .activeAlways], owner: self)
        addTrackingArea(area)
        trackingArea = area
        handleAreas.forEach(removeTrackingArea)
        handleAreas = PrompterResize.handles(pinned: pinned).map {
            NSTrackingArea(rect: PrompterResize.grabRect($0, in: cardRect), options: [.cursorUpdate, .activeAlways], owner: self)
        }
        handleAreas.forEach(addTrackingArea)
    }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        trackedRect = .zero
        updateTrackingRect()
    }

    override func mouseEntered(with event: NSEvent) { if !controller.clickThrough { setHover(true) } }
    override func mouseExited(with event: NSEvent) {
        if cornerCursorShown { NSCursor.arrow.set(); cornerCursorShown = false }
        if !menuOpen { setHover(false) }
    }

    func setHover(_ value: Bool) {
        guard isHovering != value else { return }
        isHovering = value
        if !value {
            tipTimer?.invalidate()
            tip.isHidden = true
            controls.arrangedSubviews.forEach { ($0 as? PrompterButton)?.clearHover() }
        }
        let target: CGFloat = value ? 1 : 0
        let shown = plate
        for grip in grips.values {
            if reduceMotion || window == nil { grip.opacity = Float(target) } else {
                let fade = CABasicAnimation(keyPath: "opacity")
                fade.fromValue = grip.presentation()?.opacity ?? grip.opacity
                fade.duration = 0.16
                grip.opacity = Float(target)
                grip.add(fade, forKey: "fade")
            }
        }
        if value { shown.isHidden = false; controls.isHidden = false }
        if reduceMotion || window == nil {
            shown.alphaValue = target
            controls.alphaValue = target
            shown.isHidden = !value
            controls.isHidden = !value
            window?.invalidateShadow()
        } else {
            NSAnimationContext.runAnimationGroup({ context in
                context.duration = 0.16
                shown.animator().alphaValue = target
                controls.animator().alphaValue = target
            }, completionHandler: { [weak self] in
                MainActor.assumeIsolated {
                    guard let self else { return }
                    if !self.isHovering {
                        self.plate.isHidden = true
                        self.controls.isHidden = true
                    }
                    self.window?.invalidateShadow()
                }
            })
        }
        updateLink()
        needsLayout = true
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        updateLink()
    }

    // MARK: Gear menu

    private weak var gearButton: NSView?

    private func showGearMenu(from button: NSView) {
        if let lookMenu { lookMenu.dismiss(); return }
        gearButton = button
        guard let window, let screen = window.screen else { return }
        let menu = PrompterLookMenuWindow(content: PrompterLookMenu(prompter: controller, lang: language) { [weak self] in
            self?.lookMenu?.dismiss()
            self?.openAllSettings()
        })
        menu.onClose = { [weak self] in
            guard let self else { return }
            lookMenu = nil
            if let window = self.window, !NSMouseInRect(window.mouseLocationOutsideOfEventStream, trackedRect, false) {
                setHover(false)
            }
        }
        lookMenu = menu
        menu.show(below: window.convertToScreen(button.convert(button.bounds, to: nil)), on: screen)
    }

    /// Closes the "Aa" menu when the panel it belongs to goes away.
    func closeLookMenu() { lookMenu?.dismiss() }

    func followLookMenu() {
        guard let lookMenu, let button = gearButton, let window, let screen = window.screen else { return }
        lookMenu.place(below: window.convertToScreen(button.convert(button.bounds, to: nil)), on: screen)
    }

    private func openAllSettings() { controller.openModuleSettings?() }

}

/// A transparent overlay that lets every click through.
final class PrompterDecorView: NSView {
    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
    }

    required init?(coder: NSCoder) { fatalError() }

    override func hitTest(_ point: NSPoint) -> NSView? { nil }
}

/// Tells when a window that is still resizing has stopped: the same size twice in a row.
struct PrompterPlaceHold {
    private var last: CGSize?

    mutating func settled(at size: CGSize) -> Bool {
        defer { last = size }
        return last == size
    }
}
