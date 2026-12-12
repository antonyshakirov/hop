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
    @AppStorage(SettingsKey.automationAgent) private var storedClient = AgentClient.claudeCode.rawValue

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

    private var linkCommand: String { AgentConnectionGuide.linkCommand(hopctlPath: hopctlPath) }

    /// Alphabetical by product name, "another program" last.
    private static let clients: [AgentClient] = AgentClient.allCases.sorted {
        ($0.displayName ?? "\u{10FFFF}").localizedCaseInsensitiveCompare($1.displayName ?? "\u{10FFFF}") == .orderedAscending
    }

    private var client: AgentClient {
        AgentClient(rawValue: Snapshot.automationAgentForRender ?? storedClient) ?? .claudeCode
    }

    private func name(_ client: AgentClient) -> String {
        client.displayName ?? t(.automationAgentOther)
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
                    pathText(linkCommand)
                    Spacer()
                    copyButton(linkCommand, id: "link")
                }
                SettingsNote(text: t(.automationHopctlLinkNote))
                SettingsNote(text: t(.automationHopctlPathNote))
                HStack(spacing: 8) {
                    pathText(AgentConnectionGuide.pathCommand)
                    Spacer()
                    copyButton(AgentConnectionGuide.pathCommand, id: "path")
                }
            }

            // Connect an agent: the program picker and exactly what to paste there.
            SettingsCard {
                row(title: t(.automationMcpTitle), note: t(.automationMcpNote))
                SettingsNote(text: t(.automationAgentModelNote))
                HStack(spacing: 8) {
                    Text(t(.automationAgentPickerLabel))
                        .font(Theme.font(.body))
                        .foregroundStyle(Theme.textPrimary)
                    Picker("", selection: Binding(get: { client.rawValue }, set: { storedClient = $0 })) {
                        ForEach(Self.clients) { Text(name($0)).tag($0.rawValue) }
                    }
                    .labelsHidden()
                    .pickerStyle(.menu)
                    .fixedSize()
                    Spacer()
                }
                SettingsRule()
                connection
            }

            // hop:// links, one line: Shortcuts and scripts open them.
            SettingsCard {
                row(title: t(.automationLinksTitle), note: t(.automationLinksNote))
            }
        }
    }

    @ViewBuilder private var connection: some View {
        let info = AgentConnectionGuide.connection(for: client, hopctlPath: hopctlPath)
        switch info.placement {
        case .terminal:
            SettingsNote(text: t(.automationAgentRunTerminal))
            codeRow(info.text, id: "agent")
            if let verify = info.verifyCommand {
                SettingsNote(text: String(format: t(.automationAgentCheck), verify))
            }
        case .file(let path):
            SettingsNote(text: t(.automationAgentFileNote))
            HStack(spacing: 8) {
                pathText(path)
                Spacer()
                copyButton(path, id: "agentPath")
            }
            codeRow(info.text, id: "agent")
        case .menu(let place):
            SettingsNote(text: String(format: t(.automationAgentMenuNote), place))
            codeRow(info.text, id: "agent")
        case .generic:
            codeRow(info.text, id: "agent")
            SettingsNote(text: t(.automationAgentOtherNote))
        }
    }

    private func codeRow(_ text: String, id: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text(text)
                .font(Theme.font(.micro))
                .foregroundStyle(Theme.textSecondary)
                .textSelection(.enabled)
                .fixedSize(horizontal: false, vertical: true)
            Spacer()
            copyButton(text, id: id)
        }
    }

    private func row(title: String, note: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(Theme.font(.body))
                .foregroundStyle(Theme.textPrimary)
            SettingsNote(text: note)
        }
    }

    private func pathText(_ path: String) -> some View {
        Text(path)
            .font(Theme.font(.micro))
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
