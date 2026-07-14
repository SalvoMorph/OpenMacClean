import Foundation
import Darwin

class SystemMonitor {
    
    // A real-time CPU and RAM monitor. You must use native low-level APIs like `host_statistics64` to retrieve these metrics efficiently.
    
    struct MemoryUsage {
        var active: Double
        var inactive: Double
        var wired: Double
        var compressed: Double
        var free: Double
        var total: Double
        
        var activeString: String { formatMemory(active) }
        var inactiveString: String { formatMemory(inactive) }
        var wiredString: String { formatMemory(wired) }
        var compressedString: String { formatMemory(compressed) }
        var freeString: String { formatMemory(free) }
        var totalString: String { formatMemory(total) }
        
        private func formatMemory(_ bytes: Double) -> String {
            let formatter = ByteCountFormatter()
            formatter.allowedUnits = [.useGB, .useMB]
            formatter.countStyle = .memory
            return formatter.string(fromByteCount: Int64(bytes))
        }
    }
    
    struct CPUUsage {
        var system: Double
        var user: Double
        var idle: Double
    }
    
    private var previousCPUInfo: host_cpu_load_info?
    
    func getMemoryUsage() -> MemoryUsage? {
        let HOST_VM_INFO64_COUNT = mach_msg_type_number_t(MemoryLayout<vm_statistics64_data_t>.size / MemoryLayout<integer_t>.size)
        var size = HOST_VM_INFO64_COUNT
        var hostInfo = vm_statistics64_data_t()
        
        let result = withUnsafeMutablePointer(to: &hostInfo) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(size)) {
                host_statistics64(mach_host_self(), HOST_VM_INFO64, $0, &size)
            }
        }
        
        if result != KERN_SUCCESS {
            print("Error retrieving memory info")
            return nil
        }
        
        let pageSize = Double(vm_kernel_page_size)
        
        let active = Double(hostInfo.active_count) * pageSize
        let inactive = Double(hostInfo.inactive_count) * pageSize
        let wired = Double(hostInfo.wire_count) * pageSize
        let compressed = Double(hostInfo.compressor_page_count) * pageSize
        let free = Double(hostInfo.free_count) * pageSize
        
        // Physical memory
        var mib = [CTL_HW, HW_MEMSIZE]
        var totalPhysicalMemory: UInt64 = 0
        var totalMemorySize = MemoryLayout<UInt64>.size
        sysctl(&mib, 2, &totalPhysicalMemory, &totalMemorySize, nil, 0)
        
        return MemoryUsage(
            active: active,
            inactive: inactive,
            wired: wired,
            compressed: compressed,
            free: free,
            total: Double(totalPhysicalMemory)
        )
    }
    
    func getCPUUsage() -> CPUUsage? {
        let HOST_CPU_LOAD_INFO_COUNT = mach_msg_type_number_t(MemoryLayout<host_cpu_load_info_data_t>.size / MemoryLayout<integer_t>.size)
        var size = HOST_CPU_LOAD_INFO_COUNT
        var cpuInfo = host_cpu_load_info_data_t()
        
        let result = withUnsafeMutablePointer(to: &cpuInfo) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(size)) {
                host_statistics(mach_host_self(), HOST_CPU_LOAD_INFO, $0, &size)
            }
        }
        
        if result != KERN_SUCCESS {
            print("Error retrieving CPU info")
            return nil
        }
        
        guard let prev = previousCPUInfo else {
            previousCPUInfo = cpuInfo
            return nil // First call doesn't have a diff
        }
        
        let userDiff = Double(cpuInfo.cpu_ticks.0 - prev.cpu_ticks.0)
        let systemDiff = Double(cpuInfo.cpu_ticks.1 - prev.cpu_ticks.1)
        let idleDiff = Double(cpuInfo.cpu_ticks.2 - prev.cpu_ticks.2)
        let niceDiff = Double(cpuInfo.cpu_ticks.3 - prev.cpu_ticks.3) // nice ticks included in user usually
        
        let totalTicks = userDiff + systemDiff + idleDiff + niceDiff
        
        previousCPUInfo = cpuInfo
        
        guard totalTicks > 0 else {
            return nil
        }
        
        return CPUUsage(
            system: (systemDiff / totalTicks) * 100.0,
            user: ((userDiff + niceDiff) / totalTicks) * 100.0,
            idle: (idleDiff / totalTicks) * 100.0
        )
    }
}
