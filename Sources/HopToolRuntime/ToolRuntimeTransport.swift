import Foundation
import HopToolKit

/// The main-actor boundary the app drives to run tools in the sidecar process.
///
/// The transport owns one XPC connection to a `<bundle-id>.tool-runtime`
/// service. The service hosts the Swift `ToolProvider` implementations, so a
/// tool that misbehaves cannot take the app down with it. Everything the
/// transport reports back is a `ToolError`: the tool-domain error currency the
/// rest of the toolkit already speaks.
@MainActor
public protocol ToolRuntimeTransport: AnyObject {
    /// Called once when the sidecar goes away, with the reason it stopped.
    var didStop: ((ToolError) -> Void)? { get set }
    /// Starts the sidecar and activates one tool against it.
    func activate(manifest: ToolManifest) async throws
    /// Deactivates an activated tool, leaving the sidecar itself running.
    func deactivate(toolID: String) async throws
    /// Runs one agent verb inside the sidecar and returns its raw result bytes.
    func invoke(toolID: String, verb: String, args: Data) async throws -> Data
    /// Shuts the sidecar down, killing it if it does not exit in time.
    func stop()
}
