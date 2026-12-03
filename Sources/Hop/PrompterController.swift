import Combine
import Foundation
import HopCore

enum PrompterPanelState: Equatable {
    case closed, expanded, collapsed
}

/// What the on-screen panel offers the controller. The controller holds every
/// decision; the window only draws what it is told and reports what the reader
/// did, so the rules stay testable without a screen.
@MainActor
protocol PrompterWindowing: AnyObject {
    func render()
    /// Hands the controller the scroll place now, not at the next throttled report.
    func reportPlace()
}

/// SPEC: docs/spec.md — "Prompter".
@MainActor
final class PrompterController: ObservableObject {
    static let moduleID = "prompter"

    @Published private(set) var state: PrompterPanelState = .closed
    @Published private(set) var isPlaying = false
    @Published private(set) var speed: Int
    @Published private(set) var scripts: [PrompterScript] = []
    @Published private(set) var current: PrompterScript?
    @Published private(set) var appearance: PrompterAppearance
    /// The open panel lets the mouse through to what is under it. Lasts until the panel collapses or closes.
    @Published private(set) var clickThrough = false

    /// Points scrolled, kept by the window's scroll; written every frame, so not published.
    var offset: Double = 0
    private(set) var progress: Double = 0
    /// Place remembered from the last run or the last collapse, taken by the window when it next opens.
    private var restoredProgress: Double?
    /// Set by every rewind; the window applies it to its own scroll and clears it.
    private var rewindRequested = false

    weak var windowing: PrompterWindowing?
    var openScriptsWindow: (() -> Void)?
    var openModuleSettings: (() -> Void)?

    let library: PrompterLibrary
    private let defaults: UserDefaults
    private let isModuleOn: () -> Bool
    private let holdKeys: (Bool) -> Void

    init(library: PrompterLibrary = PrompterController.defaultLibrary(),
         defaults: UserDefaults = .standard,
         isModuleOn: (() -> Bool)? = nil,
         holdKeys: ((Bool) -> Void)? = nil) {
        self.library = library
        self.defaults = defaults
        self.isModuleOn = isModuleOn ?? { ModuleActivation.isOn(PrompterController.moduleID) }
        self.holdKeys = holdKeys ?? { HotkeyManager.shared.setPrompterExpanded($0) }
        let saved = defaults.object(forKey: SettingsKey.prompterSpeed) as? Int
        speed = PrompterSpeed.clamped(saved ?? PrompterSpeed.standard)
        appearance = PrompterAppearance.load(from: defaults)
        restoredProgress = defaults.object(forKey: SettingsKey.prompterProgress) as? Double
        reloadScripts()
        if let id = defaults.string(forKey: SettingsKey.prompterScript) {
            current = library.load(id: id)
        }
    }

    /// Per bundle id, so a dev build never reads the installed one's scripts.
    nonisolated static func defaultLibrary() -> PrompterLibrary {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return PrompterLibrary(directory: base
            .appendingPathComponent(Bundle.storageIdentifier, isDirectory: true)
            .appendingPathComponent("Prompter", isDirectory: true))
    }

    // MARK: Panel state

    func openKey() {
        guard isModuleOn() else { return }
        state == .expanded ? collapse() : expand()
    }

    func expand() {
        guard isModuleOn() else { return }
        reloadCurrent()
        seedSampleIfFirstOpen()
        state = .expanded
        holdKeys(true)
        windowing?.render()
    }

    func collapse() {
        guard state == .expanded else { return }
        isPlaying = false
        clickThrough = false
        state = .collapsed
        holdKeys(false)
        rememberPlace()
        windowing?.render()
    }

    func close() {
        guard state != .closed else { return }
        // A collapsed prompter already remembered its place; the text it shows now may have moved since.
        let wasExpanded = state == .expanded
        isPlaying = false
        clickThrough = false
        state = .closed
        holdKeys(false)
        if wasExpanded { rememberPlace() }
        windowing?.render()
    }

    func toggleClickThrough() {
        guard state == .expanded else { return }
        clickThrough.toggle()
        windowing?.render()
    }

    func moduleActivationChanged() {
        if !isModuleOn() { close() }
    }

    // MARK: Reading

    func togglePlay() {
        guard state == .expanded else { return }
        if isPlaying {
            isPlaying = false
        } else {
            guard current != nil else { return }
            if progress >= 1 { rewind() }
            isPlaying = true
        }
        windowing?.render()
    }

    func restart() {
        isPlaying = false
        rewind()
        windowing?.render()
    }

    func faster() { setSpeed(PrompterSpeed.faster(speed)) }
    func largerText() { updateAppearance { $0.size += 2 } }
    func smallerText() { updateAppearance { $0.size -= 2 } }
    func slower() { setSpeed(PrompterSpeed.slower(speed)) }

