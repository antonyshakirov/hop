import AppKit
import XCTest
import HopCore
@testable import Hop

final class PrompterResizeTests: XCTestCase {
    private let card = NSRect(x: 100, y: 300, width: 700, height: 200)

    private func opposite(_ handle: PrompterResize.Handle) -> (x: CGFloat, y: CGFloat) {
        (handle.isRight ? 0 : 1, handle.isTop ? 0 : 1)
    }

    func testAFloatingCardKeepsItsAnchorPointSoLettingGoDoesNotMoveIt() {
        let centre = PrompterResize.resized(card: card, handle: .bottomRight, delta: CGSize(width: 40, height: -30),
                                            pinned: PrompterResize.pinned(anchor: .center, hanging: false))
        XCTAssertEqual(centre.midX, card.midX)
        XCTAssertEqual(centre.midY, card.midY)
        XCTAssertEqual(centre.width, 780)
        XCTAssertEqual(centre.height, 260)
        let corner = PrompterResize.resized(card: card, handle: .bottomRight, delta: CGSize(width: 40, height: -30),
                                            pinned: PrompterResize.pinned(anchor: .bottomTrailing, hanging: false))
        XCTAssertEqual(corner.maxX, card.maxX)
        XCTAssertEqual(corner.minY, card.minY)
        XCTAssertEqual(corner.width, 740)
    }

    func testBottomRightKeepsTopLeft() {
        let result = PrompterResize.resized(card: card, handle: .bottomRight, delta: CGSize(width: 50, height: -40), pinned: opposite(.bottomRight))
        XCTAssertEqual(result, NSRect(x: 100, y: 260, width: 750, height: 240))
    }

    func testTopLeftKeepsBottomRight() {
        let result = PrompterResize.resized(card: card, handle: .topLeft, delta: CGSize(width: -60, height: 30), pinned: opposite(.topLeft))
        XCTAssertEqual(result.maxX, card.maxX)
        XCTAssertEqual(result.minY, card.minY)
        XCTAssertEqual(result.width, 760)
        XCTAssertEqual(result.height, 230)
    }

    func testTopRightAndBottomLeftKeepOpposite() {
        let topRight = PrompterResize.resized(card: card, handle: .topRight, delta: CGSize(width: 20, height: 20), pinned: opposite(.topRight))
        XCTAssertEqual(topRight.minX, card.minX)
        XCTAssertEqual(topRight.minY, card.minY)
        let bottomLeft = PrompterResize.resized(card: card, handle: .bottomLeft, delta: CGSize(width: -20, height: -20), pinned: opposite(.bottomLeft))
        XCTAssertEqual(bottomLeft.maxX, card.maxX)
        XCTAssertEqual(bottomLeft.maxY, card.maxY)
    }

    func testClampsToRangesAndOppositeCornerStaysWhenClamped() {
        let big = PrompterResize.resized(card: card, handle: .bottomRight, delta: CGSize(width: 3000, height: -3000), pinned: opposite(.bottomRight))
        XCTAssertEqual(big.width, 2560)
        XCTAssertEqual(big.height, 1000)
        XCTAssertEqual(big.minX, card.minX)
        XCTAssertEqual(big.maxY, card.maxY)
        let small = PrompterResize.resized(card: card, handle: .topLeft, delta: CGSize(width: 1000, height: -1000), pinned: opposite(.topLeft))
        XCTAssertEqual(small.width, 280)
        XCTAssertEqual(small.height, 80)
        XCTAssertEqual(small.maxX, card.maxX)
        XCTAssertEqual(small.minY, card.minY)
    }

    func testHangingGrowsSymmetricallyAndDown() {
        let right = PrompterResize.resized(card: card, handle: .bottomRight, delta: CGSize(width: 30, height: -20), pinned: PrompterResize.pinned(anchor: .center, hanging: true))
        XCTAssertEqual(right.width, 760)
        XCTAssertEqual(right.midX, card.midX)
        XCTAssertEqual(right.maxY, card.maxY)
        XCTAssertEqual(right.height, 220)
        let left = PrompterResize.resized(card: card, handle: .bottomLeft, delta: CGSize(width: -30, height: 0), pinned: PrompterResize.pinned(anchor: .center, hanging: true))
        XCTAssertEqual(left.width, 760)
        XCTAssertEqual(left.midX, card.midX)
    }

    func testHeldSidesHaveNoHandle() {
        let hanging = PrompterResize.pinned(anchor: .center, hanging: true)
        XCTAssertEqual(PrompterResize.handles(pinned: hanging), [.left, .right, .bottomLeft, .bottom, .bottomRight])
        XCTAssertEqual(PrompterResize.handles(pinned: PrompterResize.pinned(anchor: .center, hanging: false)).count, 8)
        XCTAssertEqual(PrompterResize.handles(pinned: PrompterResize.pinned(anchor: .topLeading, hanging: false)),
                       [.right, .bottom, .bottomRight])
    }

