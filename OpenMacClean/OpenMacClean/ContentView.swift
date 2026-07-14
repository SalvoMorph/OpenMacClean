//
//  ContentView.swift
//  OpenMacClean
//
//  Created by Salvatore Cattano on 15/07/2026.
//

import SwiftUI

struct ContentView: View {
    @State private var selectedItem: NavigationItem? = .monitor
    @AppStorage("AppLanguage") private var appLanguage: String = "system"
    
    var body: some View {
        NavigationSplitView {
            List(selection: $selectedItem) {
                ForEach(NavigationSection.allCases, id: \.self) { section in
                    Section(header: Text(section.localizedTitle).fontWeight(.semibold)) {
                        ForEach(NavigationItem.allCases.filter { $0.section == section }, id: \.self) { item in
                            NavigationLink(value: item) {
                                Label(item.localizedTitle, systemImage: item.icon)
                                    .font(.system(size: 15, weight: .medium, design: .rounded))
                            }
                        }
                    }
                }
            }
            .navigationTitle(LocalizedStringKey("OpenMacClean"))
            .listStyle(.sidebar)
        } detail: {
            ZStack {
                // Background Base
                Color.black.opacity(0.85).ignoresSafeArea()
                
                // Content Switcher
                Group {
                    switch selectedItem {
                    case .fastCleanup:
                        FastCleanupView()
                    case .mailAttachments:
                        PlaceholderView(title: "Mail Attachments", icon: "paperclip", color: .blue)
                    case .duplicates:
                        DuplicatesView()
                    case .largeOldFiles:
                        PlaceholderView(title: "Large & Old Files", icon: "hourglass", color: .orange)
                    case .archiveFiles:
                        PlaceholderView(title: "Archive Files", icon: "doc.zipper", color: .gray)
                    case .movieFiles:
                        PlaceholderView(title: "Movie Files", icon: "film", color: .purple)
                    case .audioFiles:
                        PlaceholderView(title: "Audio Files", icon: "music.note", color: .pink)
                    case .pdfFiles:
                        PlaceholderView(title: "PDF Files", icon: "doc.text.fill", color: .red)
                    case .pkgDmgFiles:
                        PlaceholderView(title: "PKG & DMG Files", icon: "shippingbox.fill", color: .brown)
                    case .monitor:
                        MonitorView()
                    case .uninstaller:
                        UninstallerView()
                    case .privacy:
                        PlaceholderView(title: "Privacy", icon: "hand.raised.fill", color: .teal)
                    case .extensions:
                        PlaceholderView(title: "Extensions", icon: "puzzlepiece.extension.fill", color: .yellow)
                    case .settings:
                        SettingsView()
                    case .none:
                        Text(LocalizedStringKey("Select a module"))
                            .font(.title)
                            .foregroundColor(.white.opacity(0.5))
                    }
                }
                .transition(.asymmetric(insertion: .opacity.animation(.easeInOut(duration: 0.3)), removal: .opacity.animation(.easeInOut(duration: 0.3))))
            }
        }
        .preferredColorScheme(.dark)
        // Set a minimum window size for better chart visibility
        .frame(minWidth: 800, minHeight: 600)
        .environment(\.locale, appLanguage == "system" ? .current : Locale(identifier: appLanguage))
    }
}

#Preview {
    ContentView()
}
