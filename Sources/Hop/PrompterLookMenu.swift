import AppKit
import HopCore
import SwiftUI

/// A titled row of chips, the way Hop's settings offer a choice.
struct PrompterChoices<Option: Hashable>: ThemeScoped {
    let title: String
    let options: [Option]
    let selected: Option
    var enabled = true
    let name: (Option) -> String
    let id: (Option) -> String
    let pick: (Option) -> Void

    var scopedBody: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(Theme.font(.body)).foregroundStyle(enabled ? Theme.textPrimary : Theme.disabledForeground)
            HStack(spacing: 6) {
                ForEach(options, id: \.self) { option in
                    SettingChip(name(option), active: option == selected, enabled: enabled) { pick(option) }
                        .accessibilityIdentifier(id(option))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct PrompterSwitchRow: ThemeScoped {
    let title: String
    let isOn: Binding<Bool>
    let id: String

    var scopedBody: some View {
        HStack {
            Text(title).font(Theme.font(.body)).foregroundStyle(Theme.textPrimary)
            Spacer(minLength: 8)
            Theme.MiniSwitch(isOn: isOn)
        }
        .accessibilityIdentifier("prompter.settings.\(id)")
    }
}

struct PrompterSliderRow: ThemeScoped {
    let title: String
    let shown: String
    let range: ClosedRange<Int>
    let value: Binding<Int>
    let id: String
    var enabled = true

    var scopedBody: some View {
        HStack(spacing: 8) {
            Text(title).font(Theme.font(.body)).foregroundStyle(Theme.textPrimary)
            Spacer(minLength: 8)
            MiniSlider(value: value, range: range, width: 120, showsNumber: false, accessibilityName: title)
            Text(shown)
                .font(Theme.font(.caption, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)
                .frame(width: 48, alignment: .trailing)
        }
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.45)
        .accessibilityIdentifier("prompter.settings.\(id)")
    }
}

extension PrompterController {
    func binding(_ keyPath: WritableKeyPath<PrompterAppearance, Int>, scale: Int = 1) -> Binding<Int> {
        Binding(get: { self.appearance[keyPath: keyPath] / scale },
                set: { value in self.updateAppearance { $0[keyPath: keyPath] = value * scale } })
    }

    func binding(_ keyPath: WritableKeyPath<PrompterAppearance, Bool>) -> Binding<Bool> {
        Binding(get: { self.appearance[keyPath: keyPath] },
                set: { value in self.updateAppearance { $0[keyPath: keyPath] = value } })
    }
}

/// The look rows shared by the panel's "Aa" menu and the module page.
struct PrompterLookRows: View {
    @ObservedObject var prompter: PrompterController
    var lang: AppLanguage

    private func t(_ key: PrompterText) -> String { PrompterCopy.text(key, lang) }

    var body: some View {
        let look = prompter.appearance
        let glass = look.style != .island
        PrompterChoices(title: t(.style), options: PrompterStyle.allCases, selected: look.style,
                        name: { PrompterCopy.styleName($0, lang) }, id: { "prompter.settings.style.\($0.rawValue)" }) { style in
            prompter.updateAppearance { $0.style = style }
        }
        PrompterChoices(title: t(.tone), options: PrompterTone.allCases, selected: look.tone,
                        name: { PrompterCopy.toneName($0, lang) }, id: { "prompter.settings.tone.\($0.rawValue)" }) { tone in
            prompter.updateAppearance { $0.tone = tone }
        }
        if glass {
            PrompterSliderRow(title: t(.dim), shown: "\(look.dim) %", range: 0...20,
                              value: prompter.binding(\.dim, scale: 5), id: "dim")
            PrompterSliderRow(title: t(.blur), shown: "\(look.blur) %", range: 0...20,
                              value: prompter.binding(\.blur, scale: 5), id: "blur")
        }
        PrompterSwitchRow(title: t(.readingLine), isOn: prompter.binding(\.readingLine), id: "readingLine")
        if look.readingLine {
            PrompterSliderRow(title: t(.readingMarks), shown: "\(look.marks) %", range: 0...10,
                              value: prompter.binding(\.marks, scale: 10), id: "marks")
        }
    }
}

/// The panel's "Aa" menu: Hop's chips, sliders and switch on Hop's panel background.
struct PrompterLookMenu: ThemeScoped {
    @ObservedObject var prompter: PrompterController
    var lang: AppLanguage
    var openAllSettings: () -> Void

    static let width: CGFloat = 410

    private func t(_ key: PrompterText) -> String { PrompterCopy.text(key, lang) }

    var scopedBody: some View {
        VStack(alignment: .leading, spacing: 14) {
            PrompterLookRows(prompter: prompter, lang: lang)
            PrompterFontPicker(prompter: prompter, lang: lang, inline: true)
            PrompterSwitchRow(title: t(.sideProgress), isOn: prompter.binding(\.sideProgress), id: "sideProgress")
            Rectangle().fill(Theme.divider).frame(height: 1)
            Button(action: openAllSettings) {
                HStack(spacing: 6) {
                    Text(t(.allSettings))
                    Spacer(minLength: 8)
                    Image(systemName: "chevron.forward").font(Theme.font(.micro))
                }
                .font(Theme.font(.body)).foregroundStyle(Theme.textPrimary)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain).hoverDim()
            .accessibilityIdentifier("prompter.settings.all")
        }
        .padding(16)
        .frame(width: Self.width)
        .fixedSize(horizontal: false, vertical: true)
        .background(Theme.panelBackground)
        .hopLayoutDirection()
    }
}

/// Holds the "Aa" menu. A non-activating panel rather than a popover: a popover window takes focus
/// when clicked, and the app the user is presenting from would lose it mid-call.
@MainActor
final class PrompterLookMenuWindow: NSPanel {
    private var monitors: [Any] = []
    /// The button that opened the menu: its own click toggles the menu, so it is not an outside click.
    private var anchor: NSRect = .zero
    private var content: CGSize
    var onClose: () -> Void = {}

    init(content menu: some View) {
        // Black in both themes (Anton, 2026-12-03), from the first measurement on and for this window only.
        let content = menu.environment(\.themeDark, true)
        // The first size, before the rows have been laid out in the window: a scroll view has no height of its own.
        self.content = NSHostingView(rootView: AnyView(content)).fittingSize
        super.init(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        level = NSWindow.Level(rawValue: NSWindow.Level.statusBar.rawValue + 2)
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        hidesOnDeactivate = false
        isReleasedWhenClosed = false
        sharingType = .none
        appearance = NSAppearance(named: .darkAqua)
        // The rows scroll when the space under the panel is shorter than the menu.
        let host = NSHostingView(rootView: AnyView(ScrollView(.vertical) {
            content.background(GeometryReader { Color.clear.preference(key: PrompterMenuSize.self, value: $0.size) })
        }
        .scrollBounceBehavior(.basedOnSize)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .onPreferenceChange(PrompterMenuSize.self) { [weak self] size in
            MainActor.assumeIsolated { self?.fit(size) }
        }))
        host.wantsLayer = true
        // The window's height is set by `frame(content:below:area:)`, not by the content's ideal size.
        host.sizingOptions = []
        contentView = host
    }

    /// Rows come and go with the style and the font list, so the menu follows the rows it shows.
    private func fit(_ size: CGSize) {
        guard size.height > 0, size != content else { return }
        content = size
        if anchor != .zero, let screen { place(below: anchor, on: screen) }
    }

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }

    override func cancelOperation(_ sender: Any?) { dismiss() }

    /// Under `anchor` (screen coordinates), or above it when there is no room below.
    func show(below anchor: NSRect, on screen: NSScreen) {
        appearance = NSAppearance(named: .darkAqua)
        place(below: anchor, on: screen)
        orderFrontRegardless()
        // The menu never takes the keyboard, so Esc is watched rather than received.
        let event: (NSEvent) -> Void = { [weak self] event in
            MainActor.assumeIsolated {
                guard let self else { return }
                if event.type == .keyDown {
                    if event.keyCode == 53 { self.dismiss() }
                    return
                }
                let point = NSEvent.mouseLocation
                guard !NSMouseInRect(point, self.frame, false), !NSMouseInRect(point, self.anchor, false) else { return }
                self.dismiss()
            }
        }
        let kinds: NSEvent.EventTypeMask = [.leftMouseDown, .rightMouseDown, .keyDown]
        if let global = NSEvent.addGlobalMonitorForEvents(matching: kinds, handler: event) {
            monitors.append(global)
        }
        if let local = NSEvent.addLocalMonitorForEvents(matching: kinds, handler: { [weak self] incoming in
            if incoming.window !== self || incoming.type == .keyDown { event(incoming) }
            return incoming
        }) {
            monitors.append(local)
        }
    }

    /// Follows the button when the panel moves or changes size under an open menu.
    func place(below anchor: NSRect, on screen: NSScreen) {
        self.anchor = anchor
        setFrame(Self.frame(content: content, below: anchor, area: screen.visibleFrame), display: true)
    }

    /// Under the button when the whole menu fits there, else over it when it fits there; otherwise the menu
    /// is lifted until it fits the screen. It scrolls only when it is taller than the screen's visible
    /// area `area`.
    static func frame(content: CGSize, below anchor: NSRect, area: NSRect) -> NSRect {
        let gap: CGFloat = 6, margin: CGFloat = 4
        let below = anchor.minY - gap - (area.minY + margin)
        let above = area.maxY - margin - (anchor.maxY + gap)
        let height = max(0, min(content.height, area.height - margin * 2))
        let y: CGFloat
        if height <= below {
            y = anchor.minY - gap - height
        } else if height <= above {
            y = anchor.maxY + gap
        } else {
            y = area.minY + margin
        }
        let x = min(max(area.minX + margin, anchor.midX - content.width / 2), area.maxX - content.width - margin)
        return NSRect(x: x, y: y, width: content.width, height: height)
    }

    func dismiss() {
        monitors.forEach(NSEvent.removeMonitor)
        monitors = []
        guard isVisible else { return }
        orderOut(nil)
        onClose()
    }
}

private struct PrompterMenuSize: PreferenceKey {
    static let defaultValue = CGSize.zero
    static func reduce(value: inout CGSize, nextValue: () -> CGSize) { value = nextValue() }
}
