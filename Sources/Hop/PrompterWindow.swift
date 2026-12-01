import AppKit
import HopCore
import NaturalLanguage

/// Where the panel stands: under the camera on the built-in display.
/// SPEC: docs/spec.md — "Prompter", position and size.
enum PrompterGeometry {
    static let panelSize = NSSize(width: 620, height: 200)
    /// How far below the notch the black fades out.
    static let fadeBelowNotch: CGFloat = 73
    /// The black capsule an Island draws on a display without a notch.
    static let capsuleSize = NSSize(width: 200, height: 32)
    static let pillSideExtra: CGFloat = 64
    static let cornerRadius: CGFloat = 26

    static func targetScreen() -> NSScreen? {
        let builtIn = NSScreen.screens.first { screen in
            let id = (screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value ?? 0
            return CGDisplayIsBuiltin(id) != 0
        }
        return builtIn ?? NSScreen.main ?? NSScreen.screens.first
    }

    /// The notch in screen coordinates, or nil on a display without one.
    static func notch(on screen: NSScreen) -> NSRect? {
        let height = screen.safeAreaInsets.top
        guard height > 0, let left = screen.auxiliaryTopLeftArea, let right = screen.auxiliaryTopRightArea else { return nil }
        return NSRect(x: left.maxX, y: screen.frame.maxY - height, width: right.minX - left.maxX, height: height)
    }

    /// Height of the black top part: the notch, or the capsule where there is none.
    static func topBlack(on screen: NSScreen) -> CGFloat {
        notch(on: screen)?.height ?? capsuleSize.height
    }

    static func expandedFrame(on screen: NSScreen) -> NSRect {
        NSRect(x: screen.frame.midX - panelSize.width / 2, y: screen.frame.maxY - panelSize.height,
               width: panelSize.width, height: panelSize.height)
    }

    static func collapsedFrame(on screen: NSScreen) -> NSRect {
        let width = (notch(on: screen)?.width ?? capsuleSize.width) + pillSideExtra * 2
        let height = topBlack(on: screen)
        return NSRect(x: screen.frame.midX - width / 2, y: screen.frame.maxY - height, width: width, height: height)
    }
}

/// Never takes focus and never shows in screen sharing or recordings.
final class PrompterPanel: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }

    init() {
        super.init(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        level = NSWindow.Level(rawValue: NSWindow.Level.statusBar.rawValue + 1)
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        hidesOnDeactivate = false
        isMovable = false
        isReleasedWhenClosed = false
        sharingType = .none
    }

    override func animationResizeTime(_ newFrame: NSRect) -> TimeInterval { 0.2 }
}

/// The text, drawn a few lines at a time: a long script as one tall layer would
/// outgrow what a view can back, so only the lines in view are ever painted.
final class PrompterTextCanvas: NSView {
    override var isFlipped: Bool { true }

    private let storage = NSTextStorage()
    private let layoutManager = NSLayoutManager()
    private let container = NSTextContainer()
    private(set) var contentHeight: Double = 0

    var offset: Double = 0 {
        didSet { if offset != oldValue { needsDisplay = true } }
    }

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        container.lineFragmentPadding = 0
        layoutManager.allowsNonContiguousLayout = true
        storage.addLayoutManager(layoutManager)
        layoutManager.addTextContainer(container)
    }

    required init?(coder: NSCoder) { fatalError() }

    /// Lays the text out at `width` and returns its height.
    @discardableResult
    func configure(text: String, font: NSFont, lineHeight: CGFloat, paragraphSpacing: CGFloat,
                   rightToLeft: Bool, width: CGFloat) -> Double {
        let paragraph = NSMutableParagraphStyle()
        // size × 1.4 as a fixed line box; a multiple would scale the font's own taller one
        paragraph.minimumLineHeight = lineHeight
        paragraph.maximumLineHeight = lineHeight
        paragraph.paragraphSpacing = paragraphSpacing
        paragraph.baseWritingDirection = rightToLeft ? .rightToLeft : .leftToRight
        paragraph.alignment = .natural
        storage.setAttributedString(NSAttributedString(string: text, attributes: [
            .font: font, .foregroundColor: NSColor.white.withAlphaComponent(0.88), .paragraphStyle: paragraph,
        ]))
        container.size = NSSize(width: max(1, width), height: .greatestFiniteMagnitude)
        layoutManager.ensureLayout(for: container)
        contentHeight = ceil(layoutManager.usedRect(for: container).height)
        needsDisplay = true
        return contentHeight
    }

    override func draw(_ dirtyRect: NSRect) {
        guard storage.length > 0 else { return }
        let visible = NSRect(x: 0, y: offset, width: bounds.width, height: bounds.height)
        let glyphs = layoutManager.glyphRange(forBoundingRect: visible, in: container)
        layoutManager.drawGlyphs(forGlyphRange: glyphs, at: NSPoint(x: 0, y: -offset))
    }
}

