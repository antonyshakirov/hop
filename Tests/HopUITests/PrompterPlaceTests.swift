import AppKit
import XCTest
import HopCore
@testable import Hop

@MainActor
final class PrompterPlaceTests: XCTestCase {
    private var directory: URL!
    private var defaults: UserDefaults!
    private var suite = ""

    override func setUp() {
        super.setUp()
        directory = FileManager.default.temporaryDirectory.appendingPathComponent("prompter-place-\(UUID().uuidString)")
        suite = "prompter-place-\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suite)
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: directory)
        defaults.removePersistentDomain(forName: suite)
        super.tearDown()
    }

    private func make() -> PrompterController {
        PrompterController(library: PrompterLibrary(directory: directory), defaults: defaults,
                           isModuleOn: { true }, holdKeys: { _ in })
    }

    private var longText: String { (1...80).map { "Line number \($0) of the script, long enough to wrap around the panel width." }.joined(separator: "\n\n") }

    private func open(_ controller: PrompterController) -> (PrompterPanelView, NSPanel) {
        let panel = PrompterPanelView(controller: controller)
        let size = PrompterGeometry.expandedSize(controller.appearance)
        let window = NSPanel(contentRect: NSRect(x: 200, y: 200, width: size.width, height: size.height),
                             styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = panel
        controller.expand()
        panel.apply(active: true, screen: nil)
        panel.layoutSubtreeIfNeeded()
        return (panel, window)
    }

    func testFirstOpenStartsAtTheTopWhateverWasLeftBehind() {
        defaults.set(0.6, forKey: SettingsKey.prompterProgress)
        let controller = make()
        controller.expand()
        XCTAssertEqual(controller.current?.id, PrompterCopy.text(.sampleTitle))
        let (_, window) = open(controller)
        defer { window.close() }
        XCTAssertEqual(controller.offset, 0)
        XCTAssertEqual(controller.progress, 0)
    }

    func testAStoredPlaceBelongsToTheScriptItWasLeftIn() throws {
        let script = try PrompterLibrary(directory: directory).create(title: "A", text: longText)
        defaults.set(true, forKey: SettingsKey.prompterSampleSeeded)
        defaults.set(script.id, forKey: SettingsKey.prompterScript)
        defaults.set(0.4, forKey: SettingsKey.prompterProgress)
        let controller = make()
        let (_, window) = open(controller)
        defer { window.close() }
        XCTAssertEqual(controller.progress, 0.4, accuracy: 0.01)
        let b = try PrompterLibrary(directory: directory).create(title: "B", text: longText)
        controller.show(id: b.id)
        let (_, window2) = open(controller)
        defer { window2.close() }
        XCTAssertEqual(controller.offset, 0)
    }

    func testReopeningReturnsToTheSamePlace() throws {
        let script = try PrompterLibrary(directory: directory).create(title: "A", text: longText)
        defaults.set(true, forKey: SettingsKey.prompterSampleSeeded)
        defaults.set(script.id, forKey: SettingsKey.prompterScript)
        defaults.set(0.4, forKey: SettingsKey.prompterProgress)
        let controller = make()
        let (panel, window) = open(controller)
        defer { window.close() }
        let before = controller.offset
        controller.collapse()
        controller.expand()
        panel.apply(active: true, screen: nil)
        panel.layoutSubtreeIfNeeded()
        XCTAssertEqual(controller.offset, before, accuracy: 0.5)
        controller.close()
        controller.expand()
        panel.apply(active: true, screen: nil)
        panel.layoutSubtreeIfNeeded()
        XCTAssertEqual(controller.offset, before, accuracy: 0.5)
    }

    func testARelaunchPlaceSurvivesAFirstLayoutAtAnotherSize() throws {
        let script = try PrompterLibrary(directory: directory).create(title: "A", text: longText)
        defaults.set(true, forKey: SettingsKey.prompterSampleSeeded)
        defaults.set(script.id, forKey: SettingsKey.prompterScript)
        defaults.set(0.4, forKey: SettingsKey.prompterProgress)
        let controller = make()
        let panel = PrompterPanelView(controller: controller)
        let size = PrompterGeometry.expandedSize(controller.appearance)
        let window = NSPanel(contentRect: NSRect(x: 200, y: 200, width: 120, height: 60),
                             styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        defer { window.close() }
        window.contentView = panel
        controller.expand()
        panel.apply(active: true, screen: nil)
        panel.layoutSubtreeIfNeeded()
        window.setFrame(NSRect(x: 200, y: 200, width: size.width, height: size.height), display: true)
        panel.layoutSubtreeIfNeeded()
        XCTAssertEqual(controller.progress, 0.4, accuracy: 0.01)
    }

    func testReopeningThroughSmallerSizesKeepsThePlace() throws {
        let script = try PrompterLibrary(directory: directory).create(title: "A", text: longText)
        defaults.set(true, forKey: SettingsKey.prompterSampleSeeded)
        defaults.set(script.id, forKey: SettingsKey.prompterScript)
        defaults.set(0.4, forKey: SettingsKey.prompterProgress)
        let controller = make()
        let (panel, window) = open(controller)
        defer { window.close() }
        let full = window.frame
        XCTAssertEqual(controller.progress, 0.4, accuracy: 0.01)
        controller.collapse()
        window.setFrame(NSRect(x: 200, y: 200, width: 90, height: 30), display: true)
        panel.layoutSubtreeIfNeeded()
        controller.expand()
        panel.apply(active: true, screen: nil)
        window.setFrame(full, display: true)
        panel.layoutSubtreeIfNeeded()
        XCTAssertEqual(controller.progress, 0.4, accuracy: 0.01)
    }

    func testPlaceIsHeldUntilTheSizeStopsChanging() {
        var hold = PrompterPlaceHold()
        XCTAssertFalse(hold.settled(at: CGSize(width: 100, height: 40)))
        XCTAssertFalse(hold.settled(at: CGSize(width: 300, height: 120)))
        XCTAssertTrue(hold.settled(at: CGSize(width: 300, height: 120)))
    }

    func testClosingFromCollapsedKeepsTheRememberedPlace() throws {
        let script = try PrompterLibrary(directory: directory).create(title: "A", text: longText)
        defaults.set(true, forKey: SettingsKey.prompterSampleSeeded)
        defaults.set(script.id, forKey: SettingsKey.prompterScript)
        defaults.set(0.4, forKey: SettingsKey.prompterProgress)
        let controller = make()
        let (_, window) = open(controller)
        defer { window.close() }
        controller.collapse()
        controller.report(offset: 10, progress: 0.9)
        controller.close()
        XCTAssertEqual(defaults.double(forKey: SettingsKey.prompterProgress), 0.4, accuracy: 0.01)
    }

    func testQuittingWithThePanelOpenSavesThePlace() throws {
        let script = try PrompterLibrary(directory: directory).create(title: "A", text: longText)
        defaults.set(true, forKey: SettingsKey.prompterSampleSeeded)
        defaults.set(script.id, forKey: SettingsKey.prompterScript)
        defaults.set(0.4, forKey: SettingsKey.prompterProgress)
        let controller = make()
        let (_, window) = open(controller)
        defer { window.close() }
        controller.report(offset: 10, progress: 0.7)
        controller.rememberPlaceOnQuit()
        XCTAssertEqual(defaults.double(forKey: SettingsKey.prompterProgress), 0.7, accuracy: 0.01)
    }

    func testSwitchingScriptStartsAtTheTop() throws {
        let library = PrompterLibrary(directory: directory)
        let a = try library.create(title: "A", text: longText)
        _ = try library.create(title: "B", text: longText)
        defaults.set(true, forKey: SettingsKey.prompterSampleSeeded)
        defaults.set(a.id, forKey: SettingsKey.prompterScript)
        defaults.set(0.4, forKey: SettingsKey.prompterProgress)
        let controller = make()
        let (panel, window) = open(controller)
        defer { window.close() }
        controller.show(id: "B")
        panel.apply(active: true, screen: nil)
        panel.layoutSubtreeIfNeeded()
        XCTAssertEqual(controller.offset, 0)
        controller.collapse()
        controller.expand()
        panel.apply(active: true, screen: nil)
        panel.layoutSubtreeIfNeeded()
        XCTAssertEqual(controller.offset, 0)
    }
}
