import AppKit
import XCTest
@testable import Hop

@MainActor
final class PrompterScriptsPlacementTests: XCTestCase {
    private let visible = NSRect(x: 0, y: 0, width: 1440, height: 860)
    private let size = NSSize(width: 760, height: 480)

    func testCentredWhenNothingIsInTheWay() {
        let rect = PrompterScriptsPlacement.frame(size: size, visibleFrame: visible, avoiding: nil)
        XCTAssertEqual(rect.midX, visible.midX)
        XCTAssertEqual(rect.midY, visible.midY)
    }

    func testCentredOnASecondScreen() {
        let other = NSRect(x: 1440, y: 100, width: 1920, height: 1000)
        let rect = PrompterScriptsPlacement.frame(size: size, visibleFrame: other, avoiding: nil)
        XCTAssertEqual(rect.midX, other.midX)
        XCTAssertEqual(rect.midY, other.midY)
    }

    func testMovesBelowAPanelItWouldCover() {
        let panel = NSRect(x: 370, y: 400, width: 700, height: 460)
        let rect = PrompterScriptsPlacement.frame(size: size, visibleFrame: visible, avoiding: panel)
        XCTAssertGreaterThanOrEqual(rect.height, PrompterScriptsPlacement.minHeight)
        XCTAssertFalse(rect.intersects(panel))
        XCTAssertTrue(visible.contains(rect))
        XCTAssertEqual(rect.midX, visible.midX)
    }

    func testStaysPutWhenThePanelIsClear() {
        let low = NSRect(x: 370, y: 700, width: 700, height: 160)
        let moved = PrompterScriptsPlacement.frame(size: size, visibleFrame: visible, avoiding: low)
        XCTAssertFalse(moved.intersects(low))
        XCTAssertEqual(moved.height, size.height)
        let panel = NSRect(x: 570, y: 800, width: 300, height: 60)
        let rect = PrompterScriptsPlacement.frame(size: size, visibleFrame: visible, avoiding: panel)
        XCTAssertEqual(rect.midY, visible.midY)
    }

    func testMovesAboveAPanelAtTheBottom() {
        let panel = NSRect(x: 740, y: 0, width: 700, height: 300)
        let rect = PrompterScriptsPlacement.frame(size: size, visibleFrame: visible, avoiding: panel)
        XCTAssertFalse(rect.intersects(panel))
        XCTAssertTrue(visible.contains(rect))
        XCTAssertEqual(rect.height, size.height)
    }

    func testStaysOnScreenWhenThereIsNoRoomBelow() {
        let panel = NSRect(x: 0, y: 100, width: 1440, height: 760)
        let rect = PrompterScriptsPlacement.frame(size: size, visibleFrame: visible, avoiding: panel)
        XCTAssertGreaterThanOrEqual(rect.minY, visible.minY)
    }

    func testIconIsPinnedToTheLeftSlot() {
        let icon = NSImage(size: NSSize(width: 22, height: 17), flipped: false) { rect in
            NSColor.black.setFill(); rect.fill(); return true
        }
        let padded = StatusItemController.leadingPadded(icon, slot: 24, totalWidth: 72)
        XCTAssertEqual(padded?.size.width, 72)
        XCTAssertEqual(padded?.size.height, 17)
    }
}