final class PrompterButton: NSButton {
    private let handler: () -> Void

    init(symbol: String, label: String, action: @escaping () -> Void) {
        handler = action
        super.init(frame: .zero)
        target = self
        self.action = #selector(fire)
        translatesAutoresizingMaskIntoConstraints = false
        image = NSImage(systemSymbolName: symbol, accessibilityDescription: label)?
            .withSymbolConfiguration(.init(pointSize: 13, weight: .semibold))
        toolTip = label
        setAccessibilityLabel(label)
        contentTintColor = NSColor.white.withAlphaComponent(0.92)
        isBordered = false
        widthAnchor.constraint(equalToConstant: 30).isActive = true
        heightAnchor.constraint(equalToConstant: 30).isActive = true
    }

    required init?(coder: NSCoder) { fatalError() }

    @objc private func fire() { handler() }
    func setSymbol(_ symbol: String, label: String) {
        image = NSImage(systemSymbolName: symbol, accessibilityDescription: label)?
            .withSymbolConfiguration(.init(pointSize: 13, weight: .semibold))
        toolTip = label
        setAccessibilityLabel(label)
    }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}

/// The Island style: black from the notch, fading out below, text under the camera.
/// The panel never becomes key, so a plain button would spend its first click on focus.
final class FirstClickButton: NSButton {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}

@MainActor
final class PrompterIslandView: NSView {
    static let fontSize: CGFloat = 24

    private let controller: PrompterController
    private let background = CAGradientLayer()
    private let viewport = NSView()
    private let bottomFade = CAGradientLayer()
    private let canvas = PrompterTextCanvas()
    private let controls = NSStackView()
    private let endBadge = NSTextField(labelWithString: "")
    private let emptyLabel = NSTextField(labelWithString: "")
    private let emptyButton: FirstClickButton
    private let playButton: PrompterButton
    private let speedLabel = NSTextField(labelWithString: "")
    private var trackingArea: NSTrackingArea?
    private var link: CADisplayLink?
    private var lastTimestamp: CFTimeInterval = 0

    private var scroll = PrompterScroll(contentHeight: 0, viewportHeight: 0, lineHeight: 34)
    private var shownScriptKey: String?
    private var laidOutWidth: CGFloat = 0
    private var isHovering = false
    private var active = false
    private var topBlack: CGFloat = 37 { didSet { needsLayout = true } }
    private var language = L10n.current

    private var rightToLeft = false
    private var font = NSFont.systemFont(ofSize: PrompterIslandView.fontSize, weight: .medium)
    private var lineHeight: CGFloat { (font.pointSize * 1.4 * PrompterFont.lineSpacingFactor(languageCode: textLanguage)).rounded() }
    private var textLanguage = "en"

