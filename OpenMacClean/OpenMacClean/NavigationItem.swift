import SwiftUI

enum NavigationItem: String, CaseIterable, Hashable {
    case fastCleanup = "Fast Cleanup"
    case duplicates = "Duplicates"
    case uninstaller = "Uninstaller"
    case monitor = "Monitor"
    case settings = "Settings"
    
    var icon: String {
        switch self {
        case .fastCleanup: return "sparkles"
        case .duplicates: return "doc.on.doc.fill"
        case .uninstaller: return "trash.fill"
        case .monitor: return "chart.xyaxis.line"
        case .settings: return "gearshape.fill"
        }
    }
    
    var localizedTitle: LocalizedStringKey {
        LocalizedStringKey(self.rawValue)
    }
}
