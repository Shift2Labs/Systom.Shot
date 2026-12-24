import AppKit
import SwiftUI

@main
struct SystomShotApp: App {
    @StateObject private var settings: ShotSettingsStore
    @StateObject private var captures: CaptureCoordinator
    @State private var statusItem: StatusItemController?

    init() {
        let settingsStore = ShotSettingsStore()
        _settings = StateObject(wrappedValue: settingsStore)
        _captures = StateObject(wrappedValue: CaptureCoordinator(settings: settingsStore))
    }

    var body: some Scene {
        WindowGroup("Systom.Shot") {
            ContentView()
                .environmentObject(settings)
                .environmentObject(captures)
                .onAppear {
                    installStatusItemIfNeeded()
                    NSApp.setActivationPolicy(.regular)
                    NSApp.activate(ignoringOtherApps: true)
                }
        }
        .defaultSize(width: 820, height: 560)
        .commands {
            CommandGroup(replacing: .newItem) {}
            CommandMenu("Capture") {
                ForEach(CaptureMode.allCases) { mode in
                    Button("Capture \(mode.displayName)") {
                        captures.requestCapture(mode)
                    }
                }
            }
        }

        Settings {
            SettingsView()
                .environmentObject(settings)
                .frame(width: 480, height: 360)
        }
    }

    private func installStatusItemIfNeeded() {
        guard statusItem == nil else { return }
        let controller = StatusItemController(captureCoordinator: captures) {
            NSApp.activate(ignoringOtherApps: true)
            for window in NSApp.windows where window.isVisible {
                window.makeKeyAndOrderFront(nil)
                return
            }
        }
        controller.install()
        statusItem = controller
    }
}
