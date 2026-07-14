import Foundation
import AppKit

struct InstalledApp: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let bundleID: String
    let url: URL
    let icon: NSImage
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(url)
    }
    
    static func == (lhs: InstalledApp, rhs: InstalledApp) -> Bool {
        lhs.url == rhs.url
    }
}

class UninstallerEngine {
    
    let fileManager = FileManager.default
    
    func scanApplications() async -> [InstalledApp] {
        var apps: [InstalledApp] = []
        let systemAppsURL = URL(fileURLWithPath: "/Applications")
        let userAppsURL = URL(fileURLWithPath: NSHomeDirectory() + "/Applications")
        
        let urlsToScan = [systemAppsURL, userAppsURL]
        
        for baseAppUrl in urlsToScan {
            if let enumerator = fileManager.enumerator(at: baseAppUrl, includingPropertiesForKeys: [.isApplicationKey], options: [.skipsHiddenFiles, .skipsPackageDescendants, .skipsSubdirectoryDescendants]) {
                for case let fileURL as URL in enumerator {
                    if fileURL.pathExtension == "app" {
                        let name = fileURL.deletingPathExtension().lastPathComponent
                        let bundleID = Bundle(url: fileURL)?.bundleIdentifier ?? ""
                        let icon = NSWorkspace.shared.icon(forFile: fileURL.path)
                        
                        let app = InstalledApp(name: name, bundleID: bundleID, url: fileURL, icon: icon)
                        apps.append(app)
                    }
                }
            }
        }
        
        return apps.sorted { $0.name.lowercased() < $1.name.lowercased() }
    }
    
    func findAssociatedFiles(for app: InstalledApp) async -> [URL] {
        var associatedFiles: [URL] = [app.url] // Include the app itself
        let homeDir = NSHomeDirectory()
        let bundleID = app.bundleID
        let appName = app.name
        
        if bundleID.isEmpty { return associatedFiles }
        
        let searchPaths = [
            "\(homeDir)/Library/Preferences/\(bundleID).plist",
            "\(homeDir)/Library/Application Support/\(appName)",
            "\(homeDir)/Library/Application Support/\(bundleID)",
            "\(homeDir)/Library/Caches/\(bundleID)",
            "\(homeDir)/Library/Saved Application State/\(bundleID).savedState",
            "\(homeDir)/Library/Logs/\(appName)",
            "\(homeDir)/Library/Logs/\(bundleID)",
            "\(homeDir)/Library/Containers/\(bundleID)",
            "\(homeDir)/Library/Group Containers/\(bundleID)",
            "\(homeDir)/Library/WebKit/\(bundleID)"
        ]
        
        for path in searchPaths {
            if fileManager.fileExists(atPath: path) {
                associatedFiles.append(URL(fileURLWithPath: path))
            }
        }
        
        // Deep search inside Application Support
        if let appSupportEnum = fileManager.enumerator(atPath: "\(homeDir)/Library/Application Support") {
            while let file = appSupportEnum.nextObject() as? String {
                if file.lowercased() == appName.lowercased() || file.lowercased() == bundleID.lowercased() {
                    let fullPath = "\(homeDir)/Library/Application Support/\(file)"
                    if !associatedFiles.contains(where: { $0.path == fullPath }) {
                        associatedFiles.append(URL(fileURLWithPath: fullPath))
                    }
                }
                appSupportEnum.skipDescendants()
            }
        }
        
        return associatedFiles.filter { fileManager.fileExists(atPath: $0.path) }
    }
}
