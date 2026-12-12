import HopCore
import SwiftUI
import UniformTypeIdentifiers

/// Numeric field with free-form input: lets only digits through,
/// clamps to the range on submit/blur.
struct NumericField: View {
    @Binding var value: Int
    let range: ClosedRange<Int>
    var color: Color = Theme.textPrimary
    /// What this number is, on hover — a bare field says nothing once the label
    /// beside it has scrolled out of the eye's way.
    var help: String?
    /// Minimum digits shown, zero-padded. A clock field passes 2 so single-digit
    /// hours and minutes read as `09` rather than `9` — "22 : 0" is not a time.
    var padTo: Int = 0

    /// A zero-padded display never fits in fewer digits than its padding.
    private var digitCap: Int { max(String(range.upperBound).count, padTo) }

    private func commit() {
        if edited, let v = Int(text) { value = NumericInput.clamp(v, into: range) }
        text = display(value)
        edited = false
    }

    private func display(_ value: Int) -> String {
        let digits = "\(value)"
        guard digits.count < padTo else { return digits }
        return String(repeating: "0", count: padTo - digits.count) + digits
    }

    @State private var text = ""
    // Whether the user actually typed since gaining focus. A focus→blur with no
    // edit must NOT rewrite the value: the displayed text can be a clamp-on-read
    // of the stored value (e.g. a legacy 0 shown as the default), and committing
    // that on a bare blur would needlessly overwrite what is on disk.
    @State private var edited = false
    @State private var focused = false

    var body: some View {
        // The chain below is long enough that the type-checker gives up when a
        // modifier is added to it directly, so the tooltip goes on the outside.
        field.helpIfAny(help)
    }

    private var field: some View {
        SteadyField(text: Binding(get: { text }, set: { draft in
            // only a live edit (focused) owns the value; programmatic
            // reformats (onAppear, value/preview sync) must not parse back.
            text = draft
            edited = true
            if let number = Int(draft), range.contains(number) { value = number }
        }), weight: .semibold, alignment: .center,
                    colour: color, focus: $focused,
                    filter: { NumericInput.filterDigits($0, maxDigits: digitCap) },
                    onSubmit: commit, onEndEditing: commit)
            .frame(width: 44, height: 24)
            .background(Theme.fieldBg, in: RoundedRectangle(cornerRadius: 5))
            .onAppear { text = display(value) }
            .onChange(of: value) { _, v in
                if !focused { text = display(v) }
            }
    }
}

/// "visible rows" chooser for the to-do and tracker modules: a single always-active
/// numeric field (range 3…15), sharing `NumericField` with the clipboard's
/// setting. The "all"/unlimited option is gone (`RowCap` always caps). A stored 0
/// — the previous "all" sentinel — reads as the default so nothing needs
/// migrating; any edit writes a clamped 3…15 count.
struct VisibleRowsField: View {
    @Binding var stored: Int

    var body: some View {
        NumericField(value: Binding(
            get: { RowCap.cap(stored) },
            set: { stored = min(max($0, RowCap.minRows), RowCap.maxRows) }
        ), range: RowCap.minRows...RowCap.maxRows)
    }
}

/// Torrent speed-limit entry: a free-form field bound to a CANONICAL KB/s value,
/// shown and entered in the chosen unit (KB/s or MB/s). KB mode accepts up to 6
/// digits; MB mode accepts up to 4 integer digits plus one optional decimal
/// (e.g. 12.5). Empty / 0 = unlimited (kept). Toggling the unit reformats the
/// displayed value in place; the stored KB/s never changes. Conversion, parsing
/// and clamping live in `HopCore.RateLimit` (tested). A ZERO value (= no limit,
/// including one the user just typed) renders in the tertiary/placeholder gray so
/// it reads as "off"; any non-zero value uses the normal active color.
struct RateLimitField: View {
    @Binding var kb: Int
    let unit: RateUnit
    var color: Color = Theme.textPrimary

    @State private var text = ""
    @State private var focused = false

    var body: some View {
        // kb is kept in sync with the field live while typing, so 0 (empty or a
        // typed "0") dims the text the instant it becomes unlimited.
        SteadyField(text: Binding(get: { text }, set: { draft in
            // only WHILE TYPING does the field own the value. The programmatic
            // reformats below (unit / kb changes) also fire this handler, so the
            // focus guard keeps them display-only and never parses back into kb.
            text = draft
            if let rate = RateLimit.parse(draft, unit: unit) { kb = rate }
        }), weight: .semibold, alignment: .center,
                    colour: kb == 0 ? Theme.textTertiary : color, focus: $focused,
                    filter: { Self.filter($0, unit: unit) },
                    onEndEditing: {
                // kb was already updated live while typing; on blur just normalize
                // the display ("1." → "1000", "1.20" → "1.2").
                        text = RateLimit.display(kb: kb, unit: unit)
                    })
            .frame(width: 56, height: 24)
            .background(Theme.fieldBg, in: RoundedRectangle(cornerRadius: 5))
            .onAppear { text = RateLimit.display(kb: kb, unit: unit) }
            // unit toggled by the parent: reformat the SAME canonical value in the
            // new unit. DISPLAY only — it must never rewrite kb, or merely viewing
            // 1234 KB/s as MB would round the stored value to 1200.
            .onChange(of: unit) { _, u in text = RateLimit.display(kb: kb, unit: u) }
            .onChange(of: kb) { _, v in
                if !focused { text = RateLimit.display(kb: v, unit: unit) }
            }

    }

    /// Keep only the characters valid for the unit and cap the digit count:
    /// KB — up to 6 digits; MB — up to 4 integer digits + one dot + one decimal.
    private static func filter(_ raw: String, unit: RateUnit) -> String {
        switch unit {
        case .kb:
            return String(raw.filter(\.isNumber).prefix(6))
        case .mb:
            var seenDot = false, intDigits = 0, fracDigits = 0
            var out = ""
            for ch in raw {
                if ch.isNumber {
                    if seenDot {
                        guard fracDigits < 1 else { continue }
                        fracDigits += 1
                    } else {
                        guard intDigits < 4 else { continue }
                        intDigits += 1
                    }
                    out.append(ch)
                } else if ch == ".", !seenDot {
                    seenDot = true
                    out.append(ch)
                }
            }
            return out
        }
    }
}

/// Threshold row: two free-form fields, red is always stricter than yellow
/// (regular metrics: red > yellow; battery is inverted: red < yellow).
struct ThresholdRow: View {
    let label: String
    @Binding var yellow: Int
    @Binding var red: Int
    let maxValue: Int
    var inverted = false

