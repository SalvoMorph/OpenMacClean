import SwiftUI

struct UninstallerView: View {
    @State private var engine = UninstallerEngine()
    @State private var searchQuery: String = ""
    @State private var bundleID: String = ""
    @State private var associatedFiles: [URL] = []
    @State private var hasSearched = false
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "trash.fill")
                .font(.system(size: 80))
                .foregroundColor(.red)
                .shadow(color: .red.opacity(0.6), radius: 20)
                .padding(.top, 40)
            
            Text(LocalizedStringKey("Uninstaller"))
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text(LocalizedStringKey("Deep scan for leftover application files."))
                .font(.title3)
                .foregroundColor(.white.opacity(0.7))
            
            HStack {
                TextField("App Name (e.g. Chrome)", text: $searchQuery)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .frame(width: 200)
                
                TextField("Bundle ID (e.g. com.google.Chrome)", text: $bundleID)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .frame(width: 250)
                
                Button(action: {
                    associatedFiles = engine.findAssociatedFiles(forBundleID: bundleID, appName: searchQuery)
                    hasSearched = true
                }) {
                    Text(LocalizedStringKey("Scan"))
                        .fontWeight(.bold)
                        .padding(.horizontal)
                }
                .buttonStyle(.borderedProminent)
                .tint(.red)
            }
            .padding(.top, 20)
            
            if hasSearched {
                if associatedFiles.isEmpty {
                    Text(LocalizedStringKey("No files found."))
                        .foregroundColor(.green)
                        .padding()
                } else {
                    List(associatedFiles, id: \.self) { url in
                        Text(url.path)
                            .font(.system(.caption, design: .monospaced))
                    }
                    .listStyle(.sidebar)
                    .background(.ultraThinMaterial)
                    .cornerRadius(12)
                    .padding()
                }
            }
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial)
        .environment(\.colorScheme, .dark)
    }
}
