import AppKit
import HopCore

/// Dragging a corner or an edge of the text area. SPEC: docs/spec.md — "Prompter", resizing by the corners and edges.
enum PrompterResize {
    enum Handle: CaseIterable {
        case topLeft, top, topRight, left, right, bottomLeft, bottom, bottomRight

        var isRight: Bool { self == .topRight || self == .right || self == .bottomRight }
        var isLeft: Bool { self == .topLeft || self == .left || self == .bottomLeft }
        var isTop: Bool { self == .topLeft || self == .top || self == .topRight }
        var isBottom: Bool { self == .bottomLeft || self == .bottom || self == .bottomRight }
        var isCorner: Bool { (isLeft || isRight) && (isTop || isBottom) }
    }

    /// Side of the square that grabs a corner from the very edge, and the band along an edge.
    static let cornerGrab: CGFloat = 22
    static let edgeGrab: CGFloat = 8

    static let widthRange = CGFloat(PrompterAppearance.panelWidthRange.lowerBound)...CGFloat(PrompterAppearance.panelWidthRange.upperBound)
    static let heightRange = CGFloat(PrompterAppearance.panelHeightRange.lowerBound)...CGFloat(PrompterAppearance.panelHeightRange.upperBound)

    /// The sides the card is held by stay put, so they have no handle: dragging one would move the opposite side.
    static func handles(pinned: (x: CGFloat, y: CGFloat)) -> [Handle] {
        Handle.allCases.filter { handle in
            !(handle.isLeft && pinned.x == 0) && !(handle.isRight && pinned.x == 1)
                && !(handle.isBottom && pinned.y == 0) && !(handle.isTop && pinned.y == 1)
        }
    }

    static func grabRect(_ handle: Handle, in card: NSRect) -> NSRect {
        let size = handle.isCorner ? cornerGrab : edgeGrab
        let x = handle.isRight ? card.maxX - size : handle.isLeft ? card.minX : card.minX + cornerGrab
        let y = handle.isTop ? card.maxY - size : handle.isBottom ? card.minY : card.minY + cornerGrab
        let width = handle.isLeft || handle.isRight ? size : card.width - cornerGrab * 2
        let height = handle.isTop || handle.isBottom ? size : card.height - cornerGrab * 2
        return NSRect(x: x, y: y, width: width, height: height)
    }

    /// Corners win over the edges they touch.
    static func handle(at point: NSPoint, in card: NSRect, pinned: (x: CGFloat, y: CGFloat)) -> Handle? {
        let available = handles(pinned: pinned)
        return (available.filter(\.isCorner) + available.filter { !$0.isCorner }).first { grabRect($0, in: card).contains(point) }
    }

    /// The point of the card that stays put while it is resized, as a fraction of its size (y up). A floating card
    /// keeps the point of its anchor, so letting go does not move it; a hanging card keeps its top centre.
    static func pinned(anchor: PrompterAnchor, hanging: Bool) -> (x: CGFloat, y: CGFloat) {
        hanging ? (0.5, 1) : (CGFloat(anchor.unit.x), CGFloat(anchor.unit.y))
    }

    /// The card after the grabbed handle moved by `delta` (y grows upward). The `pinned` point stays; a card pinned
    /// at its middle grows equally to both sides. Sizes are whole points inside the ranges the settings allow.
    static func resized(card: NSRect, handle: Handle, delta: CGSize, pinned: (x: CGFloat, y: CGFloat),
                        limit: CGSize = CGSize(width: CGFloat.greatestFiniteMagnitude, height: .greatestFiniteMagnitude)) -> NSRect {
        let dx = (handle.isRight ? delta.width : handle.isLeft ? -delta.width : 0) * (pinned.x == 0.5 ? 2 : 1)
        let dy = (handle.isTop ? delta.height : handle.isBottom ? -delta.height : 0) * (pinned.y == 0.5 ? 2 : 1)
        let width = min(max((card.width + dx).rounded(), widthRange.lowerBound), widthRange.upperBound, max(widthRange.lowerBound, limit.width.rounded(.down)))
        let height = min(max((card.height + dy).rounded(), heightRange.lowerBound), heightRange.upperBound, max(heightRange.lowerBound, limit.height.rounded(.down)))
        let fixed = NSPoint(x: card.minX + card.width * pinned.x, y: card.minY + card.height * pinned.y)
        return NSRect(x: fixed.x - width * pinned.x, y: fixed.y - height * pinned.y, width: width, height: height)
    }

    /// The window around a card: the room for the control plate below and Island's shoulders. The window is never
    /// narrower than the plate; a narrower card keeps to the side it is anchored to.
    static func windowFrame(card: NSRect, look: PrompterAppearance) -> NSRect {
        let room = PrompterGeometry.plateRoom, sides = PrompterGeometry.sides(look.style)
        let width = max(PrompterGeometry.minimumWindowWidth, card.width + sides)
        let x = card.minX - sides / 2 - (width - sides - card.width) * PrompterGeometry.cardAlign(look)
        return NSRect(x: x, y: card.minY - room, width: width, height: card.height + room)
    }

    /// The card in its window, no wider than the window holds while it animates or is held to a small screen.
    static func card(inWindow frame: NSRect, look: PrompterAppearance) -> NSRect {
        let room = PrompterGeometry.plateRoom, sides = PrompterGeometry.sides(look.style)
        let width = max(0, min(CGFloat(look.panelWidth), frame.width - sides))
        let x = frame.minX + sides / 2 + (frame.width - sides - width) * PrompterGeometry.cardAlign(look)
        return NSRect(x: x, y: frame.minY + room, width: width, height: frame.height - room)
    }

    @available(macOS 15.0, *)
    private static func frameResizeCursor(_ handle: Handle) -> NSCursor {
        let position: NSCursor.FrameResizePosition
        switch handle {
        case .topLeft: position = .topLeft
        case .top: position = .top
        case .topRight: position = .topRight
        case .left: position = .left
        case .right: position = .right
        case .bottomLeft: position = .bottomLeft
        case .bottom: position = .bottom
        case .bottomRight: position = .bottomRight
        }
        return NSCursor.frameResize(position: position, directions: [.inward, .outward])
    }

    static func cursor(_ handle: Handle) -> NSCursor {
        if #available(macOS 15.0, *) { return frameResizeCursor(handle) }
        if handle.isCorner { return .crosshair }
        return handle.isLeft || handle.isRight ? .resizeLeftRight : .resizeUpDown
    }
}
