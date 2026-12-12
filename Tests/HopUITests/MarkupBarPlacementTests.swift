import XCTest
@testable import Hop

final class MarkupBarPlacementTests: XCTestCase {
    private let canvas = CGSize(width: 1000, height: 600)
    private let bar = CGSize(width: 320, height: 30)

    private func place(midX: CGFloat, top: CGFloat = 100, bottom: CGFloat = 200) -> CGPoint {
        MarkupBarPlacement.origin(boxMidX: midX, boxTop: top, boxBottom: bottom, bar: bar, canvas: canvas)
    }

    func testCentredUnderMarkWhenRoomy() {
        let p = place(midX: 500)
        XCTAssertEqual(p.x, 340)
        XCTAssertEqual(p.y, 212)
    }

    func testNarrowMarkAtLeftEdgeShiftsInward() {
        XCTAssertEqual(place(midX: 20).x, MarkupBarPlacement.margin)
    }

    func testNarrowMarkAtRightEdgeShiftsInward() {
        let p = place(midX: 990)
        XCTAssertEqual(p.x + bar.width, canvas.width - MarkupBarPlacement.margin)
    }

    func testMarkAtBottomPutsBarAbove() {
        let p = place(midX: 500, top: 500, bottom: 590)
        XCTAssertEqual(p.y, 500 - 12 - 30)
    }

    func testBarWiderThanCanvasStaysAtLeftMargin() {
        let p = MarkupBarPlacement.origin(boxMidX: 50, boxTop: 10, boxBottom: 20,
                                          bar: CGSize(width: 400, height: 30),
                                          canvas: CGSize(width: 300, height: 200))
        XCTAssertEqual(p.x, MarkupBarPlacement.margin)
    }
}
