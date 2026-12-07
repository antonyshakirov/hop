import HopCore
import AppKit
import AVFoundation
import CoreGraphics
import ServiceManagement
import SwiftUI
import UserNotifications

/// The "permissions" tab of the info window: every permission Hop can ask for,
/// what it is for, and whether it is granted right now — plus what Hop never
/// does. The list is taken from the CODE (the actual API calls), not written
/// from memory, and it stays that way: a new permission means a new row here.
struct PermissionsView: View {
    let lang: AppLanguage
    /// SPEC: docs/spec.md — "Lid mode without a password", taking the rule back.
    var removeLidRule: () -> Void = {}
    /// Onboarding shows the pledge on a screen of its own, one step earlier.
    var showsPledge = true
    /// Onboarding gives this list a whole window; the settings tab shares one.
    /// SPEC: docs/spec.md — "Onboarding".
    var large = false
    /// The adaptive filter (the compressed onboarding): when non-nil, only the
    /// permissions these module keys cost appear, plus the asks that are not
    /// module-scoped but are the app's own (login item, notifications when a
    /// time module is on). Nil means the full list, as settings shows it.
    var enabledModules: Set<String>? = nil

    private var titleFont: Font { Theme.mono(large ? 13 : 11, weight: .semibold) }
    private var bodyFont: Font { Theme.mono(large ? 12 : 10) }
    private var buttonFont: Font { Theme.mono(large ? 12 : 10, weight: .semibold) }
    private var statusFont: Font { Theme.mono(large ? 11 : 9) }
    private var symbolSize: CGFloat { large ? 15 : 12 }
    private var rowHeight: CGFloat { large ? 28 : 24 }

    /// Live state is read once per appearance; notifications answer asynchronously.
    @State private var notificationsGranted: Bool?
    /// SPEC: docs/spec.md — "Permissions (settings window)", the 2s re-read.
    @State private var poll = 0
    /// SPEC: docs/spec.md — "Permissions (settings window)", system reads stay off the main thread.
    @ObservedObject private var cooling = CoolingController.shared
    @ObservedObject private var login = LaunchAtLogin.shared

    private struct Item: Identifiable {
        let id: String
        let symbol: String
        let title: L10nKey
        let body: L10nKey
        /// nil — nothing to check (network, the admin prompt): informational only.
        let granted: Bool?
        /// System Settings deep link, when the user can flip it by hand.
        let settingsURL: String?
        /// nil where nothing can be asked for from here.
        var grant: (() -> Void)?
        /// Set where a permission already given can be taken back from here.
        var revoke: (() -> Void)?
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(items) { item in
                row(item)
            }
            restartRow
            Rectangle().fill(Theme.divider).frame(height: 1)
                .padding(.top, large ? 14 : 2)
            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 8) {
                    Image(systemName: "lock.shield")
                        .font(.system(size: symbolSize))
                        .foregroundStyle(Theme.accentGreen)
                    Text(L10n.t(.permNeverTitle, lang))
                        .font(titleFont)
                        .foregroundStyle(Theme.textPrimary)
                }
                Text(L10n.t(.permNeverBody, lang))
                    .font(bodyFont)
                    .foregroundStyle(Theme.docText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, large ? 6 : 0)
            // The closing statement, deliberately the loudest thing on the
            // page: a list of permissions reads as a list of risks unless
            // somebody says plainly what they are FOR and what is not
            // happening. And it ends with the receipt — the source is open.
            if showsPledge {
            VStack(alignment: .leading, spacing: 7) {
                Text(L10n.t(.permPledgeTitle, lang))
                    .font(Theme.font(.title, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(L10n.t(.permPledgeBody, lang))
                    .font(Theme.font(.callout))
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 6) {
                    Image(systemName: "chevron.left.forwardslash.chevron.right")
                        .font(.system(size: 10))
                        .foregroundStyle(Theme.textTertiary)
                    FooterLink(url: "https://github.com/antonyshakirov/hop",
                               label: L10n.t(.permPledgeLink, lang))
                        .font(Theme.font(.callout, weight: .semibold))
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.rowBg, in: RoundedRectangle(cornerRadius: 9))
            }
        }
        .task {
            // UNUserNotificationCenter throws outright in a process with no
            // bundle (a snapshot render, a raw `swift run`), so it is only asked
            // in the real app.
            guard !Snapshot.active else { return }
            cooling.refreshServiceState()
            await login.read()
            guard Bundle.main.bundleIdentifier != nil else { return }
            let settings = await UNUserNotificationCenter.current().notificationSettings()
            notificationsGranted = settings.authorizationStatus == .authorized
        }
        .onReceive(Timer.publish(every: 2, on: .main, in: .common).autoconnect()) { _ in
            guard !Snapshot.active else { return }
            poll &+= 1
            cooling.refreshServiceState()
            Task { await login.read() }
            guard Bundle.main.bundleIdentifier != nil else { return }
            Task {
                let settings = await UNUserNotificationCenter.current().notificationSettings()
                let granted = settings.authorizationStatus == .authorized
                await MainActor.run { notificationsGranted = granted }
            }
        }
    }

