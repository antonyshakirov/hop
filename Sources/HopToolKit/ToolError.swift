import Foundation

/// An error raised by the tool manifest, registry, or agent verb surface.
public enum ToolError: Error, Equatable, Sendable {
    case invalidManifest(String)
    case invalidDescription(String)
    case duplicateTool(String)
    case unknownTool(String)
    case inactiveTool(String)
    case permissionDenied(String)
    case invalidVerb(String)
    case duplicateVerb(String)
    case unknownVerb(String)
    case verbUnavailable(String)
    case invalidInput(String)
    // Transport failures
    case runtimeUnavailable
    case runtimeStopped
    case runtimeTimeout
    case memoryLimit
}

extension ToolError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .invalidManifest(let detail): return "Invalid tool manifest: \(detail)"
        case .invalidDescription(let detail): return "Invalid tool description: \(detail)"
        case .duplicateTool(let id): return "Duplicate tool: \(id)"
        case .unknownTool(let id): return "Unknown tool: \(id)"
        case .inactiveTool(let id): return "Inactive tool: \(id)"
        case .permissionDenied(let detail): return "Tool permission denied: \(detail)"
        case .invalidVerb(let detail): return "Invalid agent verb: \(detail)"
        case .duplicateVerb(let name): return "Duplicate agent verb: \(name)"
        case .unknownVerb(let name): return "Unknown agent verb: \(name)"
        case .verbUnavailable(let name): return "Agent verb has no handler: \(name)"
        case .invalidInput(let detail): return "Invalid agent verb input: \(detail)"
        case .runtimeUnavailable: return "Tool runtime unavailable"
        case .runtimeStopped: return "Tool runtime stopped"
        case .runtimeTimeout: return "Tool runtime request timed out"
        case .memoryLimit: return "Tool runtime exceeded memory limit"
        }
    }
}
