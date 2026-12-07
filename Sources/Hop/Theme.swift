import SwiftUI
import HopPluginAPI

enum Theme {
    static var pluginOverlay: PluginTheme?
    static func pluginColor(_ token: String) -> Color? {
        guard let raw = (isDark ? pluginOverlay?.dark : pluginOverlay?.light)?[token],
              let rgb = UInt32(raw.dropFirst(), radix: 16) else { return nil }
        return Color(red: Double((rgb >> 16) & 255) / 255, green: Double((rgb >> 8) & 255) / 255, blue: Double(rgb & 255) / 255)
    }
    static let themeKey = "appTheme" // auto | dark | light
    /// Transparent margin a floating card's window keeps around it, so its
    /// shadow fades out inside the window instead of ending on a straight edge.
    static let floatingShadowRoom: CGFloat = 28
    /// Kept up to date by the system theme change observer.
    static var systemDark = true

    /// Set only while a view inside a `\.themeDark` subtree builds its body (see `ThemeScope`).
    private(set) static var scopedDark: Bool?

    static func scoped<V>(_ dark: Bool?, _ build: () -> V) -> V {
        guard let dark else { return build() }
        let outer = scopedDark
        scopedDark = dark
        defer { scopedDark = outer }
        return build()
    }

    static var isDark: Bool {
        if let scopedDark { return scopedDark }
        switch UserDefaults.standard.string(forKey: themeKey) ?? "auto" {
        case "dark": return true
        case "light": return false
        default: return systemDark
        }
    }