    private var microphoneGranted: Bool? {
        switch AVCaptureDevice.authorizationStatus(for: .audio) {
        case .authorized: return true
        case .notDetermined: return nil
        default: return false
        }
    }

    /// Whether an item survives the adaptive filter. Module permissions follow
    /// the enabled set exactly — what is off never asks. Notifications are the
    /// time modules' ask; the login item is the app's own; network and the
    /// hardware helper are not macOS permission asks at all, so the adaptive
    /// screen leaves them to the settings tab.
    private func includedInAdaptive(_ id: String, enabled: Set<String>) -> Bool {
        switch id {
        case "accessibility":
            return ModuleCatalogMeta.permissions(forEnabled: enabled).contains(.accessibility)
        case "screen":
            return ModuleCatalogMeta.permissions(forEnabled: enabled).contains(.screen)
        case "microphone":
            return ModuleCatalogMeta.permissions(forEnabled: enabled).contains(.microphone)
        case "notify":
            return !enabled.isDisjoint(with: ["timer", "awake", "tracker", "todos"])
        case "login":
            return true
        default:
            return false
        }
    }

    private var items: [Item] {
        _ = poll
        let all: [Item] = [
            Item(id: "network", symbol: "arrow.down.circle", title: .permNetworkTitle,
                 body: .permNetworkBody, granted: nil, settingsURL: nil),
            Item(id: "accessibility", symbol: "accessibility", title: .permAccessibilityTitle,
                 body: .permAccessibilityBody,
                 granted: Snapshot.active ? true : AXIsProcessTrusted(),
                 settingsURL: KeyboardLockController.privacySettingsURL,
                 grant: { PermissionRepair.askByHand(.accessibility) }),
            Item(id: "screen", symbol: "rectangle.dashed", title: .permScreenTitle,
                 body: .permScreenBody,
                 granted: Snapshot.active ? false : CGPreflightScreenCaptureAccess(),
                 settingsURL: ScreenTextController.privacySettingsURL,
                 grant: { PermissionRepair.askByHand(.screenCapture) }),
            Item(id: "microphone", symbol: "mic", title: .soundInput,
                 body: .soundPermission,
                 granted: Snapshot.active ? false : microphoneGranted,
                 settingsURL: MicrophoneLevelMeter.privacySettingsURL,
                 grant: {
                     if let url = URL(string: MicrophoneLevelMeter.privacySettingsURL) { NSWorkspace.shared.open(url) }
                 }),
            Item(id: "notify", symbol: "bell", title: .permNotifyTitle, body: .permNotifyBody,
                 granted: Snapshot.active ? true : notificationsGranted,
                 settingsURL: "x-apple.systempreferences:com.apple.preference.notifications",
                 grant: { requestNotifications() }),
            Item(id: "admin", symbol: "lock", title: .hardwareInstall, body: .hardwareInstallHint,
                 granted: Snapshot.active ? false : cooling.serviceEnabled, settingsURL: nil,
                 grant: {
                     if cooling.approvalRequired { cooling.settings() }
                     else { cooling.install() }
                 },
                 revoke: KeepAwakeController.lidRuleInstalled ? removeLidRule : nil),
            Item(id: "login", symbol: "power", title: .permLoginTitle, body: .permLoginBody,
                 granted: Snapshot.active ? true : login.known,
                 settingsURL: nil,
                 grant: { Task { await login.set(true) } }),
        ]
        guard let enabledModules else { return all }
        return all.filter { includedInAdaptive($0.id, enabled: enabledModules) }
    }

