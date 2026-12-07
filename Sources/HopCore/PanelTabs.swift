import Foundation

/// Where a module last sat in the spatial view: which space and at what
/// index. Remembered when the module leaves every space, so re-adding it
/// later can put it back where the user had it instead of at some default
/// end. SPEC: docs/spec.md — "Modules".
public struct ModulePlacement: Codable, Equatable {
    public var tabID: UUID
    public var index: Int

    public init(tabID: UUID, index: Int) {
        self.tabID = tabID
        self.index = index
    }
}

/// A single user-managed tab ("space") in the panel: an icon plus the
/// ordered module keys shown while that tab is selected.
public struct PanelTab: Codable, Equatable, Identifiable {
    public let id: UUID
    public var icon: String
    public var moduleKeys: [String]

    public init(id: UUID = UUID(), icon: String, moduleKeys: [String]) {
        self.id = id
        self.icon = icon
        self.moduleKeys = moduleKeys
    }
}

/// The user's arrangement of panel tabs. SPEC: docs/spec.md — "Modules".
public struct PanelTabsModel: Codable, Equatable {
    public var tabs: [PanelTab]
    public var inactive: [String]
    /// Modules that keep their place on a space but are not drawn there.
    public var hidden: Set<String>
    /// Where each module sat the last time it was on a space, captured as it
    /// left. Modules currently on a space do not need an entry — their
    /// placement is their position — so this only holds keys for modules
    /// that are off the spatial view entirely.
    public var lastPlacement: [String: ModulePlacement]

    public static let maxTabs = 4

    public init(tabs: [PanelTab], inactive: [String] = [], hidden: Set<String> = [], lastPlacement: [String: ModulePlacement] = [:]) {
        self.tabs = tabs
        self.inactive = inactive
        self.hidden = hidden
        self.lastPlacement = lastPlacement
    }

    private enum CodingKeys: String, CodingKey { case tabs, inactive, hidden, lastPlacement }

