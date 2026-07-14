import SwiftUI

struct FastCleanupView: View {
    @State private var engine = FastCleanupEngine()
    @State private var totalSize: Int64 = 0
    @State private var isScanning = false
    @State private var isCleaning = false
    @State private var scanCompleted = false
    @State private var itemsRemoved: [String] = []
    
    var body: some View {
        VStack(spacing: 30) {
            Image(systemName: "sparkles")
                .font(.system(size: 80))
                .foregroundColor(.purple)
                .shadow(color: .purple.opacity(0.6), radius: 20)
                .padding(.top, 40)
            
            Text(LocalizedStringKey("Fast Cleanup"))
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text(LocalizedStringKey("Clean browser caches, system logs, and Xcode junk."))
                .font(.title3)
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            if isScanning {
                ProgressView(LocalizedStringKey("Scanning for junk..."))
                    .padding()
            } else if scanCompleted {
                VStack(spacing: 15) {
                    Text(LocalizedStringKey("Junk Found:"))
                        .font(.headline)
                    Text(formatBytes(totalSize))
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                        .foregroundColor(.orange)
                    
                    if isCleaning {
                        ProgressView(LocalizedStringKey("Cleaning..."))
                            .padding()
                    } else if !itemsRemoved.isEmpty {
                        Text(LocalizedStringKey("Successfully cleaned!"))
                            .foregroundColor(.green)
                            .fontWeight(.bold)
                    } else {
                        Button(action: {
                            Task {
                                await cleanJunk()
                            }
                        }) {
                            Text(LocalizedStringKey("Clean Now"))
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding()
                                .frame(width: 200)
                                .background(totalSize > 0 ? Color.purple : Color.gray)
                                .cornerRadius(12)
                                .shadow(color: totalSize > 0 ? .purple.opacity(0.5) : .clear, radius: 10)
                        }
                        .disabled(totalSize == 0)
                        .buttonStyle(.plain)
                    }
                }
                .padding(30)
                .background(.ultraThinMaterial)
                .cornerRadius(20)
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.white.opacity(0.1), lineWidth: 1))
            } else {
                Button(action: {
                    Task {
                        await scanJunk()
                    }
                }) {
                    Text(LocalizedStringKey("Scan Now"))
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(width: 200)
                        .background(Color.blue)
                        .cornerRadius(12)
                        .shadow(color: .blue.opacity(0.5), radius: 10)
                }
                .buttonStyle(.plain)
            }
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial)
        .environment(\.colorScheme, .dark)
    }
    
    private func scanJunk() async {
        isScanning = true
        totalSize = await engine.calculateJunkSize()
        isScanning = false
        scanCompleted = true
    }
    
    private func cleanJunk() async {
        isCleaning = true
        do {
            itemsRemoved = try await engine.cleanJunk()
            totalSize = 0
        } catch {
            print("Cleanup error: \(error)")
        }
        isCleaning = false
    }
    
    private func formatBytes(_ bytes: Int64) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useAll]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: bytes)
    }
}
