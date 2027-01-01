import XCTest
@testable import Clipr

@MainActor
final class CaptureOverlayWindowTests: XCTestCase {
    /// macOS only lets a regular app's window onto another app's full-screen Space if it's a
    /// non-activating panel that may join that Space; anything else is silently left off screen.
    func testOverlayCanAppearOverAnotherAppsFullScreenSpace() throws {
        let screen = try XCTUnwrap(NSScreen.screens.first)
        let overlay: NSWindow = CaptureOverlayWindow.makeOverlay(for: screen, frozenImage: nil) { _ in }

        XCTAssertTrue(overlay is NSPanel)
        XCTAssertTrue(overlay.styleMask.contains(.nonactivatingPanel))
        XCTAssertTrue(overlay.collectionBehavior.contains([.canJoinAllSpaces, .fullScreenAuxiliary]))
        XCTAssertFalse(overlay.hidesOnDeactivate)
        XCTAssertTrue(overlay.canBecomeKey)
        XCTAssertEqual(overlay.level, .screenSaver)
        XCTAssertEqual(overlay.frame, screen.frame)
    }
}
