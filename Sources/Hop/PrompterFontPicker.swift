import AppKit
import HopCore
import SwiftUI

/// The reading font: the presets first, then every family installed on the Mac,
/// each shown in its own face. Built like `LanguagePicker`, Hop's dropdown.
/// SPEC: docs/spec.md — "Prompter", fonts.
struct PrompterFontPicker: View {
    @ObservedObject var prompter: PrompterController
    var lang: AppLanguage
    @State private var open = false
    @State private var query = ""
    @State private var installed: [(name: String, readable: Bool)] = []

    private var look: PrompterAppearance { PrompterFontFactory.effective(prompter.appearance) }

    private var title: String {
        look.fontFamily.isEmpty ? PrompterCopy.fontName(look.font, lang) : look.fontFamily
    }

    var body: some View {
        Button {
            query = ""
            open.toggle()
        } label: {
            HStack(spacing: 6) {
                Text(title)
                    .font(Theme.mono(11, weight: .semibold))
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
        .popover(isPresented: $open, arrowEdge: .bottom) { panel }
    }

    private var needle: String { query.trimmingCharacters(in: .whitespaces).lowercased() }

    private var presets: [PrompterFontChoice] {
        PrompterFontChoice.allCases.filter { needle.isEmpty || PrompterCopy.fontName($0, lang).lowercased().contains(needle) }
    }

    private var families: [(name: String, readable: Bool)] {
        needle.isEmpty ? installed : installed.filter { $0.name.lowercased().contains(needle) }
    }

    /// Symbol faces cannot spell their own name, so those rows are written in Hop's font.
    private static func loadFamilies() -> [(name: String, readable: Bool)] {
        NSFontManager.shared.availableFontFamilies.filter { !$0.hasPrefix(".") }.map { name in
            let font = NSFont(name: name, size: 12) ?? NSFontManager.shared.font(withFamily: name, traits: [], weight: 5, size: 12)
            let letters = CharacterSet(charactersIn: name)
            return (name, font.map { letters.isSubset(of: $0.coveredCharacterSet) } ?? false)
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
                        row(PrompterCopy.fontName(choice, lang), face: Theme.mono(11, weight: .medium),
                            selected: look.fontFamily.isEmpty && look.font == choice) {
                            prompter.updateAppearance { $0.font = choice; $0.fontFamily = "" }
                        }
                    }
                    if !presets.isEmpty && !families.isEmpty {
                        Divider().padding(.vertical, 4)
                    }
                    ForEach(families, id: \.name) { family in
                        row(family.name, face: family.readable ? .custom(family.name, size: 12) : Theme.mono(11, weight: .medium),
                            selected: look.fontFamily == family.name) {
                            prompter.updateAppearance { $0.fontFamily = family.name }
                        }
                    }
                }
            }
            .frame(height: 280)
        }
        .padding(10)
        .frame(width: 240)
        .background(Theme.panelBackground)
        .onAppear { if installed.isEmpty { installed = Self.loadFamilies() } }
    }

    private func row(_ title: String, face: Font, selected: Bool, pick: @escaping () -> Void) -> some View {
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
