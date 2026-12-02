import AppKit
import Combine

/// Play/pause and click-through as their own menu bar icons while the prompter is open.
/// SPEC: docs/spec.md — "Prompter", menu bar controls.
@MainActor
final class PrompterMenuBarItems: NSObject {
    private let controller: PrompterController
    // The first item created sits rightmost, so play ends up on the left.
    private let clickThrough = PrompterMenuBarItems.makeItem("prompter.clickThrough")
    private let play = PrompterMenuBarItems.makeItem("prompter.play")
    private var observers: Set<AnyCancellable> = []
    private var language = L10n.current

    private(set) var isShown = false
    private(set) var playSymbol = "play.fill"

    init(controller: PrompterController) {
        self.controller = controller
        super.init()
        for (item, action) in [(play, #selector(togglePlay)), (clickThrough, #selector(toggleClickThrough))] {
            item.button?.target = self
            item.button?.action = action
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
                    self.refresh()
                }
            }
            .store(in: &observers)
    }

    isolated deinit {
        NSStatusBar.system.removeStatusItem(play)
        NSStatusBar.system.removeStatusItem(clickThrough)
    }

    private func refresh() {
        update(open: controller.state == .expanded, playing: controller.isPlaying, clickThrough: controller.clickThrough)
    }

    private func update(open: Bool, playing: Bool, clickThrough through: Bool) {
        isShown = open
        play.isVisible = open
        clickThrough.isVisible = open
        language = L10n.current
        playSymbol = playing ? "pause.fill" : "play.fill"
        let playLabel = PrompterCopy.text(playing ? .pause : .play, language)
        set(play, image: NSImage(systemSymbolName: playSymbol, accessibilityDescription: playLabel), label: playLabel)
        let throughLabel = PrompterCopy.text(.clickThrough, language)
        set(clickThrough, image: Self.clickThroughImage(on: through, label: throughLabel), label: throughLabel)
        clickThrough.button?.setAccessibilityValue(through ? "1" : "0")
        clickThrough.button?.setAccessibilitySelected(through)
    }

    /// Kept for the app's lifetime and only shown or hidden, so a place the user drags it to sticks.
    private static func makeItem(_ name: String) -> NSStatusItem {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.autosaveName = name
        item.isVisible = false
        return item
    }

    private func set(_ item: NSStatusItem, image: NSImage?, label: String) {
        guard let button = item.button else { return }
        image?.isTemplate = true
        button.image = image
        button.toolTip = label
        button.setAccessibilityLabel(label)
    }

    /// On: the glyph cut out of a filled rounded plate, a state the menu bar cannot clear the way it clears a highlight.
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
