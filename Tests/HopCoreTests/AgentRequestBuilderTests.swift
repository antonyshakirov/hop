import XCTest
@testable import HopCore

final class AgentRequestBuilderTests: XCTestCase {
    private func roundTrip(_ command: [String: Any]) throws -> AgentRequestV2 {
        let now = Date()
        let data = try AgentRequestBuilder.build(command: command, now: now)
        return try AgentRequestV2.parse(data, now: now.addingTimeInterval(1))
    }

    func testATimerRequestRoundTripsThroughTheAppParser() throws {
        let request = try roundTrip(["do": "timer.start", "seconds": 300])
        guard case .legacy(.timerStart(let seconds)) = request.command else { return XCTFail("wrong command") }
        XCTAssertEqual(seconds, 300)
    }

    func testATodoAddRoundTripsWithNoteAndImportance() throws {
        let request = try roundTrip(["do": "todo.add", "text": "write the thing", "note": "a note", "important": true])
        guard case .legacy(.todoAdd(let todo)) = request.command else { return XCTFail("wrong command") }
        XCTAssertEqual(todo.text, "write the thing")
        XCTAssertEqual(todo.note, "a note")
        XCTAssertTrue(todo.important)
    }

    func testAnInvalidCommandIsRejectedBeforeAnythingIsWritten() {
        XCTAssertThrowsError(try AgentRequestBuilder.build(command: ["do": "timer.start", "seconds": 0])) { error in
            XCTAssertEqual((error as? AgentProtocolError)?.code, "invalid_duration")
        }
    }

    func testAnUnknownVerbIsRejectedBeforeAnythingIsWritten() {
        XCTAssertThrowsError(try AgentRequestBuilder.build(command: ["do": "nonsense.verb"]))
    }

    func testACommandWithoutAVerbIsRejected() {
        XCTAssertThrowsError(try AgentRequestBuilder.build(command: ["seconds": 5])) { error in
            XCTAssertEqual(error as? AgentRequestBuilder.BuildError, .missingField("do"))
        }
    }

    func testTheRequestCarriesTheAttestationConfirmation() throws {
        let data = try AgentRequestBuilder.build(command: ["do": "timer.pause"])
        let root = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let confirmation = root?["confirmation"] as? [String: Any]
        XCTAssertEqual(confirmation?["method"] as? String, "client_agent_attestation")
    }

    func testTheLifetimeStaysInsideTheCeiling() throws {
        let data = try AgentRequestBuilder.build(command: ["do": "timer.pause"])
        let root = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let iso = ISO8601DateFormatter()
        let created = iso.date(from: root?["createdAt"] as? String ?? "")!
        let expires = iso.date(from: root?["expiresAt"] as? String ?? "")!
        XCTAssertLessThanOrEqual(expires.timeIntervalSince(created), 600)
    }

    // MARK: - CLI argument shape

    func testTimerStartSugarExpands() throws {
        let command = try HopctlCommand.command(arguments: ["timer", "start", "300"])
        XCTAssertEqual(command?["do"] as? String, "timer.start")
        XCTAssertEqual(command?["seconds"] as? Int, 300)
    }

    func testTodoAddSugarExpandsFlags() throws {
        let command = try HopctlCommand.command(arguments: ["todo", "add", "write tests", "--note", "the note", "--important"])
        XCTAssertEqual(command?["text"] as? String, "write tests")
        XCTAssertEqual(command?["note"] as? String, "the note")
        XCTAssertEqual(command?["important"] as? Bool, true)
    }

    func testTodoCompleteRequiresAUUID() {
        XCTAssertThrowsError(try HopctlCommand.command(arguments: ["todo", "complete", "not-a-uuid"]))
    }

    func testTheGenericDoVerbTypesItsValues() throws {
        let command = try HopctlCommand.command(arguments: ["do", "audio.master.volume", "direction=output", "value=0.5"])
        XCTAssertEqual(command?["do"] as? String, "audio.master.volume")
        XCTAssertEqual(command?["direction"] as? String, "output")
        XCTAssertEqual(command?["value"] as? Double, 0.5)
    }

    func testGenericTypingKeepsBooleansAndIntegers() {
        XCTAssertEqual(HopctlCommand.typedValue("true") as? Bool, true)
        XCTAssertEqual(HopctlCommand.typedValue("42") as? Int, 42)
        XCTAssertEqual(HopctlCommand.typedValue("abc") as? String, "abc")
    }