    static var background: Color { pluginColor("background") ?? (isDark ? Color(white: 0.045) : Color(red: 0.973, green: 0.968, blue: 0.955)) } // light theme: warm, near-white
    static var dotBright: Color { isDark ? .white : Color(white: 0.05) }
    static var dotHalo: Color { isDark ? Color.white.opacity(0.16) : .clear } // halos look smeared on light backgrounds
    static var dotDim: Color { isDark ? Color.white.opacity(0.30) : Color.black.opacity(0.27) }
    static var dotOff: Color { isDark ? Color.white.opacity(0.02) : Color.black.opacity(0.022) }
    static var textPrimary: Color { pluginColor("foreground") ?? (isDark ? Color.white.opacity(0.92) : Color.black.opacity(0.88)) }
    static var textSecondary: Color { pluginColor("secondary") ?? (isDark ? Color.white.opacity(0.66) : Color.black.opacity(0.68)) }
    /// Long help text: noticeably lighter than secondary — readable without glare.
    static var docText: Color { isDark ? Color.white.opacity(0.70) : Color.black.opacity(0.75) }
    /// List text (clipboard): gray rows are hard to read in the light theme.
    static var listText: Color { isDark ? Color.white.opacity(0.62) : Color.black.opacity(0.78) }
    static var textTertiary: Color { isDark ? Color.white.opacity(0.44) : Color.black.opacity(0.52) }
    static var disabledForeground: Color { Color(white: isDark ? 0.28 : 0.66) }
    static var disabledTrack: Color { Color(white: isDark ? 0.10 : 0.90) }
    static var disabledFill: Color { Color(white: isDark ? 0.20 : 0.77) }
    static var disabledSurface: Color { Color(white: isDark ? 0.07 : 0.94) }
    static var disabledStroke: Color { Color(white: isDark ? 0.13 : 0.84) }
    static func sliderThumb(dimmed: Bool) -> Color {
        Color(white: isDark ? (dimmed ? 0.42 : 0.96) : (dimmed ? 0.58 : 0.20))
    }
    static var controlStroke: Color { isDark ? Color.white.opacity(0.2) : Color.black.opacity(0.28) }
    static var divider: Color { pluginColor("line") ?? (isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.1)) }

    // fill backgrounds
    static var chipBg: Color { isDark ? Color.white.opacity(0.09) : Color.black.opacity(0.11) }
    static var fieldBg: Color { isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.06) }
    static var rowBg: Color { pluginColor("surface") ?? (isDark ? Color.white.opacity(0.045) : Color.black.opacity(0.032)) }
    static var hoverBg: Color { isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.06) }
    static var switchOffBg: Color { isDark ? Color.white.opacity(0.14) : Color.black.opacity(0.15) }
    static var playBg: Color { isDark ? .white : Color(white: 0.1) }
    static var playFg: Color { isDark ? .black : .white }
    /// Solid ink for a glyph drawn as fill AND stroke of one colour (the house
    /// play triangle). A translucent colour doubles up where the two overlap
    /// and the difference reads as an outline around the shape — so those
    /// glyphs take solid ink and wear their transparency on the outside.
    static var glyphInk: Color { isDark ? .white : .black }
    /// The opacity that makes `glyphInk` match `textSecondary`.
    static var glyphInkSecondary: Double { isDark ? 0.66 : 0.68 }
    /// Accent for "currently editing / awake active" — yellow;
    /// in the light theme it is dark gold (accentYellow adapts on its own).
    static var editing: Color { accentYellow }

    /// Panel background: base color + barely visible grain (film vibe).
    static var panelBackground: some View {
        ZStack {
            background
            NoiseOverlay()
        }
    }

    /// The panel is set in a monospaced face. That is right for Latin and
    /// Cyrillic, but a fixed-width cell per glyph pulls a cursive script apart:
    /// Arabic, Persian and Urdu letters must join, and Hebrew is drawn for
    /// proportional metrics too. Those languages get the proportional system
    /// face with monospaced digits, so figures still hold their column and the
    /// timer does not jitter.
    static func mono(_ size: CGFloat, weight: Font.Weight = .medium) -> Font {
        let size = size * (pluginOverlay?.fontScale ?? 1)
        return L10n.current.isRTL
            ? .system(size: size, weight: weight).monospacedDigit()
            : .system(size: size, weight: weight, design: .monospaced)
    }

    /// Long-form reading face: proportional system font with monospaced
    /// digits. Mono is for data — figures, paths, key caps — but prose set
    /// in a fixed-width face reads measurably slower, so the handbook and
    /// onboarding paragraphs take this instead.
    static func prop(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        let size = size * (pluginOverlay?.fontScale ?? 1)
        return .system(size: size, weight: weight).monospacedDigit()
    }

    /// The type scale: named size bands so a text size is a decision, not a
    /// literal. `mono(_:)` stays for one-off display numerals (timers, big
    /// readouts); anything that is text picks a role. A role names the band —
    /// the weight still names the emphasis.
    enum TextRole {
        case micro    // 9 — the floor: badges, fine print, dense metadata
        case caption  // 10 — hints, secondary labels
        case callout  // 11 — descriptions, list subtitles
        case body     // 12 — default reading text
        case title    // 13 — headers, emphasized rows
        case display  // 15 — section titles, empty states

        var size: CGFloat {
            switch self {
            case .micro: 9
            case .caption: 10
            case .callout: 11
            case .body: 12
            case .title: 13
            case .display: 15
            }
        }
    }

    static func font(_ role: TextRole, weight: Font.Weight = .medium) -> Font {
        mono(role.size, weight: weight)
    }

    // Mini toggle in the panel style (the system Toggle does not render in
    // ImageRenderer and clashes with the dark style)
    struct MiniSwitch: ThemeScoped {
        @Binding var isOn: Bool
        var tint: Color = Theme.accentGreen

        var scopedBody: some View {
            Button {
                isOn.toggle()
            } label: {
                ZStack(alignment: isOn ? .trailing : .leading) {
                    // both states are the same size (30×18); off = a plain
                    // capsule with no stroke, like the native macOS switch
                    Capsule()
                        .fill(isOn ? tint : Theme.switchOffBg)
                        .frame(width: 30, height: 18)
                    Circle()
                        .fill(.white)
                        .frame(width: 14, height: 14)
                        .padding(2)
                        .shadow(color: .black.opacity(0.3), radius: 1, y: 0.5)
                }
                .contentShape(Capsule())
            }
            .buttonStyle(.plain)
        }
    }

    // Hover highlight — applied to every clickable element
    struct HoverHighlight: ViewModifier {
        @Environment(\.isEnabled) private var controlsEnabled
        var cornerRadius: CGFloat = 6
        /// How far the highlight bleeds OUTWARD past the content, sideways
        /// only. A full-width row starts on the panel's own inset, so without
        /// this the highlight's edge lands exactly on the first glyph and on
        /// the panel's border at once, which reads as a box someone forgot to
        /// pad. Drawn in the background, so it never moves the layout.
        var bleed: CGFloat = 0
        @State private var hovering = false

        func body(content: Content) -> some View {
            ThemeScope {
                content
                    .background(
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .fill(hovering && controlsEnabled ? Theme.hoverBg : .clear)
                            .padding(.horizontal, -bleed)
                    )
                    .animation(.easeOut(duration: 0.12), value: hovering)
                    .onHover { inside in hovering = inside }
                    .handCursor()
            }
        }
    }

    // Native Apple system colors
    static let accentBlue = Color(nsColor: .systemBlue)
    static let accentCyan = Color(nsColor: .systemCyan)
    static let accentGreen = Color(nsColor: .systemGreen)
    static var accentYellow: Color {
        // light theme: dark yellow (goldenrod) — readable without turning orange
        pluginColor("accent") ?? (isDark ? Color(nsColor: .systemYellow) : Color(red: 0.85, green: 0.53, blue: 0.0)) // light: amber, not brown
    }
    static var accentOrange: Color {
        // light: a notch darker than system orange — reads better on the
        // light panel and matches the converter progress row
        isDark ? Color(nsColor: .systemOrange) : Color(red: 0.72, green: 0.38, blue: 0.02)
    }
    static var accentRed: Color {
        // system red glares on a light background — darken it
        isDark ? Color(nsColor: .systemRed) : Color(red: 0.85, green: 0.30, blue: 0.04)
    }
    static let accentPurple = Color(nsColor: .systemPurple)

    // Monitor row-icon colors with their own light-theme tuning: the shared
    // accent tokens are calibrated for VALUES (thresholds, converter
    // progress), and on icons they read brown (power) or washed out (health).
    /// The power bolt: a bright amber-orange, clearly apart from the
    /// goldenrod disk icon (two "different oranges" read as a mistake).
    static var iconPower: Color {
        isDark ? Color(nsColor: .systemOrange) : Color(red: 0.93, green: 0.52, blue: 0.08)
    }
    /// The health heart: a saturated true red, not the muted value-red.
    static var iconHealth: Color {
        isDark ? Color(nsColor: .systemRed) : Color(red: 0.86, green: 0.17, blue: 0.12)
    }

    /// Second shade for graphs: the same color at a different lightness with
    /// full opacity — both lines carry equal visual weight.
    static func graphShade(_ base: Color) -> Color {
        let ns = NSColor(base)
        let blended = ns.blended(withFraction: isDark ? 0.5 : 0.42,
                                 of: isDark ? .white : .black) ?? ns
        return Color(nsColor: blended)
    }
}

