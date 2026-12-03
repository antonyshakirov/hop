import AppKit
import XCTest
import HopCore
@testable import Hop

@MainActor
final class PrompterPanelClickTests: XCTestCase {
    private func makeController() -> (PrompterController, URL) {
        let defaults = UserDefaults(suiteName: "prompter-click-\(UUID().uuidString)")!
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("prompter-\(UUID().uuidString)")
        let controller = PrompterController(library: PrompterLibrary(directory: directory), defaults: defaults,
                                            isModuleOn: { true }, holdKeys: { _ in })
        return (controller, directory)
    }

    private func buttons(in view: NSView) -> [PrompterButton] {
        view.subviews.flatMap { sub -> [PrompterButton] in
            guard !sub.isHidden else { return [] }
            return (sub as? PrompterButton).map { [$0] } ?? buttons(in: sub)
        }
    }

    private func window(for panel: PrompterPanelView, look: PrompterAppearance) -> NSPanel {
        let size = PrompterGeometry.expandedSize(look)
        let window = NSPanel(contentRect: NSRect(x: 200, y: 200, width: size.width, height: size.height),
                             styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = panel
        panel.apply(active: true, screen: nil)
        panel.setHover(true)
        panel.layoutSubtreeIfNeeded()
        return window
    }

    // SPEC: docs/spec.md — Prompter controls
    func testEveryControlOnThePlateIsTheViewThatTakesAClickAtItsCentre() {
        for style in PrompterStyle.allCases {
            let (controller, directory) = makeController()
            defer { try? FileManager.default.removeItem(at: directory) }
            controller.updateAppearance { $0.style = style }
            let panel = PrompterPanelView(controller: controller)
            let window = window(for: panel, look: controller.appearance)
            defer { window.close() }
            let found = buttons(in: panel)
            XCTAssertGreaterThanOrEqual(found.count, 10, "\(style)")
            for button in found {
                let centre = button.convert(NSPoint(x: button.bounds.midX, y: button.bounds.midY), to: nil)
                let hit = panel.hitTest(panel.superview?.convert(centre, from: nil) ?? centre)
                XCTAssertTrue(hit === button || hit?.isDescendant(of: button) == true,
                              "\(style) \(button.label): click lands on \(hit.map { String(describing: type(of: $0)) } ?? "nothing")")
                XCTAssertTrue(window.contentView!.bounds.contains(window.contentView!.convert(centre, from: nil)),
                              "\(style) \(button.label) sits outside the window")
            }
        }
    }

    // SPEC: docs/spec.md — Prompter controls (cursor)
    func testAMovableCardShowsAnOpenHandAndEdgesShowAResizeCursor() {
        for style in PrompterStyle.allCases {
            let (controller, directory) = makeController()
            defer { try? FileManager.default.removeItem(at: directory) }
            controller.updateAppearance { $0.style = style }
            let panel = PrompterPanelView(controller: controller)
            let window = window(for: panel, look: controller.appearance)
            defer { window.close() }
            let card = PrompterResize.card(inWindow: panel.bounds, look: controller.appearance)
            let inside = NSPoint(x: card.minX + card.width * 0.25, y: card.maxY - card.height * 0.3)
            XCTAssertEqual(panel.cursor(at: inside), style == .island ? nil : NSCursor.openHand, "\(style)")
            let pinned = PrompterResize.pinned(anchor: controller.appearance.anchor, hanging: !PrompterGeometry.floats(controller.appearance))
            for handle in PrompterResize.handles(pinned: pinned) {
                let grab = PrompterResize.grabRect(handle, in: card)
                XCTAssertEqual(panel.cursor(at: NSPoint(x: grab.midX, y: grab.midY)), PrompterResize.cursor(handle), "\(style) \(handle)")
            }
        }
    }
}