    var body: some View {
        HStack {
            Text(label)
                .font(Theme.font(.body))
                .foregroundStyle(Theme.textPrimary)
            Spacer()
            NumericField(value: $yellow, range: 1...maxValue, color: Theme.accentYellow)
            NumericField(value: $red, range: 1...maxValue, color: Theme.accentRed)
        }
        .onChange(of: yellow) { _, y in
            if !inverted, y >= red { red = min(maxValue, y + 1) }
            if inverted, y <= red { red = max(1, y - 1) }
        }
        .onChange(of: red) { _, r in
            if !inverted, r <= yellow { yellow = max(1, r - 1) }
            if inverted, r >= yellow { yellow = min(maxValue, r + 1) }
        }
    }
}

/// Target for NSMenu items built from SwiftUI (language picker etc.).
final class MenuPickTarget: NSObject {
    private let handler: (String) -> Void

    init(_ handler: @escaping (String) -> Void) {
        self.handler = handler
    }

    @objc func pick(_ sender: NSMenuItem) {
        if let raw = sender.representedObject as? String {
            handler(raw)
        }
    }
}

/// Link in the about footer: looks like plain text,
/// turns white with an underline on hover.
struct FooterLink: View {
    let url: String
    var label = "antonshakirov.com"
    // the footer's own link size; the donation CTA passes a bolder font.
    var font: Font = Theme.font(.callout)
    @State private var hovering = false

    var body: some View {
        Button {
            if let link = URL(string: url) { NSWorkspace.shared.open(link) }
        } label: {
            Text(label)
                .font(font)
                .foregroundStyle(hovering ? Theme.textPrimary : Theme.textSecondary)
                .underline(hovering)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .animation(.easeOut(duration: 0.12), value: hovering)
        .onHover { inside in hovering = inside }
        .handCursor()
        .help(label)
    }
}

/// Unified section switcher (settings, about): equal widths,
/// constant background, the same hover everywhere.
/// Panel-style slider: the system Slider doesn't render in snapshots
/// and clashes with the dot-matrix style.
struct MiniSlider: ThemeScoped {
    @Binding var value: Int
    let range: ClosedRange<Int>
    var width: CGFloat? = 110
    var showsNumber = true
    var accessibilityName: String? = nil
    var subdued = false
    var onEditingChanged: (Bool) -> Void = { _ in }
    @Environment(\.isEnabled) private var controlsEnabled

    @State private var text = ""
    @State private var edited = false
    @State private var focused = false

    var scopedBody: some View {
        HStack(spacing: 8) {
            GeometryReader { geo in
                // The reader's closure runs outside the body, so it takes the scope itself.
                ThemeScope { track(geo) }
            }
            .frame(width: width, height: 14)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(accessibilityName ?? "")
            .accessibilityValue("\(value)")
            .accessibilityHidden(accessibilityName == nil)
            .accessibilityAdjustableAction { direction in
                guard controlsEnabled else { return }
                switch direction {
                case .increment: value = min(range.upperBound, value + 1)
                case .decrement: value = max(range.lowerBound, value - 1)
                @unknown default: break
                }
            }
            if showsNumber { number }
        }
    }

    @ViewBuilder private func track(_ geo: GeometryProxy) -> some View {
        let span = CGFloat(range.upperBound - range.lowerBound)
        let fraction = CGFloat(value - range.lowerBound) / span
        ZStack(alignment: .leading) {
            Capsule()
                .fill(controlsEnabled ? Theme.switchOffBg : Theme.disabledTrack)
                .frame(height: 3)
            Capsule()
                .fill(controlsEnabled ? Theme.textSecondary : Theme.disabledFill)
                .frame(width: max(0, fraction * geo.size.width), height: 3)
            Circle()
                .fill(controlsEnabled ? Theme.sliderThumb(dimmed: subdued) : Theme.disabledForeground)
                .frame(width: 11, height: 11)
                .shadow(color: .black.opacity(0.3), radius: 1, y: 0.5)
                .offset(x: fraction * (geo.size.width - 11))
        }
        .frame(maxHeight: .infinity)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { gesture in
                    guard controlsEnabled else { return }
                    onEditingChanged(true)
                    if focused { edited = false; focused = false }
                    let f = min(1, max(0, gesture.location.x / geo.size.width))
                    value = range.lowerBound + Int((f * span).rounded())
                }
                .onEnded { _ in onEditingChanged(false) }
        )
    }

    // ImageRenderer draws no NSViewRepresentable — it paints a yellow 🚫 in its
    // place — and this dial is hand-drawn precisely to survive a snapshot.
    @ViewBuilder private var number: some View {
        if Snapshot.active {
            Text("\(value)")
                .font(Theme.font(.caption, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)
                .frame(width: 26, alignment: .trailing)
        } else {
            SteadyField(text: Binding(get: { text }, set: { draft in
                // only a live edit owns the value; programmatic reformats
                // must not parse back
                text = draft
                edited = true
                if let typed = Int(draft), range.contains(typed) { value = typed }
            }), size: 10, weight: .semibold, alignment: .right,
                        colour: Theme.textPrimary, focus: $focused,
                        filter: { NumericInput.filterDigits($0, range: range) },
                        onSubmit: commit, onEndEditing: commit, onCancel: cancel)
                .frame(width: 26, height: 14)
                .onAppear { text = "\(value)" }
                .onChange(of: value) { _, v in if !focused { text = "\(v)" } }
        }
    }

    private func commit() {
        if edited { value = NumericInput.commit(text, range: range, fallback: value) }
        text = "\(value)"
        edited = false
    }

    private func cancel() {
        edited = false
        text = "\(value)"
        focused = false
    }
}

/// Metric chart in the iStat spirit: a full-width filled area right under the
/// metric's row — no scale, no legend, no time labels. The row above already
/// shows the current value; the shape only conveys the trend. The first series
/// is the filled primary, any further series (temperature, upload) draw as
/// thinner plain lines.
struct SparklineCard: View {
    struct Series: Identifiable {
        let label: String // identity only — never rendered
        let points: [SystemStatsController.HistoryPoint]
        let color: Color
        let maxValue: Double
        var dashed = false
        var id: String { label }
    }

    let series: [Series]
    /// Time window: points are placed by their timestamps, not at equal steps —
    /// history accumulates in the background and is shown "as is", without stretching.
    let start: Date
    let end: Date
    /// Tiny marker in the corner for paired charts (network ↓/↑) —
    /// two identical areas would otherwise be indistinguishable.
    var cornerSymbol: String?
    var height: CGFloat = 34

