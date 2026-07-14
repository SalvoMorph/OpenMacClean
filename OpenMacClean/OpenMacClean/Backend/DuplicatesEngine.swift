import Foundation
import CryptoKit

actor DuplicatesEngine {
    
    // Implement a two-pass duplicate finder algorithm. First, group files by size. Then, for files with identical sizes, compute their SHA256 hash using `CryptoKit` to confirm they are duplicates.
    
    func findDuplicates(in directory: URL) async throws -> [DuplicateGroup] {
        let scanner = FileScannerEngine()
        let files = try await scanner.scanDirectory(at: directory)
        
        // Pass 1: Group by size
        var sizeDict: [Int64: [URL]] = [:]
        
        for file in files {
            await Task.yield()
            if let attrs = try? FileManager.default.attributesOfItem(atPath: file.path),
               let size = attrs[.size] as? Int64 {
                sizeDict[size, default: []].append(file)
            }
        }
        
        // Pass 2: Hash files with identical sizes
        var duplicateGroups: [DuplicateGroup] = []
        
        for (_, urls) in sizeDict where urls.count > 1 {
            var hashDict: [String: [URL]] = [:]
            
            for url in urls {
                await Task.yield()
                if let hash = try? computeSHA256(for: url) {
                    hashDict[hash, default: []].append(url)
                }
            }
            
            for (_, dupUrls) in hashDict where dupUrls.count > 1 {
                var duplicateFiles: [DuplicateFile] = []
                for dupUrl in dupUrls {
                    if let attrs = try? FileManager.default.attributesOfItem(atPath: dupUrl.path),
                       let size = attrs[.size] as? Int64,
                       let creationDate = attrs[.creationDate] as? Date,
                       let modificationDate = attrs[.modificationDate] as? Date {
                        
                        let duplicateFile = DuplicateFile(
                            url: dupUrl,
                            size: size,
                            creationDate: creationDate,
                            modificationDate: modificationDate
                        )
                        duplicateFiles.append(duplicateFile)
                    } else {
                        // Fallback if attributes fail (unlikely)
                        let duplicateFile = DuplicateFile(
                            url: dupUrl,
                            size: 0,
                            creationDate: Date(),
                            modificationDate: Date()
                        )
                        duplicateFiles.append(duplicateFile)
                    }
                }
                
                // Sort files by creation date (oldest first) so there's a deterministic order
                duplicateFiles.sort { $0.creationDate < $1.creationDate }
                
                let group = DuplicateGroup(files: duplicateFiles)
                duplicateGroups.append(group)
            }
        }
        
        return duplicateGroups
    }
    
    private func computeSHA256(for url: URL) throws -> String {
        let fileHandle = try FileHandle(forReadingFrom: url)
        defer { try? fileHandle.close() }
        
        var hasher = SHA256()
        
        while autoreleasepool(invoking: {
            let data = fileHandle.readData(ofLength: 1024 * 1024) // 1MB chunks
            if data.isEmpty {
                return false
            }
            hasher.update(data: data)
            return true
        }) {}
        
        let digest = hasher.finalize()
        return digest.map { String(format: "%02hhx", $0) }.joined()
    }
}
