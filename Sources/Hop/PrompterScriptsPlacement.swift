import AppKit

/// Where the scripts window opens: centred on the prompter's screen, or beside the prompter panel
/// on the side with more room if they would overlap.
/// SPEC: docs/spec.md — "Prompter", scripts window placement.
enum PrompterScriptsPlacement {
    static let gap: CGFloat = 12
    static let minHeight: CGFloat = 320

    static func frame(size: NSSize, visibleFrame: NSRect, avoiding panel: NSRect?) -> NSRect {
        let fitted = NSSize(width: min(size.width, visibleFrame.width), height: min(size.height, visibleFrame.height))
        var rect = NSRect(x: visibleFrame.midX - fitted.width / 2, y: visibleFrame.midY - fitted.height / 2,
                          width: fitted.width, height: fitted.height)
        if let panel, rect.intersects(panel) {
            let below = panel.minY - gap - visibleFrame.minY
            let above = visibleFrame.maxY - panel.maxY - gap
            let room = max(below, above)
            rect.size.height = min(fitted.height, max(room, min(minHeight, fitted.height)))
            rect.origin.y = below >= above
                ? max(visibleFrame.minY, panel.minY - gap - rect.height)
                : min(visibleFrame.maxY - rect.height, panel.maxY + gap)
        }
        return rect
    }

    static let contentSize = NSSize(width: 760, height: 480)

    @MainActor
    static func place(_ window: NSWindow) {
        let panel = NSApp.windows.first { $0 is PrompterPanel && $0.isVisible }
        guard let screen = panel?.screen ?? NSScreen.main ?? NSScreen.screens.first else { return }
        let rect = frame(size: window.frameRect(forContentRect: NSRect(origin: .zero, size: contentSize)).size, visibleFrame: screen.visibleFrame, avoiding: panel?.frame)
        window.setFrame(rect, display: false)
    }
}
