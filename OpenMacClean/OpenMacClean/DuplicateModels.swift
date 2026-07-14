import Foundation
import SwiftUI
import UniformTypeIdentifiers

struct DuplicateFile: Identifiable, Hashable {
    let id: UUID
    let url: URL
    let size: Int64
    let creationDate: Date
    let modificationDate: Date
    var isSelected: Bool
    
    init(id: UUID = UUID(), url: URL, size: Int64, creationDate: Date, modificationDate: Date, isSelected: Bool = false) {
        self.id = id
        self.url = url
        self.size = size
        self.creationDate = creationDate
        self.modificationDate = modificationDate
        self.isSelected = isSelected
    }
}

struct DuplicateGroup: Identifiable, Hashable {
    let id: UUID
    var files: [DuplicateFile]
    
    init(id: UUID = UUID(), files: [DuplicateFile]) {
        self.id = id
        self.files = files
    }
    
    var representativeName: String {
        files.first?.url.lastPathComponent ?? "Unknown"
    }
    
    var totalSize: Int64 {
        files.reduce(0) { $0 + $1.size }
    }
    
    var singleFileSize: Int64 {
        files.first?.size ?? 0
    }
}
