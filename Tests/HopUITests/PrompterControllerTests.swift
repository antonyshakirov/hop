import XCTest
import HopCore
@testable import Hop

@MainActor
final class PrompterControllerTests: XCTestCase {
    private var directory: URL!
    private var defaults: UserDefaults!
    private var moduleOn = true
    private var heldKeys: [Bool] = []

    override func setUp() {
        super.setUp()
        directory = FileManager.default.temporaryDirectory.appendingPathComponent("prompter-\(UUID().uuidString)")
        defaults = UserDefaults(suiteName: "prompter-tests-\(UUID().uuidString)")
        // the first-open sample is tested on its own; elsewhere it would fill the empty states
        defaults.set(true, forKey: SettingsKey.prompterSampleSeeded)
        moduleOn = true
        heldKeys = []
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: directory)
        super.tearDown()
    }

    private func make() -> PrompterController {
        PrompterController(library: PrompterLibrary(directory: directory), defaults: defaults,
                           isModuleOn: { [unowned self] in moduleOn },
                           holdKeys: { [unowned self] in heldKeys.append($0) })
    }

    func testOpenKeyExpandsThenCollapses() {
        let prompter = make()
        prompter.openKey()
        XCTAssertEqual(prompter.state, .expanded)
        prompter.openKey()
        XCTAssertEqual(prompter.state, .collapsed)
        prompter.openKey()
        XCTAssertEqual(prompter.state, .expanded)
    }

    func testKeysAreHeldOnlyWhileExpanded() {
        let prompter = make()
        prompter.expand()
        prompter.collapse()
        prompter.expand()
        prompter.close()
        XCTAssertEqual(heldKeys, [true, false, true, false])
    }

    func testModuleOffClosesAndReleasesKeys() {
        let prompter = make()
        prompter.expand()
        moduleOn = false
        prompter.moduleActivationChanged()
        XCTAssertEqual(prompter.state, .closed)
        XCTAssertEqual(heldKeys.last, false)
        prompter.openKey()
        XCTAssertEqual(prompter.state, .closed)
    }

    func testSpeedStaysInRangeAndIsRemembered() {
        let prompter = make()
        prompter.expand()
        for _ in 0..<40 { prompter.faster() }
        XCTAssertEqual(prompter.speed, PrompterSpeed.maximum)
        for _ in 0..<40 { prompter.slower() }
        XCTAssertEqual(prompter.speed, PrompterSpeed.minimum)
        XCTAssertEqual(make().speed, PrompterSpeed.minimum)
    }

    func testSpeedKeysDoNothingWhenCollapsed() {
        let prompter = make()
        prompter.expand()
        prompter.collapse()
        prompter.fasterKey()
        XCTAssertEqual(prompter.speed, PrompterSpeed.standard)
    }

    func testPlayNeedsAScriptAndCollapsePauses() {
        let prompter = make()
        prompter.expand()
        prompter.togglePlay()
        XCTAssertFalse(prompter.isPlaying)
        let script = prompter.createScript(title: "a", text: "one two three")
        prompter.show(id: script!.id)
        prompter.togglePlay()
        XCTAssertTrue(prompter.isPlaying)
        prompter.collapse()
        XCTAssertFalse(prompter.isPlaying)
        prompter.expand()
        XCTAssertFalse(prompter.isPlaying)
    }

    func testReachingTheEndStopsAndPlayRestarts() {
        let prompter = make()
        let script = prompter.createScript(title: "a", text: "text")
        prompter.show(id: script!.id)
        prompter.report(offset: 100, progress: 1)
        prompter.togglePlay()
        XCTAssertTrue(prompter.isPlaying)
        XCTAssertEqual(prompter.progress, 0)
        prompter.report(offset: 100, progress: 1)
        prompter.reachedEnd()
        XCTAssertFalse(prompter.isPlaying)
        prompter.togglePlay()
        XCTAssertEqual(prompter.offset, 0)
    }

    func testScriptsCreateRenameDelete() {
        let prompter = make()
        let script = prompter.createScript(title: "Intro", text: "hello")!
        XCTAssertEqual(prompter.scripts.map(\.id), [script.id])
        prompter.show(id: script.id)
        let newID = prompter.rename(id: script.id, to: "Outro")
        XCTAssertEqual(prompter.current?.id, newID)
        XCTAssertEqual(prompter.currentTitle, "Outro")
        prompter.delete(id: newID)
        XCTAssertNil(prompter.current)
        XCTAssertTrue(prompter.scripts.isEmpty)
    }

    func testCurrentScriptDeletedOutsideShowsNothing() throws {
        let prompter = make()
        let script = prompter.createScript(title: "x", text: "y")!
        prompter.show(id: script.id)
        prompter.collapse()
        try FileManager.default.removeItem(at: directory.appendingPathComponent(script.id + "." + PrompterLibrary.fileExtension))
        prompter.expand()
        XCTAssertNil(prompter.current)
    }

    func testRestoredPlaceIsTakenOnce() {
        defaults.set(0.4, forKey: SettingsKey.prompterProgress)
        let prompter = make()
        XCTAssertEqual(prompter.takeRestoredProgress(), 0.4)
        XCTAssertNil(prompter.takeRestoredProgress())
    }

    func testTheFirstOpenBringsASampleThatIsNotBroughtBackOnceDeleted() {
        defaults.removeObject(forKey: SettingsKey.prompterSampleSeeded)
        let prompter = make()
        prompter.expand()
        XCTAssertEqual(prompter.current?.id, PrompterCopy.text(.sampleTitle))
        XCTAssertEqual(prompter.current?.text, PrompterCopy.text(.sampleText))
        prompter.delete(id: PrompterCopy.text(.sampleTitle))
        prompter.close()
        prompter.expand()
        XCTAssertNil(prompter.current)
        XCTAssertEqual(prompter.scripts, [])
    }

    func testOwnScriptsMeanNoSample() throws {
        defaults.removeObject(forKey: SettingsKey.prompterSampleSeeded)
        _ = try PrompterLibrary(directory: directory).create(title: "Mine", text: "x")
        let prompter = make()
        prompter.expand()
        XCTAssertNil(prompter.current)
        XCTAssertEqual(prompter.scripts.map(\.id), ["Mine"])
    }

    // MARK: Appearance

    func testAppearanceIsKeptAndComesBackOnTheNextLaunch() {
        let prompter = make()
        prompter.updateAppearance { $0.style = .glass; $0.size = 30; $0.dim = 80 }
        let again = make()
        XCTAssertEqual(again.appearance.style, .glass)
        XCTAssertEqual(again.appearance.size, 30)
        XCTAssertEqual(again.appearance.dim, 80)
    }

    func testStyleSwitchKeepsPlaceSpeedAndState() {
        let prompter = make()
        _ = prompter.createScript(title: "A", text: "one two three")
        prompter.show(id: "A")
        prompter.faster()
        prompter.report(offset: 120, progress: 0.4, remaining: 33)
        let speed = prompter.speed
        for style in PrompterStyle.allCases {
            prompter.updateAppearance { $0.style = style }
            XCTAssertEqual(prompter.state, .expanded)
            XCTAssertEqual(prompter.speed, speed)
            XCTAssertEqual(prompter.offset, 120)
            XCTAssertEqual(prompter.progress, 0.4)
            XCTAssertEqual(prompter.current?.id, "A")
        }
    }

    func testAnOpenPanelIsRedrawnAtOnceOnAChange() {
        let prompter = make()
        let window = CountingWindow()
        prompter.windowing = window
        prompter.updateAppearance { $0.size = 40 }
        XCTAssertEqual(window.renders, 1)
        prompter.updateAppearance { $0.size = 40 }
        XCTAssertEqual(window.renders, 1, "a change that changes nothing draws nothing")
    }

    func testResetLookLeavesSpeedAndScriptsAlone() {
        let prompter = make()
        _ = prompter.createScript(title: "Keep", text: "text")
        prompter.faster()
        let speed = prompter.speed
        prompter.updateAppearance { $0.style = .haze; $0.weight = 700; $0.panelWidth = 800 }
        prompter.resetLook()
        XCTAssertEqual(prompter.appearance, PrompterAppearance())
        XCTAssertEqual(prompter.speed, speed)
        XCTAssertEqual(prompter.scripts.map(\.id), ["Keep"])
        XCTAssertEqual(make().appearance, PrompterAppearance())
    }
}

@MainActor
private final class CountingWindow: PrompterWindowing {
    var renders = 0
    func render() { renders += 1 }
}
