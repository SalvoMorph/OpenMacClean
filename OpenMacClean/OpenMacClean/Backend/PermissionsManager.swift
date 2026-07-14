import Foundation
import AppKit

class PermissionsManager {
    static let shared = PermissionsManager()
    
    func hasFullDiskAccess() -> Bool {
        // In macOS, ~/Library/Safari or ~/Library/Mail requires Full Disk Access to read.
        let path = NSHomeDirectory() + "/Library/Safari"
        // Sometimes the directory doesn't exist if Safari was never opened, but it's very rare. 
        // Another common check is ~/Library/Messages or trying to read /Library/Application Support/com.apple.TCC
        return FileManager.default.isReadableFile(atPath: path)
    }
    
    func openFullDiskAccessSettings() {
        // URL scheme to open Privacy & Security -> Full Disk Access in System Settings
        let urlString = "x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles"
        if let url = URL(string: urlString) {
            NSWorkspace.shared.open(url)
        }
    }
}
