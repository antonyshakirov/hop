import AppKit
import Combine
import CoreImage
import HopCore
import SwiftUI

/// One captured frame being marked up: the picture, the marks over it, the
/// dressing around it and the watermark on top.
@MainActor
final class ScreenshotEditor: ObservableObject {
    @Published var surface = MarkupSurface()
    @Published var dressing: FrameDressing
    @Published var watermark: Watermark
    @Published var fileName: String
    @Published var format: String
    @Published var crop: CaptureRect?
    /// The frame being chosen, while the crop tool is in hand.
    @Published var cropDraft: CGRect?
    @Published var edge: MarkupToolbar.Edge = .bottom
    @Published private(set) var dressedPreview: CGImage?
    /// The picture with blur and the loupe already in it, under the marks.
    @Published private(set) var backdrop: CGImage?

    private var watches: Set<AnyCancellable> = []

    let base: CGImage
    let rect: CaptureRect

    /// How many marks there were when the picture was last saved or copied.
    private var settledCount: Int?

    /// Marks that have never left the window. Drawing more AFTER a save makes
    /// it true again: the file on disk is no longer what is on screen.
    var hasUnsavedMarks: Bool {
        !surface.shapes.isEmpty && settledCount != surface.shapes.count
    }

    init(base: CGImage, rect: CaptureRect) {
        self.base = base
        self.rect = rect
        let format = UserDefaults.standard.string(forKey: "shotFormat") ?? "png"
        self.format = format
        fileName = ScreenshotNaming.fileName(at: Date(), calendar: .current, format: format)
        // Every shot starts clean. Carrying the last one's dressing and mark
        // into the next meant a plain screenshot came up wearing whatever the
        // one before it was dressed in (Anton, 2026-09-08). What the mark SAYS
        // is remembered — those are the user's own words, not a setting — and
        // comes back the moment the mark is switched on.
        dressing = .standard
        var mark = Watermark.standard
        let remembered = MarkupSettings.watermark()
        mark.text = remembered.text
        mark.imageName = remembered.imageName
        watermark = mark

        // The view watches the EDITOR, not the surface: without these the tool
        // could change and nothing here would hear it.
        surface.$tool
            .sink { [weak self] tool in
                guard let self else { return }
                if tool == .crop { self.beginCropping() } else { self.cropDraft = nil }
                if tool == .magnifier {
                    // A tick later: `$tool` fires BEFORE the assignment lands,
                    // so a tool set from in here is overwritten by the one that
                    // triggered it, and the loupe stayed in hand — every click
                    // on the picture then drew another lens.
                    DispatchQueue.main.async { [weak self] in
                        guard let self else { return }
                        let frame = self.full
                        self.surface.placeLens(
                            centre: MarkupPoint(x: frame.width / 2, y: frame.height / 2),
                            side: min(frame.width, frame.height) / 3
                        )
                    }
                }
            }
            .store(in: &watches)

        surface.$shapes
            .sink { [weak self] shapes in
                guard let self else { return }
                self.settled = shapes
                self.rebuildBackdrop()
                self.refreshPreview()
            }
            .store(in: &watches)

        // A region being pulled out or moved has to be blurred WHILE it is,
        // settings and all: a white wash says nothing about what will be hidden.
        surface.$drafting
            .sink { [weak self] draft in self?.previewEffects(with: draft) }
            .store(in: &watches)
        surface.$editing
            .sink { [weak self] held in self?.previewEffects(with: held) }
            .store(in: &watches)
    }

    /// The tools this surface offers: no fading ink on a picture that will be
    /// saved, and crop lives only here — over the live screen there is no file
    /// to cut. The loupe and the blur are on both surfaces.
    static let tools: [MarkupTool] = [
        .select, .crop, .pencil, .marker, .arrow, .line, .rectangle,
        .oval, .steps, .text, .magnifier, .blur, .eraser,
    ]

    var scale: Double { rect.scale }

    /// The whole picture, in points.
    var full: CGSize { CGSize(width: rect.width, height: rect.height) }

