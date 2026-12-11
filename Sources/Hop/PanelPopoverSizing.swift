import AppKit

@MainActor
enum PanelPopoverSizing {
    // AppKit's full-size content includes the chrome on macOS 27. Until the
    // popover has a window, its hosting view does not report the insets.
    private static let estimatedChrome: CGFloat = 26

    static func chrome(of view: NSView) -> NSSize {
        let insets = view.safeAreaInsets
        return NSSize(width: insets.left + insets.right, height: insets.top + insets.bottom)
    }

    @discardableResult
    static func apply(_ desired: NSSize, to popover: NSPopover) -> Bool {
        guard desired.width > 0, desired.height > 0 else { return false }

        var size = desired
        if popover.hasFullSizeContent, let view = popover.contentViewController?.view {
            // Once attached, the measured insets are the truth even when zero.
            let inset = view.window == nil ? NSSize(width: estimatedChrome, height: estimatedChrome) : Self.chrome(of: view)
            size.width += inset.width
            size.height += inset.height
            if !popover.isShown { view.setFrameSize(size) }
        }

        guard popover.contentSize != size else { return false }
        popover.contentSize = size
        return true
    }
}
