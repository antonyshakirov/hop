import XCTest
import HopCore
@testable import HopToolKit

private enum TestFailure: Error {
    case activation
}

private actor ProviderRecorder {
    private var activations = 0
    private var deactivations = 0
    private var invocations: [String] = []

    func recordActivation() { activations += 1 }
    func recordDeactivation() { deactivations += 1 }
    func recordInvocation(_ name: String) { invocations.append(name) }
    func activationCount() -> Int { activations }
    func deactivationCount() -> Int { deactivations }
    func invocationNames() -> [String] { invocations }
}

private final class TestProvider: ToolProvider {
    let manifest: ToolManifest
    let permissions: Set<ModulePermission>
    let recorder: ProviderRecorder
    let failsActivation: Bool
    let panel: ToolPanelDescription?
    let settings: ToolSettingsDescription?

    init(id: String = "test.tool", capabilities: [ToolCapability] = [], permissions: Set<ModulePermission> = [],
         failsActivation: Bool = false, recorder: ProviderRecorder = ProviderRecorder(),
         panel: ToolPanelDescription? = ToolPanelDescription(nodes: [.text("Panel")]),
         settings: ToolSettingsDescription? = nil) {
        manifest = ToolManifest(id: id, version: "1.0.0", apiVersion: 1, capabilities: capabilities, entry: "TestProvider", kind: .swift)
        self.permissions = permissions
        self.failsActivation = failsActivation
        self.recorder = recorder
        self.panel = panel
        self.settings = settings
    }

    func panelDescription() -> ToolPanelDescription? { panel }
    func settingsDescription() -> ToolSettingsDescription? { settings }

    func activate() async throws {
        if failsActivation { throw TestFailure.activation }
        await recorder.recordActivation()
    }

    func deactivate() async throws {
        await recorder.recordDeactivation()
    }

    func handleAgentVerb(_ verb: AgentVerb, args: AgentArguments) async throws -> AgentResult {
        await recorder.recordInvocation(verb.name)
        return AgentResult(status: .applied, output: .object(args))
    }

    func permissionsNeeded() -> Set<ModulePermission> {
        permissions
    }
}

final class ToolRegistryTests: XCTestCase {
    private func echoVerb() -> AgentVerb {
        AgentVerb(
            name: "test.echo",
            inputSchema: .object(
                properties: ["text": .string(AgentSchemaConstraints())],
                required: [],
                additionalProperties: false
            ),
            consentTier: .read,
            effect: "Echoes input"
        )
    }

    func testRegisterEnableActivateAndDeactivateProviderLifecycle() async throws {
        let registry = ToolRegistry()
        let recorder = ProviderRecorder()
        let provider = TestProvider(recorder: recorder)

        try await registry.register(provider)
        try await registry.setEnabled("test.tool", true)
        let enabled = await registry.enabledSet
        XCTAssertTrue(enabled.contains("test.tool"))

        try await registry.activate("test.tool")
        var active = await registry.activeToolIDs
        XCTAssertEqual(active, ["test.tool"])
        let activationCount = await recorder.activationCount()
        XCTAssertEqual(activationCount, 1)

        try await registry.deactivate("test.tool")
        active = await registry.activeToolIDs
        XCTAssertTrue(active.isEmpty)
        let deactivationCount = await recorder.deactivationCount()
        XCTAssertEqual(deactivationCount, 1)
    }

    func testActivationIsIdempotentAndFailedActivationDoesNotBecomeActive() async throws {
        let registry = ToolRegistry()
        let recorder = ProviderRecorder()
        try await registry.register(TestProvider(recorder: recorder))
        try await registry.setEnabled("test.tool", true)
        try await registry.activate("test.tool")
        try await registry.activate("test.tool")
        let activationCount = await recorder.activationCount()
        XCTAssertEqual(activationCount, 1)

        let failing = ToolRegistry()
        try await failing.register(TestProvider(failsActivation: true))
        try await failing.setEnabled("test.tool", true)
        do {
            try await failing.activate("test.tool")
            XCTFail("activation should fail")
        } catch TestFailure.activation {
            let active = await failing.activeToolIDs
            XCTAssertTrue(active.isEmpty)
        }
    }

    func testActivationRequiresEnabledTool() async throws {
        let registry = ToolRegistry()
        try await registry.register(TestProvider())

        do {
            try await registry.activate("test.tool")
            XCTFail("inactive activation should fail")
        } catch ToolError.inactiveTool(let id) {
            XCTAssertEqual(id, "test.tool")
        }

        try await registry.setEnabled("test.tool", true)
        try await registry.activate("test.tool")
        let active = await registry.activeToolIDs
        XCTAssertEqual(active, ["test.tool"])
    }

