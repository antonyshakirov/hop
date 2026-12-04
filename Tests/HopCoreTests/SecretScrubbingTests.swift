import XCTest
@testable import HopCore

final class SecretScrubbingTests: XCTestCase {

    // MARK: substitute

    func testSubstituteReplacesKnownPlaceholders() {
        let (result, used) = SecretScrubbing.substitute(
            "curl -H \"auth: {{api_key}}\" example.com",
            secrets: ["api_key": "sk-live-1234"])
        XCTAssertEqual(result, "curl -H \"auth: sk-live-1234\" example.com")
        XCTAssertEqual(used, ["api_key"])
    }

    func testSubstituteLeavesUnknownNamesVisible() {
        let (result, used) = SecretScrubbing.substitute("echo {{missing}}", secrets: [:])
        XCTAssertEqual(result, "echo {{missing}}")
        XCTAssertEqual(used, [])
    }

    func testSubstituteLeavesProseBracesAlone() {
        let (result, _) = SecretScrubbing.substitute("use {{ or }} with spaces {{ not a name }}", secrets: [:])
        XCTAssertEqual(result, "use {{ or }} with spaces {{ not a name }}")
    }

    func testSubstituteRepeatsNamesOnlyOnceInUsed() {
        let (_, used) = SecretScrubbing.substitute("{{k}} {{k}} {{k}}", secrets: ["k": "v123"])
        XCTAssertEqual(used, ["k"])
    }

    // MARK: assignments

    func testAssignmentsQuoteValuesSafely() {
        let out = SecretScrubbing.assignments(for: ["TOKEN": "ab'cd"])!
        XCTAssertEqual(out, "export TOKEN='ab'\\''cd'; ")
    }

    func testAssignmentsRefuseInjectionNames() {
        XCTAssertNil(SecretScrubbing.assignments(for: ["A;rm -rf": "x123"]))
        XCTAssertNil(SecretScrubbing.assignments(for: ["1STARTSWITHDIGIT": "x123"]))
    }

    func testAssignmentsEmptyForNoSecrets() {
        XCTAssertEqual(SecretScrubbing.assignments(for: [:]), "")
    }

    // MARK: encodings

    func testEncodingsCoverBase64URLEscapedAndJSON() {
        let forms = SecretScrubbing.encodings(of: "key with spaces&=\"")
        XCTAssertTrue(forms.contains("key with spaces&=\""))
        XCTAssertTrue(forms.contains(Data("key with spaces&=\"".utf8).base64EncodedString()))
        XCTAssertTrue(forms.contains { $0.contains("%20") || $0.contains("%26") })
        XCTAssertTrue(forms.contains { $0.contains("\\\"") })
    }

    func testShortSecretsProduceNoPatterns() {
        XCTAssertEqual(SecretScrubbing.encodings(of: "abc"), [])
    }

    func testEncodingsSortLongestFirst() {
        let forms = SecretScrubbing.encodings(of: "abcd")
        let lengths = forms.map(\.count)
        XCTAssertEqual(lengths, lengths.sorted(by: >))
    }

    // MARK: scrub

    func testScrubRedactsRawSecretNamingTheKey() {
        let out = SecretScrubbing.scrub("token is sk-live-9999 ok", secrets: ["api": "sk-live-9999"])
        XCTAssertEqual(out, "token is •••api••• ok")
    }

    func testScrubRedactsBase64Form() {
        let secret = "sk-live-abcdef"
        let b64 = Data(secret.utf8).base64EncodedString()
        let out = SecretScrubbing.scrub("dump: \(b64) end", secrets: ["api": secret])
        XCTAssertFalse(out.contains(b64))
        XCTAssertTrue(out.contains("•••api•••"))
    }

    func testScrubRedactsURLEncodedForm() {
        let secret = "pa?ss=word&x"
        let url = secret.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)!
        let out = SecretScrubbing.scrub("redirect \(url)", secrets: ["cred": secret])
        XCTAssertFalse(out.contains(url))
    }

    func testScrubHandlesOverlappingSecretsLongestFirst() {
        let out = SecretScrubbing.scrub(
            "values: abcdefghij",
            secrets: ["short": "abcd", "long": "abcdefghij"])
        XCTAssertEqual(out, "values: •••long•••")
    }

    func testScrubLeavesOrdinaryTextAlone() {
        let text = "perfectly ordinary command output"
        XCTAssertEqual(SecretScrubbing.scrub(text, secrets: ["k": "sk-123456"]), text)
    }

    func testScrubEmptySecretsIsIdentity() {
        XCTAssertEqual(SecretScrubbing.scrub("anything", secrets: [:]), "anything")
    }
}
