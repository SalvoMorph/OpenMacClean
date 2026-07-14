import Foundation
import CryptoKit

actor DuplicatesEngine {
    
    // Implement a two-pass duplicate finder algorithm. First, group files by size. Then, for files with identical sizes, compute their SHA256 hash using `CryptoKit` to confirm they are duplicates.
    
    func findDuplicates(in directory: URL) async throws -> [[URL]] {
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
        var duplicates: [[URL]] = []
        
        for (_, urls) in sizeDict where urls.count > 1 {
            var hashDict: [String: [URL]] = [:]
            
            for url in urls {
                await Task.yield()
                if let hash = try? computeSHA256(for: url) {
                    hashDict[hash, default: []].append(url)
                }
            }
            
            for (_, dupUrls) in hashDict where dupUrls.count > 1 {
                duplicates.append(dupUrls)
            }
        }
        
        return duplicates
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
