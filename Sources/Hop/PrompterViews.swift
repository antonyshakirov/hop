import Combine
import HopCore
import SwiftUI

/// The module's row in the panel: shows the prompter.
struct PrompterRow: View {
    @ObservedObject var prompter: PrompterController
    var lang: AppLanguage
    var closePanel: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "text.alignleft")
                .font(.system(size: 12))
                .foregroundStyle(Theme.textSecondary)
                .frame(width: 16)
            Text(prompter.currentTitle ?? PrompterCopy.text(.title, lang))
                .font(Theme.mono(12))
                .foregroundStyle(Theme.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .truncationMode(.tail)
            Spacer(minLength: 8)
            if prompter.state == .expanded {
                HoverIconButton(symbol: prompter.isPlaying ? "pause.fill" : "play.fill",
                                action: { prompter.togglePlay() }, size: 11,
                                help: PrompterCopy.text(prompter.isPlaying ? .pause : .play, lang))
                    .accessibilityIdentifier("prompter.play")
                HoverIconButton(symbol: "cursorarrow.rays", action: { prompter.toggleClickThrough() }, size: 11,
                                help: PrompterCopy.text(.clickThrough, lang), isOn: prompter.clickThrough)
                    .accessibilityAddTraits(prompter.clickThrough ? .isSelected : [])
                    .accessibilityIdentifier("prompter.clickThrough")
            }
            Button {
                closePanel()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                    prompter.expand()
                }
            } label: {
                HoverLabel(text: PrompterCopy.text(.show, lang), glyph: "rectangle.topthird.inset.filled", color: Theme.textSecondary)
                    .lineLimit(1)
                    .frame(height: 22)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .fixedSize()
            .accessibilityIdentifier("prompter.show")
        }
    }
}

/// What the scripts window edits: the picked script, its text, and the save that follows typing.
@MainActor
final class PrompterScriptsModel: ObservableObject {
    @Published var selectedID: String?
    @Published var text = ""
    @Published var saveFailed = false
    /// A rename or delete that did not go through.
    @Published var actionFailed = false
    @Published var renaming: String?
    @Published var renameDraft = ""

    let prompter: PrompterController
    private var loadedID: String?
    /// What the file holds as far as this editor knows; an unchanged text is never written back.
    private var savedText = ""
    private var autosave: DispatchWorkItem?

    init(prompter: PrompterController) {
        self.prompter = prompter
        select(prompter.current?.id ?? prompter.scripts.first?.id)
    }

    func select(_ id: String?) {
        flush()
        selectedID = id
        loadedID = id
        text = id.flatMap { prompter.library.load(id: $0)?.text } ?? ""
        savedText = text
        saveFailed = false
        actionFailed = false
        renaming = nil
    }

    func textChanged() {
        guard let id = loadedID, selectedID == id else { return }
        autosave?.cancel()
        autosave = nil
        guard text != savedText else { return }
        let work = DispatchWorkItem { [weak self] in self?.write() }
        autosave = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 1, execute: work)
    }

    /// Writes now, for a switch of script or a closing window.
    func flush() {
        guard autosave != nil else { return }
        autosave?.cancel()
        write()
    }

    func write() {
        autosave = nil
        guard let id = loadedID, text != savedText || saveFailed else { return }
        do {
            try prompter.save(id: id, text: text)
            savedText = text
            saveFailed = false
        } catch {
            saveFailed = true
        }
    }

    func create() {
        flush()
        guard let script = prompter.createScript(title: PrompterCopy.text(.untitled)) else { return }
        select(script.id)
        renameDraft = script.title
        renaming = script.id
    }

    func commitRename() {
        guard let id = renaming else { return }
        flush()
        do {
            let newID = try prompter.rename(id: id, to: renameDraft)
            actionFailed = false
            renaming = nil
            if selectedID == id { selectedID = newID; loadedID = newID }
        } catch {
            actionFailed = true
        }
    }

    func delete(_ id: String) {
        do {
            try prompter.delete(id: id)
        } catch {
            actionFailed = true
            return
        }
        if loadedID == id { autosave?.cancel(); autosave = nil }
        if selectedID == id { select(prompter.scripts.first?.id) }
    }

    func showInPrompter() {
        guard let id = selectedID else { return }
        flush()
        prompter.show(id: id)
    }

    /// Words that fit one line of the island at its default size.
    private static let wordsPerLine = 7.0

    var stats: String {
        let words = PrompterLibrary.wordCount(text)
        let lines = Double(words) / Self.wordsPerLine
        let seconds = Int((lines / Double(max(1, prompter.speed)) * 60).rounded())
        let time = String(format: "%d:%02d", seconds / 60, seconds % 60)
        return Substitutions.fill(PrompterCopy.text(.stats), [String(words), time])
    }
}

struct PrompterScriptsView: View {
    @ObservedObject var model: PrompterScriptsModel
    @ObservedObject var prompter: PrompterController
    var lang: AppLanguage
    @State private var pendingDelete: String?
    @FocusState private var renameFocused: Bool