    init(controller: PrompterController) {
        self.controller = controller
        let lang = L10n.current
        playButton = PrompterButton(symbol: "play.fill", label: PrompterCopy.text(.play, lang)) { [weak controller] in
            controller?.togglePlay()
        }
        emptyButton = FirstClickButton(title: PrompterCopy.text(.openScripts, lang), target: nil, action: nil)
        super.init(frame: .zero)
        wantsLayer = true
        layer?.cornerRadius = PrompterGeometry.cornerRadius
        layer?.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        background.colors = [NSColor.black.cgColor, NSColor.black.cgColor, NSColor.black.withAlphaComponent(0.62).cgColor]
        layer?.addSublayer(background)

        viewport.wantsLayer = true
        viewport.layer?.masksToBounds = true
        // the line cut by the bottom edge fades out instead of showing slivers of letters
        bottomFade.colors = [NSColor.clear.cgColor, NSColor.black.cgColor]
        viewport.layer?.mask = bottomFade
        addSubview(viewport)
        viewport.addSubview(canvas)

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
        let items: [NSView] = [
            playButton,
            PrompterButton(symbol: "minus", label: PrompterCopy.text(.slower, lang)) { [weak controller] in controller?.slower() },
            speedLabel,
            PrompterButton(symbol: "plus", label: PrompterCopy.text(.faster, lang)) { [weak controller] in controller?.faster() },
            PrompterButton(symbol: "arrow.counterclockwise", label: PrompterCopy.text(.toStart, lang)) { [weak controller] in controller?.restart() },
            PrompterButton(symbol: "list.bullet", label: PrompterCopy.text(.scripts, lang)) { [weak controller] in controller?.openScriptsWindow?() },
            PrompterButton(symbol: "chevron.up", label: PrompterCopy.text(.collapse, lang)) { [weak controller] in controller?.collapse() },
            PrompterButton(symbol: "xmark", label: PrompterCopy.text(.close, lang)) { [weak controller] in controller?.close() },
        ]
        items.forEach(controls.addArrangedSubview)
        controls.spacing = 4
        controls.edgeInsets = NSEdgeInsets(top: 4, left: 6, bottom: 4, right: 6)
        controls.wantsLayer = true
        controls.layer?.backgroundColor = NSColor.black.withAlphaComponent(0.55).cgColor
        controls.layer?.cornerRadius = 12
        controls.isHidden = true
        addSubview(controls)

        endBadge.font = .systemFont(ofSize: 12, weight: .medium)
        endBadge.textColor = .white
        endBadge.wantsLayer = true
        endBadge.layer?.backgroundColor = NSColor.black.withAlphaComponent(0.7).cgColor
        endBadge.layer?.cornerRadius = 10
        endBadge.alignment = .center
        endBadge.isHidden = true
        addSubview(endBadge)
    }

    required init?(coder: NSCoder) { fatalError() }

    isolated deinit { link?.invalidate() }

    // MARK: Driven by the controller

