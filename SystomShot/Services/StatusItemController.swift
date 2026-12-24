import AppKit

/// Menu bar status item skeleton with quick-capture actions.
@MainActor
final class StatusItemController: NSObject {
    private var statusItem: NSStatusItem?
    private let captureCoordinator: CaptureCoordinator
    private let openMainWindow: () -> Void

    init(captureCoordinator: CaptureCoordinator, openMainWindow: @escaping () -> Void) {
        self.captureCoordinator = captureCoordinator
        self.openMainWindow = openMainWindow
        super.init()
    }

    func install() {
        guard statusItem == nil else { return }
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = item.button {
            button.image = NSImage(
                systemSymbolName: "camera.viewfinder",
                accessibilityDescription: "Systom.Shot"
            )
            button.toolTip = "Systom.Shot"
        }
        item.menu = buildMenu()
        statusItem = item
    }

    func uninstall() {
        if let statusItem {
            NSStatusBar.system.removeStatusItem(statusItem)
        }
        statusItem = nil
    }

    private func buildMenu() -> NSMenu {
        let menu = NSMenu()

        let title = NSMenuItem(title: "Systom.Shot", action: nil, keyEquivalent: "")
        title.isEnabled = false
        menu.addItem(title)
        menu.addItem(.separator())

        for mode in CaptureMode.allCases {
            let item = NSMenuItem(
                title: "Capture \(mode.displayName)",
                action: #selector(handleCapture(_:)),
                keyEquivalent: ""
            )
            item.target = self
            item.representedObject = mode.rawValue
            menu.addItem(item)
        }

        menu.addItem(.separator())

        let openItem = NSMenuItem(
            title: "Open Systom.Shot",
            action: #selector(handleOpenMainWindow),
            keyEquivalent: "o"
        )
        openItem.target = self
        menu.addItem(openItem)

        let quitItem = NSMenuItem(
            title: "Quit Systom.Shot",
            action: #selector(NSApplication.terminate(_:)),
            keyEquivalent: "q"
        )
        menu.addItem(quitItem)

        return menu
    }

    @objc
    private func handleCapture(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String,
              let mode = CaptureMode(rawValue: raw) else { return }
        captureCoordinator.requestCapture(mode)
    }

    @objc
    private func handleOpenMainWindow() {
        openMainWindow()
    }
}
