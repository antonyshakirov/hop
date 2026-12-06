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

    init(id: String = "test.tool", capabilities: [ToolCapability] = [], permissions: Set<ModulePermission> = [],
         failsActivation: Bool = false, recorder: ProviderRecorder = ProviderRecorder()) {
        manifest = ToolManifest(id: id, version: "1.0.0", apiVersion: 1, capabilities: capabilities, entry: "TestProvider", kind: .swift)
        self.permissions = permissions
        self.failsActivation = failsActivation
        self.recorder = recorder
    }

    @MainActor func makePanelView(in space: UUID) -> ToolView? { .text("Panel") }
    @MainActor func makeSettingsView() -> ToolView? { nil }

    @MainActor func activate() async throws {
        if failsActivation { throw TestFailure.activation }
        await recorder.recordActivation()
    }

    @MainActor func deactivate() async throws {
        await recorder.recordDeactivation()
    }

    func handleAgentVerb(_ invocation: AgentVerbInvocation) async throws -> AgentVerbResult {
        await recorder.recordInvocation(invocation.name)
        return AgentVerbResult(status: .applied, output: .object(invocation.input))
    }

    func permissionsNeeded() -> Set<ModulePermission> {
        permissions
    }
}

final class ToolRegistryTests: XCTestCase {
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
            _ = try await registry.handleAgentVerb("test.tool", invocation: AgentVerbInvocation(name: "test.echo"))
            XCTFail("inactive dispatch should fail")
        } catch ToolError.inactiveTool(let id) {
            XCTAssertEqual(id, "test.tool")
        }

        try await registry.activate("test.tool")
        let result = try await registry.handleAgentVerb(
            "test.tool",
            invocation: AgentVerbInvocation(name: "test.echo", input: ["text": .string("hello")])
        )
        XCTAssertEqual(result.status, .applied)
        let invocations = await recorder.invocationNames()
        XCTAssertEqual(invocations, ["test.echo"])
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
