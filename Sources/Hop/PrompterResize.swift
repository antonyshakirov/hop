import AppKit
import HopCore

/// Dragging a corner of the text area. SPEC: docs/spec.md — "Prompter", resizing by the corners.
enum PrompterResize {
    enum Corner: CaseIterable {
        case topLeft, topRight, bottomLeft, bottomRight

        var isRight: Bool { self == .topRight || self == .bottomRight }
        var isTop: Bool { self == .topLeft || self == .topRight }
    }

    /// Side of the square that grabs a corner, and how far in from the edges it starts (the corner is rounded).
    static let grabSize: CGFloat = 16
    static let grabInset: CGFloat = 4

    static let widthRange = CGFloat(PrompterAppearance.panelWidthRange.lowerBound)...CGFloat(PrompterAppearance.panelWidthRange.upperBound)
    static let heightRange = CGFloat(PrompterAppearance.panelHeightRange.lowerBound)...CGFloat(PrompterAppearance.panelHeightRange.upperBound)

    /// A hanging card (Island, or glass under the menu bar) grows only down and equally to both sides.
    static func corners(hanging: Bool) -> [Corner] { hanging ? [.bottomLeft, .bottomRight] : Corner.allCases }

    static func grabRect(_ corner: Corner, in card: NSRect) -> NSRect {
        let x = corner.isRight ? card.maxX - grabInset - grabSize : card.minX + grabInset
        let y = corner.isTop ? card.maxY - grabInset - grabSize : card.minY + grabInset
        return NSRect(x: x, y: y, width: grabSize, height: grabSize)
    }

    static func corner(at point: NSPoint, in card: NSRect, hanging: Bool) -> Corner? {
        corners(hanging: hanging).first { grabRect($0, in: card).contains(point) }
    }

    /// The point of the card that stays put while it is resized, as a fraction of its size (y up). A floating card
    /// keeps the point of its anchor, so letting go does not move it; a hanging card keeps its top centre.
    static func pinned(anchor: PrompterAnchor, hanging: Bool) -> (x: CGFloat, y: CGFloat) {
        hanging ? (0.5, 1) : (CGFloat(anchor.unit.x), CGFloat(anchor.unit.y))
    }

    /// The card after the grabbed corner moved by `delta` (y grows upward). The `pinned` point stays; a card pinned
    /// at its middle grows equally to both sides. Sizes are whole points inside the ranges the settings allow.
    static func resized(card: NSRect, corner: Corner, delta: CGSize, pinned: (x: CGFloat, y: CGFloat)) -> NSRect {
        let dx = (corner.isRight ? delta.width : -delta.width) * (pinned.x == 0.5 ? 2 : 1)
        let dy = (corner.isTop ? delta.height : -delta.height) * (pinned.y == 0.5 ? 2 : 1)
        let width = min(max((card.width + dx).rounded(), widthRange.lowerBound), widthRange.upperBound)
        let height = min(max((card.height + dy).rounded(), heightRange.lowerBound), heightRange.upperBound)
        let fixed = NSPoint(x: card.minX + card.width * pinned.x, y: card.minY + card.height * pinned.y)
        return NSRect(x: fixed.x - width * pinned.x, y: fixed.y - height * pinned.y, width: width, height: height)
    }

    /// The window around a card: Island adds its shoulders, glass adds the room for the control plate below.
    static func windowFrame(card: NSRect, style: PrompterStyle) -> NSRect {
        switch style {
        case .island:
            return card.insetBy(dx: -PrompterGeometry.shoulder, dy: 0)
        case .glass:
            let extra = PrompterGeometry.glassPlateGap + PrompterGeometry.glassPlateHeight
            return NSRect(x: card.minX, y: card.minY - extra, width: card.width, height: card.height + extra)
        }
    }

    static func card(inWindow frame: NSRect, style: PrompterStyle) -> NSRect {
        switch style {
        case .island:
            return frame.insetBy(dx: PrompterGeometry.shoulder, dy: 0)
        case .glass:
            let extra = PrompterGeometry.glassPlateGap + PrompterGeometry.glassPlateHeight
            return NSRect(x: frame.minX, y: frame.minY + extra, width: frame.width, height: frame.height - extra)
        }
    }

    @available(macOS 15.0, *)
    private static func frameResizeCursor(_ corner: Corner) -> NSCursor {
        let position: NSCursor.FrameResizePosition
        switch corner {
        case .topLeft: position = .topLeft
        case .topRight: position = .topRight
        case .bottomLeft: position = .bottomLeft
        case .bottomRight: position = .bottomRight
        }
        return NSCursor.frameResize(position: position, directions: [.inward, .outward])
    }

    static func cursor(_ corner: Corner) -> NSCursor {
        if #available(macOS 15.0, *) { return frameResizeCursor(corner) }
        return .crosshair
    }
}
