import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let manager = CaffeineManager()
    private var statusItem: NSStatusItem!
    private var enableItem: NSMenuItem!
    private var disableItem: NSMenuItem!

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        buildMenu()
        // Opening the app automatically turns caffeine ON.
        try? manager.start()
        refresh()
    }

    func applicationWillTerminate(_ notification: Notification) {
        // Quitting the app turns caffeine OFF.
        manager.stop()
    }

    // MARK: - UI

    private func symbolImage(_ name: String) -> NSImage? {
        guard #available(macOS 11.0, *) else { return nil }
        let image = NSImage(systemSymbolName: name, accessibilityDescription: "cafeine")
        return image
    }

    private func buildMenu() {
        let menu = NSMenu()
        menu.title = "cafeine"
        menu.autoenablesItems = false

        enableItem = NSMenuItem(title: "Activer", action: #selector(AppDelegate.enableCaffeine), keyEquivalent: "")
        enableItem.target = self
        menu.addItem(enableItem)

        disableItem = NSMenuItem(title: "Désactiver", action: #selector(AppDelegate.disableCaffeine), keyEquivalent: "")
        disableItem.target = self
        menu.addItem(disableItem)

        menu.addItem(.separator())

        let quitItem = NSMenuItem(title: "Quitter", action: #selector(AppDelegate.quitApp), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem.menu = menu
    }

    private func refresh() {
        guard let button = statusItem.button else { return }
        let isOn = (manager.state() == .on)
        if isOn {
            button.title = " cafeine : ON"
            button.image = symbolImage("cup.and.saucer.fill")
        } else {
            button.title = " cafeine : OFF"
            button.image = symbolImage("cup.and.saucer")
        }
        enableItem.isEnabled = !isOn
        disableItem.isEnabled = isOn
    }

    // MARK: - Actions

    @objc func enableCaffeine(_ sender: Any) {
        try? manager.start()
        refresh()
    }

    @objc func disableCaffeine(_ sender: Any) {
        manager.stop()
        refresh()
    }

    @objc func quitApp(_ sender: Any) {
        NSApplication.shared.terminate(nil)
    }
}

@main
struct CafeineApp {
    static func main() {
        let application = NSApplication.shared
        let delegate = AppDelegate()
        application.delegate = delegate
        application.run()
    }
}