    func testReadOnlyVerbsProduceNoCommand() throws {
        XCTAssertNil(try HopctlCommand.command(arguments: ["state"]))
        XCTAssertNil(try HopctlCommand.command(arguments: ["capabilities"]))
    }

    func testAGenericAudioCommandRoundTripsThroughTheAppParser() throws {
        let command = try HopctlCommand.command(arguments: ["do", "audio.master.mute", "direction=input", "muted=true"])!
        let request = try roundTrip(command)
        guard case .audio = request.command else { return XCTFail("wrong command") }
    }

    func testEmptyArgumentsThrow() {
        XCTAssertThrowsError(try HopctlCommand.command(arguments: [])) { error in
            XCTAssertEqual((error as? HopctlCommand.ParseError), .noVerb)
        }
    }
}

final class PrompterAgentVerbTests: XCTestCase {
    private func roundTrip(_ command: [String: Any]) throws -> AgentRequestV2 {
        let now = Date()
        let data = try AgentRequestBuilder.build(command: command, now: now)
        return try AgentRequestV2.parse(data, now: now.addingTimeInterval(1))
    }

    func testUpsertRoundTripsWithText() throws {
        let request = try roundTrip(["do": "prompter.script.upsert", "title": "keynote", "text": "hello world"])
        guard case .prompterScriptUpsert(let title, let text) = request.command else { return XCTFail("wrong command") }
        XCTAssertEqual(title, "keynote")
        XCTAssertEqual(text, "hello world")
    }

    func testUpsertWithoutTextMeansEmpty() throws {
        let request = try roundTrip(["do": "prompter.script.upsert", "title": "keynote"])
        guard case .prompterScriptUpsert(_, let text) = request.command else { return XCTFail("wrong command") }
        XCTAssertEqual(text, "")
    }

    func testDeleteAndShowRoundTrip() throws {
        let deleted = try roundTrip(["do": "prompter.script.delete", "title": "keynote"])
        guard case .prompterScriptDelete(let title) = deleted.command else { return XCTFail("wrong command") }
        XCTAssertEqual(title, "keynote")
        let shown = try roundTrip(["do": "prompter.script.show", "title": "keynote"])
        guard case .prompterScriptShow = shown.command else { return XCTFail("wrong command") }
    }

    func testPlayRoundTrips() throws {
        let request = try roundTrip(["do": "prompter.play"])
        guard case .prompterPlay = request.command else { return XCTFail("wrong command") }
    }

    func testAnOverlongTitleIsRejectedBeforeWrite() {
        XCTAssertThrowsError(try AgentRequestBuilder.build(command: ["do": "prompter.script.show", "title": String(repeating: "a", count: 501)]))
    }

    func testStrayFieldsAreRejectedBeforeWrite() {
        XCTAssertThrowsError(try AgentRequestBuilder.build(command: ["do": "prompter.play", "unexpected": true]))
    }

    func testHopctlSugarExpandsUpsert() throws {
        let command = try HopctlCommand.command(arguments: ["prompter", "upsert", "keynote", "the text"])
        XCTAssertEqual(command?["do"] as? String, "prompter.script.upsert")
        XCTAssertEqual(command?["title"] as? String, "keynote")
        XCTAssertEqual(command?["text"] as? String, "the text")
    }

    func testHopctlSugarReadsScriptFiles() throws {
        let path = NSTemporaryDirectory() + "hopctl-test-\(UUID().uuidString).md"
        try "file body".write(toFile: path, atomically: true, encoding: .utf8)
        defer { try? FileManager.default.removeItem(atPath: path) }
        let command = try HopctlCommand.command(arguments: ["prompter", "upsert", "keynote", "--file", path])
        XCTAssertEqual(command?["text"] as? String, "file body")
    }

    func testHopctlSugarExpandsShowDeletePlay() throws {
        XCTAssertEqual(try HopctlCommand.command(arguments: ["prompter", "show", "keynote"])?["do"] as? String, "prompter.script.show")
        XCTAssertEqual(try HopctlCommand.command(arguments: ["prompter", "delete", "keynote"])?["do"] as? String, "prompter.script.delete")
        XCTAssertEqual(try HopctlCommand.command(arguments: ["prompter", "play"])?["do"] as? String, "prompter.play")
    }
}

// MARK: - convert.image (stage 7b)

final class AgentConvertBuilderTests: XCTestCase {

    private func build(_ arguments: [String]) throws -> [String: Any] {
        try XCTUnwrap(HopctlCommand.command(arguments: arguments))
    }

