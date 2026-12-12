/// Which hotkey actions may hold their combination right now. A module that is
/// switched off claims nothing, and with the master switch off nothing is
/// claimed at all; the saved combinations are never touched.
/// SPEC: docs/spec.md — "Which combination may be claimed".
public enum HotkeyActivation {
    public static func registrable(masterOn: Bool = true,
                                   windowZones: Bool = true,
                                   inactiveModules: Set<String> = [],
                                   drawingLayerUp: Bool = false,
                                   prompterExpanded: Bool = false) -> [ModuleAction] {
        guard masterOn else { return [] }
        var actions = [ModuleCatalog.panelAction]
        for module in ModuleCatalog.modules where !inactiveModules.contains(module.id) {
            actions.append(contentsOf: module.actions.filter { action in
                guard windowZones || !action.isWindowZone else { return false }
                // The drawing layer's mode key answers to nothing while there is
                // no layer, so it holds its combination only while there is one.
                if action == ModuleCatalog.annotatePassAction { return drawingLayerUp }
                if ModuleCatalog.prompterExpandedActions.contains(action) { return prompterExpanded }
                return true
            })
        }
        return actions
    }

    /// The combination an action answers to given what is stored for it: an empty
    /// value is "switched off", an absent or unreadable one is the shipped default.
    public static func combo(stored: String?, for action: ModuleAction) -> ModuleCombo? {
        if let stored {
            if stored.isEmpty { return nil }
            let parts = stored.split(separator: ":")
            if parts.count == 2, let modifiers = UInt32(parts[0]), let keyCode = UInt32(parts[1]) {
                return ModuleCombo(keyCode: keyCode, modifiers: modifiers)
            }
        }
        return action.defaultCombo
    }
}