    var body: some View {
        HStack(spacing: 0) {
            sidebar
                .frame(width: 210)
            Rectangle().fill(Theme.divider).frame(width: 1)
            editor
        }
        .background(Theme.panelBackground)
        .onDisappear { model.flush() }
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button { model.create() } label: {
                HoverLabel(text: PrompterCopy.text(.newScript, lang), glyph: "plus", size: 12, color: Theme.textSecondary)
                    .frame(height: 24)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("prompter.new")
            if prompter.scripts.isEmpty {
                Text(PrompterCopy.text(.noScriptsYet, lang))
                    .font(Theme.mono(11))
                    .foregroundStyle(Theme.textTertiary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Spacer(minLength: 0)
            } else {
                ScrollView {
                    VStack(spacing: 2) {
                        ForEach(prompter.scripts, id: \.id) { script in row(script) }
                    }
                }
            }
        }
        .padding(12)
        .padding(.top, 18)
    }

    @ViewBuilder
    private func row(_ script: PrompterScript) -> some View {
        let selected = model.selectedID == script.id
        HStack(spacing: 6) {
            if model.renaming == script.id {
                TextField("", text: $model.renameDraft)
                    .textFieldStyle(.plain)
                    .font(Theme.mono(12))
                    .focused($renameFocused)
                    .onSubmit { model.commitRename() }
                    .onExitCommand { model.renaming = nil }
                    .onAppear { renameFocused = true }
            } else {
                Text(script.title)
                    .font(Theme.mono(12))
                    .foregroundStyle(selected ? Theme.textPrimary : Theme.textSecondary)
                    .lineLimit(1)
                    .truncationMode(.tail)
                Spacer(minLength: 4)
            }
        }
        .padding(.horizontal, 8)
        .frame(height: 28)
        .background(selected ? Theme.hoverBg : .clear, in: RoundedRectangle(cornerRadius: 6))
        .contentShape(Rectangle())
        .onTapGesture { model.select(script.id) }
        .contextMenu {
            Button(PrompterCopy.text(.rename, lang)) {
                model.select(script.id)
                model.renameDraft = script.title
                model.renaming = script.id
            }
            Button(PrompterCopy.text(.delete, lang), role: .destructive) { pendingDelete = script.id }
        }
        .confirmationDialog(
            Substitutions.fill(PrompterCopy.text(.deleteAsk, lang), script.title),
            isPresented: Binding(get: { pendingDelete == script.id }, set: { if !$0 { pendingDelete = nil } })
        ) {
            Button(PrompterCopy.text(.delete, lang), role: .destructive) {
                model.delete(script.id)
                pendingDelete = nil
            }
            Button(PrompterCopy.text(.cancel, lang), role: .cancel) { pendingDelete = nil }
        }
    }

    @ViewBuilder
    private var editor: some View {
        if model.selectedID == nil {
            VStack(spacing: 10) {
                Text(PrompterCopy.text(.noScriptsYet, lang))
                    .font(Theme.mono(12))
                    .foregroundStyle(Theme.textTertiary)
                Button { model.create() } label: {
                    HoverLabel(text: PrompterCopy.text(.newScript, lang), glyph: "plus", size: 12, color: Theme.textSecondary)
                }
                .buttonStyle(.plain)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            VStack(alignment: .leading, spacing: 10) {
                TextEditor(text: $model.text)
                    .font(Theme.mono(13))
                    .scrollContentBackground(.hidden)
                    .safeAreaPadding(10)
                    .background(Theme.fieldBg, in: RoundedRectangle(cornerRadius: 8))
                    .onChange(of: model.text) { _, _ in model.textChanged() }
                    .accessibilityIdentifier("prompter.editor")
                HStack(spacing: 10) {
                    if model.actionFailed {
                        Text(PrompterCopy.text(.actionFailed, lang))
                            .font(Theme.mono(11))
                            .foregroundStyle(Theme.accentRed)
                    } else if model.saveFailed {
                        Text(PrompterCopy.text(.saveFailed, lang))
                            .font(Theme.mono(11))
                            .foregroundStyle(Theme.accentRed)
                        Button { model.write() } label: {
                            HoverLabel(text: PrompterCopy.text(.retry, lang), color: Theme.textSecondary)
                        }
                        .buttonStyle(.plain)
                    } else {
                        Text(model.stats)
                            .font(Theme.mono(11))
                            .foregroundStyle(Theme.textTertiary)
                            .lineLimit(1)
                    }
                    Spacer(minLength: 8)
                    Button { model.showInPrompter() } label: {
                        HoverLabel(text: PrompterCopy.text(.showInPrompter, lang), glyph: "text.alignleft",
                                   size: 12, color: Theme.textSecondary)
                            .frame(height: 24)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("prompter.showInPrompter")
                }
            }
            .padding(12)
            .padding(.top, 18)
        }
    }
}

/// The module page's own settings: how the panel looks. Every change is saved
/// and shown on an open panel at once.
/// SPEC: docs/spec.md — "Prompter", appearance.
struct PrompterSettingsSection: View {
    @ObservedObject var prompter: PrompterController
    var lang: AppLanguage

    private func t(_ key: PrompterText) -> String { PrompterCopy.text(key, lang) }

    private func binding(_ keyPath: WritableKeyPath<PrompterAppearance, Int>, scale: Int = 1) -> Binding<Int> {
        Binding(get: { prompter.appearance[keyPath: keyPath] / scale },
                set: { value in prompter.updateAppearance { $0[keyPath: keyPath] = value * scale } })
    }

    private func slider(_ title: PrompterText, _ shown: String, range: ClosedRange<Int>, value: Binding<Int>,
                        id: String) -> some View {
        HStack(spacing: 8) {
            Text(t(title)).font(Theme.mono(12)).foregroundStyle(Theme.textPrimary)
            Spacer(minLength: 8)
            MiniSlider(value: value, range: range, width: 120, showsNumber: false, accessibilityName: t(title))
            Text(shown)
                .font(Theme.mono(10, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)
                .frame(width: 48, alignment: .trailing)
        }
        .accessibilityIdentifier("prompter.settings.\(id)")
    }

    var body: some View {
        let look = prompter.appearance
        let widthWorks = look.font.hasWidthAxis(autoUsesSystemFont: prompter.autoUsesSystemFont)
        VStack(spacing: 14) {
            HStack {
                Text(t(.style)).font(Theme.mono(12)).foregroundStyle(Theme.textPrimary)
                Spacer()
                Picker("", selection: Binding(get: { look.style },
                                              set: { style in prompter.updateAppearance { $0.style = style } })) {
                    ForEach(PrompterStyle.allCases, id: \.self) { Text(PrompterCopy.styleName($0, lang)).tag($0) }
                }
                .labelsHidden()
                .frame(width: 170)
            }
            .accessibilityIdentifier("prompter.settings.style")
            slider(.dim, "\(look.dim) %", range: PrompterAppearance.dimRange, value: binding(\.dim), id: "dim")
            slider(.textBrightness, "\(look.brightness) %", range: PrompterAppearance.brightnessRange,
                   value: binding(\.brightness), id: "brightness")
            if look.style == .readingLine {
                slider(.readingMarks, "\(look.marks / 10 * 10) %", range: 0...10, value: binding(\.marks, scale: 10), id: "marks")
            }
            HStack {
                Text(t(.sideProgress)).font(Theme.mono(12)).foregroundStyle(Theme.textPrimary)
                Spacer(minLength: 8)
                Theme.MiniSwitch(isOn: Binding(get: { look.sideProgress },
                                               set: { on in prompter.updateAppearance { $0.sideProgress = on } }))
            }
            .accessibilityIdentifier("prompter.settings.sideProgress")
            HStack {
                Text(t(.font)).font(Theme.mono(12)).foregroundStyle(Theme.textPrimary)
                Spacer()
                Picker("", selection: Binding(get: { look.font },
                                              set: { font in prompter.updateAppearance { $0.font = font } })) {
                    ForEach(PrompterFontChoice.allCases, id: \.self) { Text(PrompterCopy.fontName($0, lang)).tag($0) }
                }
                .labelsHidden()
                .frame(width: 170)
            }
            .accessibilityIdentifier("prompter.settings.font")
            slider(.size, "\(look.size) pt", range: PrompterAppearance.sizeRange, value: binding(\.size), id: "size")
            slider(.weight, "\(look.weight / 100 * 100)", range: 3...8, value: binding(\.weight, scale: 100), id: "weight")
            VStack(alignment: .leading, spacing: 4) {
                slider(.letterWidth, "\(look.letterWidth / 5 * 5) %", range: 15...25,
                       value: binding(\.letterWidth, scale: 5), id: "letterWidth")
                    .disabled(!widthWorks)
                    .opacity(widthWorks ? 1 : 0.5)
                if !widthWorks {
                    Text(t(.letterWidthFixed))
                        .font(Theme.mono(10))
                        .foregroundStyle(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            slider(.lineSpacing, String(format: "%.1f", look.lineSpacingFactor), range: PrompterAppearance.spacingRange,
                   value: binding(\.lineSpacing), id: "lineSpacing")
            slider(.panelWidth, "\(look.panelWidth / 10 * 10) pt", range: 42...90,
                   value: binding(\.panelWidth, scale: 10), id: "panelWidth")
            slider(.panelHeight, "\(look.panelHeight / 10 * 10) pt", range: 12...32,
                   value: binding(\.panelHeight, scale: 10), id: "panelHeight")
            HStack {
                Button { prompter.resetLook() } label: {
                    Label(t(.resetLook), systemImage: "arrow.counterclockwise")
                        .font(Theme.mono(12)).foregroundStyle(Theme.textPrimary)
                }
                .buttonStyle(.plain).hoverDim()
                .accessibilityIdentifier("prompter.settings.reset")
                Spacer()
            }
        }
    }
}
