import AppKit
import SwiftUI

@main
struct CleanupMacApp: App {
    static let mainWindowID = "main-window"

    @StateObject private var state: AppState
    private let hudController: FloatingHUDController

    init() {
        let controller = FloatingHUDController()
        let appState = AppState()
        appState.attachHUDController(controller)
        self.hudController = controller
        _state = StateObject(wrappedValue: appState)
    }

    var body: some Scene {
        Window("CleanupMac", id: Self.mainWindowID) {
            MainWindowView(state: state)
                .onAppear {
                    NSApplication.shared.activate(ignoringOtherApps: true)
                }
        }
        .windowResizability(.contentSize)

        MenuBarExtra {
            MenuBarPopoverView(state: state)
        } label: {
            Image(systemName: state.menuBarSymbolName)
                .accessibilityLabel("CleanupMac")
        }
        .menuBarExtraStyle(.window)
    }
}
