import SwiftUI

/// The prompter growing out of the notch at the top of a MacBook screen, with
/// the playback strip right under it. The device keeps its own dark colours in
/// both themes: it is a picture of a screen, not a part of the panel.
/// SPEC: docs/spec.md — "Onboarding", the prompter screen.
struct PrompterOnboardingArt: View {
    let lang: AppLanguage

    private static let screen = Color(white: 0.12)
    private static let island = Color.black
    private static let bezel = Color(white: 0.32)

    var body: some View {
        ZStack(alignment: .top) {
            UnevenRoundedRectangle(topLeadingRadius: 16, topTrailingRadius: 16)
                .fill(Self.screen)
            UnevenRoundedRectangle(topLeadingRadius: 16, topTrailingRadius: 16)
                .strokeBorder(Self.bezel, lineWidth: 1.5)
            VStack(spacing: 6) {
                island
                controls
            }
        }
        .frame(height: 168)
        .mask(LinearGradient(colors: [.black, .black, .black.opacity(0)],
                             startPoint: .top, endPoint: .bottom))
        .padding(.horizontal, 18)
        .padding(.top, 16)
        .frame(maxWidth: .infinity)
        .background(Theme.panelBackground)
        .environment(\.layoutDirection, .leftToRight)
    }

    /// Flush with the top edge, the way the real island hangs from the notch,
    /// with the camera sitting in its top.
    private var island: some View {
        VStack(spacing: 7) {
            Circle()
                .fill(Color(white: 0.2))
                .frame(width: 5, height: 5)
                .padding(.top, 5)
            Text(sample)
                .font(.system(size: 11.5, weight: .semibold))
                .lineSpacing(3)
                .lineLimit(4)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                // The middle line is the one being read; the rest fade off.
                .foregroundStyle(LinearGradient(
                    stops: [.init(color: .white.opacity(0.35), location: 0),
                            .init(color: .white, location: 0.38),
                            .init(color: .white, location: 0.55),
                            .init(color: .white.opacity(0.3), location: 1)],
                    startPoint: .top, endPoint: .bottom))
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 12)
        .frame(width: 212)
        .background(Self.island,
                    in: UnevenRoundedRectangle(bottomLeadingRadius: 16, bottomTrailingRadius: 16))
    }

    private var controls: some View {
        HStack(spacing: 12) {
            Image(systemName: "play.fill")
            Image(systemName: "minus")
            Text("1.0×").font(.system(size: 10, weight: .medium).monospacedDigit())
            Image(systemName: "plus")
            Image(systemName: "textformat.size")
        }
        .font(.system(size: 9, weight: .semibold))
        .foregroundStyle(Color(white: 0.75))
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Self.island, in: Capsule())
    }

    /// The opening of the script the prompter ships with, in the reader's language.
    private var sample: String {
        let text = PrompterCopy.text(.sampleText, lang)
        return text.components(separatedBy: "\n\n").dropFirst().first ?? text
    }
}