    func testConvertImageMinimal() throws {
        let command = try build(["convert", "image", "/tmp/a.png"])
        XCTAssertEqual(command["do"] as? String, "convert.image")
        XCTAssertEqual(command["paths"] as? [String], ["/tmp/a.png"])
        XCTAssertNil(command["format"])
    }

    func testConvertImageAllOptions() throws {
        let command = try build(["convert", "image", "in.heic", "two.png",
                                 "--format", "jpeg", "--scale", "0.5", "--quality", "0.7", "--out", "/tmp/out"])
        XCTAssertEqual(command["paths"] as? [String], ["in.heic", "two.png"])
        XCTAssertEqual(command["format"] as? String, "jpeg")
        XCTAssertEqual(command["scale"] as? Double, 0.5)
        XCTAssertEqual(command["quality"] as? Double, 0.7)
        XCTAssertEqual(command["out"] as? String, "/tmp/out")
    }

    func testConvertImageWantsAPath() {
        XCTAssertThrowsError(try HopctlCommand.command(arguments: ["convert", "image"]))
    }

    func testConvertImageRejectsUnknownFlags() {
        XCTAssertThrowsError(try HopctlCommand.command(arguments: ["convert", "image", "a.png", "--faster"]))
    }

    func testConvertImageRejectsNonNumericScale() {
        XCTAssertThrowsError(try HopctlCommand.command(arguments: ["convert", "image", "a.png", "--scale", "half"]))
    }

    func testConvertRoundTripsThroughBuilder() throws {
        let command = try build(["convert", "image", "/tmp/a.png", "--format", "jpeg"])
        let data = try AgentRequestBuilder.build(command: command, id: UUID())
        let parsed = try AgentRequestV2.parse(data, now: Date())
        guard case .convertImage(let paths, let format, _, _, _) = parsed.command else {
            return XCTFail("expected convertImage, got \\(parsed.command)")
        }
        XCTAssertEqual(paths, ["/tmp/a.png"])
        XCTAssertEqual(format, "jpeg")
    }

    func testConvertRejectsBadFormat() {
        XCTAssertThrowsError(try AgentRequestBuilder.build(
            command: ["do": "convert.image", "paths": ["/tmp/a.png"], "format": "exe"], id: UUID()))
    }

    func testConvertRejectsEmptyPaths() {
        XCTAssertThrowsError(try AgentRequestBuilder.build(
            command: ["do": "convert.image", "paths": []], id: UUID()))
    }
}

// MARK: - qa verbs (stage 0)

final class AgentQAVerbTests: XCTestCase {

    private func build(_ arguments: [String]) throws -> [String: Any] {
        try XCTUnwrap(HopctlCommand.command(arguments: arguments))
    }

    func testQAStateRoundTrips() throws {
        let command = try build(["qa", "state"])
        XCTAssertEqual(command["do"] as? String, "qa.state")
        let data = try AgentRequestBuilder.build(command: command, id: UUID())
        let parsed = try AgentRequestV2.parse(data, now: Date())
        guard case .qaState = parsed.command else { return XCTFail("wrong command") }
    }

    func testQAPressCarriesControl() throws {
        let command = try build(["qa", "press", "timer.preset.25"])
        let data = try AgentRequestBuilder.build(command: command, id: UUID())
        let parsed = try AgentRequestV2.parse(data, now: Date())
        guard case .qaPress(let control) = parsed.command else { return XCTFail() }
        XCTAssertEqual(control, "timer.preset.25")
    }

    func testQADragParsesCoordinates() throws {
        let command = try build(["qa", "drag", "clipboard", "2", "3"])
        let data = try AgentRequestBuilder.build(command: command, id: UUID())
        let parsed = try AgentRequestV2.parse(data, now: Date())
        guard case .qaDrag(let module, let tab, let index) = parsed.command else { return XCTFail() }
        XCTAssertEqual(module, "clipboard")
        XCTAssertEqual(tab, 2)
        XCTAssertEqual(index, 3)
    }

    func testQADragRejectsBadCoordinates() {
        XCTAssertThrowsError(try AgentRequestBuilder.build(
            command: ["do": "qa.drag", "module": "timer", "tab": -1, "index": 0], id: UUID()))
    }

    func testQACaptureExpandsPath() throws {
        let command = try build(["qa", "capture", "~/shots/panel.png"])
        XCTAssertEqual(command["path"] as? String, NSHomeDirectory() + "/shots/panel.png")
    }

    func testQAPressWantsAControl() {
        XCTAssertThrowsError(try HopctlCommand.command(arguments: ["qa", "press"]))
    }
}
