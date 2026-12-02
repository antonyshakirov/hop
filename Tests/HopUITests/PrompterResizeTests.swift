import AppKit
import XCTest
import HopCore
@testable import Hop

final class PrompterResizeTests: XCTestCase {
    private let card = NSRect(x: 100, y: 300, width: 700, height: 200)

    private func opposite(_ corner: PrompterResize.Corner) -> (x: CGFloat, y: CGFloat) {
        (corner.isRight ? 0 : 1, corner.isTop ? 0 : 1)
    }

    func testAFloatingCardKeepsItsAnchorPointSoLettingGoDoesNotMoveIt() {
        let centre = PrompterResize.resized(card: card, corner: .bottomRight, delta: CGSize(width: 40, height: -30),
                                            pinned: PrompterResize.pinned(anchor: .center, hanging: false))
        XCTAssertEqual(centre.midX, card.midX)
        XCTAssertEqual(centre.midY, card.midY)
        XCTAssertEqual(centre.width, 780)
        XCTAssertEqual(centre.height, 260)
        let corner = PrompterResize.resized(card: card, corner: .bottomRight, delta: CGSize(width: 40, height: -30),
                                            pinned: PrompterResize.pinned(anchor: .bottomTrailing, hanging: false))
        XCTAssertEqual(corner.maxX, card.maxX)
        XCTAssertEqual(corner.minY, card.minY)
        XCTAssertEqual(corner.width, 740)
    }

    func testBottomRightKeepsTopLeft() {
        let result = PrompterResize.resized(card: card, corner: .bottomRight, delta: CGSize(width: 50, height: -40), pinned: opposite(.bottomRight))
        XCTAssertEqual(result, NSRect(x: 100, y: 260, width: 750, height: 240))
    }

    func testTopLeftKeepsBottomRight() {
        let result = PrompterResize.resized(card: card, corner: .topLeft, delta: CGSize(width: -60, height: 30), pinned: opposite(.topLeft))
        XCTAssertEqual(result.maxX, card.maxX)
        XCTAssertEqual(result.minY, card.minY)
        XCTAssertEqual(result.width, 760)
        XCTAssertEqual(result.height, 230)
    }

    func testTopRightAndBottomLeftKeepOpposite() {
        let topRight = PrompterResize.resized(card: card, corner: .topRight, delta: CGSize(width: 20, height: 20), pinned: opposite(.topRight))
        XCTAssertEqual(topRight.minX, card.minX)
        XCTAssertEqual(topRight.minY, card.minY)
        let bottomLeft = PrompterResize.resized(card: card, corner: .bottomLeft, delta: CGSize(width: -20, height: -20), pinned: opposite(.bottomLeft))
        XCTAssertEqual(bottomLeft.maxX, card.maxX)
        XCTAssertEqual(bottomLeft.maxY, card.maxY)
    }

    func testClampsToRangesAndOppositeCornerStaysWhenClamped() {
        let big = PrompterResize.resized(card: card, corner: .bottomRight, delta: CGSize(width: 1000, height: -1000), pinned: opposite(.bottomRight))
        XCTAssertEqual(big.width, 900)
        XCTAssertEqual(big.height, 320)
        XCTAssertEqual(big.minX, card.minX)
        XCTAssertEqual(big.maxY, card.maxY)
        let small = PrompterResize.resized(card: card, corner: .topLeft, delta: CGSize(width: 1000, height: -1000), pinned: opposite(.topLeft))
        XCTAssertEqual(small.width, 480)
        XCTAssertEqual(small.height, 120)
        XCTAssertEqual(small.maxX, card.maxX)
        XCTAssertEqual(small.minY, card.minY)
    }

    func testHangingGrowsSymmetricallyAndDown() {
        let right = PrompterResize.resized(card: card, corner: .bottomRight, delta: CGSize(width: 30, height: -20), pinned: PrompterResize.pinned(anchor: .center, hanging: true))
        XCTAssertEqual(right.width, 760)
        XCTAssertEqual(right.midX, card.midX)
        XCTAssertEqual(right.maxY, card.maxY)
        XCTAssertEqual(right.height, 220)
        let left = PrompterResize.resized(card: card, corner: .bottomLeft, delta: CGSize(width: -30, height: 0), pinned: PrompterResize.pinned(anchor: .center, hanging: true))
        XCTAssertEqual(left.width, 760)
        XCTAssertEqual(left.midX, card.midX)
    }

    func testHangingOnlyGrabsBottomCorners() {
        XCTAssertEqual(PrompterResize.corners(hanging: true), [.bottomLeft, .bottomRight])
        XCTAssertEqual(PrompterResize.corners(hanging: false).count, 4)
    }

    func testGrabZones() {
        let inTopLeft = NSPoint(x: card.minX + 8, y: card.maxY - 8)
        XCTAssertEqual(PrompterResize.corner(at: inTopLeft, in: card, hanging: false), .topLeft)
        XCTAssertNil(PrompterResize.corner(at: inTopLeft, in: card, hanging: true))
        XCTAssertEqual(PrompterResize.corner(at: NSPoint(x: card.maxX - 8, y: card.minY + 8), in: card, hanging: true), .bottomRight)
        XCTAssertNil(PrompterResize.corner(at: NSPoint(x: card.midX, y: card.midY), in: card, hanging: false))
    }

    func testWindowAndCardRoundTrip() {
        for style in PrompterStyle.allCases {
            let frame = PrompterResize.windowFrame(card: card, style: style)
            XCTAssertEqual(PrompterResize.card(inWindow: frame, style: style), card)
        }
    }

    func testWindowFrameMatchesExpandedSize() {
        var look = PrompterAppearance()
        look.panelWidth = 700
        look.panelHeight = 200
        for style in PrompterStyle.allCases {
            look.style = style
            let frame = PrompterResize.windowFrame(card: NSRect(x: 0, y: 0, width: 700, height: 200), style: style)
            XCTAssertEqual(frame.size, PrompterGeometry.expandedSize(look))
        }
    }
}
