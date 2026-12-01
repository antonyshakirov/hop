import Foundation
import HopCore

/// The view layer of the module registry: an identifier becomes an icon and a
/// name. HopCore carries neither SF Symbols nor translations, so the mapping
/// lives here.
/// SPEC: docs/spec.md — "Settings window".
enum ModulePresentation {
    static func titleKey(_ module: String) -> L10nKey? {
        switch module {
        case "timer": return .aboutTabTimer
        case "awake": return .awakeOff
        case "clipboard": return .tabClipboard
        case "sound": return .soundLabel
        case "convert": return .convertLabel
        case "windows": return .windowsLabel
        case "speedtest": return .speedtestLabel
        case "torrent": return .torrentLabel
        case "color": return .colorLabel
        case "ocr": return .ocrLabel
        case "shot": return .shotLabel
        case "annotate": return .annotateLabel
        case "archive": return .archiveLabel
        case "keyboard": return .keylockLabel
        case "vpn": return .vpnLabel
        case "network": return .networkLabel
        case "uninstall": return .uninstallLabel
        case "system": return .tabSystem
        case "tracker": return .trackerLabel
        case "todos": return .todosLabel
        case "prompter": return .prompterLabel
        default: return nil
        }
    }

    /// One line on what the module is for; the onboarding cards read the same key.
    static func purposeKey(_ module: String) -> L10nKey? {
        switch module {
        case "timer": return .purposeTimer
        case "awake": return .purposeAwake
        case "clipboard": return .purposeClipboard
        case "sound": return .purposeSound
        case "convert": return .purposeConvert
        case "windows": return .purposeWindows
        case "speedtest": return .purposeSpeedtest
        case "torrent": return .purposeTorrent
        case "color": return .purposeColor
        case "ocr": return .purposeOcr
        case "shot": return .purposeShot
        case "annotate": return .purposeAnnotate
        case "archive": return .purposeArchive
        case "keyboard": return .purposeKeyboard
        case "vpn": return .purposeVpn
        case "network": return .purposeNetwork
        case "uninstall": return .purposeUninstall
        case "system": return .purposeSystem
        case "tracker": return .purposeTracker
        case "todos": return .purposeTodos
        case "prompter": return .purposePrompter
        default: return nil
        }
    }

    /// SPEC: docs/spec.md — "The module page (settings window)", how it works.
    static func howKeys(_ module: String) -> [L10nKey] {
        switch module {
        case "timer": return [.docTimerFull]
        case "awake": return [.docAwakeFull]
        case "clipboard": return [.docClipboardFull]
        case "sound": return [.docSoundFull]
        case "convert": return [.docConverterFull, .docConverterDocs]
        case "windows": return [.docWindowsFull]
        case "speedtest": return [.docSpeedFull]
        case "torrent": return [.docTorrentFull]
        case "color": return [.docColorFull]
        case "ocr": return [.docOcrFull]
        case "shot": return [.docShotFull]
        case "annotate": return [.docAnnotateFull]
        case "archive": return [.docArchiveFull]
        case "keyboard": return [.docKeylockFull]
        case "vpn": return [.docVpnFull]
        case "network": return [.docNetworkFull]
        case "uninstall": return [.docUninstallFull]
        case "system": return [.docMonitorRows, .docMonitorRows2, .docMonitorColors]
        case "tracker": return [.docTrackerFull]
        case "todos": return [.docTodosFull]
        case "prompter": return [.docPrompterFull]
        case "apps": return [.docAppsFull]
        default: return []
        }
    }

    static func icon(_ module: String) -> String {
        switch module {
        case "timer": return "timer"
        case "awake": return "moon"
        case "clipboard": return "doc.on.clipboard"
        case "sound": return "speaker.wave.2"
        case "convert": return "arrow.2.squarepath"
        case "windows": return "macwindow"
        case "speedtest": return "speedometer"
        case "torrent": return "arrow.down.circle"
        case "color": return "paintpalette"
        case "ocr": return "text.viewfinder"
        case "shot": return "camera.viewfinder"
        case "annotate": return "pencil.tip"
        case "archive": return "archivebox"
        case "keyboard": return "keyboard"
        case "vpn": return "lock.shield"
        case "network": return "network.badge.shield.half.filled"
        case "uninstall": return "trash"
        case "system": return "cpu"
        case "tracker": return "stopwatch"
        case "todos": return "checklist"
        case "prompter": return "text.alignleft"
        default: return "square.grid.2x2"
        }
    }
}
