import SwiftUI

struct PlaceholderView: View {
    let title: LocalizedStringKey
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: icon)
                .font(.system(size: 70))
                .foregroundColor(color)
                .shadow(color: color.opacity(0.6), radius: 15)
            
            Text(title)
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Text(LocalizedStringKey("Module coming soon..."))
                .font(.title3)
                .foregroundColor(.white.opacity(0.6))
        }
        .padding(50)
        .background(.ultraThinMaterial)
        .environment(\.colorScheme, .dark) // Force dark mode for LiquidGlass
        .clipShape(RoundedRectangle(cornerRadius: 35, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 35, style: .continuous)
                .stroke(Color.white.opacity(0.15), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.3), radius: 20, x: 0, y: 10)
    }
}