    func apply(active: Bool, screen: NSScreen?) {
        self.active = active
        if let screen { topBlack = PrompterGeometry.topBlack(on: screen) }
        language = L10n.current
        controls.userInterfaceLayoutDirection = language.isRTL ? .rightToLeft : .leftToRight
        speedLabel.stringValue = PrompterCopy.text(.speed, language).replacingOccurrences(of: "%@", with: String(controller.speed))
        let playing = controller.isPlaying
        playButton.setSymbol(playing ? "pause.fill" : "play.fill",
                             label: PrompterCopy.text(playing ? .pause : .play, language))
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

    /// The text changed (another script, an edit): set the font for its language and lay it out again.
    private func loadScriptIfNeeded() {
        guard let script = controller.current else { shownScriptKey = nil; return }
        let key = script.id + "\u{0}" + String(script.text.hashValue)
        guard key != shownScriptKey else { return }
        let sameScript = shownScriptKey?.hasPrefix(script.id + "\u{0}") == true
        shownScriptKey = key
        let code = Self.languageCode(of: script.text)
        textLanguage = code.code
        rightToLeft = PrompterFont.isRightToLeft(languageCode: code.code)
        let size = Self.fontSize
        if let family = PrompterFont.autoFamily(languageCode: code.code, traditionalChinese: code.traditional),
           let custom = NSFont(descriptor: NSFontDescriptor(fontAttributes: [
               .family: family, .traits: [NSFontDescriptor.TraitKey.weight: NSFont.Weight.medium],
           ]), size: size) {
            font = custom
        } else {
            font = .systemFont(ofSize: size, weight: .medium)
        }
        laidOutWidth = 0
        if !sameScript { scroll.offset = controller.offset }
        needsLayout = true
    }

    private static func languageCode(of text: String) -> (code: String, traditional: Bool) {
        guard let language = NLLanguageRecognizer.dominantLanguage(for: String(text.prefix(2000))) else { return ("en", false) }
        let raw = language.rawValue
        return (String(raw.prefix { $0 != "-" }), raw == "zh-Hant")
    }

    // MARK: Layout

    override func layout() {
        super.layout()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        background.frame = bounds
        // sublayer coordinates run bottom-up here: the start point is the top edge
        let height = bounds.height
        background.startPoint = CGPoint(x: 0.5, y: 1)
        background.endPoint = CGPoint(x: 0.5, y: 0)
        background.locations = [0, NSNumber(value: Double(topBlack / height)),
                                NSNumber(value: Double(min(1, (topBlack + PrompterGeometry.fadeBelowNotch) / height)))]
        CATransaction.commit()

        let bottom: CGFloat = 16
        viewport.frame = NSRect(x: 36, y: bottom, width: bounds.width - 72, height: height - (topBlack + 7) - bottom)
        canvas.frame = viewport.bounds
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        bottomFade.frame = viewport.bounds
        bottomFade.startPoint = CGPoint(x: 0.5, y: 0)
        bottomFade.endPoint = CGPoint(x: 0.5, y: 1)
        bottomFade.locations = [0, NSNumber(value: Double(min(1, 28 / max(1, viewport.bounds.height))))]
        CATransaction.commit()
        let width = viewport.bounds.width

        if controller.current != nil, width != laidOutWidth || shownScriptKey != nil && canvas.contentHeight == 0 {
            laidOutWidth = width
            let content = canvas.configure(text: controller.current?.text ?? "", font: font, lineHeight: lineHeight,
                                           paragraphSpacing: font.pointSize * 0.6, rightToLeft: rightToLeft, width: width)
            scroll.relayout(contentHeight: content, viewportHeight: viewport.bounds.height, lineHeight: lineHeight)
            if let place = controller.takeRestoredProgress() { scroll.offset = place * scroll.maxOffset }
        } else {
            scroll.relayout(contentHeight: canvas.contentHeight, viewportHeight: viewport.bounds.height, lineHeight: lineHeight)
        }
        canvas.offset = scroll.offset
        controller.report(offset: scroll.offset, progress: scroll.progress)

        emptyLabel.sizeToFit()
        emptyButton.sizeToFit()
        let stackHeight = emptyLabel.frame.height + 10 + emptyButton.frame.height
        let top = max(0, (viewport.bounds.height - stackHeight) / 2)
        emptyButton.frame.origin = NSPoint(x: (viewport.bounds.width - emptyButton.frame.width) / 2, y: top)
        emptyLabel.frame.origin = NSPoint(x: (viewport.bounds.width - emptyLabel.frame.width) / 2,
                                          y: top + emptyButton.frame.height + 10)

        let fitting = controls.fittingSize
        controls.frame = NSRect(x: (bounds.width - fitting.width) / 2, y: 10, width: fitting.width, height: fitting.height)
        endBadge.sizeToFit()
        endBadge.frame = NSRect(x: bounds.width - endBadge.frame.width - 44, y: height - topBlack - 7 - 26,
                                width: endBadge.frame.width + 16, height: 22)
    }

    // MARK: Scrolling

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
        canvas.offset = scroll.offset
        controller.report(offset: scroll.offset, progress: scroll.progress)
        if atEnd { controller.reachedEnd() }
    }

    override func scrollWheel(with event: NSEvent) {
        guard controller.current != nil else { return }
        let delta = event.hasPreciseScrollingDeltas ? event.scrollingDeltaY : event.scrollingDeltaY * 12
        scroll.scroll(by: delta)
        canvas.offset = scroll.offset
        controller.report(offset: scroll.offset, progress: scroll.progress)
        refreshBadge()
    }

    override func mouseDown(with event: NSEvent) {
        if event.clickCount == 2, controller.current != nil { controller.restart() }
    }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    @objc private func openScripts() { controller.openScriptsWindow?() }

