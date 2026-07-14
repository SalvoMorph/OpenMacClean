import Foundation

actor FileScannerEngine {
    
    // A core engine utilizing Swift Concurrency (async/await, Actors) to asynchronously scan directories without blocking the main thread.
    
    func scanDirectory(at url: URL) async throws -> [URL] {
        if Safeguard.isProtected(path: url.path) {
            print("Safeguard blocked scanning of protected directory: \(url.path)")
            return []
        }
        
        var scannedFiles: [URL] = []
        
        // Ensure we are working with a directory
        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory), isDirectory.boolValue else {
            return []
        }
        
        let fileManager = FileManager.default
        let resourceKeys: [URLResourceKey] = [.isRegularFileKey]
        
        guard let enumerator = fileManager.enumerator(at: url, includingPropertiesForKeys: resourceKeys, options: [.skipsHiddenFiles, .skipsPackageDescendants]) else {
            return []
        }
        
        for case let fileURL as URL in enumerator {
            // Give up execution to allow other tasks to run
            await Task.yield()
            
            do {
                let resourceValues = try fileURL.resourceValues(forKeys: Set(resourceKeys))
                if resourceValues.isRegularFile == true {
                    scannedFiles.append(fileURL)
                }
            } catch {
                print("Error accessing file properties for \(fileURL): \(error)")
            }
        }
        
        return scannedFiles
    }
}
