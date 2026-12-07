import SwiftUI

struct PluginLibraryLinks: View {
    let lang: AppLanguage
    @Environment(\.openURL) private var openURL

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 16) { links }
            VStack(alignment: .leading, spacing: 8) { links }
        }
        .font(Theme.font(.callout))
        .tint(Theme.accentBlue)
    }

    @ViewBuilder private var links: some View {
        PluginActionButton(title: PluginCopy.text(.contribute, lang), action: { openURL(PluginLibraryResources.contribute) },
                           bordered: false, accessibilityID: "hop.plugins.contribute")
            .fixedSize()
            .help(PluginLibraryResources.contribute.absoluteString)
    }
}
