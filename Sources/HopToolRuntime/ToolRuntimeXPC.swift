import Foundation
import HopToolKit

/// The XPC surface of the tool sidecar: one request, one reply.
@objc public protocol ToolRuntimeXPC {
    func request(_ data: Data, reply: @escaping (Data) -> Void)
}

/// The operations the sidecar understands.
public enum ToolRuntimeOperation: String, Codable, Equatable, Sendable {
    /// Handshake. The sidecar answers with an empty result.
    case hello
    /// Ask the sidecar to exit.
    case shutdown
    /// Activate a tool from a manifest.
    case activate
    /// Deactivate an activated tool.
    case deactivate
    /// Run one agent verb inside an activated tool.
    case invoke
}

/// One request sent to the sidecar.
public struct ToolRuntimeRequest: Codable, Equatable, Sendable {
    public let operation: ToolRuntimeOperation
    /// The tool the operation targets. Empty for `hello` and `shutdown`.
    public let toolID: String
    /// The agent verb for an `invoke`. Empty otherwise.
    public let verb: String
    /// The verb arguments, already encoded as JSON.
    public let args: Data
    /// The manifest of the tool being activated. Nil otherwise.
    public let manifest: ToolManifest?
    /// Correlates the reply with the request.
    public let request: UUID

    public init(operation: ToolRuntimeOperation, toolID: String = "", verb: String = "",
                args: Data = Data(), manifest: ToolManifest? = nil, request: UUID = UUID()) {
        self.operation = operation
        self.toolID = toolID
        self.verb = verb
        self.args = args
        self.manifest = manifest
        self.request = request
    }
}

/// One reply coming back from the sidecar.
public struct ToolRuntimeReply: Codable, Equatable, Sendable {
    /// Correlates the reply with the request that asked for it.
    public let request: UUID
    /// The raw result bytes of an `invoke`.
    public let result: Data?
    /// The failure description, when the sidecar refused or failed.
    public let error: String?

    public init(request: UUID, result: Data? = nil, error: String? = nil) {
        self.request = request
        self.result = result
        self.error = error
    }

    public init(_ envelope: ToolRuntimeRequest, result: Data? = nil, error: String? = nil) {
        self.init(request: envelope.request, result: result, error: error)
    }
}
