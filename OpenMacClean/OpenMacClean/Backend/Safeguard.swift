import Foundation

public struct Safeguard {
    public static let protectedPaths: Set<String> = [
        "/",
        "/System",
        "/Library",
        "/bin",
        "/sbin",
        "/usr",
        "/Applications",
        "/private",
        "/dev",
        "/net",
        "/Volumes",
        "/cores",
        NSHomeDirectory()
    ]
    
    public static func isProtected(path: String) -> Bool {
        let standardizedPath = URL(fileURLWithPath: path).standardizedFileURL.path
        return protectedPaths.contains(standardizedPath)
    }
}
