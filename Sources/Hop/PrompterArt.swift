import SwiftUI

/// The prompter hanging under the notch of a laptop screen. One picture for the
/// onboarding page and for the feature card, sized to whatever width it gets.
/// Black, grey and white in both themes: it is a picture of a screen, not part
/// of the panel.
/// SPEC: docs/spec.md — "Onboarding", the prompter screen.
struct PrompterArt: View {
    /// Width over height of the picture.
    static let aspect: CGFloat = 3.5

    private static let backdrop = Color(white: 0.07)
    private static let screen = Color(white: 0.105)

    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            let left = w * 0.045
            let screenWidth = w * 0.91
            let top = h * 0.1
            let stroke = max(1.5, w * 0.0055)
            let inset = w * 0.013
            let radius = w * 0.036
            let notchWidth = w * 0.135
            let panelWidth = w * 0.324
            let panelHeight = w * 0.164

            ZStack(alignment: .topLeading) {
                Self.backdrop

                UnevenRoundedRectangle(topLeadingRadius: radius - inset,
                                       topTrailingRadius: radius - inset)
                    .fill(Self.screen)
                    .frame(width: screenWidth - 2 * inset, height: h)
                    .offset(x: left + inset, y: top + inset)

                Path { path in
                    let x0 = left + stroke / 2, x1 = left + screenWidth - stroke / 2
                    let y0 = top + stroke / 2
                    path.move(to: CGPoint(x: x0, y: h))
                    path.addLine(to: CGPoint(x: x0, y: y0 + radius))
                    path.addArc(center: CGPoint(x: x0 + radius, y: y0 + radius), radius: radius,
                                startAngle: .degrees(180), endAngle: .degrees(270), clockwise: false)
                    path.addLine(to: CGPoint(x: x1 - radius, y: y0))
                    path.addArc(center: CGPoint(x: x1 - radius, y: y0 + radius), radius: radius,
                                startAngle: .degrees(270), endAngle: .degrees(0), clockwise: false)
                    path.addLine(to: CGPoint(x: x1, y: h))
                }
                .stroke(LinearGradient(colors: [Color(white: 0.92), Color(white: 0.6), Color(white: 0.85)],
                                       startPoint: .leading, endPoint: .trailing),
                        style: StrokeStyle(lineWidth: stroke, lineCap: .round))
                .mask(LinearGradient(stops: [.init(color: .black, location: 0.0),
                                             .init(color: .black, location: 0.2),
                                             .init(color: .black.opacity(0), location: 0.97)],
                                     startPoint: .top, endPoint: .bottom))

                // The panel first: the notch is drawn over its top edge.
                RoundedRectangle(cornerRadius: w * 0.02)
                    .fill(Color(white: 0.5).opacity(0.24))
                    .overlay(RoundedRectangle(cornerRadius: w * 0.02)
                        .strokeBorder(Color.white.opacity(0.07), lineWidth: 1))
                    .frame(width: panelWidth, height: panelHeight)
                    .offset(x: (w - panelWidth) / 2, y: top + inset)

                VStack(alignment: .leading, spacing: w * 0.0205) {
                    line(w * 0.253, w)
                    line(w * 0.226, w)
                    line(w * 0.172, w)
                }
                .frame(width: panelWidth, alignment: .leading)
                .offset(x: (w - panelWidth) / 2 + w * 0.035, y: top + inset + w * 0.0575)

                UnevenRoundedRectangle(bottomLeadingRadius: w * 0.016, bottomTrailingRadius: w * 0.016)
                    .fill(Color.black)
                    .frame(width: notchWidth, height: w * 0.033)
                    .offset(x: (w - notchWidth) / 2, y: top + inset)

                Circle()
                    .fill(Color(white: 0.5))
                    .frame(width: w * 0.017, height: w * 0.017)
                    .offset(x: w / 2 - w * 0.0085, y: top + inset + w * 0.0055)
            }
            .frame(width: w, height: h, alignment: .topLeading)
            .clipped()
        }
        .aspectRatio(Self.aspect, contentMode: .fit)
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }

    private func line(_ length: CGFloat, _ w: CGFloat) -> some View {
        Capsule()
            .fill(Color(white: 0.66))
            .frame(width: length, height: max(3, w * 0.0105))
    }
}