    /// What the window shows: the cut, unless the cut is being chosen.
    var visible: CGRect {
        if cropDraft != nil { return CGRect(origin: .zero, size: full) }
        guard let crop, crop.isUsable else { return CGRect(origin: .zero, size: full) }
        return CGRect(x: crop.x, y: crop.y, width: crop.width, height: crop.height)
    }

    func beginCropping() {
        guard cropDraft == nil else { return }
        if let crop, crop.isUsable {
            cropDraft = CGRect(x: crop.x, y: crop.y, width: crop.width, height: crop.height)
        } else {
            cropDraft = CGRect(origin: .zero, size: full)
        }
    }

    func applyCrop() {
        defer { cropDraft = nil }
        guard let frame = cropDraft else { return }
        let cut = CaptureRect(x: frame.minX, y: frame.minY,
                              width: frame.width, height: frame.height,
                              scale: scale, displayID: rect.displayID)
        crop = cut.isUsable && frame.size != full ? cut : nil
        refreshPreview()
    }

    func resetCrop() {
        cropDraft = CGRect(origin: .zero, size: full)
    }

    private var refreshPending = false
    private var settled: [MarkupShape] = []
    private var live: MarkupShape?
    private var backdropPending = false

    /// The marks the backdrop is built from: everything committed, plus the one
    /// under the hand standing in for its stored self.
    private var effectShapes: [MarkupShape] {
        guard let live else { return settled }
        if settled.contains(where: { $0.id == live.id }) {
            return settled.map { $0.id == live.id ? live : $0 }
        }
        return settled + [live]
    }

    private func previewEffects(with shape: MarkupShape?) {
        guard shape?.tool == .blur || live?.tool == .blur else { return }
        live = shape?.tool == .blur ? shape : nil
        scheduleBackdrop()
    }

    /// Coalesced: a full Core Image pass per drag step is a slideshow.
    private func scheduleBackdrop() {
        guard !backdropPending else { return }
        backdropPending = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.03) { [weak self] in
            guard let self else { return }
            self.backdropPending = false
            self.rebuildBackdrop()
        }
    }

    private var backdropRun = 0
    private var cutMosaics: [Int: Image] = [:]

    /// SPEC: docs/spec.md — until its backdrop is built the editor's canvas
    /// hides the regions itself. Cut once per strength and kept: the picture
    /// under them never changes.
    func mosaics() -> [Int: Image] {
        guard backdrop == nil else { return [:] }
        for shape in surface.visible where shape.tool == .blur {
            guard let blur = shape.blur, blur.style == .pixels, cutMosaics[blur.strength] == nil,
                  let tiles = MarkupRender.tiled(CIImage(cgImage: base),
                                                 side: MarkupBlur.mosaic(forStrength: blur.strength)
                                                     * scale)
            else { continue }
            cutMosaics[blur.strength] = Image(decorative: tiles, scale: 1)
        }
        return cutMosaics
    }

    /// Off the main thread, and only the newest answer is kept: a Core Image
    /// pass on the main one is a stutter the size of the picture.
    private func rebuildBackdrop() {
        let marks = effectShapes
        let frame = base
        let pixels = scale
        backdropRun += 1
        let run = backdropRun
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let made = MarkupRender.effects(base: frame, shapes: marks, scale: pixels)
            DispatchQueue.main.async { [weak self] in
                guard let self, run == self.backdropRun else { return }
                self.backdrop = made
            }
        }
    }

    /// A slider dragged is a render per frame at the shot's full resolution, so
    /// the calls are coalesced. Waiting for the slider to be let go instead
    /// meant nothing moved while it was being moved.
    func scheduleRefresh() {
        guard !refreshPending else { return }
        refreshPending = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in
            guard let self else { return }
            self.refreshPending = false
            self.refreshPreview()
        }
    }

    func refreshPreview() {
        guard dressing.isOn || watermark.hasSomethingToStamp else {
            dressedPreview = nil
            return
        }
        dressedPreview = MarkupExport.render(
            base: base, shapes: surface.lasting, scale: scale,
            crop: crop, dressing: dressing, watermark: watermark
        )
    }

    func finished() -> CGImage? {
        MarkupExport.render(base: base, shapes: surface.lasting, scale: scale,
                            crop: crop, dressing: dressing, watermark: watermark)
    }

    func save() -> URL? {
        MarkupSettings.store(dressing: dressing, watermark: watermark)
        guard let picture = finished() else { return nil }
        let url = MarkupExport.save(picture, format: format, name: fileName)
        if url != nil { settledCount = surface.shapes.count }
        return url
    }

    func copyToClipboard() -> Bool {
        MarkupSettings.store(dressing: dressing, watermark: watermark)
        guard let picture = finished(), MarkupExport.copy(picture) else { return false }
        settledCount = surface.shapes.count
        return true
    }
}

