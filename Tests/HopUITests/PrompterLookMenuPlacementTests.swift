import AppKit
import XCTest
@testable import Hop

final class PrompterLookMenuPlacementTests: XCTestCase {
    private let area = NSRect(x: 0, y: 0, width: 1512, height: 944)
    private let menu = CGSize(width: 410, height: 640)

    @MainActor
    func testFitsUnderTheButtonWhenThereIsRoom() {
        let button = NSRect(x: 700, y: 700, width: 28, height: 28)
        let frame = PrompterLookMenuWindow.frame(content: menu, below: button, area: area)
        XCTAssertEqual(frame.maxY, button.minY - 6)
        XCTAssertEqual(frame.height, 640)
    }

    @MainActor
    func testShortRoomBelowLiftsTheMenuInsteadOfScrollingIt() {
        let button = NSRect(x: 700, y: 400, width: 28, height: 28)
        let frame = PrompterLookMenuWindow.frame(content: menu, below: button, area: area)
        XCTAssertEqual(frame.height, 640)
        XCTAssertEqual(frame.minY, area.minY + 4)
    }

    @MainActor
    func testOpensOverTheButtonWhenOnlyThereTheWholeMenuFits() {
        let button = NSRect(x: 700, y: 100, width: 28, height: 28)
        let frame = PrompterLookMenuWindow.frame(content: menu, below: button, area: area)
        XCTAssertEqual(frame.minY, button.maxY + 6)
        XCTAssertEqual(frame.height, 640)
        XCTAssertLessThanOrEqual(frame.maxY, area.maxY - 4)
    }

    @MainActor
    func testScrollsOnlyWhenTallerThanTheScreen() {
        let button = NSRect(x: 700, y: 760, width: 28, height: 28)
        let short = NSRect(x: 0, y: 600, width: 1512, height: 344)
        let frame = PrompterLookMenuWindow.frame(content: menu, below: button, area: short)
        XCTAssertEqual(frame.height, short.height - 8)
        XCTAssertEqual(frame.minY, short.minY + 4)
    }

    @MainActor
    func testStaysOnScreenSideways() {
        let button = NSRect(x: 1490, y: 700, width: 20, height: 20)
        XCTAssertEqual(PrompterLookMenuWindow.frame(content: menu, below: button, area: area).maxX, area.maxX - 4)
    }
}
