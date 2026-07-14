import XCTest
@testable import OpenMacClean

final class OpenMacCleanTests: XCTestCase {
    
    func testSafeguardBlocksProtectedPaths() {
        XCTAssertTrue(Safeguard.isProtected(path: "/System"))
        XCTAssertTrue(Safeguard.isProtected(path: "/Library"))
        XCTAssertTrue(Safeguard.isProtected(path: "/bin"))
        XCTAssertTrue(Safeguard.isProtected(path: "/sbin"))
        XCTAssertTrue(Safeguard.isProtected(path: "/usr"))
        XCTAssertTrue(Safeguard.isProtected(path: NSHomeDirectory()))
        
        // Allowed sub-paths
        XCTAssertFalse(Safeguard.isProtected(path: NSHomeDirectory() + "/Library/Caches"))
        XCTAssertFalse(Safeguard.isProtected(path: "/Library/Application Support/MyApp"))
        XCTAssertFalse(Safeguard.isProtected(path: "/Users/Shared"))
    }
    
    func testFileScannerEngineBlocksProtectedDirectory() async throws {
        let scanner = FileScannerEngine()
        
        let systemURL = URL(fileURLWithPath: "/System")
        let scannedFiles = try await scanner.scanDirectory(at: systemURL)
        
        XCTAssertTrue(scannedFiles.isEmpty, "Scanning a protected directory should return an empty array.")
    }
    
    func testFastCleanupEngineRespectsSafeguard() async throws {
        let engine = FastCleanupEngine()
        
        // Ensure none of the default cleanup targets are mistakenly set as globally protected paths
        for target in engine.cleanupTargets {
            XCTAssertFalse(Safeguard.isProtected(path: target.path), "Cleanup target \(target.path) must not be a protected path.")
        }
    }
}
