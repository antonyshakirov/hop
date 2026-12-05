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
                guard let script = prompter.createScript(title: title, text: text) else { return .rejected("script_write_failed") }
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
        case .convertImage(let paths, let format, let scale, let quality, let out):
            // Synchronous and local: images convert in milliseconds through the
            // same static engine the window drives, so there is nothing to
            // defer. A path that is not a readable image file fails the whole
            // request loudly — a partial silent batch is how agents lose files.
            let fm = FileManager.default
            var outDir: URL? = nil
            if let out {
                var isDir: ObjCBool = false
                guard fm.fileExists(atPath: out, isDirectory: &isDir), isDir.boolValue
                else { return .rejected("output_directory_missing") }
                outDir = URL(fileURLWithPath: out)
            }
            var written: [String] = []
            for path in paths {
                let url = URL(fileURLWithPath: path)
                guard fm.fileExists(atPath: path),
                      FileConverter.classify(url) == .image
                else { return .rejected("not_an_image: \(url.lastPathComponent)") }
                let dir = outDir ?? url.deletingLastPathComponent()
                guard let result = FileConverter.convertImage(
                    url, to: dir, format: format, scale: scale, quality: quality
                ) else { return .rejected("conversion_failed: \(url.lastPathComponent)") }
                written.append(result.path)
            }
            // The written paths ride in entityIDs — the one list the result
            // carries — so the agent reads back exactly what it can open.
            var converted = AgentResultV2.applied()
            converted.entityIDs = written
            return converted
        case .qaState:
            guard QAHarness.enabled else { return .rejected("qa_unavailable") }
            var stated = AgentResultV2(status: "applied", code: "qa_state", entityIDs: [])
            // The dump rides in the result file itself: entityIDs is a list
            // of strings, so the state JSON goes in as one encoded entry —
            // the protocol's fixed shape stays untouched.
            if let data = try? JSONSerialization.data(withJSONObject: QAHarness.state(), options: [.sortedKeys]),
               let text = String(data: data, encoding: .utf8) {
                stated.entityIDs = [text]
            }
            return stated
        case .qaOpen:
            guard QAHarness.enabled else { return .rejected("qa_unavailable") }
            onOpenPanel?()
            return .applied()
        case .qaPress(let control):
            guard QAHarness.enabled else { return .rejected("qa_unavailable") }
            return QAHarness.press(control, on: model)
        case .qaDrag(let module, let tab, let index):
            guard QAHarness.enabled else { return .rejected("qa_unavailable") }
            return QAHarness.drag(module: module, tab: tab, index: index)
        case .qaCapture(let path):
            guard QAHarness.enabled else { return .rejected("qa_unavailable") }
            return QAHarness.capture(to: path)
        case .secretSet(let name, let value, let lifetimeHours):
            do {
                try SecretStore().set(name: name, value: value, lifetimeHours: lifetimeHours)
                return .applied()
            } catch { return .rejected("secret_write_failed") }
        case .secretDelete(let name):
            do {
                return try SecretStore().delete(name: name) ? .applied() : .noChange()
            } catch { return .rejected("secret_delete_failed") }
        case .secretList:
            var listed = AgentResultV2.applied()
            listed.entityIDs = SecretStore().list()
            return listed
        case .secretGet(let name, let session):
            return performSecretGet(name: name, session: session)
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
}