    /// SPEC: docs/spec.md — "A permission that goes missing says so", the restart.
    @ViewBuilder
    private var restartRow: some View {
        if Snapshot.active ? CommandLine.arguments.contains("--restart-row")
                           : PermissionRepair.askedAnythingThisRun {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: symbolSize))
                    .foregroundStyle(Theme.textSecondary)
                    .frame(width: 18, height: rowHeight)
                VStack(alignment: .leading, spacing: 0) {
                    Text(L10n.t(.permRestartTitle, lang))
                        .font(titleFont)
                        .foregroundStyle(Theme.textPrimary)
                        .frame(height: rowHeight, alignment: .leading)
                    Text(L10n.t(.permRestartBody, lang))
                        .font(bodyFont)
                        .foregroundStyle(Theme.docText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 16)
                Button { AppRelaunch.now(reopening: .permissions) } label: {
                    Text(L10n.t(.permRestart, lang))
                        .font(buttonFont)
                        .foregroundStyle(Theme.textPrimary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Theme.chipBg, in: RoundedRectangle(cornerRadius: 6))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help(L10n.t(.permRestart, lang))
                .hoverDim()
                .frame(height: rowHeight)
            }
        }
    }

    /// A refusal already on file raises no dialog, so that case goes to the pane.
    private func requestNotifications() {
        guard !Snapshot.active, Bundle.main.bundleIdentifier != nil else { return }
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound]) { granted, _ in
            Task { @MainActor in
                notificationsGranted = granted
                guard !granted,
                      let url = URL(string: "x-apple.systempreferences:com.apple.preference.notifications")
                else { return }
                NSWorkspace.shared.open(url)
            }
        }
    }

    /// The title line is a fixed 24pt tall — the height of the "grant access"
    /// button — and the icon is centred in the same 24, so a row with a button
    /// and a row without one hold their icon at the same place.
    private func row(_ item: Item) -> some View {
        // The state sits in a column of its own rather than above the text: a
        // description that runs on under "asked when used" reads as one line.
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: item.symbol)
                .font(.system(size: symbolSize))
                .foregroundStyle(Theme.textSecondary)
                .frame(width: 18, height: rowHeight)
            VStack(alignment: .leading, spacing: 0) {
                Text(L10n.t(item.title, lang))
                    .font(titleFont)
                    .foregroundStyle(Theme.textPrimary)
                    .frame(height: rowHeight, alignment: .leading)
                Text(L10n.t(item.body, lang))
                    .font(bodyFont)
                    .foregroundStyle(Theme.docText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 16)
            trailing(item)
                .frame(height: rowHeight)
        }
    }

    /// SPEC: docs/spec.md — "Permissions (settings window)", one trailing slot.
    @ViewBuilder
    private func trailing(_ item: Item) -> some View {
        if let revoke = item.revoke {
            Button(action: revoke) {
                Text(L10n.t(.permRevoke, lang))
                    .font(buttonFont)
                    .foregroundStyle(Theme.textPrimary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Theme.chipBg, in: RoundedRectangle(cornerRadius: 6))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help(L10n.t(.permRevoke, lang))
            .hoverDim()
        } else if item.granted == false, let grant = item.grant {
            Button(action: grant) {
                Text(L10n.t(.permGrant, lang))
                    .font(buttonFont)
                    .foregroundStyle(Theme.textPrimary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Theme.chipBg, in: RoundedRectangle(cornerRadius: 6))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help(L10n.t(.permGrant, lang))
            .hoverDim()
        } else {
            Text(statusText(item))
                .font(statusFont)
                .foregroundStyle(item.granted == true ? Theme.accentGreen : Theme.textTertiary)
                .lineLimit(1)
        }
    }

    private func statusText(_ item: Item) -> String {
        switch item.granted {
        case true: return L10n.t(.permGranted, lang)
        case false: return L10n.t(.permNotGranted, lang)
        case nil: return L10n.t(.permWhenUsed, lang)
        }
    }
}