    var body: some View {
        ZStack(alignment: .topLeading) {
            ForEach(Array(series.enumerated()), id: \.element.id) { index, s in
                if index == 0 {
                    AreaPath(points: s.points, maxValue: s.maxValue, start: start, end: end)
                        .fill(LinearGradient(
                            colors: [s.color.opacity(0.4), s.color.opacity(0.06)],
                            startPoint: .top, endPoint: .bottom
                        ))
                }
                LinePath(points: s.points, maxValue: s.maxValue, start: start, end: end)
                    .stroke(
                        s.color.opacity(index == 0 ? 1 : 0.55),
                        style: StrokeStyle(
                            lineWidth: index == 0 ? 1.5 : 1,
                            dash: s.dashed ? [3, 2.5] : []
                        )
                    )
            }
            if let symbol = cornerSymbol, let color = series.first?.color {
                Image(systemName: symbol)
                    .font(.system(size: 8, weight: .bold))
                    .foregroundStyle(color)
                    .padding(.leading, 2)
                    .padding(.top, 1)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
        .clipped()
    }
}

/// The line's silhouette closed down to the chart floor — the fill under the curve.
struct AreaPath: Shape {
    let points: [SystemStatsController.HistoryPoint]
    let maxValue: Double
    let start: Date
    let end: Date

    func path(in rect: CGRect) -> Path {
        var path = LinePath(points: points, maxValue: maxValue, start: start, end: end)
            .path(in: rect)
        guard !path.isEmpty, let last = path.currentPoint else { return path }
        path.addLine(to: CGPoint(x: last.x, y: rect.maxY))
        if let firstX = path.boundingRect.minX as CGFloat? {
            path.addLine(to: CGPoint(x: firstX, y: rect.maxY))
        }
        path.closeSubpath()
        return path
    }
}

struct LinePath: Shape {
    let points: [SystemStatsController.HistoryPoint]
    let maxValue: Double
    let start: Date
    let end: Date

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let span = end.timeIntervalSince(start)
        guard points.count > 1, maxValue > 0, span > 0 else { return path }
        var started = false
        for point in points {
            let fraction = point.t.timeIntervalSince(start) / span
            let x = rect.minX + CGFloat(min(max(fraction, 0), 1)) * rect.width
            let y = rect.maxY - CGFloat(min(max(point.v / maxValue, 0), 1)) * rect.height
            if started {
                path.addLine(to: CGPoint(x: x, y: y))
            } else {
                path.move(to: CGPoint(x: x, y: y))
                started = true
            }
        }
        return path
    }
}

/// THE single chip toggle: one size across the whole app. The reference is
/// "timer size": height 28, corner radius 5, mono 10 text / 13 icon.
/// New chips go ONLY through this: local copies already drifted apart
/// in sizes (22 vs 28) and borders — hence "two different tab sizes".
struct SettingChip<Content: View>: ThemeScoped {
    let active: Bool
    /// A choice that exists but cannot be made here — an upscale the source has
    /// no pixels for, say. It stays in its place, dimmed: a row of chips that
    /// appears and disappears as the neighbouring choice changes is worse than
    /// one with a greyed-out member.
    var enabled = true
    let action: () -> Void
    private let content: Content
    @Environment(\.isEnabled) private var controlsEnabled
    private var available: Bool { enabled && controlsEnabled }

    init(active: Bool, enabled: Bool = true, action: @escaping () -> Void,
         @ViewBuilder content: () -> Content) {
        self.active = active
        self.enabled = enabled
        self.action = action
        self.content = content()
    }

    var scopedBody: some View {
        Button(action: action) {
            content
                .textSelection(.disabled)
                .foregroundStyle(available ? (active ? Theme.textPrimary : Theme.textTertiary) : Theme.disabledForeground)
                .lineLimit(1)
                .padding(.horizontal, 9)
                .frame(height: 28)
                .background(
                    available ? (active ? Theme.chipBg : .clear) : Theme.disabledSurface,
                    in: RoundedRectangle(cornerRadius: 5)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 5)
                        .stroke(available ? (active ? Theme.controlStroke : Theme.divider) : Theme.disabledStroke, lineWidth: 1)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .hoverHighlight(5)
        .disabled(!enabled)
    }
}

extension SettingChip where Content == Text {
    /// Text chip — the base case.
    init(_ label: String, active: Bool, enabled: Bool = true, action: @escaping () -> Void) {
        self.init(active: active, enabled: enabled, action: action) {
            Text(label).font(Theme.font(.caption))
        }
    }
}

/// Lid glyph (laptop side view, closing arc arrow) as an image for
/// documentation texts: docs must show OUR glyph, not the system
/// laptop. Geometry mirrors the panel's lidGlyph (open state).
@MainActor
enum LidDocIcon {
    private static var cache: [String: NSImage] = [:]

    static func image(color: NSColor) -> NSImage {
        let key = color.description
        if let hit = cache[key] { return hit }
        let size = NSSize(width: 20, height: 14)
        let img = NSImage(size: size, flipped: true) { rect in
            let w = rect.width
            let h = rect.height
            let baseY = h * 0.82
            color.setStroke()

            let base = NSBezierPath()
            base.lineWidth = 1.4
            base.lineCapStyle = .round
            let hinge = NSPoint(x: w * 0.24, y: baseY)
            base.move(to: hinge)
            base.line(to: NSPoint(x: w - 1.5, y: baseY))
            base.stroke()

            let screenLength = baseY - 1.5
            let top = NSPoint(x: hinge.x - screenLength * 0.31,
                              y: hinge.y - screenLength * 0.95)
            let screen = NSBezierPath()
            screen.lineWidth = 1.4
            screen.lineCapStyle = .round
            screen.move(to: hinge)
            screen.line(to: top)
            screen.stroke()

            // closing arc: a quadratic curve as an exact cubic
            let arcStart = NSPoint(x: w * 0.38, y: h * 0.18)
            let arcEnd = NSPoint(x: w * 0.76, y: h * 0.60)
            let control = NSPoint(x: w * 0.82, y: h * 0.16)
            let c1 = NSPoint(x: arcStart.x + (control.x - arcStart.x) * 2 / 3,
                             y: arcStart.y + (control.y - arcStart.y) * 2 / 3)
            let c2 = NSPoint(x: arcEnd.x + (control.x - arcEnd.x) * 2 / 3,
                             y: arcEnd.y + (control.y - arcEnd.y) * 2 / 3)
            let arc = NSBezierPath()
            arc.lineWidth = 1.1
            arc.lineCapStyle = .round
            arc.move(to: arcStart)
            arc.curve(to: arcEnd, controlPoint1: c1, controlPoint2: c2)
            arc.stroke()

            let head = NSBezierPath()
            head.lineWidth = 1.1
            head.lineCapStyle = .round
            head.lineJoinStyle = .round
            head.move(to: NSPoint(x: arcEnd.x - 2.6, y: arcEnd.y - 2.4))
            head.line(to: arcEnd)
            head.line(to: NSPoint(x: arcEnd.x + 2.6, y: arcEnd.y - 2.4))
            head.stroke()
            return true
        }
        cache[key] = img
        return img
    }
}

/// Formatted documentation: paragraphs, bullets with an accent marker,
/// "term — description" highlighted in bold. Works on top of finished translations.
struct DocView: View {
    let text: String

