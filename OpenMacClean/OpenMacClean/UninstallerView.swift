import SwiftUI

struct UninstallerView: View {
    @State private var engine = UninstallerEngine()
    @State private var apps: [InstalledApp] = []
    @State private var selectedApp: InstalledApp?
    @State private var associatedFiles: [URL] = []
    @State private var isScanningApps = false
    @State private var isScanningFiles = false
    @State private var searchText = ""
    @State private var showFDAAlert = false
    
    var filteredApps: [InstalledApp] {
        if searchText.isEmpty { return apps }
        return apps.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }
    
    var body: some View {
        HSplitView {
            // Left Panel - App List
            VStack(spacing: 0) {
                if isScanningApps {
                    VStack {
                        ProgressView()
                        Text("Scansione Applicazioni...")
                            .foregroundColor(.secondary)
                            .padding(.top, 8)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    TextField("Cerca App...", text: $searchText)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .padding()
                    
                    List(selection: $selectedApp) {
                        ForEach(filteredApps) { app in
                            HStack {
                                Image(nsImage: app.icon)
                                    .resizable()
                                    .frame(width: 32, height: 32)
                                VStack(alignment: .leading) {
                                    Text(app.name).font(.headline)
                                    Text(app.bundleID).font(.caption).foregroundColor(.secondary)
                                }
                            }
                            .tag(app)
                        }
                    }
                    .listStyle(.sidebar)
                }
            }
            .frame(minWidth: 250, idealWidth: 300)
            
            // Right Panel - Details & Files
            if let app = selectedApp {
                VStack(spacing: 20) {
                    HStack(spacing: 20) {
                        Image(nsImage: app.icon)
                            .resizable()
                            .frame(width: 80, height: 80)
                        
                        VStack(alignment: .leading, spacing: 5) {
                            Text(app.name).font(.largeTitle).fontWeight(.bold)
                            Text(app.bundleID).font(.title3).foregroundColor(.secondary)
                            Text(app.url.path).font(.caption).foregroundColor(.gray)
                        }
                        Spacer()
                    }
                    .padding()
                    
                    Divider()
                    
                    if isScanningFiles {
                        ProgressView("Ricerca file correlati...")
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        HStack {
                            Text("File Correlati Trovati (\(associatedFiles.count))")
                                .font(.headline)
                            Spacer()
                        }
                        .padding(.horizontal)
                        
                        List(associatedFiles, id: \.self) { fileUrl in
                            HStack {
                                Image(nsImage: NSWorkspace.shared.icon(forFile: fileUrl.path))
                                    .resizable()
                                    .frame(width: 16, height: 16)
                                Text(fileUrl.path)
                                    .font(.system(.caption, design: .monospaced))
                                    .lineLimit(1)
                                    .truncationMode(.middle)
                                Spacer()
                                Button(action: {
                                    NSWorkspace.shared.activateFileViewerSelecting([fileUrl])
                                }) {
                                    Image(systemName: "magnifyingglass")
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.vertical, 2)
                        }
                        .listStyle(.plain)
                        .background(Color.black.opacity(0.1))
                        .cornerRadius(8)
                        .padding(.horizontal)
                        
                        Button(action: { uninstallSelectedApp() }) {
                            HStack {
                                Image(systemName: "trash.fill")
                                Text("Disinstalla \(app.name)")
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                LinearGradient(gradient: Gradient(colors: [.red.opacity(0.8), .orange.opacity(0.9)]), startPoint: .leading, endPoint: .trailing)
                            )
                            .cornerRadius(10)
                            .shadow(color: .red.opacity(0.4), radius: 8, y: 4)
                        }
                        .buttonStyle(.plain)
                        .padding()
                    }
                }
                .frame(minWidth: 400)
                .task(id: selectedApp) {
                    isScanningFiles = true
                    associatedFiles = await engine.findAssociatedFiles(for: app)
                    isScanningFiles = false
                }
            } else {
                VStack(spacing: 20) {
                    Image(systemName: "trash.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.gray.opacity(0.5))
                    Text("Seleziona un'applicazione per trovare e rimuovere i file associati.")
                        .font(.headline)
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .task {
            if apps.isEmpty {
                if !PermissionsManager.shared.hasFullDiskAccess() {
                    showFDAAlert = true
                }
                isScanningApps = true
                apps = await engine.scanApplications()
                isScanningApps = false
            }
        }
        .alert(isPresented: $showFDAAlert) {
            Alert(
                title: Text("Accesso Completo al Disco"),
                message: Text("Per trovare a fondo tutti i file correlati e liberare spazio in cartelle protette, è necessario fornire l'Accesso Completo al Disco a OpenMacClean."),
                primaryButton: .default(Text("Apri Impostazioni"), action: {
                    PermissionsManager.shared.openFullDiskAccessSettings()
                }),
                secondaryButton: .cancel(Text("Ignora"))
            )
        }
    }
    
    private func uninstallSelectedApp() {
        guard let _ = selectedApp else { return }
        
        for file in associatedFiles {
            do {
                try FileManager.default.trashItem(at: file, resultingItemURL: nil)
            } catch {
                print("Error removing \(file.path): \(error)")
            }
        }
        
        // Refresh apps
        Task {
            isScanningApps = true
            apps = await engine.scanApplications()
            selectedApp = nil
            isScanningApps = false
        }
    }
}
