import AppKit
import HopCore

/// The QA harness: semantic driving and machine-readable state for the
/// regression net, gated to debug builds and the dev bundle. Gating is a
/// hard boundary, not a courtesy — a release binary answers every qa verb
/// with `qa_unavailable`, because semantic driving is exactly the power an
/// impostor client would want, and nobody's production install needs it.
///
/// The verbs do only what the user could: pressing a control that is not
/// there or not enabled fails, dragging a module goes through the same
/// `PanelTabsModel` mutations the gesture recognizer calls, and state is
/// read back from the same storage the UI reads. SPEC: docs/spec.md — "QA harness".
@MainActor
enum QAHarness {

    static var enabled: Bool {
        #if DEBUG
        return true
        #else
        return Bundle.main.bundleIdentifier?.hasSuffix(".dev") == true
        #endif
    }

    // MARK: - state

    /// The QA slice of truth: tab layout with module placement, the hidden
    /// set, the onboarding step. Everything else — timer, todos, tracking —
    /// already publishes into agent-state.json, and duplicating it here
    /// would fork the truth.
    static func state(now: Date = Date()) -> [String: Any] {
        _ = now
        let defaults = UserDefaults.standard
        var out: [String: Any] = [:]
        if let model = PanelTabsModel.decode(defaults.string(forKey: SettingsKey.panelTabs) ?? "") {
            out["spaces"] = model.tabs.enumerated().map { index, tab in
                ["index": index, "id": tab.id.uuidString.lowercased(), "icon": tab.icon, "modules": tab.moduleKeys]
            }
            out["inactiveModules"] = model.inactive
            // JSONSerialization accepts arrays, never sets — and its
            // failure is an ObjC exception Swift cannot catch, so this
            // conversion is load-bearing, not cosmetic.
            out["hiddenModules"] = Array(model.hidden).sorted()
        }
        out["onboardingStep"] = defaults.integer(forKey: SettingsKey.onboardingStep)
        return out
    }

    // MARK: - press

    /// The semantic control registry. Ids are stable strings — they double
    /// as accessibility identifiers on the views that carry them. A press
    /// on a control that does not exist or is disabled is an error, because
    /// that is exactly what a user would hit.
    static func press(_ control: String, on model: AppModel) -> AgentResultV2 {
        let engine = model.engine
        // timer.preset.<minutes> — the preset chips and the drum's quick starts.
        if control.hasPrefix("timer.preset.") {
            guard let minutes = Int(control.dropFirst("timer.preset.".count)), minutes >= 1, minutes <= 180,
                  !engine.isStopwatch, engine.state == .idle
            else { return .rejected("control_unavailable") }
            engine.setDuration(TimeInterval(minutes * 60))
            return .applied()
        }
        // module.<key>.on / .off — the catalog switches.
        if control.hasPrefix("module.") {
            let rest = String(control.dropFirst("module.".count))
            for suffix in [".on", ".off"] {
                if rest.hasSuffix(suffix) {
                    let key = String(rest.dropLast(suffix.count))
                    guard ModuleCatalog.modules.contains(where: { $0.id == key })
                    else { return .rejected("control_unknown") }
                    let wantOn = suffix == ".on"
                    if ModuleActivation.isOn(key) == wantOn { return .noChange() }
                    // Activation IS the hidden set in the stored tabs model —
                    // there is no second switch anywhere, so the press writes
                    // exactly what the catalog switch writes.
                    let defaults = UserDefaults.standard
                    guard var tabs = PanelTabsModel.decode(defaults.string(forKey: SettingsKey.panelTabs) ?? "")
                    else { return .rejected("control_unavailable") }
                    tabs.setHidden(key, hidden: !wantOn)
                    defaults.set(tabs.encoded(), forKey: SettingsKey.panelTabs)
                    ModuleActivation.announceChange()
                    return .applied()
                }
            }
            return .rejected("control_unknown")
        }
        return .rejected("control_unknown")
    }

    // MARK: - drag

    /// Module-chip placement through the stored tabs model — the same
    /// mutations the gesture recognizer commits, applied to the same
    /// storage. The running panel re-reads on its next appearance, which is
    /// exactly how an external arrange while the panel is closed should
    /// behave.
    static func drag(module: String, tab: Int, index: Int) -> AgentResultV2 {
        let defaults = UserDefaults.standard
        guard var model = PanelTabsModel.decode(defaults.string(forKey: SettingsKey.panelTabs) ?? ""),
              tab < model.tabs.count
        else { return .rejected("drag_target_missing") }
        let tabID = model.tabs[tab].id
        let known = model.tabs.flatMap(\.moduleKeys) + model.inactive + model.hidden
        guard known.contains(module) || ModuleCatalog.modules.contains(where: { $0.id == module })
        else { return .rejected("module_unknown") }
        model.applyDrop(module: module, toTab: tabID, at: index)
        defaults.set(model.encoded(), forKey: SettingsKey.panelTabs)
        ModuleActivation.announceChange()
        return .applied()
    }

    // MARK: - capture

    /// Renders the panel window to a PNG at the given path. In-process
    /// rendering needs no Screen Recording permission and no screencapture —
    /// the window draws itself into a bitmap, the bitmap writes itself out.
    static func capture(to path: String) -> AgentResultV2 {
        guard let window = NSApp.windows.first(where: { $0.isVisible && $0.contentView != nil }),
              let content = window.contentView
        else { return .rejected("no_visible_window") }
        guard let rep = content.bitmapImageRepForCachingDisplay(in: content.bounds) else { return .rejected("capture_failed") }
        content.cacheDisplay(in: content.bounds, to: rep)
        guard let png = rep.representation(using: .png, properties: [:]) else { return .rejected("capture_failed") }
        let url = URL(fileURLWithPath: (path as NSString).expandingTildeInPath)
        do {
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try png.write(to: url)
            return .applied()
        } catch { return .rejected("capture_write_failed") }
    }
}