    var body: some View {
        let blocks = text.components(separatedBy: "\n\n")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        return VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(blocks.enumerated()), id: \.offset) { index, paragraph in
                paragraphView(paragraph)
                    .padding(.top, gap(before: index, in: blocks))
            }
        }
    }

    /// The distance a block keeps from the one above it. Items of the same list
    /// sit closer to each other than two paragraphs do, and a release heading
    /// ("1.2.0 — date") opens a section rather than continuing a list — spacing
    /// says what belongs together.
    private func gap(before index: Int, in blocks: [String]) -> CGFloat {
        guard index > 0 else { return 0 }
        if isVersionHeading(blocks[index]) { return 26 }
        if isVersionHeading(blocks[index - 1]) { return 9 }
        let isList = blocks[index].hasPrefix("• ")
        let afterList = blocks[index - 1].hasPrefix("• ")
        return isList && afterList ? 9 : 17
    }

    private func isVersionHeading(_ paragraph: String) -> Bool {
        paragraph.range(of: #"^\d+\.\d+(\.\d+)? [–—] "#, options: .regularExpression) != nil
    }

    @ViewBuilder
    private func paragraphView(_ paragraph: String) -> some View {
        let isBullet = paragraph.hasPrefix("• ")
        let content = isBullet ? String(paragraph.dropFirst(2)) : paragraph
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            if isBullet {
                Text("•")
                    .font(Theme.font(.body, weight: .bold))
                    .foregroundStyle(Theme.editing)
            }
            styledText(content)
                .lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func styledText(_ content: String) -> Text {
        // "term — description": the term goes bold if the dash is near the start.
        // Distance is measured without icon tokens — {sym:...} are long,
        // but on screen they are a single glyph
        if let range = content.range(of: " — "),
           visibleLength(String(content[..<range.lowerBound])) <= 30 {
            let term = String(content[..<range.lowerBound])
            let rest = String(content[range.upperBound...])
            return rich(term, font: Theme.prop(13, weight: .semibold), color: Theme.textPrimary)
                + Text(" — ")
                .font(Theme.prop(13))
                .foregroundColor(Theme.textTertiary)
                + styled(rest, font: Theme.prop(13), color: Theme.docText)
        }
        return styled(content, font: Theme.prop(13), color: Theme.docText)
    }

    /// Inline markup on top of {sym:} icons: `**bold**` emphasizes a phrase
    /// and `` `code` `` sets a literal — a path, a flag, a key — in the mono
    /// face. An unclosed marker shows as typed rather than eating the rest
    /// of the paragraph.
    private func styled(_ string: String, font: Font, color: Color) -> Text {
        var result = Text(verbatim: "")
        var rest = Substring(string)
        while !rest.isEmpty {
            let boldAt = rest.range(of: "**")?.lowerBound
            let codeAt = rest.range(of: "`")?.lowerBound
            let marker: (at: Substring.Index, token: String)? = {
                switch (boldAt, codeAt) {
                case let (b?, c?): return b < c ? (b, "**") : (c, "`")
                case let (b?, nil): return (b, "**")
                case let (nil, c?): return (c, "`")
                case (nil, nil): return nil
                }
            }()
            guard let marker else {
                result = result + rich(String(rest), font: font, color: color)
                break
            }
            result = result + rich(String(rest[..<marker.at]), font: font, color: color)
            let afterOpen = rest.index(marker.at, offsetBy: marker.token.count)
            guard let close = rest[afterOpen...].range(of: marker.token)?.lowerBound else {
                result = result + rich(String(rest[marker.at...]), font: font, color: color)
                break
            }
            let inner = String(rest[afterOpen..<close])
            if marker.token == "**" {
                result = result + rich(inner, font: Theme.prop(13, weight: .semibold), color: Theme.textPrimary)
            } else {
                result = result + rich(inner, font: Theme.font(.callout), color: Theme.textPrimary)
            }
            rest = rest[rest.index(close, offsetBy: marker.token.count)...]
        }
        return result
    }

    /// String length as a human would see it: icon tokens = 1 character.
    private func visibleLength(_ string: String) -> Int {
        string.replacingOccurrences(
            of: #"\{sym:[a-zA-Z0-9.]+\}"#, with: "•", options: .regularExpression
        ).count
    }

    /// Text with inline icons: a {sym:name} token in a translation string
    /// turns into an SF Symbol of the same font and color.
    private func rich(_ string: String, font: Font, color: Color) -> Text {
        var result = Text(verbatim: "")
        var rest = Substring(string)
        while let open = rest.range(of: "{sym:") {
            result = result + Text(String(rest[..<open.lowerBound])).font(font).foregroundColor(color)
            guard let close = rest[open.upperBound...].firstIndex(of: "}") else {
                // unclosed token — show as is, don't lose the text
                result = result + Text(String(rest[open.lowerBound...])).font(font).foregroundColor(color)
                return result
            }
            let name = String(rest[open.upperBound..<close])
            if name == "lid" {
                // our own lid glyph — it has no SF Symbol equivalent
                result = result + Text(Image(nsImage: LidDocIcon.image(color: NSColor(color))))
                    .font(font).foregroundColor(color)
            } else if !name.isEmpty,
               NSImage(systemSymbolName: name, accessibilityDescription: nil) != nil {
                result = result + Text(Image(systemName: name)).font(font).foregroundColor(color)
            }
            rest = rest[rest.index(after: close)...]
        }
        result = result + Text(String(rest)).font(font).foregroundColor(color)
        return result
    }
}

/// "Let Hop open these files" — the one shape both offers use (torrent files
/// and archives). It shows the LIVE Launch Services state rather than a stored
/// flag: the default can be changed in Finder at any moment, and a control that
/// disagrees with the system is worse than no control. The state is re-read
/// whenever Hop becomes active again, which is exactly when a user comes back
/// from changing it elsewhere.
struct DefaultHandlerCard: View {
    let label: String
    /// Reads Launch Services; called on appear and on every app activation.
    let isDefault: () -> Bool
    /// Claims the types Hop is allowed to claim.
    let claim: () async -> Void
    /// Shown instead of the label once Hop holds them.
    let doneLabel: String

    @State private var held = false
    @State private var changing = false

    var body: some View {
        Button {
            changing = true
            Task {
                await claim()
                held = isDefault()
                changing = false
            }
        } label: {
            HStack {
                // The LABEL never changes places with the state: two of these
                // cards sit in the same settings screen, and they have to read
                // as one control in two states, not as two controls. The seal
                // carries the state — outline to offer, filled green once Hop
                // holds the types.
                Text(label)
                    .font(Theme.font(.callout, weight: .semibold))
                    .foregroundStyle(held ? Theme.textSecondary : Theme.textPrimary)
                    .lineLimit(1)
                    .truncationMode(.tail)
                Spacer(minLength: 8)
                if changing {
                    ProgressView()
                        .controlSize(.small)
                        .frame(width: 11, height: 11)
                } else {
                    Image(systemName: held ? "checkmark.seal.fill" : "checkmark.seal")
                        .font(.system(size: 11))
                        .foregroundStyle(held ? Theme.accentGreen : Theme.textSecondary)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 9)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
            .background(Theme.rowBg, in: RoundedRectangle(cornerRadius: 7))
        }
        .buttonStyle(.plain)
        .hoverHighlight(7)
        .disabled(held || changing)
        .help(held ? doneLabel : label)
        .onAppear { held = isDefault() }
        .onReceive(NotificationCenter.default.publisher(
            for: NSApplication.didBecomeActiveNotification)) { _ in
            held = isDefault()
        }
    }
}

/// A module's own mark at the head of its row. The frame is FIXED because SF
/// Symbols differ in height as well as width: `doc.zipper` is a tall document
/// and `archivebox` a squat box, so at the same point size the converter card
/// came out 1.5pt taller than the archive one right next to it. Colour stays
/// with the caller — a module marks its own state.
/// A window's drop plate: files are dragged onto it, or it is clicked to pick
/// them. SPEC: docs/spec.md, "Shared components".
struct DropPlate<Content: View>: View {
    let targeted: Bool
    let help: String
    let browse: () -> Void
    @ViewBuilder let content: Content

    var body: some View {
        Button(action: browse) {
            content
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .background(Theme.rowBg, in: RoundedRectangle(cornerRadius: 10))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(targeted ? Theme.editing : Theme.divider,
                              style: StrokeStyle(lineWidth: 1, dash: targeted ? [] : [5, 4]))
        )
        .hoverHighlight(10)
        .help(help)
    }
}

struct ModuleMarkIcon: View {
    let symbol: String
    var color: Color = Theme.textSecondary

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: 12))
            .foregroundStyle(color)
            .frame(width: 16, height: 14)
    }
}

/// The icon of a module row's action — the one place their size and weight are
/// decided. SF Symbols are not drawn to a common optical size: at the same
/// point size a dashed viewfinder looks visibly smaller than a boxed arrow, and
/// the eyedropper looks heavier than both, so the row read as a set of
/// mismatched buttons. The table below trims each glyph to the same visual
/// height; everything else stays identical — regular weight, secondary colour,
/// one tap area.
struct RowActionIcon: View {
    let symbol: String
    /// The action is running right now (the eyedropper while the loupe is up).
    var active = false
    /// The WHOLE row is the button (converter, archives), so the glyph needs no
    /// tap area of its own — and a 22pt one would make those cards taller than
    /// every other row in the panel.
    var compact = false

