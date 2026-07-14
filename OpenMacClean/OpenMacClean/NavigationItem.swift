import SwiftUI

enum NavigationSection: String, CaseIterable {
    case fastCleanup = "Fast Cleanup"
    case cleaner = "Cleaner"
    case fileManagers = "File Managers"
    case monitor = "Monitor"
    case utilities = "Utilities"
    
    var localizedTitle: LocalizedStringKey {
        LocalizedStringKey(self.rawValue)
    }
}

enum NavigationItem: String, CaseIterable, Hashable {
    // Fast Cleanup
    case fastCleanup = "Fast Cleanup"
    
    // Cleaner
    case mailAttachments = "Mail Attachments"
    case duplicates = "Duplicate Files"
    case largeOldFiles = "Large & Old Files"
    
    // File Managers
    case archiveFiles = "Archive Files"
    case movieFiles = "Movie Files"
    case audioFiles = "Audio Files"
    case pdfFiles = "PDF Files"
    case pkgDmgFiles = "PKG & DMG Files"
    
    // Monitor
    case monitor = "System Monitor"
    
    // Utilities
    case uninstaller = "Uninstaller"
    case privacy = "Privacy"
    case extensions = "Extensions"
    case settings = "Settings"
    
    var section: NavigationSection {
        switch self {
        case .fastCleanup: return .fastCleanup
        case .mailAttachments, .duplicates, .largeOldFiles: return .cleaner
        case .archiveFiles, .movieFiles, .audioFiles, .pdfFiles, .pkgDmgFiles: return .fileManagers
        case .monitor: return .monitor
        case .uninstaller, .privacy, .extensions, .settings: return .utilities
        }
    }
    
    var icon: String {
        switch self {
        case .fastCleanup: return "sparkles"
        
        case .mailAttachments: return "paperclip"
        case .duplicates: return "doc.on.doc.fill"
        case .largeOldFiles: return "hourglass"
            
        case .archiveFiles: return "doc.zipper"
        case .movieFiles: return "film"
        case .audioFiles: return "music.note"
        case .pdfFiles: return "doc.text.fill"
        case .pkgDmgFiles: return "shippingbox.fill"
            
        case .monitor: return "chart.xyaxis.line"
            
        case .uninstaller: return "trash.fill"
        case .privacy: return "hand.raised.fill"
        case .extensions: return "puzzlepiece.extension.fill"
        case .settings: return "gearshape.fill"
        }
    }
    
    var localizedTitle: LocalizedStringKey {
        LocalizedStringKey(self.rawValue)
    }
}
