import Foundation

/// A permission a module can cost. Not a system type — the catalog is pure
/// data and must not import the frameworks that enforce these.
public enum ModulePermission: String, Codable, Equatable, Hashable, Sendable, CaseIterable {
    /// Event taps and window moving: the window manager, the keyboard lock.
    case accessibility
    /// Reading the pixels of the screen: capture and markup.
    case screen
    /// Input metering and mute: the sound module.
    case microphone
}

/// What a module costs and what an agent can do with it, as data. SPEC:
/// docs/spec.md — "Modules", the catalog rows.
public enum ModuleCatalogMeta {

    /// The permissions a module cannot do its work without. Cost, not
    /// activation: turning the module on is free, but its first real use
    /// asks. A module absent from this table costs nothing.
    public static let permissionNeeds: [String: Set<ModulePermission>] = [
        "windows": [.accessibility],
        "keyboard": [.accessibility],
        "ocr": [.screen],
        "shot": [.screen],
        "annotate": [.screen],
        "sound": [.microphone],
    ]

    /// The permission set of one module, empty when it costs nothing.
    public static func permissions(for module: String) -> Set<ModulePermission> {
        permissionNeeds[module] ?? []
    }

    /// The permissions a SET of enabled modules needs, for the adaptive
    /// permissions screen: only what is on should ever ask. Ordered by the
    /// severity of the ask — accessibility first because it is the one the
    /// system makes hardest, microphone last because it is the narrowest.
    public static func permissions(forEnabled modules: Set<String>) -> [ModulePermission] {
        var union = Set<ModulePermission>()
        for module in modules { union.formUnion(permissions(for: module)) }
        return ModulePermission.allCases.filter { union.contains($0) }
    }

    /// Modules an agent can drive through the protocol-2 verbs: the ones
    /// with a confirmed verb surface today. This is what the catalog row's
    /// automation note is built from — a module absent here is manual only.
    public static let agentControllable: Set<String> = [
        "timer", "todos", "tracker", "sound", "prompter",
    ]

    public static func isAgentControllable(_ module: String) -> Bool {
        agentControllable.contains(module)
    }

    /// The modules whose Open action can claim a key at all — the shortcut
    /// opt-in control only makes sense for a module that HAS an open
    /// action. Zones are the window manager's own row and are excluded:
    /// they are configured as a grid, not per module.
    public static func hasShortcutOptIn(_ module: String) -> Bool {
        guard module != "windows" else { return false }
        return ModuleCatalog.open(module) != nil
    }
}