    /// Point size per symbol, chosen so the glyphs match on screen rather than
    /// on paper. A symbol that is not listed gets the plain row size.
    private static let opticalSize: [String: CGFloat] = [
        // a marquee, the shape the user drags on screen. Matching HEIGHT is not
        // enough for a shape this different: a landscape marquee tall enough to
        // match the arrow ran half again as wide, and width is what reads as
        // "bigger". The square one at this size draws 11.3 x 12.0 — the arrow's
        // own box to a fraction of a point.
        "square.dashed": 12.5,
        "arrow.up.forward.app": 12.5,   // boxed, fills its frame
        "eyedropper": 12,               // tall and heavy
    ]

    /// The eyedropper is a SOLID shape while its neighbours are outlines, so at
    /// the same weight it reads as a much darker button. A lighter stroke puts
    /// the same amount of ink on screen.
    private static let opticalWeight: [String: Font.Weight] = [
        "eyedropper": .light,
    ]

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: Self.opticalSize[symbol] ?? 13,
                          weight: Self.opticalWeight[symbol] ?? .regular))
            .foregroundStyle(active ? Theme.editing : Theme.textSecondary)
            .frame(width: compact ? 16 : 24, height: compact ? 14 : 22)
            .contentShape(Rectangle())
    }
}

/// Text label button: color becomes primary on hover,
/// no background fill (presets, cycle templates).
struct HoverLabel: View {
    let text: String
    /// A symbol before the word, for a label that has to read as a button.
    var glyph: String? = nil
    var size: CGFloat = 11
    var weight: Font.Weight = .medium
    var color: Color = Theme.textTertiary
    var minWidth: CGFloat? = nil
    @State private var hovering = false

    var body: some View {
        HStack(spacing: 5) {
            if let glyph {
                Image(systemName: glyph)
                    .font(.system(size: size + 2, weight: .regular))
            }
            Text(text)
                .font(Theme.mono(size, weight: weight))
        }
        .foregroundStyle(hovering ? Theme.textPrimary : color)
        .frame(minWidth: minWidth)
        .animation(.easeOut(duration: 0.12), value: hovering)
        .onHover { hovering = $0 }
        .handCursor()
    }
}

struct SectionChips: View {
    let items: [(raw: String, label: String)]
    @Binding var selection: String

    /// Minimum row width: all chips match the widest label
    /// plus side padding — no language runs into the edge.
    static func requiredWidth(for labels: [String]) -> CGFloat {
        let font = NSFont.monospacedSystemFont(ofSize: 11.5, weight: .semibold)
        let widest = labels
            .map { ceil(($0 as NSString).size(withAttributes: [.font: font]).width) }
            .max() ?? 0
        let chip = widest + 24
        let count = CGFloat(labels.count)
        return count * chip + (count - 1) * 4
    }

    /// true — chips take their natural width and wrap onto new lines
    /// when they don't fit (the about window at any width).
    var wraps = false

    var body: some View {
        if wraps {
            FlowLayout(spacing: 4) {
                ForEach(items, id: \.raw) { chip($0, natural: true) }
            }
        } else {
            HStack(spacing: 4) {
                ForEach(items, id: \.raw) { chip($0, natural: false) }
            }
        }
    }

