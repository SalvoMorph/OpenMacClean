import Foundation

class UninstallerEngine {
    
    // Given an app (or Bundle ID), find associated files such as `.plist` in `~/Library/Preferences` and folders in `~/Library/Application Support`, `~/Library/Caches`, etc.
    
    let fileManager = FileManager.default
    
    func findAssociatedFiles(forBundleID bundleID: String, appName: String) -> [URL] {
        var associatedFiles: [URL] = []
        let homeDir = NSHomeDirectory()
        
        let searchPaths = [
            "\(homeDir)/Library/Preferences/\(bundleID).plist",
            "\(homeDir)/Library/Application Support/\(appName)",
            "\(homeDir)/Library/Application Support/\(bundleID)",
            "\(homeDir)/Library/Caches/\(bundleID)",
            "\(homeDir)/Library/Saved Application State/\(bundleID).savedState",
            "\(homeDir)/Library/Logs/\(appName)",
            "\(homeDir)/Library/Logs/\(bundleID)",
            "\(homeDir)/Library/Containers/\(bundleID)",
            "\(homeDir)/Library/Group Containers/\(bundleID)"
        ]
        
        for path in searchPaths {
            if fileManager.fileExists(atPath: path) {
                associatedFiles.append(URL(fileURLWithPath: path))
            }
        }
        
        // Search inside Application Support for matching prefixes
        if let appSupportEnum = fileManager.enumerator(atPath: "\(homeDir)/Library/Application Support") {
            while let file = appSupportEnum.nextObject() as? String {
                if file.lowercased().contains(appName.lowercased()) || file.lowercased().contains(bundleID.lowercased()) {
                    let fullPath = "\(homeDir)/Library/Application Support/\(file)"
                    associatedFiles.append(URL(fileURLWithPath: fullPath))
                }
                appSupportEnum.skipDescendants() // Only look at top level of Application Support
            }
        }
        
        return associatedFiles.filter { fileManager.fileExists(atPath: $0.path) }
    }
}
