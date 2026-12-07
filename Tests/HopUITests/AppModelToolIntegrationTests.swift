import XCTest
import HopCore
import HopToolKit
@testable import Hop

/// SPEC: the app model registers one tool per module of the panel, so the
/// registry is the single place that knows which modules exist, which are on,
/// and which are busy. The registry is additive: the model still owns the
/// controllers, and the tools wrap them.
@MainActor
final class AppModelToolIntegrationTests: XCTestCase {
    private var model: AppModel!
    private var savedTabs: Any?
    private var savedModel: AppModel?

    override func setUp() async throws {
        try await super.setUp()
        savedTabs = UserDefaults.standard.object(forKey: SettingsKey.panelTabs)
        savedModel = AppModel.sharedModel
        UserDefaults.standard.removeObject(forKey: SettingsKey.panelTabs)
        model = AppModel(preview: true)
        await settle {
            await self.model.toolHost.registry.providerIDs().count == AppToolModules.all.count + 1 &&
            self.model.toolHostReady
        }
    }

    override func tearDown() async throws {
        if let savedTabs { UserDefaults.standard.set(savedTabs, forKey: SettingsKey.panelTabs) }
        else { UserDefaults.standard.removeObject(forKey: SettingsKey.panelTabs) }
        AppModel.sharedModel = savedModel
        model = nil
        try await super.tearDown()
    }

    private func settle(_ condition: @escaping () async -> Bool) async {
        let end = Date().addingTimeInterval(3)
        while !(await condition()), Date() < end {
            try? await Task.sleep(nanoseconds: 5_000_000)
        }
    }

    func testToolHostIsCreatedWithTheModel() {
        XCTAssertNotNil(model.toolHost)
        XCTAssertNotNil(model.toolHost.registry)
    }

    func testEveryModuleOfThePanelHasAToolRegistered() async {
        let ids = await self.model.toolHost.registry.providerIDs()
        for module in ModuleCatalog.allIDs {
            XCTAssertTrue(ids.contains(ToolID.forModule(module)), "missing tool for \(module)")
        }
        // The secret store is a tool too: the agent's named values ride along.
        XCTAssertTrue(ids.contains("hop.tool.secret"))
        // No duplicates, and nothing outside the catalog.
        XCTAssertEqual(Set(ids).count, ids.count)
        XCTAssertEqual(ids.count, ModuleCatalog.allIDs.count + 1)
    }

    func testAgentControllableModulesHaveTheirOwnToolKinds() async throws {
        let timerPanel = try await self.model.toolHost.panelDescription(for: ToolID.forModule("timer"))
        XCTAssertNotNil(timerPanel)
        XCTAssertEqual(timerPanel?.nodes.first?.text, "Timer")

        let todosPanel = try await self.model.toolHost.panelDescription(for: ToolID.forModule("todos"))
        XCTAssertNotNil(todosPanel)
        XCTAssertEqual(todosPanel?.nodes.first?.text, "Todos")

        let trackerPanel = try await self.model.toolHost.panelDescription(for: ToolID.forModule("tracker"))
        XCTAssertNotNil(trackerPanel)

        let prompterPanel = try await self.model.toolHost.panelDescription(for: ToolID.forModule("prompter"))
        XCTAssertNotNil(prompterPanel)

        let convertPanel = try await self.model.toolHost.panelDescription(for: ToolID.forModule("convert"))
        XCTAssertNotNil(convertPanel)
    }

    func testEnabledToolsMatchTheModulesThatAreOn() async throws {
        let enabled = await self.model.toolHost.registry.enabledSet
        let on = Set(ModuleCatalog.allIDs.filter { ModuleActivation.isOn($0) }.map { ToolID.forModule($0) })
        XCTAssertEqual(enabled.intersection(Set(ModuleCatalog.allIDs.map { ToolID.forModule($0) })), on)
    }

    func testActivationChangeSyncsTheRegistry() async throws {
        let timerID = ToolID.forModule("timer")
        XCTAssertEqual(ModuleActivation.isOn("timer"), true)

        // Switch the timer off through the same stored path the panel uses.
        var tabs = PanelTabsModel(tabs: [PanelTab(icon: "house", moduleKeys: ["timer", "awake", "clipboard"])])
        tabs.setHidden("timer", hidden: true)
        UserDefaults.standard.set(tabs.encoded(), forKey: SettingsKey.panelTabs)
        ModuleActivation.announceChange()
        await settle { await self.model.toolHost.registry.enabledSet.contains(timerID) == false }
        let afterOff = await self.model.toolHost.registry.enabledSet
        XCTAssertFalse(afterOff.contains(timerID), "registry should drop the timer when the module is off")

        tabs.setHidden("timer", hidden: false)
        UserDefaults.standard.set(tabs.encoded(), forKey: SettingsKey.panelTabs)
        ModuleActivation.announceChange()
        await settle { await self.model.toolHost.registry.enabledSet.contains(timerID) }
        let afterOn = await self.model.toolHost.registry.enabledSet
        XCTAssertTrue(afterOn.contains(timerID), "registry should bring the timer back when the module is on")
    }

    func testHasActiveUpdateWorkIncludesTheRegistry() async throws {
        let timerID = ToolID.forModule("timer")
        try await self.model.toolHost.enableTool(timerID)
        let baseline = model.hasActiveUpdateWork

        try await self.model.toolHost.registry.updateSafety(for: timerID, blocksUpdate: true, reason: "test")
        await self.model.syncToolsWithActivation()
        XCTAssertTrue(model.hasActiveUpdateWork, "a tool that reports busy must block updates")

        try await self.model.toolHost.registry.updateSafety(for: timerID, blocksUpdate: false)
        await self.model.syncToolsWithActivation()
        XCTAssertEqual(model.hasActiveUpdateWork, baseline, "registry safety must mirror back to baseline")
    }

    func testAgentVerbSurfaceIsStillUnknownThroughTheTools() async throws {
        // The agent bridge still drives the controllers directly in this phase.
        // The tool carries the module's identity, not a second set of verbs.
        let verb = AgentVerb(name: "timer.start",
                             inputSchema: .objectSchema(),
                             consentTier: .reversibleWrite,
                             effect: "Start the timer")
        try await self.model.toolHost.enableTool(ToolID.forModule("timer"))
        do {
            _ = try await self.model.toolHost.handleAgentVerb(ToolID.forModule("timer"), verb: verb, args: [:])
            XCTFail("the timer tool should still hand agent verbs back to the bridge")
        } catch ToolError.unknownVerb(let name) {
            XCTAssertEqual(name, "timer.start")
        }
    }
}
