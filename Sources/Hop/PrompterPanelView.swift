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
        var size, weight, width, spacing, panelWidth, panelHeight: Int
    }

    private let controller: PrompterController
    private var look: PrompterAppearance
    private let gradient = CAGradientLayer()
    private let sideFade = CAGradientLayer()
    private var card: PrompterBlurPlate
    private let viewport = NSView()
    private let textMask = CAGradientLayer()
    private let canvas = PrompterTextCanvas()
    private let marks = [CALayer(), CALayer()]
    private let decor = PrompterDecorView()
    private let progressTrack = CALayer()
    private let progressFill = CALayer()
    private var plate: PrompterBlurPlate
    private let controls = NSStackView()
    private let endBadge = NSTextField(labelWithString: "")
    private let emptyLabel = NSTextField(labelWithString: "")
    private let emptyButton: FirstClickButton
    private let playButton: PrompterButton
    private let speedLabel = NSTextField(labelWithString: "")
    private let tip = PrompterTip()
    private var tipTimer: Timer?
    private var separators: [NSView] = []
    private var trackingArea: NSTrackingArea?
    private var trackedRect = NSRect.zero
    private var link: CADisplayLink?
    private var lastTimestamp: CFTimeInterval = 0

    private var scroll = PrompterScroll(contentHeight: 0, viewportHeight: 0, lineHeight: 34)
    private var shownScriptKey: String?
    private var shownTextKey: TextKey?
    private var laidOutWidth: CGFloat = 0
    private var isHovering = false
    private var menuOpen = false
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

    init(controller: PrompterController) {
        self.controller = controller
        look = controller.appearance
        let lang = L10n.current
        card = PrompterBlurPlate(tint: .clear, radius: 0, blurred: false)
        plate = PrompterBlurPlate(tint: .clear, radius: 12)
        playButton = PrompterButton(symbol: "play.fill", label: PrompterCopy.text(.play, lang)) { [weak controller] in
            controller?.togglePlay()
        }
        emptyButton = FirstClickButton(title: PrompterCopy.text(.openScripts, lang), target: nil, action: nil)
        super.init(frame: .zero)
        wantsLayer = true
        layer?.addSublayer(gradient)
        viewport.wantsLayer = true
        viewport.layer?.masksToBounds = true
        viewport.layer?.mask = textMask
        addSubview(viewport)
        viewport.addSubview(canvas)

        for mark in marks {
            mark.backgroundColor = NSColor.white.withAlphaComponent(0.5).cgColor
            mark.cornerRadius = 1
            decor.layer?.addSublayer(mark)
        }
        progressTrack.backgroundColor = NSColor.white.withAlphaComponent(0.14).cgColor
        progressTrack.cornerRadius = 1
        progressFill.backgroundColor = NSColor.white.withAlphaComponent(0.6).cgColor
        progressFill.cornerRadius = 1
        decor.layer?.addSublayer(progressTrack)
        decor.layer?.addSublayer(progressFill)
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
        speedLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 84).isActive = true
        speedLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        let items: [NSView] = [
            playButton, makeSeparator(),
            PrompterButton(symbol: "minus", label: PrompterCopy.text(.slower, lang)) { [weak controller] in controller?.slower() },
            speedLabel,
            PrompterButton(symbol: "plus", label: PrompterCopy.text(.faster, lang)) { [weak controller] in controller?.faster() },
            makeSeparator(),
            PrompterButton(symbol: "arrow.counterclockwise", label: PrompterCopy.text(.toStart, lang)) { [weak controller] in controller?.restart() },
            PrompterButton(symbol: "textformat.size", label: PrompterCopy.text(.settings, lang)) { [weak self] button in self?.showGearMenu(from: button) },
            PrompterButton(symbol: "list.bullet", label: PrompterCopy.text(.scripts, lang)) { [weak controller] in controller?.openScriptsWindow?() },
            PrompterButton(symbol: "cursorarrow.rays", label: PrompterCopy.text(.clickThrough, lang)) { [weak controller] in controller?.toggleClickThrough() },
            PrompterButton(symbol: "chevron.up", label: PrompterCopy.text(.collapse, lang)) { [weak controller] in controller?.collapse() },
            PrompterButton(symbol: "xmark", label: PrompterCopy.text(.close, lang)) { [weak controller] in controller?.close() },
        ]
        items.forEach(controls.addArrangedSubview)
        for case let button as PrompterButton in items {
            button.onHover = { [weak self] button, inside in self?.hoverTip(button, inside) }
        }
        controls.spacing = 4
        controls.alignment = .centerY
        controls.isHidden = true
        addSubview(controls)

        endBadge.font = .systemFont(ofSize: 12, weight: .medium)
        endBadge.textColor = NSColor.white.withAlphaComponent(0.6)
        endBadge.isHidden = true
        addSubview(endBadge)
        plate.alphaValue = 0
        plate.isHidden = true
        applyLook()
        addSubview(plate, positioned: .below, relativeTo: controls)
        addSubview(tip)
    }

    required init?(coder: NSCoder) { fatalError() }

    isolated deinit { link?.invalidate() }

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
        speedLabel.stringValue = "\u{2068}" + PrompterCopy.text(.speed, language).replacingOccurrences(of: "%@", with: String(controller.speed)) + "\u{2069}"
        let playing = controller.isPlaying
        playButton.setSymbol(playing ? "pause.fill" : "play.fill",
                             label: PrompterCopy.text(playing ? .pause : .play, language))
        if controller.appearance != look {
            look = controller.appearance
            applyLook()
        }
        loadScriptIfNeeded()
        let empty = controller.current == nil
        canvas.isHidden = empty
        emptyLabel.isHidden = !empty
        emptyButton.isHidden = !empty
        emptyLabel.stringValue = PrompterCopy.text(.noScript, language)
        emptyButton.title = PrompterCopy.text(.openScripts, language)
        needsLayout = true
        updateLink()
        refreshBadge()
    }

    private var reduceMotion: Bool { NSWorkspace.shared.accessibilityDisplayShouldReduceMotion }

    /// Colours and materials of the style; the geometry follows in `layout()`.
    private func applyLook() {
        let style = look.style
        let black = NSColor.black
        gradient.isHidden = !(style == .island || style == .haze)
        gradient.type = .axial
        gradient.startPoint = CGPoint(x: 0.5, y: 1)
        gradient.endPoint = CGPoint(x: 0.5, y: 0)
        gradient.mask = style == .haze ? sideFade : nil
        applyBackdropStops()
        switch style {
        case .island:
            gradient.cornerRadius = PrompterGeometry.cornerRadius
            gradient.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        case .haze:
            gradient.cornerRadius = 0
            sideFade.startPoint = CGPoint(x: 0, y: 0.5)
            sideFade.endPoint = CGPoint(x: 1, y: 0.5)
            sideFade.colors = (Self.smoothFade + Self.smoothFade.reversed()).map { black.withAlphaComponent($0).cgColor }
        case .glass, .readingLine:
            break
        }
        remakeSurfaces()
        needsLayout = true

        textMask.colors = Self.edgeFade.map { black.withAlphaComponent($0).cgColor }
            + Self.edgeFade.map { black.withAlphaComponent(1 - $0).cgColor }
        textMask.startPoint = CGPoint(x: 0.5, y: 1)
        textMask.endPoint = CGPoint(x: 0.5, y: 0)

        canvas.readingLine = style == .readingLine
        canvas.textShadow = style == .haze
        canvas.textAlpha = look.textAlpha
        canvas.animatesColour = !reduceMotion
        canvas.aheadFactor = 0.36
        for mark in marks {
            mark.isHidden = style != .readingLine || look.marks == 0
            mark.backgroundColor = NSColor.white.withAlphaComponent(look.marksAlpha).cgColor
        }
        invalidateTrackingRect()
    }

    /// The same on every side, so a hovered button sits in the plate like in a frame.
    private var platePadding: NSSize {
        switch look.style {
        case .readingLine: NSSize(width: 3, height: 3)
        default: NSSize(width: 4, height: 4)
        }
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
        let dim = CGFloat(look.dimAlpha)
        card.removeFromSuperview()
        switch look.style {
        case .glass:
            card = PrompterBlurPlate(tint: NSColor(red: 22 / 255, green: 22 / 255, blue: 26 / 255, alpha: dim),
                                     radius: 20, hairline: true)
        case .readingLine:
            card = PrompterBlurPlate(tint: NSColor(red: 10 / 255, green: 10 / 255, blue: 12 / 255, alpha: dim), radius: 16)
        case .island, .haze:
            card = PrompterBlurPlate(tint: .clear, radius: 0, blurred: false)
            card.isHidden = true
        }
        addSubview(card, positioned: .below, relativeTo: viewport)

        let hairline = look.style == .glass
        let wasHidden = plate.isHidden, alpha = plate.alphaValue
        plate.removeFromSuperview()
        // WORKAROUND: no behind-window blur on the hover plate: the system starts it a beat after the plate is drawn,
        // so the hairline showed as an empty frame before the fill.
        switch look.style {
        case .island: plate = PrompterBlurPlate(tint: NSColor.black.withAlphaComponent(0.78), radius: 12, blurred: false)
        case .glass: plate = PrompterBlurPlate(tint: NSColor(red: 22 / 255, green: 22 / 255, blue: 26 / 255, alpha: 0.92),
                                               radius: 14, blurred: false, hairline: hairline)
        case .haze: plate = PrompterBlurPlate(tint: NSColor.black.withAlphaComponent(0.6), radius: 12, blurred: false)
        case .readingLine: plate = PrompterBlurPlate(tint: NSColor(red: 10 / 255, green: 10 / 255, blue: 12 / 255, alpha: 0.82),
                                                    radius: 10, blurred: false)
        }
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
            publishScroll()
            refreshBadge()
        }
        guard let script = controller.current else { shownScriptKey = nil; return }
        let key = script.id + "\u{0}" + String(script.text.hashValue)
        let textKey = TextKey(style: look.style, font: look.font, size: look.size, weight: look.weight,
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
        let atEnd = scroll.maxOffset > 0 && scroll.atEnd
        let level = scroll.offset + Double(viewport.bounds.height) * PrompterScroll.readingLevel
        anchor = (canvas.characterIndex(atY: level), scroll.offset <= 0.5, atEnd)
    }

    // MARK: Layout

    private var cardRect: NSRect {
        switch look.style {
        case .island, .haze: return bounds
        case .glass:
            let width = CGFloat(look.panelWidth)
            let height = CGFloat(look.panelHeight)
            return NSRect(x: (bounds.width - width) / 2, y: bounds.height - height, width: width, height: height)
        case .readingLine:
            let height = CGFloat(look.panelHeight)
            return NSRect(x: 0, y: bounds.height - height, width: bounds.width, height: height)
        }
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

    static let smoothFade: [CGFloat] = (0...6).map { step in
        let t = CGFloat(step) / 6
        return t * t * (3 - 2 * t)
    }
    static let backdropFadeHeight: Double = 56

    static func backdropStops(style: PrompterStyle, dim: Double, topBlack: Double, height: Double)
        -> (alphas: [CGFloat], locations: [NSNumber]) {
        let h = max(1, height)
        let band = min(0.5, backdropFadeHeight / h)
        let steps = Double(smoothFade.count - 1)
        let bottomAlphas = smoothFade.map { CGFloat(dim) * (1 - $0) }
        let bottomStops = smoothFade.indices.map { 1 - band + band * Double($0) / steps }
        guard style == .island else {
            return ([CGFloat(dim)] + bottomAlphas, ([0] + bottomStops).map { NSNumber(value: $0) })
        }
        let notch = min(1 - band, topBlack / h)
        let ease = min(1 - band - notch, backdropFadeHeight / h)
        let topAlphas = smoothFade.map { 1 - (1 - CGFloat(dim)) * $0 }
        let topStops = smoothFade.indices.map { notch + ease * Double($0) / steps }
        return ([1] + topAlphas + bottomAlphas, ([0] + topStops + bottomStops).map { NSNumber(value: $0) })
    }

    private func applyBackdropStops() {
        guard look.style == .island || look.style == .haze else { return }
        let stops = Self.backdropStops(style: look.style, dim: look.dimAlpha, topBlack: Double(topBlack),
                                       height: Double(bounds.height))
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        gradient.colors = stops.alphas.map { NSColor.black.withAlphaComponent($0).cgColor }
        gradient.locations = stops.locations
        let side = min(0.5, Self.backdropFadeHeight / max(1, Double(bounds.width)))
        let steps = Double(Self.smoothFade.count - 1)
        sideFade.locations = (Self.smoothFade.indices.map { side * Double($0) / steps }
            + Self.smoothFade.indices.map { 1 - side + side * Double($0) / steps }).map { NSNumber(value: $0) }
        CATransaction.commit()
    }

    private var viewportInsets: (top: CGFloat, bottom: CGFloat, side: CGFloat) {
        // Fixed whatever the hover: the controls lie over the text, which must not move.
        switch look.style {
        case .island: return (topBlack, 0, 36)
        case .glass: return (0, 0, 32)
        case .haze: return (topBlack, 60, 100)
        case .readingLine: return (0, 0, 40)
        }
    }

    override func layout() {
        super.layout()
        let rect = cardRect
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        gradient.frame = bounds
        sideFade.frame = gradient.bounds
        CATransaction.commit()
        applyBackdropStops()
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
        CATransaction.commit()

        layoutText()
        layoutEmpty()
        layoutControls(rect)
        layoutBadge(rect)
        updateTrackingRect()
    }

    private func layoutReadingLineParts(_ rect: NSRect) {
        guard look.style == .readingLine else { return }
        let top = viewport.frame.maxY - viewport.bounds.height * PrompterScroll.readingLevel
        marks[0].frame = CGRect(x: rect.minX + 16, y: top - 1, width: 8, height: 2)
        marks[1].frame = CGRect(x: rect.maxX - 16 - 8, y: top - 1, width: 8, height: 2)
    }

    private func layoutSideProgress(_ rect: NSRect) {
        let text = viewport.frame
        let x = look.style == .haze ? text.maxX + 24 : rect.maxX - 10
        let top: CGFloat = look.style.sitsUnderMenuBar ? 30 : 10
        progressTrack.frame = CGRect(x: x, y: text.minY + 10, width: 2, height: max(0, text.height - 10 - top))
        updateProgress()
    }

    private func updateProgress() {
        let track = progressTrack.frame
        let thumb = Self.sideProgressThumb(track: Double(track.height), progress: scroll.progress,
                                           viewport: Double(viewport.bounds.height), range: scroll.maxOffset)
        let hidden = !look.sideProgress || thumb == nil || controller.current == nil
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        progressTrack.isHidden = hidden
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
            if let place = controller.takeRestoredProgress() { scroll.offset = place * scroll.maxOffset }
            restorePlace()
        } else {
            scroll.relayout(contentHeight: canvas.contentHeight, viewportHeight: viewport.bounds.height, lineHeight: lineHeight)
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
        let x = (bounds.width - plateSize.width) / 2
        let y: CGFloat
        switch look.style {
        case .island: y = 10
        case .glass: y = rect.minY - PrompterGeometry.glassPlateGap - plateSize.height
        case .haze: y = 66
        case .readingLine: y = rect.minY - PrompterGeometry.linePlateGap - plateSize.height
        }
        plate.frame = NSRect(x: x, y: y, width: plateSize.width, height: plateSize.height)
        controls.frame = NSRect(x: x + padding.width, y: y + padding.height, width: fitting.width, height: fitting.height)
        controls.alphaValue = plate.alphaValue
    }

    private func layoutBadge(_ rect: NSRect) {
        endBadge.sizeToFit()
        let size = endBadge.frame.size
        let (left, top): (CGFloat, CGFloat)
        switch look.style {
        case .island: (left, top) = (24, 14)
        case .glass: (left, top) = (rect.width - 18 - size.width + rect.minX, 12)
        case .haze: (left, top) = (46, 54)
        case .readingLine: (left, top) = (20, 14)
        }
        var x = left
        if look.style != .glass, language.isRTL { x = bounds.width - left - size.width }
        endBadge.frame.origin = NSPoint(x: x, y: rect.maxY - top - size.height)
    }

    // MARK: Scrolling

    private func publishScroll() {
        canvas.offset = scroll.offset
        controller.report(offset: scroll.offset, progress: scroll.progress,
                          remaining: scroll.remainingSeconds(speed: controller.speed))
        updateProgress()
    }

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
        }
    }

    @objc private func step(_ link: CADisplayLink) {
        defer { lastTimestamp = link.timestamp }
        guard lastTimestamp > 0 else { return }
        let seconds = min(0.1, link.timestamp - lastTimestamp)
        let atEnd = scroll.advance(seconds: seconds, speed: controller.speed)
        publishScroll()
        if atEnd { controller.reachedEnd() }
    }

    override func scrollWheel(with event: NSEvent) {
        guard controller.current != nil else { return }
        scroll(byPoints: event.hasPreciseScrollingDeltas ? event.scrollingDeltaY : event.scrollingDeltaY * 12)
    }

    /// A manual move: positive goes back up the text.
    func scroll(byPoints delta: Double) {
        scroll.scroll(by: delta)
        publishScroll()
        refreshBadge()
    }

    var scrollOffset: Double { scroll.offset }

    override func mouseDown(with event: NSEvent) {
        if event.clickCount == 2, controller.current != nil { controller.restart() }
    }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    @objc private func openScripts() { controller.openScriptsWindow?() }

    private func refreshBadge() {
        endBadge.stringValue = PrompterCopy.text(.endOfText, language)
        let hidden = !(isHovering && controller.current != nil && scroll.atEnd && scroll.maxOffset > 0)
        if endBadge.isHidden != hidden {
            endBadge.isHidden = hidden
            window?.invalidateShadow()
        }
    }

    // MARK: Hover

    private func hoverRect() -> NSRect {
        let rect = cardRect
        switch look.style {
        case .island, .haze: return bounds
        case .glass:
            return isHovering ? NSRect(x: rect.minX, y: 0, width: rect.width, height: rect.maxY)
                : NSRect(x: rect.minX, y: rect.minY - PrompterGeometry.glassPlateGap, width: rect.width,
                         height: rect.height + PrompterGeometry.glassPlateGap)
        case .readingLine:
            return isHovering ? NSRect(x: 0, y: 0, width: bounds.width, height: rect.maxY)
                : NSRect(x: 0, y: rect.minY - PrompterGeometry.linePlateGap, width: bounds.width,
                         height: rect.height + PrompterGeometry.linePlateGap)
        }
    }

    private func invalidateTrackingRect() { trackedRect = .zero; needsLayout = true }

    private func updateTrackingRect() {
        let rect = hoverRect()
        guard rect != trackedRect else { return }
        trackedRect = rect
        if let trackingArea { removeTrackingArea(trackingArea) }
        let area = NSTrackingArea(rect: rect, options: [.mouseEnteredAndExited, .activeAlways], owner: self)
        addTrackingArea(area)
        trackingArea = area
    }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        trackedRect = .zero
        updateTrackingRect()
    }

    override func mouseEntered(with event: NSEvent) { if !controller.clickThrough { setHover(true) } }
    override func mouseExited(with event: NSEvent) { if !menuOpen { setHover(false) } }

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
        refreshBadge()
        needsLayout = true
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        updateLink()
    }

    // MARK: Gear menu

    private func showGearMenu(from button: NSView) {
        let menu = NSMenu()
        menu.autoenablesItems = false
        let styleItem = NSMenuItem(title: PrompterCopy.text(.style, language), action: nil, keyEquivalent: "")
        let styles = NSMenu()
        for style in PrompterStyle.allCases {
            let item = NSMenuItem(title: PrompterCopy.styleName(style, language), action: #selector(pickStyle(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = style.rawValue
            item.state = style == look.style ? .on : .off
            styles.addItem(item)
        }
        styleItem.submenu = styles
        menu.addItem(styleItem)
        menu.addItem(.separator())
        menu.addItem(sliderItem(title: .dim, range: PrompterAppearance.dimRange, current: look.dim, format: { "\($0) %" }) {
            $0.dim = $1
        })
        menu.addItem(sliderItem(title: .size, range: PrompterAppearance.sizeRange, current: look.size, format: { "\($0) pt" }) {
            $0.size = $1
        })
        if look.style == .readingLine {
            menu.addItem(sliderItem(title: .readingMarks, range: PrompterAppearance.marksRange, current: look.marks,
                                    format: { "\($0) %" }) { $0.marks = $1 })
        }
        let side = NSMenuItem(title: PrompterCopy.text(.sideProgress, language), action: #selector(toggleSideProgress),
                              keyEquivalent: "")
        side.target = self
        side.state = look.sideProgress ? .on : .off
        menu.addItem(side)
        menu.addItem(.separator())
        let all = NSMenuItem(title: PrompterCopy.text(.allSettings, language), action: #selector(openAllSettings), keyEquivalent: "")
        all.target = self
        menu.addItem(all)
        menu.userInterfaceLayoutDirection = language.isRTL ? .rightToLeft : .leftToRight
        menuOpen = true
        menu.popUp(positioning: nil, at: NSPoint(x: 0, y: button.bounds.height + 4), in: button)
        menuOpen = false
        if let window, !NSMouseInRect(window.mouseLocationOutsideOfEventStream, trackedRect, false) { setHover(false) }
    }

    private func sliderItem(title: PrompterText, range: ClosedRange<Int>, current: Int,
                            format: @escaping (Int) -> String,
                            apply: @escaping (inout PrompterAppearance, Int) -> Void) -> NSMenuItem {
        let item = NSMenuItem()
        item.view = PrompterMenuSlider(title: PrompterCopy.text(title, language), range: range, current: current,
                                       format: format) { [weak controller] value in
            controller?.updateAppearance { apply(&$0, value) }
        }
        return item
    }

    @objc private func pickStyle(_ item: NSMenuItem) {
        guard let raw = item.representedObject as? String, let style = PrompterStyle(rawValue: raw) else { return }
        controller.updateAppearance { $0.style = style }
    }

    @objc private func toggleSideProgress() { controller.updateAppearance { $0.sideProgress.toggle() } }

    @objc private func openAllSettings() { controller.openModuleSettings?() }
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