    @ViewBuilder
    private func chip(_ item: (raw: String, label: String), natural: Bool) -> some View {
        let active = selection == item.raw
        Button {
            selection = item.raw
        } label: {
            Text(item.label)
                .font(Theme.font(.callout, weight: .semibold))
                .foregroundStyle(active ? Theme.textPrimary : Theme.textSecondary)
                .lineLimit(1)
                .padding(.horizontal, natural ? 10 : 6)
                .frame(maxWidth: natural ? nil : .infinity)
                .padding(.vertical, 8)
                .background(
                    active ? Theme.chipBg : Theme.fieldBg,
                    in: RoundedRectangle(cornerRadius: 5)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 5)
                        .stroke(active ? Theme.controlStroke : .clear, lineWidth: 1)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .hoverHighlight(5)
    }
}

/// Flow layout: elements keep their own width; if one doesn't fit — new line.
struct FlowLayout: Layout {
    var spacing: CGFloat = 4

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, rowHeight: CGFloat = 0, widest: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x > 0, x + size.width > width {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
            widest = max(widest, x - spacing)
        }
        return CGSize(width: proposal.width ?? widest, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, rowHeight: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x > bounds.minX, x + size.width > bounds.maxX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            view.place(at: CGPoint(x: x, y: y), anchor: .topLeading, proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}

/// Outline around the pause button while the timer runs — says the clock is
/// alive and the button is there to press.
struct RunningRing: View {
    var body: some View {
        Circle().stroke(Theme.controlStroke, lineWidth: 1.5)
    }
}

/// Mini chart: one or more lines on a shared strip,
/// each series normalized to its own range.
struct Sparkline: View {
    let series: [(values: [Double], color: Color)]

    var body: some View {
        Canvas { ctx, size in
            for line in series {
                let values = line.values
                guard values.count > 1 else { continue }
                let low = values.min() ?? 0
                let high = values.max() ?? 1
                let span = max(high - low, 0.0001)
                var path = Path()
                for (index, value) in values.enumerated() {
                    let x = size.width * CGFloat(index) / CGFloat(values.count - 1)
                    let y = size.height * (1 - CGFloat((value - low) / span)) * 0.9 + size.height * 0.05
                    if index == 0 {
                        path.move(to: CGPoint(x: x, y: y))
                    } else {
                        path.addLine(to: CGPoint(x: x, y: y))
                    }
                }
                ctx.stroke(path, with: .color(line.color.opacity(0.85)), lineWidth: 1)
            }
        }
        .frame(height: 16)
    }
}

// MARK: - Inline-field and row affordances (shared by tracker + to-dos)

/// A glyph-only button that brightens tertiary → primary on hover, the
/// icon counterpart of `HoverLabel`. Used for the commit/cancel controls on
/// inline edit fields.
struct HoverIconButton: View {
    let symbol: String
    let action: () -> Void
    var size: CGFloat = 10
    /// What the icon does, on hover. Icon-only controls are unreadable without
    /// it, so it is a parameter of the shared component rather than something
    /// each call site remembers.
    var help: String?
    /// A toggle that is on stays bright.
    var isOn = false
    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: size, weight: .semibold))
                .foregroundStyle(hovering || isOn ? Theme.textPrimary : Theme.textTertiary)
                // 18pt — the floor for a comfortable hit target; sized so the
                // tracker's inline-edit fields (nameField/totalField) fit the
                // task row's untouched 22pt content budget without growing it
                // (see the row-height comment on TrackerView's taskRow).
                .frame(width: 18, height: 18)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .animation(.easeOut(duration: 0.12), value: hovering)
        .onHover { inside in hovering = inside }
        .handCursor()
        .helpIfAny(help)
    }
}

/// SPEC: docs/spec.md — "Shared components", button order.
struct FieldCommitButtons: View {
    let onCommit: () -> Void
    let onCancel: () -> Void
    var lang: AppLanguage = L10n.current

    var body: some View {
        HStack(spacing: 2) {
            HoverIconButton(symbol: "xmark", action: onCancel,
                            help: L10n.t(.quitCancel, lang))
            HoverIconButton(symbol: "checkmark", action: onCommit,
                            help: L10n.t(.fieldCommit, lang))
        }
    }
}

/// Hover-only row delete. The row modules insert it IN FLOW — never as an
/// overlay — only while the row is hovered, so a non-hovered row reserves no
/// width and the row's trailing content (the tracker's time; nothing follows
/// it in to-dos) never moves and is never covered. Its own 22×22 hit area sits
/// entirely inside the row's flexible spacer gap, with the row's normal 6pt
/// HStack spacing separating it from its neighbors on both sides, so it can
/// never intercept a click meant for the time label beside it.
struct HoverDeleteX: View {
    let action: () -> Void
    /// What a ⌘-click does instead of `action`. The to-do list passes its
    /// delete here, so a hand that already knows what it wants skips the
    /// in-row confirm — the modifier IS the confirmation. nil = ⌘ changes
    /// nothing, and the row keeps its two-step delete.
    var commandAction: (() -> Void)? = nil
    var help: String?
    /// The button's box. 22pt matches a task row, whose leading circle already
    /// makes the row that tall; a shorter row (a line of a task's history) asks
    /// for a smaller one, or the ✕ would push the row taller the moment the
    /// pointer arrives.
    var size: CGFloat = 22

    var body: some View {
        Button {
            // The flags are read at click time rather than tracked: the button
            // has no event of its own to look at, and the modifier is held
            // for exactly as long as the click.
            if let commandAction, NSEvent.modifierFlags.contains(.command) {
                commandAction()
            } else {
                action()
            }
        } label: {
            Image(systemName: "xmark")
                .font(.system(size: size * 0.5, weight: .semibold))
                .foregroundStyle(Theme.textSecondary)
                .frame(width: size, height: size)
                .background(Theme.background, in: RoundedRectangle(cornerRadius: 5))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .hoverHighlight(4)
        .helpIfAny(help)
    }
}

/// The ✓ that ends a run. It sits beside the figure of a task in the middle of
/// one — running now, or paused part-way through — and closes it: what the run
/// collected stays in the history, and the row goes back to showing the
/// period's own sum. Unlike the hover ✕ it is always visible while a run is
/// open, because it is also the row's only sign that one IS open.
struct RunCommitButton: View {
    let action: () -> Void
    var help: String?

    var body: some View {
        Button(action: action) {
            Image(systemName: "checkmark")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Theme.accentGreen)
                // the same 22pt box the row's ✕ uses, so the two never disagree
                // about the row's height when both are on screen
                .frame(width: 22, height: 22)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .hoverHighlight(4)
        .helpIfAny(help)
    }
}

/// SPEC: docs/spec.md — "Shared components", button order.
struct RowDeleteConfirm: View {
    let lang: AppLanguage
    let onDelete: () -> Void
    let onCancel: () -> Void
    /// The ✕'s own width (`HoverDeleteX.size`), held dead at the trailing end.
    var reserve: CGFloat = 22

