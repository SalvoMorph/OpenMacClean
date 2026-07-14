import Foundation

class FastCleanupEngine {
    
    // Target browser caches (Safari, Chrome, etc.), System Logs, and Xcode Junk (DerivedData, Archives, iOS DeviceSupport).
    
    let fileManager = FileManager.default
    
    struct CleanupTarget {
        let name: String
        let path: String
    }
    
    var cleanupTargets: [CleanupTarget] {
        let homeDir = NSHomeDirectory()
        return [
            CleanupTarget(name: "Safari Cache", path: "\(homeDir)/Library/Caches/com.apple.Safari"),
            CleanupTarget(name: "Chrome Cache", path: "\(homeDir)/Library/Caches/Google/Chrome/Default/Cache"),
            CleanupTarget(name: "System Logs", path: "\(homeDir)/Library/Logs"),
            CleanupTarget(name: "Xcode DerivedData", path: "\(homeDir)/Library/Developer/Xcode/DerivedData"),
            CleanupTarget(name: "Xcode Archives", path: "\(homeDir)/Library/Developer/Xcode/Archives"),
            CleanupTarget(name: "iOS DeviceSupport", path: "\(homeDir)/Library/Developer/Xcode/iOS DeviceSupport")
        ]
    }
    
    func calculateJunkSize() async -> Int64 {
        var totalSize: Int64 = 0
        for target in cleanupTargets {
            totalSize += await calculateSize(at: URL(fileURLWithPath: target.path))
        }
        return totalSize
    }
    
    func cleanJunk() async throws -> [String] {
        var removedItems: [String] = []
        for target in cleanupTargets {
            if Safeguard.isProtected(path: target.path) {
                print("Safeguard blocked deletion of protected path: \(target.path)")
                continue
            }
            
            let url = URL(fileURLWithPath: target.path)
            if fileManager.fileExists(atPath: target.path) {
                do {
                    try fileManager.removeItem(at: url)
                    removedItems.append(target.name)
                } catch {
                    print("Failed to remove \(target.name): \(error.localizedDescription)")
                }
            }
        }
        return removedItems
    }
    
    private func calculateSize(at url: URL) async -> Int64 {
        var size: Int64 = 0
        guard let enumerator = fileManager.enumerator(at: url, includingPropertiesForKeys: [.fileSizeKey]) else { return 0 }
        
        for case let fileURL as URL in enumerator {
            await Task.yield()
            if let attrs = try? fileManager.attributesOfItem(atPath: fileURL.path),
               let fileSize = attrs[.size] as? Int64 {
                size += fileSize
            }
        }
        return size
    }
}
