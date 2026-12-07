import Foundation

/// A capability a tool declares before the runtime grants it access.
public enum ToolCapability: String, Codable, Equatable, Hashable, Sendable, CaseIterable {
    case uiTheme = "ui.theme"
    case uiPanel = "ui.panel"
    case timerRead = "timer.read"
    case timerControl = "timer.control"
    case systemRead = "system.read"
    case audioControl = "audio.control"
    case fileRead = "file.read"
    case fileWrite = "file.write"
    case imageConvert = "image.convert"
    case processRun = "process.run"
    case networkAccess = "network.access"
    case windowManage = "window.manage"
    case screenRecord = "screen.record"
    case hotkeyRegister = "hotkey.register"
}