    var body: some View {
        HStack(spacing: 12) {
            Button(action: onCancel) {
                HoverLabel(text: L10n.t(.quitCancel, lang), size: 10, color: Theme.textTertiary)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .keyboardShortcut(.cancelAction)
            .help(L10n.t(.quitCancel, lang))
            Button(action: onDelete) {
                HoverLabel(text: L10n.t(.trackerDelete, lang), size: 10, color: Theme.accentRed)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help(L10n.t(.trackerDelete, lang))
            Color.clear.frame(width: reserve, height: 1)
        }
        // SPEC: docs/spec.md — Shared components, the confirm words never wrap.
        .lineLimit(1)
        .fixedSize(horizontal: true, vertical: false)
        .layoutPriority(2)
    }
}

/// SPEC: the marks at a row's tail — star, bell, note glyph — on one box and
/// one optical size, so they line up with each other and with the time.
enum RowMark {
    static let box: CGFloat = 14
    static let glyph: CGFloat = 10
    /// A star's optical centre sits above its box's — the two lower points are
    /// longer than the upper ones. Dropped by this, it centres on the bell.
    static let starDrop: CGFloat = 0.5
}

/// Shared geometry for the leading circle of the row modules (the tracker's
/// play/stop button and the to-do checkbox), so the two read as ONE control at
/// ONE size on the shared left column. The visible circle is `diameter`; both
/// modules LEFT-ALIGN it (not center it) in a `gutter`-wide leading slot, so its
/// visible edge sits exactly on the row's 2pt inset — the same line the module
/// subheader and the "+ new task" footer text start on, edge to edge, no gap.
/// This keeps the left edge and the gap-to-text identical between the two
/// modules, and leaves the tracker's long-run row inset (2 + gutter + 6 = 30pt,
/// which targets the task text past the circle, not the circle itself) unchanged.
enum RowCircle {
    static let diameter: CGFloat = 18   // between the old transport 22 and checkbox ~13
    /// The to-do checkbox is a RING, and a ring reads bigger than a disc of the
    /// same size — next to the tracker's filled play button it looked like a
    /// different control. 16pt is the optical match.
    static let checkboxDiameter: CGFloat = 16
    static let gutter: CGFloat = 22
    static let glyphSize: CGFloat = 9
    static let strokeWidth: CGFloat = 1.5
}

/// A play triangle drawn as a closed path rather than the SF glyph — lets the
/// corners come out rounded (see `PlayGlyph` below). `inset` is baked into the
/// path itself (not `.padding`) so a caller can size the stroke and the path
/// off the same box.
private struct PlayTriangleShape: Shape {
    var inset: CGFloat = 0
    /// SPEC: corner rounding, baked in so the glyph is filled ONCE (docs/spec.md).
    var round: CGFloat = 0

    func path(in rect: CGRect) -> Path {
        let triangle = corners(in: rect)
        guard round > 0 else { return triangle }
        let width = min(rect.width, rect.height) * round
        return triangle.union(triangle.strokedPath(
            StrokeStyle(lineWidth: width, lineJoin: .round)))
    }

    private func corners(in rect: CGRect) -> Path {
        let r = rect.insetBy(dx: inset, dy: inset)
        var path = Path()
        path.move(to: CGPoint(x: r.minX, y: r.minY))
        path.addLine(to: CGPoint(x: r.minX, y: r.maxY))
        path.addLine(to: CGPoint(x: r.maxX, y: r.midY))
        path.closeSubpath()
        return path
    }
}

/// The house rounded-corner play triangle — the ONE play glyph across the app
/// (the tracker/to-do transport, the main timer button, the torrent row control).
/// SF's `play.fill` is sharp-cornered; this one rounds its corners in the path
/// and fills once. Everything scales off `box`, so one `round` factor serves
/// every size; pause glyphs keep SF's `pause.fill`.
struct PlayGlyph: View {
    let color: Color
    var box: CGFloat
    /// Corner rounding, as a fraction of `box`: it sets the round-join stroke
    /// width, so a bigger fraction bulges the corners rounder. Tuned noticeably
    /// higher than the original 0.34 while the shape still reads as a play
    /// triangle down to the 18pt row circle.
    var round: CGFloat = 0.46

    var body: some View {
        PlayTriangleShape(inset: box * round / 2, round: round)
            .fill(color)
            .frame(width: box, height: box)
        // Optical centering: the triangle's mass sits toward its flat left
        // edge (the point only reaches the box's right edge at one pixel),
        // so a geometrically centered triangle reads left-heavy — nudge right.
        .offset(x: box * 0.06)
    }
}

/// A five-pointed star as a closed path, so its points can be rounded the way
/// the play triangle's corners are. SF's `star.fill` comes out needle-sharp
/// next to the house glyphs.
private struct StarShape: Shape {
    var inset: CGFloat = 0
    /// Corner rounding as a fraction of the box. The rounded outline is baked
    /// into the PATH (stroke it, then union with itself), so the shape can be
    /// filled once — filling and stroking separately made a translucent colour
    /// pile up along the rim and read as a glow.
    var round: CGFloat = 0

    func path(in rect: CGRect) -> Path {
        let star = points(in: rect)
        guard round > 0 else { return star }
        let width = min(rect.width, rect.height) * round
        return star.union(star.strokedPath(
            StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round)))
    }

    private func points(in rect: CGRect) -> Path {
        let box = rect.insetBy(dx: inset, dy: inset)
        let center = CGPoint(x: box.midX, y: box.midY)
        let outer = min(box.width, box.height) / 2
        let inner = outer * 0.42
        var path = Path()
        for step in 0..<10 {
            let radius = step.isMultiple(of: 2) ? outer : inner
            // start at the top point and walk clockwise
            let angle = -.pi / 2 + CGFloat(step) * .pi / 5
            let point = CGPoint(x: center.x + cos(angle) * radius,
                                y: center.y + sin(angle) * radius)
            step == 0 ? path.move(to: point) : path.addLine(to: point)
        }
        path.closeSubpath()
        return path
    }
}

/// The house star: filled or outlined, with rounded points. Same technique as
/// `PlayGlyph` — fill the path, then stroke it with a round join thick enough to
/// bulge the corners smooth.
struct StarGlyph: View {
    let color: Color
    var box: CGFloat
    var filled: Bool = true
    /// Point rounding as a fraction of `box`. Kept lower than the play glyph's:
    /// a star has ten corners, and rounding them as hard would turn it into a
    /// flower.
    var round: CGFloat = 0.16