    /// `inactive` is decoded leniently so models saved before the field
    /// existed keep loading (missing → empty bucket) instead of failing to
    /// decode and wiping the user's spaces back to a fresh migrate.
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        tabs = try container.decode([PanelTab].self, forKey: .tabs)
        inactive = try container.decodeIfPresent([String].self, forKey: .inactive) ?? []
        hidden = try container.decodeIfPresent(Set<String>.self, forKey: .hidden) ?? []
        lastPlacement = try container.decodeIfPresent([String: ModulePlacement].self, forKey: .lastPlacement) ?? [:]
    }

    /// Adds an empty tab with `icon`. Returns its id, or nil (no change) if
    /// `maxTabs` is already reached.
    @discardableResult
    public mutating func addTab(icon: String) -> UUID? {
        guard tabs.count < Self.maxTabs else { return nil }
        let tab = PanelTab(icon: icon, moduleKeys: [])
        tabs.append(tab)
        return tab.id
    }

    /// Removes the tab; its modules land at the END of the space to its LEFT,
    /// keeping whatever visibility they had. Deleting the first space sends them
    /// to what becomes the first.
    /// SPEC: docs/spec.md — the spaces table.
    public mutating func deleteTab(_ id: UUID) {
        guard tabs.count > 1, let index = tabs.firstIndex(where: { $0.id == id }) else { return }
        let removed = tabs.remove(at: index)
        let target = max(0, index - 1)
        tabs[target].moduleKeys.append(contentsOf: removed.moduleKeys)
    }

    /// Moves the tab at `from` to `to`. No-op if either index is out of
    /// bounds for the current tab count.
    public mutating func moveTab(from: Int, to: Int) {
        guard tabs.indices.contains(from), tabs.indices.contains(to) else { return }
        let tab = tabs.remove(at: from)
        tabs.insert(tab, at: to)
    }

    /// No-op if `tabID` doesn't match any tab.
    public mutating func setIcon(_ icon: String, tabID: UUID) {
        guard let index = tabs.firstIndex(where: { $0.id == tabID }) else { return }
        tabs[index].icon = icon
    }

    /// Moves `module` into `toTab` at `index` (clamped into the tab's range),
    /// removing it from wherever it currently lives. The positioned sibling
    /// of `move(module:toTab:)`: column layouts drop ON a card, and the card
    /// is a position, not just a destination.
    public mutating func move(module: String, toTab: UUID, at index: Int) {
        guard let toIndex = tabs.firstIndex(where: { $0.id == toTab }) else { return }
        var keys = tabs.map(\.moduleKeys)
        var inactiveCopy = inactive
        var found = false
        for tabIndex in keys.indices {
            if let at = keys[tabIndex].firstIndex(of: module) {
                keys[tabIndex].remove(at: at)
                found = true
            }
        }
        if !found {
            guard let inactiveAt = inactiveCopy.firstIndex(of: module) else { return }
            inactiveCopy.remove(at: inactiveAt)
        }
        let clamped = max(0, min(index, keys[toIndex].count))
        keys[toIndex].insert(module, at: clamped)
        for tabIndex in keys.indices { tabs[tabIndex].moduleKeys = keys[tabIndex] }
        inactive = inactiveCopy
        lastPlacement.removeValue(forKey: module)
    }

    /// Moves `module` to the end of `toTab`'s module list, removing it from
    /// wherever it currently lives — another tab OR the inactive bucket (so
    /// this is also how a hidden module is reactivated). No-op if the module or
    /// the target tab isn't known.
    public mutating func move(module: String, toTab: UUID) {
        guard let toIndex = tabs.firstIndex(where: { $0.id == toTab }) else { return }
        if let fromIndex = tabs.firstIndex(where: { $0.moduleKeys.contains(module) }) {
            tabs[fromIndex].moduleKeys.removeAll { $0 == module }
        } else if inactive.contains(module) {
            inactive.removeAll { $0 == module }
        } else {
            return   // unknown module — no-op
        }
        tabs[toIndex].moduleKeys.append(module)
        lastPlacement.removeValue(forKey: module)
    }

    /// Forgets `module` completely — for one that is gone, not one that is hidden.
    /// Its position is captured into `lastPlacement` first: gone from the
    /// spatial view should not mean gone from memory.
    public mutating func remove(module: String) {
        capturePlacement(module)
        for index in tabs.indices { tabs[index].moduleKeys.removeAll { $0 == module } }
        inactive.removeAll { $0 == module }
        hidden.remove(module)
    }

    /// Records the module's current space and index into `lastPlacement`.
    /// No-op for a module that is not on any space — memory is only ever
    /// written from a real position, never invented.
    public mutating func capturePlacement(_ module: String) {
        for tab in tabs {
            if let index = tab.moduleKeys.firstIndex(of: module) {
                lastPlacement[module] = ModulePlacement(tabID: tab.id, index: index)
                return
            }
        }
    }

    /// Puts `module` back where `lastPlacement` says the user last had it:
    /// same space if it still exists (clamped into its current range), the
    /// nearest surviving space if it does not. Returns false when there is
    /// nothing to restore — no memory, or no spaces at all — so the caller
    /// can fall back to its default placement. Explicit placement (a drop, a
    /// move) always wins over memory: both `move` and `applyDrop` clear the
    /// entry, since the module is once again where the user put it.
    @discardableResult
    public mutating func restoreToRememberedPlacement(module: String) -> Bool {
        guard let remembered = lastPlacement[module], !tabs.isEmpty else { return false }
        guard !tabs.contains(where: { $0.moduleKeys.contains(module) }) else { return false }
        inactive.removeAll { $0 == module }
        let tabIndex = tabs.firstIndex(where: { $0.id == remembered.tabID }) ?? 0
        let clamped = min(max(remembered.index, 0), tabs[tabIndex].moduleKeys.count)
        tabs[tabIndex].moduleKeys.insert(module, at: clamped)
        lastPlacement.removeValue(forKey: module)
        return true
    }

    public func isHidden(_ module: String) -> Bool { hidden.contains(module) }

    /// Hides or shows `module` where it already sits; its place does not change.
    public mutating func setHidden(_ module: String, hidden isHidden: Bool) {
        if isHidden { hidden.insert(module) } else { hidden.remove(module) }
    }

    /// SPEC: docs/spec.md — the old bucket's modules become hidden on space one.
    public mutating func liftInactiveIntoHidden() {
        guard !inactive.isEmpty, !tabs.isEmpty else { return }
        tabs[0].moduleKeys.append(contentsOf: inactive)
        hidden.formUnion(inactive)
        inactive = []
    }

    /// Repositions `module` within `inTab`'s own module list. `to` is
    /// clamped to the tab's valid index range, so a caller can pass an
    /// out-of-range index to mean "move to the start/end". No-op if the tab
    /// or the module within it isn't known.
    public mutating func reorder(module: String, inTab: UUID, to: Int) {
        guard let tabIndex = tabs.firstIndex(where: { $0.id == inTab }),
              let moduleIndex = tabs[tabIndex].moduleKeys.firstIndex(of: module) else { return }
        tabs[tabIndex].moduleKeys.remove(at: moduleIndex)
        let clamped = min(max(to, 0), tabs[tabIndex].moduleKeys.count)
        tabs[tabIndex].moduleKeys.insert(module, at: clamped)
    }

    /// Appends any of `modules` not already present in a tab OR the inactive
    /// bucket to the first tab. Used at app-update time to place newly
    /// introduced modules somewhere (new modules ship visible) without
    /// disturbing existing tabs or reactivating a hidden module.
    public mutating func ensure(modules: [String]) {
        // A caller can construct a model with no tabs (the public init does not
        // forbid it, unlike `decode`). There is nowhere to place new modules
        // then, so this is a no-op rather than a `tabs[0]` out-of-bounds crash.
        guard !tabs.isEmpty else { return }
        var known = Set(tabs.flatMap(\.moduleKeys)).union(inactive)
        let missing = modules.filter { key in
            guard !known.contains(key) else { return false }
            known.insert(key)
            return true
        }
        // SPEC: docs/spec.md — "Network access": a new reporting module joins the
        // space the monitor already lives on, not the first one.
        for key in missing {
            let home = Self.reportingModules.contains(key)
                ? tabs.firstIndex { $0.moduleKeys.contains(where: Self.reportingModules.contains) } ?? 0
                : 0
            tabs[home].moduleKeys.append(key)
        }
    }

    /// Applies a settings-table drop of `module` onto `tabID` at `index`: the
    /// module is removed from wherever it currently lives (another tab or the
    /// inactive bucket) and pinned to `index` within `tabID`. Because it is a
    /// remove-then-insert, dropping a module onto its own slot is a no-op; the
    /// underlying mutators guard, so an unknown tab or module is a no-op too.
    /// This is the pure resolver the panel's drop UI feeds an insert index into.
    public mutating func applyDrop(module: String, toTab tabID: UUID, at index: Int) {
        move(module: module, toTab: tabID)
        reorder(module: module, inTab: tabID, to: index)
    }

    /// Drop resolution in VISIBLE coordinates. The organizer's columns draw
    /// only the modules that are on; hidden ones keep their place in
    /// `moduleKeys` but take no visible slot, so an insertion index read off
    /// the screen counts only visible chips. This maps that index back into
    /// the full list: the position after the (visibleIndex)-th visible key,
    /// skipping hidden ones. Dropping at the visible end lands after the last
    /// visible key but before any hidden keys that trail it — a hidden module
    /// never leaps ahead of one the user can see.
    public mutating func applyDropAtVisibleIndex(module: String, toTab tabID: UUID, visibleIndex: Int) {
        guard let tabIndex = tabs.firstIndex(where: { $0.id == tabID }) else { return }
        move(module: module, toTab: tabID)
        guard let full = tabs[tabIndex].moduleKeys.firstIndex(of: module) else { return }
        tabs[tabIndex].moduleKeys.remove(at: full)
        var visibleSeen = 0
        var insertion = tabs[tabIndex].moduleKeys.count
        for (index, key) in tabs[tabIndex].moduleKeys.enumerated() {
            if hidden.contains(key) { continue }
            if visibleSeen == visibleIndex {
                insertion = index
                break
            }
            visibleSeen += 1
        }
        // Past the last visible key: land right after it, ahead of trailing hidden ones.
        if visibleSeen == visibleIndex && insertion == tabs[tabIndex].moduleKeys.count {
            insertion = tabs[tabIndex].moduleKeys.count
            for (index, key) in tabs[tabIndex].moduleKeys.enumerated().reversed() {
                if hidden.contains(key) { insertion = index } else { break }
            }
        }
        tabs[tabIndex].moduleKeys.insert(module, at: min(insertion, tabs[tabIndex].moduleKeys.count))
    }

    /// The visible keys of a tab, in order — what the organizer's columns
    /// draw and what visible-coordinate drops count over.
    public func visibleKeys(inTab tabID: UUID) -> [String] {
        guard let tab = tabs.first(where: { $0.id == tabID }) else { return [] }
        return tab.moduleKeys.filter { !hidden.contains($0) }
    }

    /// Puts a module back into the spatial view: where the memory says the
    /// user had it when there is a memory, the end of the first space when
    /// there is not. Used by tap-to-add in the catalog tray — the path that
    /// has no drop coordinates to be explicit with. Returns false when the
    /// module cannot be placed at all (no spaces, which a valid model never
    /// has, or the module already placed).
    @discardableResult
    public mutating func placeRestoringMemory(module: String) -> Bool {
        guard !tabs.isEmpty, !tabs.contains(where: { $0.moduleKeys.contains(module) }) else { return false }
        if restoreToRememberedPlacement(module: module) { return true }
        inactive.removeAll { $0 == module }
        tabs[0].moduleKeys.append(module)
        return true
    }

    /// The id of the tab holding `module`, or nil if no tab does.
    public func tabID(containing module: String) -> UUID? {
        tabs.first { $0.moduleKeys.contains(module) }?.id
    }

    /// JSON representation for UserDefaults storage.
    public func encoded() -> String {
        guard let data = try? JSONEncoder().encode(self),
              let string = String(data: data, encoding: .utf8) else {
            return ""
        }
        return string
    }

    /// Inverse of `encoded()`. Returns nil for anything that isn't a valid
    /// encoding of this type, so callers can fall back to `migrate` on
    /// first launch or corrupted storage. This also rejects well-formed
    /// JSON that violates the model's own invariants (tab count, unique
    /// module keys) — storage is UserDefaults, which a user can hand-edit.
    public static func decode(_ raw: String) -> PanelTabsModel? {
        guard let data = raw.data(using: .utf8),
              let model = try? JSONDecoder().decode(PanelTabsModel.self, from: data),
              model.isValid else { return nil }
        return model
    }

    /// Whether the model currently satisfies both documented invariants: a
    /// valid tab count, and every module key unique across tabs AND inactive.
    private var isValid: Bool {
        guard (1...Self.maxTabs).contains(tabs.count) else { return false }
        let allKeys = tabs.flatMap(\.moduleKeys) + inactive
        guard hidden.isSubset(of: Set(allKeys)) else { return false }
        return Set(allKeys).count == allKeys.count
    }

    /// Rebuilds the ACTIVE layout onto the canonical three-space shape a fresh
    /// install gets, converging any decoded legacy (1.3.x) or mid-shuffled state
    /// in one shot — this is the pure core of the 1.4.0 migration, so the new
    /// time-management modules appear immediately with no opt-in:
    ///   - space 1: every active module that is NOT system/tracker/todos, in the
    ///     order first encountered scanning the current spaces front to back,
    ///     keeping space 1's current icon;
    ///   - a "display" space with `system` alone — only if system is active;
    ///   - a "clock" space with `tracker` then `todos` — only whichever of the
    ///     two are active.
    /// A hidden module stays hidden: one the user had put away
    /// (e.g. a monitor they turned off before updating) stays hidden, exactly
    /// where they left it — canonicalization only rearranges what is ON a space.
    /// Any space beyond these three dissolves; its active modules were already
    /// folded into space 1. Defensive no-op on a caller-built empty model (there
    /// is no first-tab icon to keep).
    /// The second space is everything that REPORTS: the monitor, the speed test
    /// and the torrents. The first space was carrying all
    /// three plus every tool, which is more than one panel should say at once.
    public static let reportingModules = ["system", "speedtest", "torrent", "network"]
    public static let timeModules = ["tracker", "todos"]
    /// The fourth space: what works ON files rather than reporting about the
    /// Mac.
    public static let toolModules = ["archive", "uninstall", "color"]

    public func canonicalized() -> PanelTabsModel {
        guard let firstIcon = tabs.first?.icon else { return self }
        let managed = Set(Self.reportingModules + Self.timeModules + Self.toolModules)

        var seen = Set<String>()
        var primary: [String] = []
        for tab in tabs {
            for key in tab.moduleKeys where !managed.contains(key) && !seen.contains(key) {
                seen.insert(key)
                primary.append(key)
            }
        }

        var canonical = [PanelTab(icon: firstIcon, moduleKeys: primary)]
        // A module that is off still belongs to its space, so the space exists as
        // long as ANY of its modules is on.
        let reporting = Self.reportingModules.filter { !isPutAway($0) }
        if !reporting.isEmpty {
            canonical.append(PanelTab(icon: "display", moduleKeys: reporting))
        }
        let clock = Self.timeModules.filter { !isPutAway($0) }
        if !clock.isEmpty {
            canonical.append(PanelTab(icon: "clock", moduleKeys: clock))
        }
        let tools = Self.toolModules.filter { !isPutAway($0) }
        if !tools.isEmpty {
            canonical.append(PanelTab(icon: "tray", moduleKeys: tools))
        }

        var result = self
        result.tabs = canonical
        return result
    }

    private func isPutAway(_ module: String) -> Bool {
        hidden.contains(module) || inactive.contains(module)
    }

    /// First-launch migration from the old flat module order: everything
    /// goes into a "house" tab, with the system monitor split into its own
    /// "display" tab (it should LOOK like a monitor) and the time-management
    /// pair — tracker + to-dos — into a "clock" tab. A fresh migrate already
    /// contains "system", "tracker" and "todos", so `ensure` appends nothing
    /// for them.
    public static func migrate(moduleOrder: [String]) -> PanelTabsModel {
        let managed = Set(reportingModules + timeModules + toolModules)
        let primary = PanelTab(icon: "house", moduleKeys: moduleOrder.filter { !managed.contains($0) })
        let system = PanelTab(icon: "display", moduleKeys: reportingModules)
        let tracker = PanelTab(icon: "clock", moduleKeys: timeModules)
        let tools = PanelTab(icon: "tray", moduleKeys: toolModules)
        return PanelTabsModel(tabs: [primary, system, tracker, tools])
    }
}
