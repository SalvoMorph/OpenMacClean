import SwiftUI

struct SettingsView: View {
    @AppStorage("AppLanguage") private var appLanguage: String = "system"
    
    let languages = [
        ("system", "System Default"),
        ("en", "English"),
        ("it", "Italiano"),
        ("fr", "Français"),
        ("es", "Español"),
        ("de", "Deutsch")
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Settings")
                .font(.largeTitle)
                .fontWeight(.bold)
                .padding(.bottom, 10)
            
            GroupBox {
                HStack {
                    Text("Language")
                        .font(.headline)
                    Spacer()
                    Picker("", selection: $appLanguage) {
                        ForEach(languages, id: \.0) { id, name in
                            Text(LocalizedStringKey(name)).tag(id)
                        }
                    }
                    .frame(width: 200)
                }
                .padding()
            }
            .backgroundStyle(Color.black.opacity(0.3))
            
            Spacer()
        }
        .padding(30)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        // LiquidGlass style background for settings
        .background(.ultraThinMaterial)
    }
}

#Preview {
    SettingsView()
}