    func playKey() { togglePlay() }
    func fasterKey() { guard state == .expanded else { return }; faster() }
    func slowerKey() { guard state == .expanded else { return }; slower() }

    private func setSpeed(_ value: Int) {
        speed = PrompterSpeed.clamped(value)
        defaults.set(speed, forKey: SettingsKey.prompterSpeed)
        windowing?.render()
    }

    func report(offset: Double, progress: Double) {
        self.offset = offset
        self.progress = progress
    }

    // MARK: Appearance

    /// Applies a change to the look, keeps it, and shows it on an open panel at once.
    /// Place in the text, speed and playing state are not touched.
    func updateAppearance(_ change: (inout PrompterAppearance) -> Void) {
        var look = appearance
        change(&look)
        guard look != appearance else { return }
        appearance = look
        look.save(to: defaults)
        windowing?.render()
    }

    /// Auto sets the text in SF Pro unless its language needs another face; only SF Pro has a width axis.
    var autoUsesSystemFont: Bool {
        guard let text = current?.text else { return true }
        return PrompterFont.autoFamily(languageCode: PrompterLanguage.code(of: text).code) == nil
    }

    func resetLook() {
        PrompterAppearance.reset(in: defaults)
        appearance = PrompterAppearance()
        windowing?.render()
    }

    func reachedEnd() {
        guard isPlaying else { return }
        isPlaying = false
        windowing?.render()
    }

    /// The window's first layout picks up the place left at the last quit, once.
    func takeRestoredProgress() -> Double? {
        defer { restoredProgress = nil }
        return restoredProgress
    }

    /// True once per rewind, so the window sets its scroll back to the top.
    func takeRewindRequest() -> Bool {
        defer { rewindRequested = false }
        return rewindRequested
    }

    private func rewind() {
        rewindRequested = true
        offset = 0
        progress = 0
        restoredProgress = nil
    }

    /// Quitting with the panel open keeps the place like closing it does.
    func rememberPlaceOnQuit() {
        if state == .expanded { rememberPlace() }
    }

    private func rememberPlace() {
        windowing?.reportPlace()
        defaults.set(progress, forKey: SettingsKey.prompterProgress)
        if current != nil { restoredProgress = progress }
    }

    // MARK: Scripts

    private func seedSampleIfFirstOpen() {
        guard current == nil, !defaults.bool(forKey: SettingsKey.prompterSampleSeeded) else { return }
        defaults.set(true, forKey: SettingsKey.prompterSampleSeeded)
        reloadScripts()
        guard scripts.isEmpty,
              let sample = createScript(title: PrompterCopy.text(.sampleTitle), text: PrompterCopy.text(.sampleText))
        else { return }
        select(sample)
    }

    func reloadScripts() {
        scripts = library.list()
    }

    /// The file may have changed or gone outside Hop.
    private func reloadCurrent() {
        guard let id = current?.id else { return }
        current = library.load(id: id)
        if current == nil { defaults.removeObject(forKey: SettingsKey.prompterScript) }
    }

    func show(id: String) {
        guard let script = library.load(id: id) else { reloadScripts(); return }
        select(script)
        expand()
    }

    private func select(_ script: PrompterScript) {
        current = script
        isPlaying = false
        rewind()
        defaults.set(script.id, forKey: SettingsKey.prompterScript)
        defaults.set(0.0, forKey: SettingsKey.prompterProgress)
    }

    @discardableResult
    func createScript(title: String, text: String = "") -> PrompterScript? {
        guard let script = try? library.create(title: title, text: text) else { return nil }
        reloadScripts()
        return script
    }

    /// Writes the text; a failure is returned so the editor can offer a retry.
    func save(id: String, text: String) throws {
        try library.save(id: id, text: text)
        reloadScripts()
        if current?.id == id {
            current = library.load(id: id)
            windowing?.render()
        }
    }

    /// A failure is thrown so the editor can say so instead of keeping quiet.
    @discardableResult
    func rename(id: String, to title: String) throws -> String {
        let newID = try library.rename(id: id, to: title)
        if current?.id == id {
            current = library.load(id: newID)
            defaults.set(newID, forKey: SettingsKey.prompterScript)
            windowing?.render()
        }
        reloadScripts()
        return newID
    }

    func delete(id: String) throws {
        defer { reloadScripts() }
        do {
            try library.delete(id: id)
        } catch let error as CocoaError where error.code == .fileNoSuchFile {
            // already gone outside Hop: the list just needs refreshing
        }
        if current?.id == id {
            current = nil
            isPlaying = false
            defaults.removeObject(forKey: SettingsKey.prompterScript)
            windowing?.render()
        }
    }

    var currentTitle: String? { current?.title }
}
