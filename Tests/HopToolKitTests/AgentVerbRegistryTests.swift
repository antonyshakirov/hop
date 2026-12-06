import XCTest
@testable import HopToolKit

private actor VerbRecorder {
    private var invocations: [AgentVerbInvocation] = []

    func record(_ invocation: AgentVerbInvocation) { invocations.append(invocation) }
    func all() -> [AgentVerbInvocation] { invocations }
}

final class AgentVerbRegistryTests: XCTestCase {
    private func timerSchema() -> AgentSchema {
        .object(
            properties: ["seconds": .integer(AgentSchemaConstraints(minimum: 1, maximum: 86_400))],
            required: ["seconds"],
            additionalProperties: false
        )
    }

    private func timerVerb() -> AgentVerb {
        AgentVerb(
            name: "timer.start",
            inputSchema: timerSchema(),
            consentTier: .commit,
            effect: "Starts or replaces the countdown timer",
            scope: "current_timer"
        )
    }

    func testSchemaRoundTripsInJSONSchemaLikeWireFormat() throws {
        let schema = timerSchema()
        let data = try JSONEncoder().encode(schema)
        let object = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        XCTAssertEqual(object["type"] as? String, "object")
        XCTAssertEqual(object["additionalProperties"] as? Bool, false)
        let decoded = try JSONDecoder().decode(AgentSchema.self, from: data)
        XCTAssertEqual(decoded, schema)
    }

    func testSchemaValidationReportsMissingInvalidAndAdditionalInput() {
        XCTAssertNil(timerSchema().validationError(for: .object(["seconds": .number(60)])))
        XCTAssertEqual(timerSchema().validationError(for: .object([:])), "$.seconds: required")
        XCTAssertEqual(timerSchema().validationError(for: .object(["seconds": .number(0)])), "$.seconds: below 1.0")
        XCTAssertEqual(timerSchema().validationError(for: .object(["seconds": .number(60), "extra": .bool(true)])), "$.extra: additional property")
    }

    func testRegisterListAndDispatchVerb() async throws {
        let registry = AgentVerbRegistry()
        let recorder = VerbRecorder()
        try await registry.register(timerVerb()) { verb, args in
            await recorder.record(AgentVerbInvocation(name: verb.name, input: args))
            return AgentResult(status: .applied, output: .object(args))
        }

        let verbs = await registry.list()
        XCTAssertEqual(verbs, [timerVerb()])
        let result = try await registry.dispatch(name: "timer.start", input: ["seconds": .number(60)])
        XCTAssertEqual(result.status, .applied)
        XCTAssertEqual(result.output, .object(["seconds": .number(60)]))
        let recorded = await recorder.all()
        XCTAssertEqual(recorded, [AgentVerbInvocation(name: "timer.start", input: ["seconds": .number(60)])])
    }

    func testDispatchValidatesInputBeforeCallingHandler() async throws {
        let registry = AgentVerbRegistry()
        let recorder = VerbRecorder()
        try await registry.register(timerVerb()) { verb, args in
            await recorder.record(AgentVerbInvocation(name: verb.name, input: args))
            return AgentResult(status: .applied)
        }

        do {
            _ = try await registry.dispatch(name: "timer.start", input: [:])
            XCTFail("invalid input should fail")
        } catch ToolError.invalidInput(let detail) {
            XCTAssertEqual(detail, "$.seconds: required")
        }
        let recorded = await recorder.all()
        XCTAssertEqual(recorded, [])
    }

    func testUnknownDuplicateAndUnavailableVerbsAreDistinct() async throws {
        let registry = AgentVerbRegistry()
        try await registry.register(timerVerb())
        let verbs = await registry.list()
        XCTAssertEqual(verbs.count, 1)

        do {
            try await registry.register(timerVerb())
            XCTFail("duplicate registration should fail")
        } catch ToolError.duplicateVerb(let name) {
            XCTAssertEqual(name, "timer.start")
        }

        do {
            _ = try await registry.dispatch(name: "timer.pause")
            XCTFail("unknown verb should fail")
        } catch ToolError.unknownVerb(let name) {
            XCTAssertEqual(name, "timer.pause")
        }

        do {
            _ = try await registry.dispatch(name: "timer.start", input: ["seconds": .number(60)])
            XCTFail("metadata-only verb should fail")
        } catch ToolError.verbUnavailable(let name) {
            XCTAssertEqual(name, "timer.start")
        }
    }

    func testVerbRegistrationRequiresObjectSchemaAndEffect() async throws {
        let registry = AgentVerbRegistry()
        let badSchema = AgentVerb(name: "bad", inputSchema: .boolean, consentTier: .read, effect: "Bad")
        do {
            try await registry.register(badSchema)
            XCTFail("non-object input schema should fail")
        } catch ToolError.invalidVerb(let detail) {
            XCTAssertTrue(detail.contains("object"))
        }

        let badEffect = AgentVerb(name: "bad.effect", inputSchema: .objectSchema(), consentTier: .read, effect: "")
        do {
            try await registry.register(badEffect)
            XCTFail("empty effect should fail")
        } catch ToolError.invalidVerb(let detail) {
            XCTAssertEqual(detail, "effect")
        }
    }
}