extension View {
    func hoverHighlight(_ cornerRadius: CGFloat = 6, bleed: CGFloat = 0) -> some View {
        modifier(Theme.HoverHighlight(cornerRadius: cornerRadius, bleed: bleed))
    }

    /// Hover without a background — brightness only: no layout shifts, no confused alignment.
    func hoverDim() -> some View {
        modifier(Theme.HoverDim())
    }
}

/// WORKAROUND: a cursor rect counts only for the view the pointer hits, and this
/// one is hit by nothing so the clicks reach the button — the rect never showed
/// the hand and the hosting view kept the arrow (Anton, 2026-09-15). So the hand
/// is set on every move, as `ToolCursor` does, and again whenever the view is
/// rebuilt or moved under a pointer that has not moved, which gets no `onHover`
/// (the onboarding lost the hand that way, 2026-09-09).
struct HandCursorArea: NSViewRepresentable {
    @Environment(\.isEnabled) private var isEnabled

    final class Area: NSView {
        struct PointerState {
            let windowVisible: Bool
            let frontWindowNumber: Int
            let location: NSPoint
        }

        private var area: NSTrackingArea?
        private var refreshPending = false
        var isEnabled = true
        var pointerState: (NSWindow) -> PointerState = { window in
            let location = NSEvent.mouseLocation
            return PointerState(windowVisible: window.isVisible,
                frontWindowNumber: NSWindow.windowNumber(at: location, belowWindowWithWindowNumber: 0),
                location: location)
        }
        var setCursor: (NSCursor) -> Void = { $0.set() }

