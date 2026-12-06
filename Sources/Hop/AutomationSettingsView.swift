import SwiftUI
import HopCore
import AppKit

/// The automation page of the settings window: how an agent, a script or a
/// shortcut reaches Hop. The features themselves — the file bridge, hopctl,
/// the MCP server, hop:// links — shipped without a surface anywhere in the
/// app, so they were undiscoverable unless one read the repository. This page
/// is the surface: what each piece is, where it lives, and the exact text to
/// paste, copyable in one click rather than transcribed.
/// SPEC: docs/spec.md — "Agent bridge".
struct AutomationSettingsView: View {
    let lang: AppLanguage

    @State private var copied: String? = nil

    private func t(_ key: L10nKey) -> String { L10n.t(key, lang) }

    /// The bridge's directory: the same Application Support folder the todos
    /// store computes, where agent-state.json and agent-commands.json live.
    private var bridgeDirectory: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return base.appendingPathComponent(Bundle.storageIdentifier, isDirectory: true)
    }

    /// hopctl ships inside the bundle, signed with the app it drives.
    private var hopctlPath: String {
        Bundle.main.bundleURL.appendingPathComponent("Contents/MacOS/hopctl").path
    }

    private var mcpConfig: String {
        """
        {
          "mcpServers": {
            "hop": {
              "command": "\(hopctlPath)",
              "args": ["mcp"]
            }
          }
        }
        """
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // The file bridge: what it is and where it lives.
            SettingsCard {
                row(title: t(.automationBridgeTitle), note: t(.automationBridgeNote))
                SettingsRule()
                HStack(spacing: 8) {
                    pathText(bridgeDirectory.path)
                    Spacer()
                    copyButton(bridgeDirectory.path, id: "bridge")
                    Button(t(.automationReveal)) {
                        NSWorkspace.shared.activateFileViewerSelecting([bridgeDirectory])
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
            }

            // hopctl: the CLI, inside the bundle since it shipped nowhere else.
            SettingsCard {
                row(title: t(.automationHopctlTitle), note: t(.automationHopctlNote))
                SettingsRule()
                HStack(spacing: 8) {
                    pathText(hopctlPath)
                    Spacer()
                    copyButton(hopctlPath, id: "hopctl")
                }
                SettingsRule()
                HStack(spacing: 8) {
                    pathText("sudo ln -sf \"\(hopctlPath)\" /usr/local/bin/hopctl")
                    Spacer()
                    copyButton("sudo ln -sf \"\(hopctlPath)\" /usr/local/bin/hopctl", id: "link")
                }
                Text(t(.automationHopctlLinkNote))
                    .font(Theme.mono(9))
                    .foregroundStyle(Theme.textTertiary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            // The MCP server: the exact block the client's config file wants.
            SettingsCard {
                row(title: t(.automationMcpTitle), note: t(.automationMcpNote))
                SettingsRule()
                HStack(alignment: .top, spacing: 8) {
                    Text(mcpConfig)
                        .font(Theme.mono(9))
                        .foregroundStyle(Theme.textSecondary)
                        .textSelection(.enabled)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer()
                    copyButton(mcpConfig, id: "mcp")
                }
            }

            // hop:// links, one line: Shortcuts and scripts open them.
            SettingsCard {
                row(title: t(.automationLinksTitle), note: t(.automationLinksNote))
            }
        }
    }

    private func row(title: String, note: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(Theme.mono(12))
                .foregroundStyle(Theme.textPrimary)
            Text(note)
                .font(Theme.mono(9.5))
                .foregroundStyle(Theme.textTertiary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func pathText(_ path: String) -> some View {
        Text(path)
            .font(Theme.mono(9))
            .foregroundStyle(Theme.textSecondary)
            .textSelection(.enabled)
            .lineLimit(2)
            .truncationMode(.middle)
    }

    private func copyButton(_ text: String, id: String) -> some View {
        Button(copied == id ? t(.automationCopied) : t(.automationCopy)) {
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(text, forType: .string)
            copied = id
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                if copied == id { copied = nil }
            }
        }
        .buttonStyle(.bordered)
        .controlSize(.small)
    }
}
