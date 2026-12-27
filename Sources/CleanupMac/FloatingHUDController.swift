import AppKit
import SwiftUI

@MainActor
final class FloatingHUDController {
    private var panel: NSPanel?

    func show(state: AppState) {
        if let existing = panel {
            positionTopCenter(existing)
            existing.orderFrontRegardless()
            return
        }

        let contentView = NSHostingView(rootView: FloatingHUDView(state: state))
        let fittingSize = contentView.fittingSize
        let initialRect = NSRect(x: 0, y: 0, width: 340, height: max(220, fittingSize.height))

        let panel = NSPanel(
            contentRect: initialRect,
            styleMask: [.nonactivatingPanel, .borderless],
            backing: .buffered,
            defer: false
        )
        panel.level = .statusBar
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.hidesOnDeactivate = false
        panel.isMovableByWindowBackground = true
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        panel.contentView = contentView

        positionTopCenter(panel)
        panel.orderFrontRegardless()
        self.panel = panel
    }

    func hide() {
        panel?.orderOut(nil)
    }

    private func positionTopCenter(_ panel: NSPanel) {
        let screen = NSScreen.main ?? NSScreen.screens.first
        guard let visibleFrame = screen?.visibleFrame else { return }
        let x = visibleFrame.midX - (panel.frame.width / 2)
        let y = visibleFrame.maxY - panel.frame.height - 20
        panel.setFrameOrigin(NSPoint(x: x, y: y))
    }
}
