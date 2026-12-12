import AppKit
import CoreGraphics
import HopCore
import os

/// Lets something outside the app — the user's own AI agent, a script, a
/// Shortcut — both READ what Hop is doing and TELL it what to do, through two
/// plain JSON files next to the app's other data:
///
///   agent-commands.json   written by the agent, performed and then emptied
///   agent-state.json      written by Hop, a snapshot of what is running
///
/// Files rather than a URL scheme or a CLI because that is the surface an agent
/// already has: it can read and write files without being taught anything, and
/// the same mechanism serves a hand edit and a machine on the other end of a
/// synced folder.
@MainActor
final class AgentBridge {
    static let commandsFileName = "agent-commands.json"
    static let stateFileName = "agent-state.json"

    private static let log = Logger(subsystem: "com.antonshakirov.hop", category: "AgentBridge")

    private let directory: URL
    private weak var model: AppModel?
    /// Opening the panel belongs to the status item, not the model — wired at launch.
    var onOpenPanel: (() -> Void)?
    private var commandWatcher: FileWatcher?
    private var stateTicker: Timer?
    private var operationStore: AgentOperationStore?
    private var requestWatcher: FileWatcher?
    var audioAcknowledgementTimeout: Duration = .seconds(15)

    var commandsURL: URL { directory.appendingPathComponent(Self.commandsFileName) }
    var stateURL: URL { directory.appendingPathComponent(Self.stateFileName) }

    init(directory: URL) {
        self.directory = directory
    }

    /// Starts watching for commands and publishing state.
    /// Also makes itself reachable to App Intents, which run in this same process. A snapshot render is
    /// skipped outright: it must not touch real user data.
    func start(model: AppModel) {
        guard !Snapshot.active else { return }
        self.model = model
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        if !FileManager.default.fileExists(atPath: commandsURL.path) {
            // create it empty so an agent can find the path before ever writing,
            // and so the watcher has a descriptor to hold from the start
            write(Data("{\"commands\": []}\n".utf8), to: commandsURL)
        }
        do {
            let store = try AgentOperationStore(directory: directory)
            operationStore = store
            try store.publishDiscoveryFile(AgentCapabilitiesV2.data(), name: "agent-capabilities.json")
            let requests = FileWatcher(url: store.requestsURL) { [weak self] in self?.runConfirmedCommands() }
            requests.start()
            requestWatcher = requests
        } catch {
            Self.log.error("confirmed agent bridge unavailable: \(error.localizedDescription, privacy: .public)")
        }
        publishState()

        let watcher = FileWatcher(url: commandsURL) { [weak self] in self?.runCommands() }
        watcher.start()
        commandWatcher = watcher

        // The state snapshot is a courtesy, not a live feed: a 5s refresh keeps
        // "what is running right now" honest without writing a file every tick.
        let ticker = Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { _ in
            Task { @MainActor in self.runConfirmedCommands(publish: false); self.publishState(passive: true) }
        }
        ticker.tolerance = 2
        stateTicker = ticker

        // Catch anything written while Hop was not running.
        runCommands()
        runConfirmedCommands()
    }

    private func runConfirmedCommands(publish: Bool = true) {
        guard let model, let operationStore else { return }
        do {
            try operationStore.drainDeferred(now: Date()) { [self] request, completed in
                if case .audio(let command) = request.command {
                    performAudio(command, on: model) { [weak self] result in completed(result); self?.publishState() }
                } else if case .convertImage(let paths, let format, let scale, let quality, let out) = request.command {
                    performConvert(paths: paths, format: format, scale: scale, quality: quality, out: out) { [weak self] result in
                        completed(result); self?.publishState()
                    }
                } else { completed(performConfirmed(request, on: model)) }
            }
            // The timer publishes after draining, including when the store is unavailable.
            if publish { publishState() }
        } catch {
            Self.log.error("confirmed agent request failed: \(error.localizedDescription, privacy: .public)")
        }
    }

    // MARK: - Commands

