import SwiftUI
import XCTest
@testable import Clipr

@MainActor
final class EditorDeleteKeyTests: XCTestCase {
    /// The forward-delete (DEL) key, not just Backspace, removes the selected annotations.
    func testForwardDeleteRemovesSelection() throws {
        let annotation = AnnotationObject(
            id: UUID(), kind: .rectangle, frame: CGRect(x: 10, y: 10, width: 40, height: 40),
            color: RGBAColor(red: 1, green: 0, blue: 0, alpha: 1), strokeWidth: 4)
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "EditorDeleteKeyTests"))
        let commands = EditorCommands()
        var latest = [annotation]
        let view = EditorView(
            image: testImage(width: 200, height: 200) {}, currentURL: URL(fileURLWithPath: "/nonexistent/a.png"),
            recentCaptures: [], annotations: latest,
            onOpenCapture: { _, _ in }, onAutoSave: { _, _ in }, onAnnotationsChanged: { latest = $0 },
            onHistoryChanged: { _ in }, onCopy: { _ in }, settingsDefaults: defaults, onClose: {},
            onSaveAs: { _ in }, onRevealInFinder: { _ in }, onShare: { _, _ in }, onCropApplied: { _, _ in },
            onCanvasResize: { _, _ in }, onDeleteCapture: { _, _ in }, onRename: nil, commands: commands)
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 1100, height: 720),
                              styleMask: [.titled], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = NSHostingView(rootView: view)
        window.orderFront(nil)
        defer { window.close() }
        settle()
        try XCTUnwrap(commands.perform)(.selectAll)
        settle()

        let forwardDelete = "\u{F728}"
        let event = try XCTUnwrap(NSEvent.keyEvent(
            with: .keyDown, location: .zero, modifierFlags: .function, timestamp: 0,
            windowNumber: window.windowNumber, context: nil, characters: forwardDelete,
            charactersIgnoringModifiers: forwardDelete, isARepeat: false, keyCode: 117))
        XCTAssertTrue(window.performKeyEquivalent(with: event))
        settle()
        XCTAssertEqual(latest, [])
    }

    private func settle() { RunLoop.main.run(until: Date().addingTimeInterval(0.3)) }
}
