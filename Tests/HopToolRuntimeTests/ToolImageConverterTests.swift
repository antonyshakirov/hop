import XCTest
import HopCore
import HopToolKit
@testable import HopToolRuntime

final class ToolImageConverterTests: XCTestCase {

    func testManifestIsValid() throws {
        let tool = ToolImageConverter()
        try tool.manifest.validate()
        XCTAssertEqual(tool.manifest.id, "hop.tool.image-converter")
        XCTAssertEqual(tool.manifest.entry, "image-converter")
        XCTAssertEqual(tool.manifest.kind, .swift)
        XCTAssertTrue(tool.manifest.capabilities.contains(.imageConvert))
        XCTAssertTrue(tool.manifest.capabilities.contains(.fileRead))
        XCTAssertTrue(tool.manifest.capabilities.contains(.fileWrite))
    }

    func testPanelDescriptionValidates() throws {
        let tool = ToolImageConverter()
        try tool.panelDescription()?.validate()
        try tool.settingsDescription()?.validate()
    }

    func testUnknownVerbThrows() async throws {
        let tool = ToolImageConverter()
        let verb = AgentVerb(name: "unknown.verb", inputSchema: .objectSchema(), consentTier: .read, effect: "test")
        do {
            _ = try await tool.handleAgentVerb(verb, args: [:])
            XCTFail("should throw")
        } catch let error as ToolError {
            switch error {
            case .unknownVerb(let name): XCTAssertEqual(name, "unknown.verb")
            default: XCTFail("wrong error: \(error)")
            }
        }
    }

    func testMissingPathsThrows() async throws {
        let tool = ToolImageConverter()
        let verb = AgentVerb(name: "convert.image", inputSchema: .objectSchema(), consentTier: .read, effect: "convert")
        do {
            _ = try await tool.handleAgentVerb(verb, args: ["paths": .array([])])
            XCTFail("should throw")
        } catch let error as ToolError {
            switch error {
            case .invalidInput(let msg): XCTAssertTrue(msg.contains("path"))
            default: XCTFail("wrong error: \(error)")
            }
        }
    }

    func testTooManyPathsThrows() async throws {
        let tool = ToolImageConverter()
        let verb = AgentVerb(name: "convert.image", inputSchema: .objectSchema(), consentTier: .read, effect: "convert")
        let paths = Array(repeating: "/tmp/test.png", count: 21)
        let args: AgentArguments = ["paths": .array(paths.map { .string($0) })]
        do {
            _ = try await tool.handleAgentVerb(verb, args: args)
            XCTFail("should throw")
        } catch let error as ToolError {
            switch error {
            case .invalidInput(let msg): XCTAssertTrue(msg.contains("20"))
            default: XCTFail("wrong error: \(error)")
            }
        }
    }

    func testInvalidFormatThrows() async throws {
        let tool = ToolImageConverter()
        let verb = AgentVerb(name: "convert.image", inputSchema: .objectSchema(), consentTier: .read, effect: "convert")
        let args: AgentArguments = [
            "paths": .array([.string("/tmp/test.png")]),
            "format": .string("gif")
        ]
        do {
            _ = try await tool.handleAgentVerb(verb, args: args)
            XCTFail("should throw")
        } catch let error as ToolError {
            switch error {
            case .invalidInput(let msg): XCTAssertTrue(msg.contains("format"))
            default: XCTFail("wrong error: \(error)")
            }
        }
    }

    func testScaleOutOfRangeThrows() async throws {
        let tool = ToolImageConverter()
        let verb = AgentVerb(name: "convert.image", inputSchema: .objectSchema(), consentTier: .read, effect: "convert")
        let args: AgentArguments = [
            "paths": .array([.string("/tmp/test.png")]),
            "scale": .number(2.0)
        ]
        do {
            _ = try await tool.handleAgentVerb(verb, args: args)
            XCTFail("should throw")
        } catch let error as ToolError {
            switch error {
            case .invalidInput(let msg): XCTAssertTrue(msg.contains("scale"))
            default: XCTFail("wrong error: \(error)")
            }
        }
    }

    func testQualityOutOfRangeThrows() async throws {
        let tool = ToolImageConverter()
        let verb = AgentVerb(name: "convert.image", inputSchema: .objectSchema(), consentTier: .read, effect: "convert")
        let args: AgentArguments = [
            "paths": .array([.string("/tmp/test.png")]),
            "quality": .number(1.5)
        ]
        do {
            _ = try await tool.handleAgentVerb(verb, args: args)
            XCTFail("should throw")
        } catch let error as ToolError {
            switch error {
            case .invalidInput(let msg): XCTAssertTrue(msg.contains("quality"))
            default: XCTFail("wrong error: \(error)")
            }
        }
    }

    func testCatalogResolvesImageConverter() throws {
        let manifest = ToolManifest(
            id: "hop.tool.image-converter",
            version: "1.0.0",
            apiVersion: 1,
            capabilities: [.imageConvert],
            entry: "image-converter",
            kind: .swift
        )
        let resolution = ToolProviderCatalog.resolve(manifest)
        switch resolution {
        case .provider(let provider):
            XCTAssertEqual(provider.manifest.id, "hop.tool.image-converter")
            XCTAssertEqual(provider.manifest.entry, "image-converter")
        case .unknownEntry(let entry):
            XCTFail("catalog should resolve image-converter, got unknownEntry: \(entry)")
        case .unsupportedKind(let kind):
            XCTFail("catalog should not reject swift kind, got unsupportedKind: \(kind.rawValue)")
        }
    }

    func testPermissionsNeededIsEmpty() throws {
        let tool = ToolImageConverter()
        XCTAssertTrue(tool.permissionsNeeded().isEmpty)
    }
}