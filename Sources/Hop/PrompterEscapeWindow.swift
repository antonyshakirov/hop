import AppKit
import HopCore

/// While the panel lets clicks through, it cannot be clicked, and the menu bar may hide its items.
/// This opaque pair by the card always takes clicks: start or stop the text, and turn click-through off.
/// SPEC: docs/spec.md — "Prompter", click-through.
@MainActor
final class PrompterEscapeWindow: NSPanel {
    static let gap: CGFloat = 8
    private static let padding: CGFloat = 6
    private let playButton: PrompterButton
    private let release: PrompterButton
    private let controller: PrompterController

    init(controller: PrompterController) {
        self.controller = controller
        playButton = PrompterButton(symbol: "play.fill", label: "") { [weak controller] in controller?.togglePlay() }
        release = PrompterButton(symbol: "cursorarrow.rays", label: "") { [weak controller] in controller?.toggleClickThrough() }
        super.init(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        level = NSWindow.Level(rawValue: NSWindow.Level.statusBar.rawValue + 2)
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        hidesOnDeactivate = false
        isMovable = false
        isReleasedWhenClosed = false
        sharingType = .none

        release.setAccessibilityIdentifier("prompter.escape.clickThrough")
        playButton.setAccessibilityIdentifier("prompter.escape.play")
        let stack = NSStackView(views: [playButton, release])
        stack.spacing = 4
        stack.translatesAutoresizingMaskIntoConstraints = false
        let side = PrompterButton.side + Self.padding * 2
        let plate = PrompterPlate(tint: NSColor(white: 0.08, alpha: 0.94), radius: side / 2, hairline: 0.12)
        plate.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: plate.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: plate.centerYAnchor),
        ])
        contentView = plate
        setContentSize(Self.size)
    }

    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }

    static var size: NSSize {
        NSSize(width: PrompterButton.side * 2 + 4 + padding * 2, height: PrompterButton.side + padding * 2)
    }

    /// Centred under the card, or over it when the card sits at the bottom of the screen.
    /// `area` is the screen's visible frame.
    static func frame(card: NSRect, area: NSRect) -> NSRect {
        let x = min(max(area.minX + 4, card.midX - size.width / 2), area.maxX - size.width - 4)
        let under = card.minY - gap - size.height
        let y = under >= area.minY + 4 ? under : card.maxY + gap
        return NSRect(origin: NSPoint(x: x, y: y), size: size)
    }

    func refresh() {
        let lang = L10n.current
        let playing = controller.isPlaying
        playButton.setSymbol(playing ? "pause.fill" : "play.fill",
                             label: PrompterCopy.text(playing ? .pause : .play, lang))
        release.setSymbol("cursorarrow.rays", label: PrompterCopy.text(.clickThrough, lang))
    }
}