    func testGrabZonesStartAtTheEdge() {
        let free = PrompterResize.pinned(anchor: .center, hanging: false)
        let hanging = PrompterResize.pinned(anchor: .center, hanging: true)
        let topLeft = NSPoint(x: card.minX + 1, y: card.maxY - 1)
        XCTAssertEqual(PrompterResize.handle(at: topLeft, in: card, pinned: free), .topLeft)
        XCTAssertNil(PrompterResize.handle(at: topLeft, in: card, pinned: hanging))
        XCTAssertEqual(PrompterResize.handle(at: NSPoint(x: card.minX + 3, y: card.midY), in: card, pinned: hanging), .left)
        XCTAssertEqual(PrompterResize.handle(at: NSPoint(x: card.maxX - 20, y: card.minY + 20), in: card, pinned: hanging), .bottomRight)
        XCTAssertEqual(PrompterResize.handle(at: NSPoint(x: card.midX, y: card.minY + 3), in: card, pinned: hanging), .bottom)
        XCTAssertEqual(PrompterResize.handle(at: NSPoint(x: card.maxX - 3, y: card.midY), in: card, pinned: free), .right)
        XCTAssertNil(PrompterResize.handle(at: NSPoint(x: card.midX, y: card.midY), in: card, pinned: free))
        XCTAssertNil(PrompterResize.handle(at: NSPoint(x: card.midX, y: card.maxY - 3), in: card, pinned: hanging))
    }

    func testAnEdgeChangesOnlyItsOwnSide() {
        let pinned = PrompterResize.pinned(anchor: .topLeading, hanging: false)
        let right = PrompterResize.resized(card: card, handle: .right, delta: CGSize(width: 40, height: -30), pinned: pinned)
        XCTAssertEqual(right, NSRect(x: card.minX, y: card.minY, width: 740, height: 200))
        let bottom = PrompterResize.resized(card: card, handle: .bottom, delta: CGSize(width: 40, height: -30), pinned: pinned)
        XCTAssertEqual(bottom.width, card.width)
        XCTAssertEqual(bottom.height, 230)
        XCTAssertEqual(bottom.maxY, card.maxY)
    }

    func testAResizeStopsAtTheScreen() {
        let held = PrompterResize.resized(card: card, handle: .bottomRight, delta: CGSize(width: 3000, height: -3000),
                                          pinned: opposite(.bottomRight), limit: CGSize(width: 1488, height: 880))
        XCTAssertEqual(held.size, CGSize(width: 1488, height: 880))
    }

    func testWindowAndCardRoundTrip() {
        var look = PrompterAppearance()
        for style in PrompterStyle.allCases {
            for anchor in PrompterAnchor.allCases {
                look.style = style
                look.anchor = anchor
                for card in [card, NSRect(x: 100, y: 300, width: 300, height: 90)] {
                    look.panelWidth = Int(card.width)
                    let frame = PrompterResize.windowFrame(card: card, look: look)
                    XCTAssertEqual(PrompterResize.card(inWindow: frame, look: look), card, "\(style) \(anchor)")
                }
            }
        }
    }

    func testANarrowCardKeepsToItsAnchorInAWindowWideEnoughForTheControls() {
        let narrow = NSRect(x: 500, y: 300, width: 300, height: 120)
        var look = PrompterAppearance()
        look.panelWidth = 300
        look.style = .glass
        for (anchor, edge) in [(PrompterAnchor.bottomLeading, \NSRect.minX), (.bottomTrailing, \.maxX), (.bottom, \.midX)] {
            look.anchor = anchor
            let frame = PrompterResize.windowFrame(card: narrow, look: look)
            XCTAssertEqual(frame.width, PrompterGeometry.minimumWindowWidth)
            XCTAssertEqual(frame[keyPath: edge], narrow[keyPath: edge], "\(anchor)")
        }
        look.style = .island
        XCTAssertEqual(PrompterResize.windowFrame(card: narrow, look: look).midX, narrow.midX)
    }

    func testACardHeldToASmallWindowFitsIt() {
        var look = PrompterAppearance()
        look.panelWidth = 2000
        look.style = .glass
        let frame = NSRect(x: 0, y: 0, width: 1488, height: 400)
        XCTAssertEqual(PrompterResize.card(inWindow: frame, look: look).width, 1488)
    }

    @MainActor
    func testTheControlPlateFitsTheNarrowestWindow() {
        let defaults = UserDefaults(suiteName: "prompter-plate-\(UUID().uuidString)")!
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("prompter-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: directory) }
        let controller = PrompterController(library: PrompterLibrary(directory: directory), defaults: defaults,
                                            isModuleOn: { true }, holdKeys: { _ in })
        let panel = PrompterPanelView(controller: controller)
        panel.apply(active: true, screen: nil)
        for language in AppLanguage.allCases {
            XCTAssertLessThanOrEqual(panel.plateWidth(for: language), PrompterGeometry.minimumWindowWidth - 16, language.rawValue)
        }
    }

    func testWindowFrameMatchesExpandedSize() {
        var look = PrompterAppearance()
        look.panelWidth = 700
        look.panelHeight = 200
        for style in PrompterStyle.allCases {
            look.style = style
            let frame = PrompterResize.windowFrame(card: NSRect(x: 0, y: 0, width: 700, height: 200), look: look)
            XCTAssertEqual(frame.size, PrompterGeometry.expandedSize(look))
        }
    }

    @MainActor
    func testClickThroughButtonsSitUnderTheCardOrOverItAtTheBottom() {
        let area = NSRect(x: 0, y: 0, width: 1512, height: 944)
        let high = NSRect(x: area.midX - 300, y: area.maxY - 200, width: 600, height: 200)
        let under = PrompterEscapeWindow.frame(card: high, area: area)
        XCTAssertEqual(under.maxY, high.minY - PrompterEscapeWindow.gap)
        XCTAssertEqual(under.midX, high.midX)
        let low = NSRect(x: area.midX - 300, y: area.minY, width: 600, height: 200)
        XCTAssertEqual(PrompterEscapeWindow.frame(card: low, area: area).minY, low.maxY + PrompterEscapeWindow.gap)
    }
}
