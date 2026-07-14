import SwiftUI

struct DuplicatesView: View {
    @State private var engine = DuplicatesEngine()
    @State private var isScanning = false
    @State private var duplicates: [[URL]] = []
    @State private var scanCompleted = false
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "doc.on.doc.fill")
                .font(.system(size: 80))
                .foregroundColor(.orange)
                .shadow(color: .orange.opacity(0.6), radius: 20)
                .padding(.top, 40)
            
            Text(LocalizedStringKey("Duplicates"))
                .font(.largeTitle)
                .fontWeight(.bold)
            
            if isScanning {
                ProgressView(LocalizedStringKey("Scanning for duplicates..."))
                    .padding()
            } else if scanCompleted {
                if duplicates.isEmpty {
                    Text(LocalizedStringKey("No duplicates found!"))
                        .font(.title2)
                        .foregroundColor(.green)
                } else {
                    List {
                        ForEach(duplicates.indices, id: \.self) { index in
                            let group = duplicates[index]
                            Section(header: Text("Group \(index + 1)")) {
                                ForEach(group, id: \.self) { url in
                                    Text(url.lastPathComponent)
                                        .font(.system(.body, design: .monospaced))
                                }
                            }
                        }
                    }
                    .listStyle(.sidebar)
                    .background(.ultraThinMaterial)
                    .cornerRadius(12)
                    .padding()
                }
                
                Button(action: { selectFolderAndScan() }) {
                    Text(LocalizedStringKey("Scan Another Folder"))
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(width: 250)
                        .background(Color.orange)
                        .cornerRadius(12)
                }
                .buttonStyle(.plain)
                
            } else {
                Text(LocalizedStringKey("Find and safely remove duplicate files."))
                    .font(.title3)
                    .foregroundColor(.white.opacity(0.7))
                
                Button(action: { selectFolderAndScan() }) {
                    Text(LocalizedStringKey("Select Folder to Scan"))
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(width: 250)
                        .background(Color.orange)
                        .cornerRadius(12)
                        .shadow(color: .orange.opacity(0.5), radius: 10)
                }
                .buttonStyle(.plain)
                .padding(.top, 20)
            }
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial)
        .environment(\.colorScheme, .dark)
    }
    
    private func selectFolderAndScan() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        
        if panel.runModal() == .OK, let url = panel.url {
            Task {
                isScanning = true
                scanCompleted = false
                do {
                    duplicates = try await engine.findDuplicates(in: url)
                } catch {
                    print("Error scanning duplicates: \(error)")
                }
                isScanning = false
                scanCompleted = true
            }
        }
    }
}