        /// The clicks belong to the SwiftUI button this sits behind.
        override func hitTest(_ point: NSPoint) -> NSView? { nil }

        override func updateTrackingAreas() {
            super.updateTrackingAreas()
            if let area { removeTrackingArea(area) }
            let fresh = NSTrackingArea(
                rect: bounds,
                options: [.mouseMoved, .mouseEnteredAndExited, .cursorUpdate,
                          .activeAlways, .inVisibleRect],
                owner: self
            )
            addTrackingArea(fresh)
            area = fresh
            refreshCursor()
        }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            refreshCursor()
        }

        func recheck() {
            guard let window, !isHiddenOrHasHiddenAncestor else { return }
            let pointer = pointerState(window)
            guard pointer.windowVisible,
                  pointer.frontWindowNumber == window.windowNumber else { return }
            let point = convert(window.convertPoint(fromScreen: pointer.location), from: nil)
            guard visibleRect.contains(point) else { return }
            setCursor(isEnabled ? NSCursor.pointingHand : NSCursor.arrow)
        }

        func refreshCursor() {
            recheck()
            guard !refreshPending else { return }
            refreshPending = true
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                self.refreshPending = false
                self.recheck()
            }
        }

        override func mouseEntered(with event: NSEvent) { refreshCursor() }
        override func mouseMoved(with event: NSEvent) { recheck() }
        override func cursorUpdate(with event: NSEvent) { recheck() }

        override func mouseExited(with event: NSEvent) {
            if let contentView = window?.contentView {
                window?.invalidateCursorRects(for: contentView)
            }
        }
    }

    func makeNSView(context: Context) -> Area {
        let view = Area()
        view.isEnabled = isEnabled
        return view
    }

    func updateNSView(_ nsView: Area, context: Context) {
        nsView.isEnabled = isEnabled
        nsView.refreshCursor()
    }
}

extension View {
    /// The pointer says the thing is clickable, and keeps saying it after a
    /// rebuild. SPEC: docs/spec.md — "The pointer over a control".
    /// Nothing hovers in a picture, and ImageRenderer paints a yellow 🚫 where
    /// it cannot draw the cursor rect's NSView.
    @ViewBuilder func handCursor() -> some View {
        if Snapshot.active { self } else { background(HandCursorArea()) }
    }
}

extension Theme {
    struct HoverDim: ViewModifier {
        @State private var hovering = false

        func body(content: Content) -> some View {
            content
                .opacity(hovering ? 0.65 : 1)
                .animation(.easeOut(duration: 0.12), value: hovering)
                .onHover { inside in hovering = inside }
                .handCursor()
        }
    }
}

private struct ThemeDarkKey: EnvironmentKey { static let defaultValue: Bool? = nil }

extension EnvironmentValues {
    /// A subtree that is dark (or light) whatever the app theme says: the prompter's "Aa" menu.
    var themeDark: Bool? {
        get { self[ThemeDarkKey.self] }
        set { self[ThemeDarkKey.self] = newValue }
    }
}

/// Theme colours are read from statics while a body builds, so the override is applied around that build.
/// A view whose body (or lazy row closure) reads `Theme` and may sit under `\.themeDark` goes through this.
struct ThemeScope<Content: View>: View {
    @Environment(\.themeDark) private var dark
    let build: () -> Content

    var body: some View { Theme.scoped(dark, build) }
}

protocol ThemeScoped: View {
    associatedtype Scoped: View
    @ViewBuilder var scopedBody: Scoped { get }
}

extension ThemeScoped {
    var body: some View { ThemeScope { scopedBody } }
}