struct ScreenshotEditorView: View {
    @ObservedObject var editor: ScreenshotEditor
    var lang: AppLanguage
    var onClose: () -> Void

    @State private var saved: URL?
    @State private var copied = false
    @State private var whereCopy: (() -> CGRect)?
    @State private var whereSave: (() -> CGRect)?
    @State private var naming = false
    @State private var overName = false
    @State private var showingDressing = false
    @State private var showingWatermark = false

    var body: some View {
        stage
            .background(Theme.panelBackground)
            .frame(minWidth: 960, maxWidth: .infinity, minHeight: 380, maxHeight: .infinity)
    }

    private var stage: some View {
        GeometryReader { geometry in
            let seen = editor.visible
            let dressed = editor.cropDraft == nil ? editor.dressedPreview : nil
            let natural = dressed.map {
                CGSize(width: Double($0.width) / editor.scale, height: Double($0.height) / editor.scale)
            } ?? seen.size
            // While the frame is up the picture stands off the window's edges,
            // or the handles on its own edge have nowhere to be grabbed from.
            let room = editor.cropDraft == nil
                ? geometry.size
                : CGSize(width: geometry.size.width - 72, height: geometry.size.height - 72)
            let s = fitScale(natural, in: room)
            ZStack {
                Theme.background.opacity(0.4)

                if let dressed {
                    // The dressing widens the canvas, so what is shown is no
                    // longer the shot's own shape and nothing has to be offset.
                    Image(decorative: dressed, scale: 1)
                        .resizable().scaledToFit()
                        .frame(width: natural.width * s, height: natural.height * s)
                } else {
                    Color.clear
                        .frame(width: seen.width * s, height: seen.height * s)
                        .overlay(alignment: .topLeading) {
                            MarkupCanvas(surface: editor.surface,
                                         background: Image(decorative: editor.backdrop ?? editor.base,
                                                           scale: 1),
                                         baked: editor.backdrop != nil,
                                         source: Image(decorative: editor.base, scale: 1),
                                         mosaics: editor.mosaics(),
                                         scale: s)
                                .frame(width: editor.full.width * s, height: editor.full.height * s)
                                .allowsHitTesting(editor.cropDraft == nil)
                                .offset(x: -seen.minX * s, y: -seen.minY * s)
                        }
                        .clipped()
                        .overlay(alignment: .topLeading) {
                            if editor.cropDraft != nil {
                                CropOverlay(rect: Binding(
                                    get: { editor.cropDraft ?? .zero },
                                    set: { editor.cropDraft = $0 }
                                ), bounds: editor.full, scale: s)
                            }
                        }
                }

                MarkupToolbarLayer(surface: editor.surface,
                                   tools: ScreenshotEditor.tools,
                                   edge: $editor.edge,
                                   size: geometry.size,
                                   lang: lang,
                                   trailing: AnyView(undoRedo),
                                   leading: AnyView(picture),
                                   companion: AnyView(companion))
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .background(MarkupKeys(surface: editor.surface, tools: ScreenshotEditor.tools))
            .background(CropKeys(
                cropping: editor.cropDraft != nil,
                onApply: {
                    editor.applyCrop()
                    editor.surface.tool = .pencil
                },
                onCancel: {
                    editor.cropDraft = nil
                    editor.surface.tool = .pencil
                }
            ))
        }
    }

    /// While a frame is being chosen the keeping panel gives way to the two
    /// answers the frame needs.
    @ViewBuilder
    private var companion: some View {
        if editor.cropDraft != nil { cropping } else { keeping }
    }

    /// The same three slots the keeping panel has, so nothing moves when the
    /// frame goes up: what the cut will be, and the two answers to it.
    private var cropping: some View {
        HStack(spacing: 6) {
            Text(cropSize)
                .font(Theme.font(.callout))
                .foregroundStyle(Theme.textSecondary)
                .lineLimit(1)
                .padding(.horizontal, 8)
                .frame(width: 130, height: 26, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 7).fill(Theme.fieldBg))

            Button {
                editor.cropDraft = nil
                editor.surface.tool = .pencil
            } label: {
                Text(L10n.t(.quitCancel, lang))
                    .font(Theme.font(.callout))
                    .foregroundStyle(Theme.textSecondary)
                    .lineLimit(1)
                    .padding(.horizontal, 10)
                    .frame(height: 32)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Button {
                editor.applyCrop()
                editor.surface.tool = .pencil
            } label: {
                Text(L10n.t(.okLabel, lang))
                    .font(Theme.font(.callout, weight: .semibold))
                    .foregroundStyle(Theme.playFg)
                    .lineLimit(1)
                    .padding(.horizontal, 12)
                    .frame(height: 32)
                    .background(RoundedRectangle(cornerRadius: 7).fill(Theme.playBg))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .frame(height: 32)
    }

    private var cropSize: String {
        guard let frame = editor.cropDraft else { return "" }
        let scale = editor.scale
        return "\(Int((frame.width * scale).rounded())) × \(Int((frame.height * scale).rounded()))"
    }

    /// Done TO the picture rather than drawn on it. SPEC: docs/spec.md
    private var picture: some View {
        HStack(spacing: 4) {
            toolbarButton(glyph: .dressing, lit: editor.dressing.isOn,
                          help: L10n.t(.dressLabel, lang)) { showingDressing.toggle() }
                .popover(isPresented: $showingDressing,
                         arrowEdge: editor.edge == .top ? .bottom : .top) {
                    FrameDressingPopover(editor: editor, lang: lang)
                }

            toolbarButton(glyph: .watermark, lit: editor.watermark.hasSomethingToStamp,
                          help: L10n.t(.markLabel, lang)) { showingWatermark.toggle() }
                .popover(isPresented: $showingWatermark,
                         arrowEdge: editor.edge == .top ? .bottom : .top) {
                    WatermarkPopover(editor: editor, lang: lang)
                }
        }
    }

    /// Where the picture goes when it is done: its name, a copy, a save. Its
    /// own small panel beside the tools rather than a bar across the top — the
    /// window is for the picture.
    private var keeping: some View {
        HStack(spacing: 6) {
            // A filled box round a name nobody is typing is a control shouting
            // for attention it does not need. It appears under the pointer and
            // stays while the name is being typed.
            SteadyField(text: $editor.fileName, focus: $naming)
                .padding(.horizontal, 8)
                .frame(width: 130, height: 26)
                .background(
                    RoundedRectangle(cornerRadius: 7)
                        .fill(naming ? Theme.fieldBg : (overName ? Theme.hoverBg : .clear))
                )
                .onHover { overName = $0 }

            Button {
                let spot = whereCopy?() ?? .zero
                guard editor.copyToClipboard() else {
                    return MarkupNote.show(L10n.t(.mkCopyFailed, lang), over: spot)
                }
                copied = true
                MarkupNote.show(L10n.t(.clipboardCopied, lang), over: spot)
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) { copied = false }
            } label: {
                MarkupIcon(glyph: copied ? .done : .copy)
                    .foregroundStyle(copied ? Theme.accentGreen : Theme.textSecondary)
                    .frame(width: 32, height: 32)
                    .background(RoundedRectangle(cornerRadius: 7)
                        .fill(copied ? Theme.chipBg : .clear))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .markupAnchor { whereCopy = $0 }
            .markupTip(L10n.t(.copyLabel, lang) + "\n" + L10n.t(.mkDoCopy, lang))

            Button {
                let spot = whereSave?() ?? .zero
                saved = editor.save()
                if let saved {
                    MarkupNote.show(L10n.t(.mkSaved, lang) + " · "
                                        + Substitutions.isolate(saved.lastPathComponent),
                                    detail: Substitutions.isolate(
                                        saved.deletingLastPathComponent().lastPathComponent)
                                        + " · " + L10n.t(.convReveal, lang),
                                    file: saved, over: spot)
                    onClose()
                } else {
                    MarkupNote.show(L10n.t(.mkSaveFailed, lang), over: spot)
                }
            } label: {
                MarkupIcon(glyph: .save)
                    .foregroundStyle(Theme.playFg)
                    .frame(width: 32, height: 32)
                    .background(RoundedRectangle(cornerRadius: 7).fill(Theme.playBg))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .markupAnchor { whereSave = $0 }
            .markupTip(L10n.t(.featureSave, lang) + "\n" + L10n.t(.mkDoSave, lang))
        }
        .frame(height: 32)
    }

    private func toolbarButton(
        glyph: MarkupGlyph, lit: Bool, help: String, run: @escaping () -> Void
    ) -> some View {
        Button(action: run) {
            MarkupIcon(glyph: glyph)
                .foregroundStyle(lit ? Theme.textPrimary : Theme.textSecondary)
                .frame(width: 32, height: 32)
                .background(RoundedRectangle(cornerRadius: 7).fill(lit ? Theme.chipBg : .clear))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .markupTip(help)
    }

    private var undoRedo: some View {
        HStack(spacing: 4) {
            Button { editor.surface.clear() } label: {
                MarkupIcon(glyph: .clear)
                    .foregroundStyle(editor.surface.shapes.isEmpty
                                     ? Theme.textTertiary : Theme.textPrimary)
                    .frame(width: 32, height: 32)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .markupTip(L10n.t(.annotateClear, lang) + "\n" + L10n.t(.mkDoClear, lang))

            Button { editor.surface.undo() } label: {
                MarkupIcon(glyph: .undo)
                    .foregroundStyle(editor.surface.canUndo ? Theme.textPrimary : Theme.textTertiary)
                    .frame(width: 32, height: 32)
            }
            .buttonStyle(.plain)
            .markupTip(L10n.t(.mkUndo, lang) + "\n" + L10n.t(.mkDoUndo, lang))

            Button { editor.surface.redo() } label: {
                MarkupIcon(glyph: .redo)
                    .foregroundStyle(editor.surface.canRedo ? Theme.textPrimary : Theme.textTertiary)
                    .frame(width: 32, height: 32)
            }
            .buttonStyle(.plain)
            .markupTip(L10n.t(.mkRedo, lang) + "\n" + L10n.t(.mkDoRedo, lang))
        }
    }

    /// The picture IS the window. SPEC: docs/spec.md
    private func fitScale(_ natural: CGSize, in canvas: CGSize) -> CGFloat {
        guard natural.width > 0, natural.height > 0 else { return 1 }
        let fit = min(max(120, canvas.width) / natural.width,
                      max(90, canvas.height) / natural.height)
        return min(fit, 2)
    }
}


/// Return keeps the frame, escape drops it. A crop that has to be aimed at a
/// button is a crop nobody finishes.
private struct CropKeys: NSViewRepresentable {
    let cropping: Bool
    let onApply: () -> Void
    let onCancel: () -> Void

    func makeNSView(context: Context) -> NSView {
        let view = KeyView()
        view.state = self
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        (nsView as? KeyView)?.state = self
    }

    final class KeyView: NSView {
        var state: CropKeys?
        private var monitor: Any?

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            guard window != nil, monitor == nil else { return }
            monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
                guard let self, let state = self.state, state.cropping,
                      self.window?.isKeyWindow == true,
                      !(self.window?.firstResponder is NSTextView)
                else { return event }
                switch event.keyCode {
                case 36, 76: state.onApply(); return nil
                case 53: state.onCancel(); return nil
                default: return event
                }
            }
        }

        deinit {
            if let monitor { NSEvent.removeMonitor(monitor) }
        }
    }
}