    var body: some View {
        let shape = StarShape(inset: box * round / 2, round: round)
        Group {
            // Filled = a flat solid shape, nothing on top of it. Outlined = the
            // same rounded silhouette drawn as a thin line.
            if filled {
                shape.fill(color)
            } else {
                shape.stroke(color, style: StrokeStyle(lineWidth: max(1.1, box * 0.09),
                                                       lineCap: .round, lineJoin: .round))
            }
        }
        .frame(width: box, height: box)
    }
}

/// The panel's play/pause transport look, shared so the tracker's play/stop
/// button AND the to-do checkbox belong to one family at one `RowCircle.diameter`:
/// a circle that is FILLED (a solid disc, glyph knocked out in `glyphColor`) or
/// BORDERED (a ring in `strokeColor`, glyph — if any — in `glyphColor`). An empty
/// `systemName` draws no glyph (an unchecked box). Colors default to the timer
/// transport palette; the checkbox passes its own muted tokens. The "start"
/// glyph is our own rounded-corner triangle (`PlayGlyph`), not SF's
/// `play.fill` — pause keeps the SF `pause.fill` bars, whose caps are already
/// rounded via `.semibold`'s corner treatment.
struct TransportCircle: View {
    let systemName: String   // "play.fill" (start) / "pause.fill" (running) / "" (empty ring)
    let filled: Bool         // true = solid disc, false = ring
    var diameter: CGFloat = RowCircle.diameter
    var iconSize: CGFloat = RowCircle.glyphSize
    var fillColor: Color = Theme.playBg
    var strokeColor: Color = Theme.controlStroke
    var glyphColor: Color? = nil   // nil = playFg when filled, textPrimary when bordered

    var body: some View {
        let glyph = glyphColor ?? (filled ? Theme.playFg : Theme.textPrimary)
        Group {
            if systemName == "play.fill" {
                // Bigger than the 0.315 it shrank to, and LESS rounded with it:
                // at 0.46 the round join eats the tip and the top and bottom
                // corners, so growing the box only looked like growing the
                // width. A tighter join keeps the height the growth was meant
                // to buy.
                PlayGlyph(color: glyph, box: diameter * 0.38, round: 0.36)
            } else if systemName.isEmpty {
                Color.clear
            } else {
                Image(systemName: systemName)
                    .font(.system(size: iconSize, weight: .semibold))
                    .foregroundStyle(glyph)
            }
        }
        .frame(width: diameter, height: diameter)
        .background(filled ? fillColor : .clear, in: Circle())
        .overlay {
            // strokeBorder, not stroke: a centred stroke straddles the path and
            // grows the circle by its own width, which is half of why the ring
            // outsized the disc.
            if !filled { Circle().strokeBorder(strokeColor, lineWidth: RowCircle.strokeWidth) }
        }
        .contentShape(Circle())
    }
}

/// What happens to a picture that is not the frame's shape, drawn: the chosen
/// FRAME with a source-shaped picture inside it — filling it and spilling over
/// the edges (crop), sitting whole between empty bars (bars), or sitting whole
/// over a filled ground (blur). Three words are three guesses until you see
/// them, and a diagram that ignored the frame said even less.
struct FitGlyph: View {
    /// "fill" | "pad" | "blur" — the stored `convVideoFit` values.
    let fit: String
    /// The frame being produced. `.source` never reaches here: the fit row only
    /// exists once a shape has been chosen.
    let shape: VideoFrame.Shape

    /// Big enough to read at a glance — a vertical frame is narrow, so the box
    /// has to be generous or the diagram becomes two stripes.
    private static let box = CGSize(width: 62, height: 40)
    /// The picture inside is drawn as ordinary landscape footage.
    private static let sourceRatio: CGFloat = 16.0 / 9

    private var frameSize: CGSize {
        let ratio = CGFloat(shape.ratio ?? Double(Self.sourceRatio))
        let byHeight = CGSize(width: Self.box.height * ratio, height: Self.box.height)
        guard byHeight.width > Self.box.width else { return byHeight }
        return CGSize(width: Self.box.width, height: Self.box.width / ratio)
    }

    /// The source picture at the scale this fit gives it: covering the frame, or
    /// contained within it.
    private var pictureSize: CGSize {
        let frame = frameSize
        let scale = fit == "fill"
            ? max(frame.width / Self.sourceRatio, frame.height)
            : min(frame.width / Self.sourceRatio, frame.height)
        return CGSize(width: scale * Self.sourceRatio, height: scale)
    }

    var body: some View {
        let frame = frameSize
        let picture = pictureSize
        let outline = RoundedRectangle(cornerRadius: 3)
        ZStack {
            // the ground the bars show: empty for "bars", filled for "blur"
            if fit == "blur" {
                outline.fill(Theme.textSecondary.opacity(0.35))
            }
            Rectangle()
                .fill(Theme.textPrimary)
                .frame(width: picture.width, height: picture.height)
        }
        // the FRAME is what clips, so an overflowing picture is cut by it
        // instead of stretching the diagram (that made "crop" a plain white
        // rectangle with no frame at all)
        .frame(width: frame.width, height: frame.height)
        .clipShape(outline)
        .overlay(outline.stroke(Theme.textSecondary, lineWidth: 1))
        .frame(width: Self.box.width, height: Self.box.height)
    }
}

/// SPEC: docs/spec.md — "A right-click menu marks its row".
private struct MenuTargetOutline: ViewModifier {
    let radius: CGFloat
    /// A row inside a row (a torrent's file) outranks the row around it.
    let depth: Int
    @State private var hovered = false
    @State private var target = false
    @MainActor private static var deepest = -1

    func body(content: Content) -> some View {
        content
            .overlay {
                RoundedRectangle(cornerRadius: radius)
                    .stroke(Theme.textPrimary.opacity(0.55), lineWidth: 1)
                    .opacity(target ? 1 : 0)
                    .allowsHitTesting(false)
            }
            .onHover { hovered = $0 }
            .onReceive(NotificationCenter.default.publisher(for: NSMenu.didBeginTrackingNotification)) { _ in
                guard hovered else { return }
                Self.deepest = max(Self.deepest, depth)
                DispatchQueue.main.async { target = hovered && depth == Self.deepest }
            }
            .onReceive(NotificationCenter.default.publisher(for: NSMenu.didEndTrackingNotification)) { _ in
                Self.deepest = -1
                target = false
            }
    }
}

extension View {
    func menuTargetOutline(_ radius: CGFloat, depth: Int = 0) -> some View {
        modifier(MenuTargetOutline(radius: radius, depth: depth))
    }
}
