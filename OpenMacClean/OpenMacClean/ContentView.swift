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
            List(NavigationItem.allCases, id: \.self, selection: $selectedItem) { item in
                NavigationLink(value: item) {
                    Label(item.localizedTitle, systemImage: item.icon)
                        .font(.system(size: 15, weight: .medium, design: .rounded))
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
                    case .duplicates:
                        DuplicatesView()
                    case .uninstaller:
                        UninstallerView()
                    case .monitor:
                        MonitorView()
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
