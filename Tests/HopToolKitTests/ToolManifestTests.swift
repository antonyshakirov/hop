import XCTest
@testable import HopToolKit

final class ToolManifestTests: XCTestCase {
    func testCapabilityRawValuesAreWireCompatibleWithPluginCapabilities() {
        XCTAssertEqual(ToolCapability.uiTheme.rawValue, "ui.theme")
        XCTAssertEqual(ToolCapability.uiPanel.rawValue, "ui.panel")
        XCTAssertEqual(ToolCapability.timerRead.rawValue, "timer.read")
        XCTAssertEqual(ToolCapability.timerControl.rawValue, "timer.control")
        XCTAssertEqual(ToolCapability.systemRead.rawValue, "system.read")
        XCTAssertEqual(Set(ToolCapability.allCases).count, 13)
    }

    func testValidManifestRoundTripsThroughCodable() throws {
        let manifest = ToolManifest(
            id: "hop.timer",
            version: "1.2.3",
            apiVersion: 1,
            capabilities: [.timerRead, .timerControl],
            entry: "TimerTool",
            kind: .swift
        )
        XCTAssertNoThrow(try manifest.validate())
        let decoded = try JSONDecoder().decode(ToolManifest.self, from: JSONEncoder().encode(manifest))
        XCTAssertEqual(decoded, manifest)
    }

    func testManifestRejectsDuplicateCapabilities() {
        let manifest = ToolManifest(
            id: "hop.timer",
            version: "1.0.0",
            apiVersion: 1,
            capabilities: [.timerRead, .timerRead],
            entry: "TimerTool",
            kind: .swift
        )
        XCTAssertThrowsError(try manifest.validate()) { error in
            guard case ToolError.invalidManifest = error else { return XCTFail("unexpected error: \(error)") }
        }
    }

    func testManifestRejectsMalformedIdentityAndVersion() {
        let badID = ToolManifest(id: "Hop", version: "1.0.0", apiVersion: 1, capabilities: [], entry: "x", kind: .manifest)
        XCTAssertThrowsError(try badID.validate())
        let badVersion = ToolManifest(id: "hop", version: "1.0", apiVersion: 1, capabilities: [], entry: "x", kind: .manifest)
        XCTAssertThrowsError(try badVersion.validate())
    }

    func testToolDescriptionTreeRoundTripsThroughCodable() throws {
        let description = ToolPanelDescription(nodes: [
            .column([
                .text("Timer", style: "title"),
                .button("Start", action: "timer.start"),
                .module("timer"),
            ]),
        ])
        XCTAssertNoThrow(try description.validate())
        let data = try JSONEncoder().encode(description)
        let object = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        let nodes = try XCTUnwrap(object["nodes"] as? [[String: Any]])
        XCTAssertEqual(nodes.first?["type"] as? String, "column")
        let decoded = try JSONDecoder().decode(ToolPanelDescription.self, from: data)
        XCTAssertEqual(decoded, description)
    }

    func testToolDescriptionValidationIsBounded() {
        var deep = ToolNode.text("leaf")
        for _ in 0..<9 { deep = .column([deep]) }
        XCTAssertThrowsError(try ToolPanelDescription(nodes: [deep]).validate()) { error in
            guard case ToolError.invalidDescription = error else { return XCTFail("unexpected error: \(error)") }
        }

        let wide = ToolPanelDescription(nodes: Array(repeating: ToolNode(type: .spacer), count: 257))
        XCTAssertThrowsError(try wide.validate()) { error in
            guard case ToolError.invalidDescription = error else { return XCTFail("unexpected error: \(error)") }
        }
    }

    func testModuleNodeIsRegistryOpaqueRatherThanHardcoded() {
        XCTAssertNoThrow(try ToolPanelDescription(nodes: [.module("future.tool")]).validate())
        XCTAssertThrowsError(try ToolPanelDescription(nodes: [.module("Future")]).validate())
        XCTAssertThrowsError(try ToolPanelDescription(nodes: [.module("future.tool"), .module("future.tool")]).validate())
    }
}
