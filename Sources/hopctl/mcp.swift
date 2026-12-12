import Foundation
import HopCore

// SPEC: docs/spec.md — "hopctl mcp". Only wires stdin/stdout to MCPServer;
// stdout carries protocol lines and nothing else.

func runMCPServer(bridge: FileAgentBridge) -> Never {
    let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
    let server = MCPServer(bridge: bridge, serverVersion: version ?? "dev")
    FileHandle.standardError.write(Data("hop mcp: serving \(bridge.directory.path)\n".utf8))
    while let line = readLine(strippingNewline: true) {
        guard let reply = server.handle(line: line) else { continue }
        FileHandle.standardOutput.write(Data((reply + "\n").utf8))
    }
    exit(0)
}
