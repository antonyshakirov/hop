import XCTest
import HopToolKit
@testable import HopToolRuntime

final class ToolRuntimeTransportTests: XCTestCase {

    // MARK: - Protocol conformance

    @MainActor
    final class MockTransport: ToolRuntimeTransport {
        var didStop: ((ToolError) -> Void)?
        var activated: [ToolManifest] = []
        var deactivated: [String] = []
        var invoked: [(tool: String, verb: String)] = []
        var stopped = 0

        func activate(manifest: ToolManifest) async throws { activated.append(manifest) }
        func deactivate(toolID: String) async throws { deactivated.append(toolID) }
        func invoke(toolID: String, verb: String, args: Data) async throws -> Data {
            invoked.append((tool: toolID, verb: verb))
            return Data("ok".utf8)
        }
        func stop() { stopped += 1 }
    }

    @MainActor
    func testToolRuntimeClientConformsToToolRuntimeTransport() {
        // The concrete type is checked at compile time: if ToolRuntimeClient ever
        // stops conforming, this line stops compiling.
        func accept(_ transport: some ToolRuntimeTransport) -> any ToolRuntimeTransport { transport }
        _ = accept(ToolRuntimeClient(serviceName: "unused-for-conformance"))
    }

    func testMockTransportIsUsableThroughProtocol() async throws {
        let mock = await MainActor.run { MockTransport() }
        let manifest = ToolManifest(id: "hop.timer", version: "1.0.0", apiVersion: 1,
                                    capabilities: [.timerRead], entry: "Timer", kind: .swift)
        try await mock.activate(manifest: manifest)
        _ = try await mock.invoke(toolID: manifest.id, verb: "timer.read", args: Data())
        try await mock.deactivate(toolID: manifest.id)
        await mock.stop()

        let counts = await MainActor.run { (mock.activated.count, mock.invoked.count, mock.deactivated.count, mock.stopped) }
        XCTAssertEqual(counts.0, 1)
        XCTAssertEqual(counts.1, 1)
        XCTAssertEqual(counts.2, 1)
        XCTAssertEqual(counts.3, 1)
    }

    // MARK: - Request/Reply round-trip

    func testToolRuntimeRequestRoundTrip() throws {
        let manifest = ToolManifest(
            id: "test.tool",
            version: "1.0.0",
            apiVersion: 1,
            capabilities: [.timerRead],
            entry: "TestTool",
            kind: .swift
        )
        let request = ToolRuntimeRequest(operation: .activate, toolID: manifest.id, manifest: manifest)
        let data = try JSONEncoder().encode(request)
        let decoded = try JSONDecoder().decode(ToolRuntimeRequest.self, from: data)
        XCTAssertEqual(decoded, request)
        XCTAssertEqual(decoded.manifest, manifest)
        XCTAssertEqual(decoded.operation, .activate)
    }

    func testToolRuntimeInvokeRequestCarriesArguments() throws {
        let args = Data(#"{"seconds":30}"#.utf8)
        let request = ToolRuntimeRequest(operation: .invoke, toolID: "hop.timer", verb: "timer.start", args: args)
        let decoded = try JSONDecoder().decode(ToolRuntimeRequest.self, from: JSONEncoder().encode(request))
        XCTAssertEqual(decoded.args, args)
        XCTAssertEqual(decoded.verb, "timer.start")
        XCTAssertNil(decoded.manifest)
    }

    func testToolRuntimeReplyRoundTrip() throws {
        let request = ToolRuntimeRequest(operation: .invoke, toolID: "a", verb: "v")
        let reply = ToolRuntimeReply(request, result: Data("result".utf8))
        let decoded = try JSONDecoder().decode(ToolRuntimeReply.self, from: JSONEncoder().encode(reply))
        XCTAssertEqual(decoded.request, request.request)
        XCTAssertEqual(decoded.result, Data("result".utf8))
        XCTAssertNil(decoded.error)

        let errorReply = ToolRuntimeReply(request, error: "something failed")
        let errorDecoded = try JSONDecoder().decode(ToolRuntimeReply.self, from: JSONEncoder().encode(errorReply))
        XCTAssertEqual(errorDecoded.error, "something failed")
        XCTAssertNil(errorDecoded.result)
    }

    func testAllOperationsEncode() throws {
        for op in [ToolRuntimeOperation.hello, .shutdown, .activate, .deactivate, .invoke] {
            let request = ToolRuntimeRequest(operation: op, toolID: "t", verb: "v")
            let decoded = try JSONDecoder().decode(ToolRuntimeRequest.self, from: JSONEncoder().encode(request))
            XCTAssertEqual(decoded.operation, op)
        }
    }

    // MARK: - Timeout behavior

    @MainActor
    func testClientTimeoutIsThreeSeconds() {
        // The client gives every request three seconds before it gives up. This
        // is a public constant so the test can pin the contract without needing
        // a live sidecar process.
        XCTAssertEqual(ToolRuntimeClient.requestTimeout, 3)
        XCTAssertEqual(ToolRuntimeClient.shutdownGrace, 3)
    }

    // MARK: - Restart-after-stop behavior

    @MainActor
    func testClientStopWithoutConnectionIsNoOp() {
        // Stopping a client that never connected must not crash and must not
        // trigger didStop: there is nothing to stop.
        let client = ToolRuntimeClient(serviceName: "unused")
        var stopped: ToolError?
        client.didStop = { stopped = $0 }
        client.stop()
        client.stop()
        XCTAssertNil(stopped)
        XCTAssertNil(client.processIdentifier)
    }

    @MainActor
    func testClientRejectsInvalidManifestBeforeConnecting() async {
        // An invalid manifest must be rejected locally, before any connection is
        // attempted: the sidecar is never started for a request it would reject.
        let client = ToolRuntimeClient(serviceName: "unused")
        let manifest = ToolManifest(id: "BAD", version: "1.0.0", apiVersion: 1, capabilities: [], entry: "x", kind: .swift)
        do {
            try await client.activate(manifest: manifest)
            XCTFail("expected an invalid-manifest error")
        } catch {
            guard case ToolError.invalidManifest = error else { return XCTFail("unexpected error: \(error)") }
        }
        XCTAssertNil(client.processIdentifier)
    }

    @MainActor
    func testClientRejectsEmptyInvokeIdentifiers() async {
        let client = ToolRuntimeClient(serviceName: "unused")
        do {
            _ = try await client.invoke(toolID: "", verb: "v", args: Data())
            XCTFail("expected unknown-tool")
        } catch {
            guard case ToolError.unknownTool = error else { return XCTFail("unexpected error: \(error)") }
        }
        do {
            _ = try await client.invoke(toolID: "t", verb: "", args: Data())
            XCTFail("expected invalid-verb")
        } catch {
            guard case ToolError.invalidVerb = error else { return XCTFail("unexpected error: \(error)") }
        }
    }

    // MARK: - Error mapping

    func testToolErrorTransportCasesHaveDescriptions() {
        let cases: [ToolError] = [.runtimeUnavailable, .runtimeStopped, .runtimeTimeout, .memoryLimit]
        for c in cases {
            XCTAssertNotNil(c.errorDescription)
            XCTAssertFalse(c.errorDescription!.isEmpty)
        }
    }
}
