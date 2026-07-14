import SwiftUI
import UniformTypeIdentifiers

enum SelectionMode: String, CaseIterable {
    case auto
    case newest
    case oldest
    case deselect
    
    var localizedTitle: String {
        switch self {
        case .auto: return "Auto"
        case .newest: return "Più Recenti"
        case .oldest: return "Più Vecchi"
        case .deselect: return "Deseleziona"
        }
    }
}

struct DuplicatesView: View {
    @State private var engine = DuplicatesEngine()
    @State private var isScanning = false
    @State private var duplicates: [DuplicateGroup] = []
    @State private var scanCompleted = false
    @State private var selectedGroupId: UUID?
    
    var body: some View {
        Group {
            if isScanning {
                VStack(spacing: 20) {
                    ProgressView(LocalizedStringKey("Scanning for duplicates..."))
                        .padding()
                }
            } else if scanCompleted {
                if duplicates.isEmpty {
                    VStack {
                        Text(LocalizedStringKey("No duplicates found!"))
                            .font(.title2)
                            .foregroundColor(.green)
                        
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
                        .padding(.top, 20)
                    }
                } else {
                    duplicatesLayout
                }
            } else {
                initialScanView
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial)
        .environment(\.colorScheme, .dark)
    }
    
    var initialScanView: some View {
        VStack(spacing: 20) {
            Image(systemName: "doc.on.doc.fill")
                .font(.system(size: 80))
                .foregroundColor(.orange)
                .shadow(color: .orange.opacity(0.6), radius: 20)
                .padding(.top, 40)
            
            Text(LocalizedStringKey("Duplicates"))
                .font(.largeTitle)
                .fontWeight(.bold)
            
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
            
            Spacer()
        }
    }
    
    var duplicatesLayout: some View {
        HSplitView {
            // Left Panel
            List(selection: $selectedGroupId) {
                ForEach(duplicates) { group in
                    HStack {
                        Image(nsImage: NSWorkspace.shared.icon(forFile: group.files.first?.url.path ?? ""))
                            .resizable()
                            .frame(width: 24, height: 24)
                        
                        Text(group.representativeName)
                            .lineLimit(1)
                            .truncationMode(.middle)
                        
                        Spacer()
                        
                        Text(formatSize(group.singleFileSize))
                            .foregroundColor(.secondary)
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Capsule().stroke(Color.secondary.opacity(0.5)))
                    }
                    .tag(group.id)
                }
            }
            .listStyle(.sidebar)
            .frame(minWidth: 250, idealWidth: 300)
            
            // Right Panel
            if let selectedGroupId, let groupIndex = duplicates.firstIndex(where: { $0.id == selectedGroupId }) {
                let currentGroup = duplicates[groupIndex]
                
                VStack(spacing: 0) {
                    // Preview Area
                    previewArea(for: currentGroup)
                        .frame(maxHeight: .infinity)
                    
                    Divider()
                    
                    // Selection Tools
                    selectionTools(for: currentGroup)
                        .padding(.vertical, 12)
                        .padding(.horizontal)
                        .background(Color.white.opacity(0.02))
                    
                    Divider()
                    
                    // File List
                    fileList(for: currentGroup)
                        .frame(maxHeight: .infinity)
                    
                    Divider()
                        
                    // Clean Button (Modern & Premium Design)
                    cleanButton(for: currentGroup)
                        .padding(.horizontal)
                        .padding(.vertical, 16)
                        .background(Color.white.opacity(0.02))
                }
                .frame(minWidth: 400)
            } else {
                Text("Seleziona un gruppo per visualizzare i dettagli")
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }
    
    @ViewBuilder
    func previewArea(for group: DuplicateGroup) -> some View {
        if let firstFile = group.files.first {
            let path = firstFile.url.path
            let uti = try? firstFile.url.resourceValues(forKeys: [.typeIdentifierKey]).typeIdentifier
            
            VStack {
                if let uti = uti {
                    if let type = UTType(uti), type.conforms(to: .image), let nsImage = NSImage(contentsOf: firstFile.url) {
                        Image(nsImage: nsImage)
                            .resizable()
                            .scaledToFit()
                            .cornerRadius(8)
                            .shadow(color: .black.opacity(0.3), radius: 8)
                            .padding()
                    } else if let type = UTType(uti), type.conforms(to: .text), let text = try? String(contentsOf: firstFile.url, encoding: .utf8) {
                        ScrollView {
                            Text(text)
                                .font(.system(.body, design: .monospaced))
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .background(Color.black.opacity(0.3))
                        .cornerRadius(8)
                        .padding()
                    } else {
                        defaultIconPreview(for: path)
                    }
                } else {
                    defaultIconPreview(for: path)
                }
            }
        } else {
            EmptyView()
        }
    }
    
    @ViewBuilder
    func defaultIconPreview(for path: String) -> some View {
        VStack(spacing: 12) {
            Image(nsImage: NSWorkspace.shared.icon(forFile: path))
                .resizable()
                .scaledToFit()
                .frame(width: 96, height: 96)
                .shadow(color: .black.opacity(0.2), radius: 6)
            
            Text(URL(fileURLWithPath: path).lastPathComponent)
                .font(.headline)
                .foregroundColor(.secondary)
                .lineLimit(1)
        }
        .padding()
    }
    
    @ViewBuilder
    func selectionTools(for group: DuplicateGroup) -> some View {
        HStack(spacing: 12) {
            Text("Seleziona:")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            HStack(spacing: 0) {
                ForEach(SelectionMode.allCases, id: \.self) { mode in
                    Button(action: {
                        applySelectionMode(mode, to: group)
                    }) {
                        Text(mode.localizedTitle)
                            .font(.system(size: 12, weight: .medium))
                            .padding(.vertical, 6)
                            .padding(.horizontal, 12)
                            .background(Color.white.opacity(0.06))
                            .foregroundColor(.white)
                    }
                    .buttonStyle(.plain)
                    
                    if mode != SelectionMode.allCases.last {
                        Divider()
                            .frame(height: 14)
                            .background(Color.white.opacity(0.12))
                    }
                }
            }
            .background(Color.white.opacity(0.04))
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
            
            Spacer()
        }
    }
    
    @ViewBuilder
    func fileList(for group: DuplicateGroup) -> some View {
        List {
            ForEach(group.files) { file in
                HStack {
                    Toggle("", isOn: Binding(
                        get: { file.isSelected },
                        set: { newValue in
                            toggleFileSelection(file, in: group, to: newValue)
                        }
                    ))
                    .labelsHidden()
                    .toggleStyle(.checkbox)
                    
                    Image(nsImage: NSWorkspace.shared.icon(forFile: file.url.path))
                        .resizable()
                        .frame(width: 16, height: 16)
                    
                    Text("\(file.url.deletingLastPathComponent().lastPathComponent) > \(file.url.lastPathComponent)")
                        .lineLimit(1)
                        .truncationMode(.middle)
                    
                    Spacer()
                    
                    Button(action: {
                        NSWorkspace.shared.activateFileViewerSelecting([file.url])
                    }) {
                        Image(systemName: "magnifyingglass.circle")
                            .foregroundColor(.secondary)
                            .font(.system(size: 16))
                    }
                    .buttonStyle(.plain)
                    
                    Button(action: {
                        NSWorkspace.shared.open(file.url)
                    }) {
                        Image(systemName: "eye")
                            .foregroundColor(.secondary)
                            .font(.system(size: 16))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.vertical, 4)
            }
        }
        .listStyle(.plain)
    }
    
    @ViewBuilder
    func cleanButton(for group: DuplicateGroup) -> some View {
        let selectedCount = duplicates.flatMap { $0.files }.filter { $0.isSelected }.count
        let totalReclaimableBytes = duplicates.flatMap { $0.files }
            .filter { $0.isSelected }
            .reduce(0) { $0 + $1.size }
        
        Button(action: {
            cleanSelectedFiles()
        }) {
            HStack(spacing: 8) {
                Image(systemName: "trash.fill")
                    .font(.headline)
                
                if selectedCount > 0 {
                    Text("Elimina \(selectedCount) file selezionati (\(formatSize(totalReclaimableBytes)))")
                        .font(.system(size: 14, weight: .bold))
                } else {
                    Text("Seleziona i file da rimuovere")
                        .font(.system(size: 14, weight: .bold))
                }
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                LinearGradient(
                    gradient: Gradient(colors: selectedCount > 0 ? [Color.red.opacity(0.85), Color.orange.opacity(0.85)] : [Color.gray.opacity(0.3), Color.gray.opacity(0.2)]),
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(10)
            .shadow(color: selectedCount > 0 ? Color.red.opacity(0.3) : Color.clear, radius: 8, x: 0, y: 4)
        }
        .disabled(selectedCount == 0)
        .buttonStyle(.plain)
    }
    
    // MARK: - Actions
    
    private func applySelectionMode(_ mode: SelectionMode, to group: DuplicateGroup) {
        guard let groupIndex = duplicates.firstIndex(where: { $0.id == group.id }) else { return }
        
        var updatedGroup = duplicates[groupIndex]
        
        switch mode {
        case .auto:
            // Select all files except the first one (usually the oldest)
            if !updatedGroup.files.isEmpty {
                for i in updatedGroup.files.indices {
                    updatedGroup.files[i].isSelected = (i != 0)
                }
            }
        case .newest:
            if let newestIndex = updatedGroup.files.indices.max(by: { updatedGroup.files[$0].creationDate < updatedGroup.files[$1].creationDate }) {
                for i in updatedGroup.files.indices {
                    updatedGroup.files[i].isSelected = (i == newestIndex)
                }
            }
        case .oldest:
            if let oldestIndex = updatedGroup.files.indices.min(by: { updatedGroup.files[$0].creationDate < updatedGroup.files[$1].creationDate }) {
                for i in updatedGroup.files.indices {
                    updatedGroup.files[i].isSelected = (i == oldestIndex)
                }
            }
        case .deselect:
            for i in updatedGroup.files.indices {
                updatedGroup.files[i].isSelected = false
            }
        }
        
        // Mutate array directly to force SwiftUI view updates immediately
        duplicates[groupIndex] = updatedGroup
    }
    
    private func toggleFileSelection(_ file: DuplicateFile, in group: DuplicateGroup, to newValue: Bool) {
        if let gIndex = duplicates.firstIndex(where: { $0.id == group.id }),
           let fIndex = duplicates[gIndex].files.firstIndex(where: { $0.id == file.id }) {
            duplicates[gIndex].files[fIndex].isSelected = newValue
        }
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
                duplicates = []
                selectedGroupId = nil
                
                do {
                    let results = try await engine.findDuplicates(in: url)
                    await MainActor.run {
                        self.duplicates = results
                    }
                } catch {
                    print("Error scanning duplicates: \(error)")
                }
                
                await MainActor.run {
                    isScanning = false
                    scanCompleted = true
                    if let first = duplicates.first {
                        selectedGroupId = first.id
                    }
                }
            }
        }
    }
    
    private func cleanSelectedFiles() {
        for groupIndex in duplicates.indices.reversed() {
            for fileIndex in duplicates[groupIndex].files.indices.reversed() {
                let file = duplicates[groupIndex].files[fileIndex]
                if file.isSelected {
                    do {
                        try FileManager.default.trashItem(at: file.url, resultingItemURL: nil)
                        duplicates[groupIndex].files.remove(at: fileIndex)
                    } catch {
                        print("Failed to trash item: \(error)")
                    }
                }
            }
        }
        
        duplicates.removeAll { $0.files.count < 2 }
        
        if duplicates.isEmpty {
            scanCompleted = false
            selectedGroupId = nil
        } else if let selected = selectedGroupId, !duplicates.contains(where: { $0.id == selected }) {
            selectedGroupId = duplicates.first?.id
        }
    }
    
    private func formatSize(_ bytes: Int64) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useBytes, .useKB, .useMB, .useGB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: bytes)
    }
}
