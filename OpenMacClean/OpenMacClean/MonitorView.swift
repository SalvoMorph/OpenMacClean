import SwiftUI
import Charts
import Combine

struct MonitorView: View {
    // Dummy Data for CPU and RAM
    @State private var cpuData: [PerformanceData] = MonitorView.generateMockData()
    @State private var ramData: [PerformanceData] = MonitorView.generateMockData()
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        VStack(spacing: 20) {
            Text(LocalizedStringKey("System Monitor"))
                .font(.largeTitle)
                .fontWeight(.bold)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)
            
            HStack(spacing: 20) {
                // CPU Chart
                ChartCard(title: LocalizedStringKey("CPU Usage"), data: cpuData, color: .blue)
                
                // RAM Chart
                ChartCard(title: LocalizedStringKey("RAM Usage"), data: ramData, color: .purple)
            }
            .padding(.horizontal)
            
            Spacer()
        }
        .padding(.vertical)
        .background(
            ZStack {
                Color.black.opacity(0.8) // Dark mode base
                Circle()
                    .fill(Color.blue.opacity(0.15))
                    .blur(radius: 120)
                    .frame(width: 500, height: 500)
                    .offset(x: -250, y: -250)
                Circle()
                    .fill(Color.purple.opacity(0.15))
                    .blur(radius: 120)
                    .frame(width: 500, height: 500)
                    .offset(x: 250, y: 250)
            }
            .ignoresSafeArea()
        )
        .onReceive(timer) { _ in
            withAnimation(.linear(duration: 1.0)) {
                updateData()
            }
        }
    }
    
    private func updateData() {
        cpuData.removeFirst()
        cpuData.append(PerformanceData(time: Date(), value: Double.random(in: 10...90)))
        
        ramData.removeFirst()
        ramData.append(PerformanceData(time: Date(), value: Double.random(in: 40...80)))
    }
    
    static func generateMockData() -> [PerformanceData] {
        let now = Date()
        return (0..<20).map { i in
            PerformanceData(time: now.addingTimeInterval(TimeInterval(i - 20)), value: Double.random(in: 10...90))
        }
    }
}

struct ChartCard: View {
    let title: LocalizedStringKey
    let data: [PerformanceData]
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Image(systemName: "cpu")
                    .foregroundColor(color)
                    .font(.title2)
                Text(title)
                    .font(.headline)
                    .foregroundColor(.white.opacity(0.9))
                Spacer()
                if let last = data.last {
                    Text(String(format: "%.1f%%", last.value))
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(color)
                        .contentTransition(.numericText())
                }
            }
            
            Chart(data) { item in
                AreaMark(
                    x: .value("Time", item.time),
                    y: .value("Usage", item.value)
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [color.opacity(0.4), color.opacity(0.0)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                
                LineMark(
                    x: .value("Time", item.time),
                    y: .value("Usage", item.value)
                )
                .foregroundStyle(color)
                .lineStyle(StrokeStyle(lineWidth: 2))
            }
            .chartXAxis {
                AxisMarks(values: .automatic) { _ in
                    AxisGridLine().foregroundStyle(Color.white.opacity(0.1))
                }
            }
            .chartYAxis {
                AxisMarks(values: .automatic) { _ in
                    AxisGridLine().foregroundStyle(Color.white.opacity(0.1))
                    AxisValueLabel().foregroundStyle(Color.white.opacity(0.6))
                }
            }
            .chartYScale(domain: 0...100)
            .frame(height: 220)
            // Glowing shadow for the line
            .shadow(color: color.opacity(0.6), radius: 5, x: 0, y: 3)
        }
        .padding(20)
        .background(.ultraThinMaterial)
        .environment(\.colorScheme, .dark) // Force dark mode for LiquidGlass
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.white.opacity(0.15), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.3), radius: 15, x: 0, y: 10)
    }
}

struct PerformanceData: Identifiable {
    let id = UUID()
    let time: Date
    let value: Double
}
