import AppKit
import Combine

/// Play/pause and click-through next to the Hop icon while the prompter is open.
/// They live inside Hop's own menu bar item: separate items were placed by the system far from it.
/// SPEC: docs/spec.md — "Prompter", menu bar controls.
@MainActor
final class PrompterMenuBarItems: NSObject {
    private let controller: PrompterController
    private let place: (NSView?) -> Void
    let view = NSView(frame: NSRect(x: 0, y: 0, width: PrompterMenuBarItems.slot * 2, height: 22))
    let playButton = PrompterMenuBarItems.makeButton(x: 0)
    let clickThroughButton = PrompterMenuBarItems.makeButton(x: PrompterMenuBarItems.slot)
    private var observers: Set<AnyCancellable> = []
    private var language = L10n.current

    private(set) var isShown = false
    private(set) var playSymbol = "play.fill"

    private static let slot: CGFloat = 24

    init(controller: PrompterController, place: @escaping (NSView?) -> Void) {
        self.controller = controller
        self.place = place
        super.init()
        for (button, action) in [(playButton, #selector(togglePlay)), (clickThroughButton, #selector(toggleClickThrough))] {
            button.target = self
            button.action = action
            view.addSubview(button)
        }
        controller.$state.combineLatest(controller.$isPlaying, controller.$clickThrough)
            .sink { [weak self] state, playing, through in
                self?.update(open: state == .expanded, playing: playing, clickThrough: through)
            }
            .store(in: &observers)
        NotificationCenter.default.publisher(for: UserDefaults.didChangeNotification)
            .sink { [weak self] _ in
                MainActor.assumeIsolated {
                    guard let self, L10n.current != self.language else { return }
                    self.update(open: self.controller.state == .expanded, playing: self.controller.isPlaying,
                                clickThrough: self.controller.clickThrough)
                }
            }
            .store(in: &observers)
    }

    private func update(open: Bool, playing: Bool, clickThrough through: Bool) {
        if open != isShown { place(open ? view : nil) }
        isShown = open
        language = L10n.current
        playSymbol = playing ? "pause.fill" : "play.fill"
        let playLabel = PrompterCopy.text(playing ? .pause : .play, language)
        set(playButton, image: NSImage(systemSymbolName: playSymbol, accessibilityDescription: playLabel), label: playLabel)
        let throughLabel = PrompterCopy.text(.clickThrough, language)
        set(clickThroughButton, image: Self.clickThroughImage(on: through, label: throughLabel), label: throughLabel)
        clickThroughButton.setAccessibilityValue(through ? "1" : "0")
        clickThroughButton.setAccessibilitySelected(through)
    }

    private static func makeButton(x: CGFloat) -> NSButton {
        let button = NSButton(frame: NSRect(x: x, y: 0, width: slot, height: 22))
        button.isBordered = false
        button.imagePosition = .imageOnly
        button.imageScaling = .scaleNone
        button.setButtonType(.momentaryChange)
        return button
    }

    private func set(_ button: NSButton, image: NSImage?, label: String) {
        image?.isTemplate = true
        button.image = image
        button.toolTip = label
        button.setAccessibilityLabel(label)
    }

    /// On: the glyph cut out of a filled rounded plate, so the state reads without a highlight.
    static func clickThroughImage(on: Bool, label: String) -> NSImage? {
        guard let symbol = NSImage(systemSymbolName: "cursorarrow.rays", accessibilityDescription: label) else { return nil }
        guard on else { return symbol }
        let side: CGFloat = 18
        let image = NSImage(size: NSSize(width: side, height: side), flipped: false) { rect in
            NSColor.black.setFill()
            NSBezierPath(roundedRect: rect, xRadius: 4, yRadius: 4).fill()
            let glyph = symbol.withSymbolConfiguration(.init(pointSize: 11, weight: .semibold)) ?? symbol
            let size = glyph.size
            glyph.draw(in: NSRect(x: rect.midX - size.width / 2, y: rect.midY - size.height / 2,
                                  width: size.width, height: size.height),
                       from: .zero, operation: .destinationOut, fraction: 1)
            return true
        }
        image.accessibilityDescription = label
        return image
    }

    @objc private func togglePlay() { controller.togglePlay() }
    @objc private func toggleClickThrough() { controller.toggleClickThrough() }
}