    private func refreshBadge() {
        endBadge.stringValue = PrompterCopy.text(.endOfText, language)
        endBadge.isHidden = !(isHovering && controller.current != nil && scroll.atEnd && scroll.maxOffset > 0)
    }

    // MARK: Hover

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let trackingArea { removeTrackingArea(trackingArea) }
        let area = NSTrackingArea(rect: bounds, options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect], owner: self)
        addTrackingArea(area)
        trackingArea = area
    }

    override func mouseEntered(with event: NSEvent) { setHover(true) }
    override func mouseExited(with event: NSEvent) { setHover(false) }

    func setHover(_ value: Bool) {
        guard isHovering != value else { return }
        isHovering = value
        controls.isHidden = !value
        updateLink()
        refreshBadge()
        needsLayout = true
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        updateLink()
    }
}

/// The collapsed plate beside the notch: a text icon and how much has been read.
@MainActor
final class PrompterPillView: NSView {
    private let controller: PrompterController
    private let percent = NSTextField(labelWithString: "0 %")
    private let icon = NSImageView()

    init(controller: PrompterController) {
        self.controller = controller
        super.init(frame: .zero)
        wantsLayer = true
        layer?.backgroundColor = NSColor.black.cgColor
        layer?.cornerRadius = 16
        layer?.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        icon.image = NSImage(systemSymbolName: "text.alignleft", accessibilityDescription: nil)?
            .withSymbolConfiguration(.init(pointSize: 12, weight: .semibold))
        icon.contentTintColor = NSColor.white.withAlphaComponent(0.85)
        percent.font = .monospacedDigitSystemFont(ofSize: 12, weight: .medium)
        percent.textColor = NSColor.white.withAlphaComponent(0.7)
        addSubview(icon)
        addSubview(percent)
        setAccessibilityRole(.button)
    }

    required init?(coder: NSCoder) { fatalError() }

    func refresh() {
        percent.stringValue = "\(Int((controller.progress * 100).rounded())) %"
        setAccessibilityLabel(PrompterCopy.text(.title, L10n.current))
        needsLayout = true
    }

    override func layout() {
        super.layout()
        icon.frame = NSRect(x: 18, y: (bounds.height - 14) / 2, width: 14, height: 14)
        percent.sizeToFit()
        percent.frame.origin = NSPoint(x: bounds.width - 18 - percent.frame.width, y: (bounds.height - percent.frame.height) / 2)
    }

    override func mouseDown(with event: NSEvent) { controller.expand() }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}

/// Puts the controller's state on the screen.
@MainActor
final class PrompterWindowController: NSObject, PrompterWindowing {
    private let controller: PrompterController
    private var panel: PrompterPanel?
    private lazy var island = PrompterIslandView(controller: controller)
    private lazy var pill = PrompterPillView(controller: controller)
    private var screenObserver: NSObjectProtocol?

    init(controller: PrompterController) {
        self.controller = controller
        super.init()
        screenObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.render() }
        }
    }

    isolated deinit {
        if let screenObserver { NotificationCenter.default.removeObserver(screenObserver) }
    }

    func render() {
        guard controller.state != .closed, let screen = PrompterGeometry.targetScreen() else {
            island.apply(active: false, screen: nil)
            island.setHover(false)
            panel?.orderOut(nil)
            return
        }
        let panel = self.panel ?? PrompterPanel()
        self.panel = panel
        let animate = panel.isVisible && !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
        switch controller.state {
        case .expanded:
            island.apply(active: true, screen: screen)
            place(panel, content: island, frame: PrompterGeometry.expandedFrame(on: screen), animate: animate)
        case .collapsed:
            island.apply(active: false, screen: screen)
            island.setHover(false)
            pill.refresh()
            place(panel, content: pill, frame: PrompterGeometry.collapsedFrame(on: screen), animate: animate)
        case .closed:
            break
        }
        panel.orderFrontRegardless()
    }

    private func place(_ panel: PrompterPanel, content: NSView, frame: NSRect, animate: Bool) {
        if panel.contentView !== content { panel.contentView = content }
        if panel.frame != frame { panel.setFrame(frame, display: true, animate: animate) }
    }
}