    private func runCommands() {
        guard let model else { return }
        guard let data = try? Data(contentsOf: commandsURL), !data.isEmpty else { return }
        let commands = AgentCommandParser.parse(data)
        guard !commands.isEmpty else {
            // Nothing usable: leave the file alone rather than silently eating
            // whatever the agent wrote, so a malformed file can be seen and fixed.
            return
        }
        for command in commands { perform(command, on: model) }
        Self.log.info("agent: performed \(commands.count, privacy: .public) command(s)")
        // Emptying the file IS the acknowledgement — an agent can watch for it.
        write(Data("{\"commands\": []}\n".utf8), to: commandsURL)
        publishState()
    }

    /// Performs one command from wherever it came — the file or a `hop://` link.
    func perform(_ command: AgentCommand) {
        guard let model else { return }
        perform(command, on: model)
        publishState()
    }

    func perform(_ command: AgentCommand, on model: AppModel) {
        switch command {
        case .timerStart(let seconds):
            model.engine.setStopwatch(false)
            model.engine.reset()
            model.engine.setDuration(TimeInterval(seconds))
            model.engine.start()
        case .timerPause:
            model.engine.pause()
        case .timerReset:
            model.engine.reset()
        case .stopwatchStart:
            model.engine.setStopwatch(true)
            model.engine.start()
        case .stopwatchStop:
            model.engine.pause()
        case .trackerStart(let name):
            // Match an existing task by name before inventing one, so "track
            // design" twice does not leave two tasks called design.
            let existing = model.tracker.engine.data.tasks.first {
                $0.name.compare(name, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
            }
            let id = existing?.id ?? model.tracker.engine.addTask(name: name)
            model.tracker.engine.start(taskID: id)
        case .trackerStop:
            // "stop tracking" from an agent means the stretch is finished — it
            // has no ✓ to press afterwards, and a run left open would keep the
            // row counting it forever. Closing it files the session and puts the
            // period's own figure back.
            let running = model.tracker.engine.activeTaskIDs
            model.tracker.engine.stopActive()
            for id in running { model.tracker.engine.commitRun(taskID: id) }
        case .todoAdd(let draft):
            guard let id = model.todos.add(text: draft.text) else { return }
            if !draft.note.isEmpty { model.todos.setNote(id, to: draft.note) }
            if draft.important { model.todos.setImportant(id, true) }
            if let at = draft.remindAt {
                model.todos.setReminder(id, at: at, repeatDays: draft.repeatDays)
            }
        case .todoComplete(let text):
            if let match = matchingTodo(text, in: model), !match.done {
                model.todos.toggle(match.id)
            }
        case .todoDelete(let text):
            if let match = matchingTodo(text, in: model) { model.todos.delete(match.id) }
        case .keepAwake(let on, let seconds):
            if on {
                // With no duration this means "until told otherwise" — an agent
                // that wants 30 minutes has to say so.
                let option = seconds.map { KeepAwakeController.Option(label: "agent",
                                                                     seconds: TimeInterval($0)) }
                    ?? KeepAwakeController.options.first { $0.seconds == nil }
                if let option { model.keepAwake.activate(option) }
            } else {
                model.keepAwake.deactivate()
            }
        case .lidMode(let on):
            model.keepAwake.setLidEnabled(on)
        case .keyboardLock(let on, let seconds):
            on ? model.keyboardLock.lock(seconds: seconds) : model.keyboardLock.unlock()
        case .windowSnap(let name):
            // Accept "leftHalf" and "left-half" alike; a name nobody recognises
            // is skipped rather than guessed at.
            let normalized = name.replacingOccurrences(of: "-", with: "")
                .replacingOccurrences(of: "_", with: "")
                .lowercased()
            guard let position = WindowSnapController.Position.allCases.first(where: {
                $0.rawValue.lowercased() == normalized
            }) else { return }
            WindowSnapController.shared.apply(position)
        case .speedTest:
            model.speedTest.run()
        case .colorPick:
            model.colorPicker.pick()
        case .recognizeText:
            model.screenText.capture()
        case .clipboardCopy(let text):
            model.clipboard.remember(external: text)
        case .openPanel:
            onOpenPanel?()
        }
    }

    /// The first task whose text matches, ignoring case and accents — an agent
    /// names a task the way a person would, not by id.
    private func matchingTodo(_ text: String, in model: AppModel) -> TodoItem? {
        model.todos.list.items.first {
            $0.text.compare(text, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
        }
    }

    // MARK: - State

    /// A snapshot of what Hop is doing, for an agent to read before it decides
    /// anything. Written whole each time; never partially updated.
    /// One formatter for the whole file: building an ISO8601DateFormatter is
    /// expensive, and the old code built one per to-do per write.
    private static let iso = ISO8601DateFormatter()

    /// The bytes last written, so an unchanged snapshot is not written again.
    private var lastPublished: Data?

    // A fresh app scan walks every audio process; on the 5s tick it cost Hop
    // about 2% CPU with nobody reading the file. After a command the list is
    // rescanned when older than 2s and the state is written again once it lands.
    static let passiveAudioInventoryAge: TimeInterval = 30

    private func publishState(passive: Bool = false) {
        guard let model else { return }
        let timer = model.engine
        var state: [String: Any] = [
            "version": 1,
            "timer": [
                "mode": timer.isStopwatch ? "stopwatch" : "countdown",
                "state": "\(timer.state)",
                "remainingSeconds": Int(timer.remaining),
                "durationSeconds": Int(timer.duration),
                "elapsedSeconds": Int(timer.elapsed),
            ],
            "keepAwake": model.keepAwake.isActive,
            "lidMode": model.keepAwake.lidApplied,
            "keyboardLocked": model.keyboardLock.isLocked,
            // Why `keyboard.lock` or `window.snap` did nothing: an agent sees
            // neither the system dialog nor the panel's banner.
            "accessibility": AccessibilityWatch.shared.alert.rawValue,
            // Same for `ocr.read`: framing an area needs screen recording.
            "screenRecording": Snapshot.active ? true : CGPreflightScreenCaptureAccess(),
        ]
        let engine = model.tracker.engine
        if let activeID = engine.activeTaskID,
           let task = engine.data.tasks.first(where: { $0.id == activeID }) {
            state["tracking"] = ["task": task.name, "todaySeconds": Int(engine.today(taskID: activeID))]
        }
        state["trackingSessions"] = engine.data.tasks.filter { engine.activeTaskIDs.contains($0.id) }.map {
            ["id": $0.id.uuidString.lowercased(), "task": $0.name]
        }
        // The prompter as the agent needs it: what is selected, whether the
        // panel is open and the scroll is running, and every title the library
        // holds — the "list" half of the script verbs, since reads are state,
        // not commands. Titles only: the texts live one file away in the same
        // data directory, and a snapshot that repeated them would rewrite whole
        // scripts every five seconds.
        var prompterState: [String: Any] = [
            "panel": "\(model.prompter.state)",
            "playing": model.prompter.isPlaying,
            "scripts": model.prompter.scripts.map { $0.id },
        ]
        if let current = model.prompter.current { prompterState["current"] = current.id }
        state["prompter"] = prompterState
        var rescanned: (@MainActor () -> Void)?
        if !passive { rescanned = { [weak self] in self?.publishState(passive: true) } }
        state["audio"] = audioState(model, passive: passive, rescanned: rescanned)
        state["supportedAgentProtocols"] = operationStore == nil ? [1] : [1, 2]
        state["todos"] = model.todos.list.items.map { item -> [String: Any] in
            var out: [String: Any] = ["id": item.id.uuidString, "text": item.text, "done": item.done]
            if !item.note.isEmpty { out["note"] = item.note }
            if item.important { out["important"] = true }
            if let at = item.remindAt { out["remindAt"] = Self.iso.string(from: at) }
            if !item.repeatDays.isEmpty { out["repeatDays"] = item.repeatDays }
            return out
        }

        guard let data = try? JSONSerialization.data(withJSONObject: state,
                                                     options: [.prettyPrinted, .sortedKeys]) else { return }
        // The snapshot is written every five seconds for as long as Hop runs, and
        // most of that time nothing in it has changed: an idle app rewrote the
        // same bytes seventeen thousand times a day.
        guard data != lastPublished else { return }
        lastPublished = data
        write(data, to: stateURL)
    }

    private func write(_ data: Data, to url: URL) {
        do {
            if let operationStore {
                try operationStore.publishDiscoveryFile(data, name: url.lastPathComponent)
            } else {
                try data.write(to: url, options: .atomic)
            }
        } catch {
            // One line per failure, no per-write spam — same rule the stores follow.
            Self.log.error("agent file write failed: \(error.localizedDescription, privacy: .public)")
        }
    }
}