    func testUpdateSafetyMarksActiveWorkAndClearsOnDeactivate() async throws {
        let registry = ToolRegistry()
        let recorder = ProviderRecorder()
        try await registry.register(TestProvider(recorder: recorder))
        try await registry.setEnabled("test.tool", true)
        try await registry.activate("test.tool")

        try await registry.updateSafety(for: "test.tool", blocksUpdate: true, reason: "conversion running")
        var hasActiveWork = await registry.hasActiveUpdateWork
        XCTAssertTrue(hasActiveWork)
        var safety = try await registry.safety(for: "test.tool")
        XCTAssertEqual(safety, ToolSafety(blocksUpdate: true, reason: "conversion running"))

        try await registry.deactivate("test.tool")
        hasActiveWork = await registry.hasActiveUpdateWork
        XCTAssertFalse(hasActiveWork)
        safety = try await registry.safety(for: "test.tool")
        XCTAssertEqual(safety, ToolSafety())
        let deactivationCount = await recorder.deactivationCount()
        XCTAssertEqual(deactivationCount, 1)
    }

    func testUpdateSafetyCanClearActiveWorkWithoutDeactivating() async throws {
        let registry = ToolRegistry()
        let recorder = ProviderRecorder()
        try await registry.register(TestProvider(recorder: recorder))
        try await registry.setEnabled("test.tool", true)
        try await registry.activate("test.tool")
        try await registry.updateSafety(for: "test.tool", blocksUpdate: true, reason: "conversion running")
        try await registry.updateSafety(for: "test.tool", blocksUpdate: false)

        let hasActiveWork = await registry.hasActiveUpdateWork
        XCTAssertFalse(hasActiveWork)
        let active = await registry.activeToolIDs
        XCTAssertEqual(active, ["test.tool"])
        let deactivationCount = await recorder.deactivationCount()
        XCTAssertEqual(deactivationCount, 0)
    }

    func testPermissionsAreAggregatedOnlyForEnabledToolsInSeverityOrder() async throws {
        let registry = ToolRegistry()
        try await registry.register(TestProvider(id: "test.one", permissions: [.screen]))
        try await registry.register(TestProvider(id: "test.two", permissions: [.accessibility]))
        try await registry.register(TestProvider(id: "test.three", permissions: [.microphone]))
        try await registry.setEnabled("test.one", true)

        var permissions = await registry.permissionsForEnabled()
        XCTAssertEqual(permissions, [.screen])
        try await registry.setEnabled("test.two", true)
        try await registry.setEnabled("test.three", true)
        permissions = await registry.permissionsForEnabled()
        XCTAssertEqual(permissions, [.accessibility, .screen, .microphone])
    }

    func testProviderCannotRegisterTwice() async throws {
        let registry = ToolRegistry()
        try await registry.register(TestProvider())
        do {
            try await registry.register(TestProvider())
            XCTFail("duplicate registration should fail")
        } catch ToolError.duplicateTool(let id) {
            XCTAssertEqual(id, "test.tool")
        }
    }

    func testAgentVerbReachesOnlyAnActiveProvider() async throws {
        let registry = ToolRegistry()
        let recorder = ProviderRecorder()
        try await registry.register(TestProvider(recorder: recorder))
        try await registry.setEnabled("test.tool", true)

        do {
            _ = try await registry.handleAgentVerb("test.tool", verb: echoVerb(), args: [:])
            XCTFail("inactive dispatch should fail")
        } catch ToolError.inactiveTool(let id) {
            XCTAssertEqual(id, "test.tool")
        }

        try await registry.activate("test.tool")
        let result = try await registry.handleAgentVerb(
            "test.tool",
            verb: echoVerb(),
            args: ["text": .string("hello")]
        )
        XCTAssertEqual(result.status, .applied)
        let invocations = await recorder.invocationNames()
        XCTAssertEqual(invocations, ["test.echo"])
    }

    func testPanelAndSettingsDescriptionsComeFromRegisteredProvider() async throws {
        let registry = ToolRegistry()
        let panel = ToolPanelDescription(nodes: [
            .column([
                .text("Timer", style: "title"),
                .button("Start", action: "timer.start"),
                .module("timer"),
            ]),
        ])
        let settings = ToolSettingsDescription(nodes: [.text("Settings")])
        try await registry.register(TestProvider(panel: panel, settings: settings))

        let host = await ToolHost(registry: registry)
        let actualPanel = try await host.panelDescription(for: "test.tool")
        let actualSettings = try await host.settingsDescription(for: "test.tool")
        XCTAssertEqual(actualPanel, panel)
        XCTAssertEqual(actualSettings, settings)
    }

    func testInvalidDescriptionIsRejectedAtRegistryBoundary() async throws {
        let registry = ToolRegistry()
        let invalid = ToolPanelDescription(nodes: [
            ToolNode(type: .text, text: "bad", children: [.text("child")]),
        ])
        try await registry.register(TestProvider(panel: invalid))

        do {
            _ = try await registry.panelDescription(for: "test.tool")
            XCTFail("invalid description should fail")
        } catch ToolError.invalidDescription(let detail) {
            XCTAssertEqual(detail, "children on a leaf node")
        }
    }

    func testToolHostDrivesEnableAndShutdownLifecycle() async throws {
        let registry = ToolRegistry()
        let recorder = ProviderRecorder()
        let host = await ToolHost(registry: registry)
        try await host.register(TestProvider(recorder: recorder))
        try await host.enableTool("test.tool")
        let activationCount = await recorder.activationCount()
        XCTAssertEqual(activationCount, 1)
        try await host.deactivateAllTools()
        let deactivationCount = await recorder.deactivationCount()
        XCTAssertEqual(deactivationCount, 1)
    }
}
