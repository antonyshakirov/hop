import AppKit
import HopCore
import SwiftUI

/// The reading font: the presets first, then the families installed on the Mac that can write
/// the script's language (Hop's own when there is no script), each shown in its own face.
/// Built like `LanguagePicker`, Hop's dropdown. Inline, the list opens inside the "Aa" menu:
/// a popover would be a window of its own and take focus from the app being presented.
/// SPEC: docs/spec.md — "Prompter", fonts.
struct PrompterFontPicker: ThemeScoped {
    @ObservedObject var prompter: PrompterController
    var lang: AppLanguage
    var inline = false
    @State private var open = false
    @State private var query = ""
    @State private var installed: [(name: String, readable: Bool)] = []
    @State private var installedFor: String?
    @State private var fittingPresets: [PrompterFontChoice] = PrompterFontChoice.allCases

    private var look: PrompterAppearance { PrompterFontFactory.effective(prompter.appearance) }

    private var language: (code: String, traditional: Bool) {
        guard let text = prompter.current?.text, !text.isEmpty else { return (lang.rawValue, false) }
        return PrompterLanguage.code(of: text)
    }

    /// Letters the font has to draw: the script's own, or Hop's words when there is no script.
    private var sample: String {
        let text = prompter.current?.text ?? ""
        let source = text.isEmpty ? [PrompterText.title, .noScript, .openScripts, .settings, .allSettings]
            .map { PrompterCopy.text($0, lang) }.joined() : String(text.prefix(800))
        return String(Set(source.unicodeScalars.filter(CharacterSet.letters.contains).map(Character.init)).sorted())
    }

    private var title: String {
        guard look.fontFamily.isEmpty else { return look.fontFamily }
        let name = PrompterCopy.fontName(look.font, lang)
        guard look.font == .auto else { return name }
        return "\(name) (\(Self.familyName(PrompterFontFactory.make(look, languageCode: language.code, traditional: language.traditional))))"
    }

    /// The system face reports a hidden name, so it goes by the one people know.
    private static func familyName(_ font: NSFont) -> String {
        let family = font.familyName ?? font.fontName
        return family.hasPrefix(".") ? "SF Pro" : family
    }

    @ViewBuilder var scopedBody: some View {
        if inline {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(PrompterCopy.text(.font, lang)).font(Theme.font(.body)).foregroundStyle(Theme.textPrimary)
                    Spacer(minLength: 8)
                    button
                }
                if open { panel }
            }
            .accessibilityIdentifier("prompter.settings.font")
        } else {
            button.popover(isPresented: $open, arrowEdge: .bottom) { panel }
        }
    }

    private var button: some View {
        Button {
            query = ""
            open.toggle()
        } label: {
            HStack(spacing: 6) {
                Text(title)
                    .font(Theme.font(.callout, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(1)
                Image(systemName: "chevron.down")
                    .font(.system(size: 8, weight: .semibold))
                    .foregroundStyle(Theme.textTertiary)
            }
            .padding(.vertical, 4)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .hoverDim()
        .accessibilityLabel(PrompterCopy.text(.font, lang))
        .accessibilityValue(title)
    }

    private var needle: String { query.trimmingCharacters(in: .whitespaces).lowercased() }

    private var presets: [PrompterFontChoice] {
        fittingPresets.filter { needle.isEmpty || PrompterCopy.fontName($0, lang).lowercased().contains(needle) }
    }

    private var families: [(name: String, readable: Bool)] {
        needle.isEmpty ? installed : installed.filter { $0.name.lowercased().contains(needle) }
    }

    /// A font fits when it draws nearly every letter of the sample; a rare ideograph may be missing.
    static func covers(_ font: NSFont, _ sample: String) -> Bool {
        let scalars = sample.unicodeScalars
        guard !scalars.isEmpty else { return true }
        let set = font.coveredCharacterSet
        return Double(scalars.filter(set.contains).count) >= Double(scalars.count) * 0.97
    }

    /// Symbol faces cannot spell their own name, so those rows are written in Hop's font.
    static func loadFamilies(sample: String, keep: String) -> [(name: String, readable: Bool)] {
        NSFontManager.shared.availableFontFamilies.filter { !$0.hasPrefix(".") }.compactMap { name in
            let font = NSFont(name: name, size: 12) ?? NSFontManager.shared.font(withFamily: name, traits: [], weight: 5, size: 12)
            guard let font, covers(font, sample) || name == keep else { return nil }
            return (name, CharacterSet(charactersIn: name).isSubset(of: font.coveredCharacterSet))
        }
    }

    private func refreshFonts() {
        let sample = sample, language = language
        guard installedFor != sample else { return }
        installedFor = sample
        installed = Self.loadFamilies(sample: sample, keep: prompter.appearance.fontFamily)
        fittingPresets = PrompterFontChoice.allCases.filter { choice in
            var preset = prompter.appearance
            preset.font = choice
            preset.fontFamily = ""
            return choice == .auto || choice == prompter.appearance.font
                || Self.covers(PrompterFontFactory.make(preset, languageCode: language.code, traditional: language.traditional), sample)
        }
    }

    private var panel: some View {
        VStack(spacing: 8) {
            SteadyField(text: $query, placeholder: L10n.t(.searchLabel, lang))
                .padding(.horizontal, 8)
                .frame(height: 26)
                .background(Theme.fieldBg, in: RoundedRectangle(cornerRadius: 6))
            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 1) {
                    ForEach(presets, id: \.self) { choice in
                        row(PrompterCopy.fontName(choice, lang), face: Theme.font(.callout, weight: .medium),
                            selected: look.fontFamily.isEmpty && look.font == choice) {
                            prompter.updateAppearance { $0.font = choice; $0.fontFamily = "" }
                        }
                    }
                    if !presets.isEmpty && !families.isEmpty {
                        Divider().padding(.vertical, 4)
                    }
                    ForEach(families, id: \.name) { family in
                        row(family.name, face: family.readable ? .custom(family.name, size: 12) : Theme.font(.callout, weight: .medium),
                            selected: look.fontFamily == family.name) {
                            prompter.updateAppearance { $0.fontFamily = family.name }
                        }
                    }
                }
            }
            .frame(height: inline ? 220 : 280)
        }
        .padding(inline ? 0 : 10)
        .frame(width: inline ? nil : 240)
        .background { if !inline { Theme.panelBackground } }
        .onAppear(perform: refreshFonts)
    }

    private func row(_ title: String, face: Font, selected: Bool, pick: @escaping () -> Void) -> some View {
        ThemeScope { rowButton(title, face: face, selected: selected, pick: pick) }
    }

    private func rowButton(_ title: String, face: Font, selected: Bool, pick: @escaping () -> Void) -> some View {
        Button {
            pick()
            open = false
        } label: {
            HStack(spacing: 6) {
                Text(title)
                    .font(face)
                    .fontWeight(selected ? .semibold : nil)
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(1)
                Spacer()
                if selected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundStyle(Theme.textPrimary)
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .hoverHighlight(5)
        .accessibilityLabel(title)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
