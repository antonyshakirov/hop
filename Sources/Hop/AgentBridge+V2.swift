import Foundation
import HopCore

extension AgentBridge {
    func performConfirmed(_ request: AgentRequestV2, on model: AppModel) -> AgentResultV2 {
        switch request.command {
        case .audio: return .rejected("audio_requires_deferred_execution")
        case .prompterScriptUpsert(let title, let text):
            // The library's own rules decide the file name: the title is
            // sanitized exactly the way the in-app editor's titles are, and an
            // existing script of that name is overwritten rather than duplicated —
            // "upsert" the agent said, not "write another copy".
            let prompter = model.prompter
            let wanted = PrompterLibrary.sanitized(title)
            do {
                if let existing = prompter.scripts.first(where: { $0.id.lowercased() == wanted.lowercased() }) {
                    try prompter.save(id: existing.id, text: text)
                    return .applied(ids: [])
                }
                guard prompter.createScript(title: title, text: text) != nil else { return .rejected("script_write_failed") }
                return .applied(ids: [])
            } catch { return .rejected("script_write_failed") }
        case .prompterScriptDelete(let title):
            let prompter = model.prompter
            let wanted = PrompterLibrary.sanitized(title)
            guard let existing = prompter.scripts.first(where: { $0.id.lowercased() == wanted.lowercased() })
            else { return .rejected("script_not_found") }
            do { try prompter.delete(id: existing.id) } catch { return .rejected("script_write_failed") }
            return .applied(ids: [])
        case .prompterScriptShow(let title):
            let prompter = model.prompter
            guard ModuleActivation.isOn(PrompterController.moduleID) else { return .rejected("module_off") }
            let wanted = PrompterLibrary.sanitized(title)
            guard let existing = prompter.scripts.first(where: { $0.id.lowercased() == wanted.lowercased() })
            else { return .rejected("script_not_found") }
            if prompter.current?.id == existing.id, prompter.state == .expanded { return .noChange() }
            prompter.show(id: existing.id)
            return .applied(ids: [])
        case .prompterPlay:
            let prompter = model.prompter
            guard ModuleActivation.isOn(PrompterController.moduleID) else { return .rejected("module_off") }
            guard prompter.current != nil else { return .rejected("no_script_selected") }
            if prompter.state != .expanded { prompter.expand() }
            if prompter.isPlaying { return .noChange() }
            prompter.togglePlay()
            return .applied(ids: [])
        case .convertImage: return .rejected("convert_requires_deferred_execution")
        case .completeTodo(let id):
            guard let item = model.todos.list.items.first(where: { $0.id == id }) else { return .rejected("todo_not_found") }
            if item.done { return .noChange() }
            model.todos.toggle(id)
            return .applied(ids: [id])
        case .deleteTodo(let id):
            guard model.todos.list.items.contains(where: { $0.id == id }) else { return .rejected("todo_not_found") }
            model.todos.delete(id)
            return .applied(ids: [id])
        case .legacy(let command):
            switch command {
            case .todoAdd:
                let before = Set(model.todos.list.items.map(\.id))
                perform(command, on: model)
                let added = model.todos.list.items.filter { !before.contains($0.id) }.map(\.id)
                return added.count == 1 ? .applied(ids: added) : .indeterminate()
            case .trackerStart(let name):
                let matches = model.tracker.engine.data.tasks.filter {
                    $0.name.compare(name, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
                }
                guard matches.count < 2 else { return .rejected("ambiguous_tracking_task") }
                if let task = matches.first, model.tracker.engine.activeTaskIDs.contains(task.id) { return .noChange() }
                perform(command, on: model)
                let ids = model.tracker.engine.data.tasks.filter {
                    $0.name.compare(name, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
                }.map(\.id)
                return .applied(ids: ids)
            case .trackerStop:
                let ids = Array(model.tracker.engine.activeTaskIDs)
                if ids.isEmpty { return .noChange() }
                perform(command, on: model)
                return .applied(ids: ids)
            case .timerStart(let seconds):
                model.engine.reset()
                model.engine.setStopwatch(false)
                model.engine.setDuration(TimeInterval(seconds))
                model.engine.start()
                return .applied()
            case .timerPause:
                guard !model.engine.isStopwatch else { return .rejected("timer_mode_required") }
                guard model.engine.state == .running else { return .noChange() }
                model.engine.pause()
                return .applied()
            case .timerReset:
                guard !model.engine.isStopwatch else { return .rejected("timer_mode_required") }
                model.engine.reset()
                return .applied()
            case .stopwatchStart:
                if model.engine.isStopwatch {
                    if model.engine.state == .running { return .noChange() }
                    if model.engine.state == .paused { model.engine.resume(); return .applied() }
                } else if model.engine.state == .running || model.engine.state == .paused {
                    return .rejected("timer_in_progress")
                }
                model.engine.setStopwatch(true)
                model.engine.start()
                return .applied()
            case .stopwatchStop:
                guard model.engine.isStopwatch else { return .rejected("stopwatch_mode_required") }
                guard model.engine.state == .running else { return .noChange() }
                model.engine.pause()
                return .applied()
            default: return .rejected("unsupported_command")
            }
        }
    }

    /// Every path is checked before anything is written, and the encoding runs
    /// off the main thread so a large batch never freezes the panel. If one
    /// file still fails mid-batch, the files already written are removed: a
    /// rejected request that leaves orphans behind is how agents lose track.
    func performConvert(paths: [String], format: String, scale: Double, quality: Double, out: String?,
                        completed: @escaping (AgentResultV2) -> Void) {
        let fm = FileManager.default
        var outDir: URL? = nil
        if let out {
            var isDir: ObjCBool = false
            guard fm.fileExists(atPath: out, isDirectory: &isDir), isDir.boolValue
            else { completed(.rejected("output_directory_missing")); return }
            outDir = URL(fileURLWithPath: out)
        }
        let urls = paths.map { URL(fileURLWithPath: $0) }
        for url in urls {
            guard fm.fileExists(atPath: url.path), FileConverter.classify(url) == .image
            else { completed(.rejected("not_an_image: \(url.lastPathComponent)")); return }
        }
        DispatchQueue.global(qos: .userInitiated).async {
            var written: [URL] = []
            var failed: String?
            for url in urls {
                let dir = outDir ?? url.deletingLastPathComponent()
                guard let result = FileConverter.convertImage(url, to: dir, format: format, scale: scale, quality: quality)
                else { failed = url.lastPathComponent; break }
                written.append(result)
            }
            if failed != nil { written.forEach { try? FileManager.default.removeItem(at: $0) } }
            let paths = written.map(\.path)
            Task { @MainActor in
                if let failed { completed(.rejected("conversion_failed: \(failed)")); return }
                var converted = AgentResultV2.applied()
                converted.entityIDs = paths
                completed(converted)
            }
        }
    }
}
