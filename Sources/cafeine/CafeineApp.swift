import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let manager = CaffeineManager()
    private var statusItem: NSStatusItem!
    private var enableItem: NSMenuItem!
    private var disableItem: NSMenuItem!
    private var dotView: DotView!

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        buildMenu()
        setupDot()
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

    private func setupDot() {
        guard let button = statusItem.button else { return }
        dotView = DotView()
        dotView.translatesAutoresizingMaskIntoConstraints = false
        dotView.isHidden = true
        button.addSubview(dotView)
        NSLayoutConstraint.activate([
            dotView.widthAnchor.constraint(equalToConstant: 12),
            dotView.heightAnchor.constraint(equalToConstant: 12),
            dotView.trailingAnchor.constraint(equalTo: button.trailingAnchor, constant: -2),
            dotView.centerYAnchor.constraint(equalTo: button.centerYAnchor),
        ])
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

        let aboutItem = NSMenuItem(title: "À propos", action: #selector(AppDelegate.showAbout), keyEquivalent: "")
        aboutItem.target = self
        menu.addItem(aboutItem)

        menu.addItem(.separator())

        let quitItem = NSMenuItem(title: "Quitter", action: #selector(AppDelegate.quitApp), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem.menu = menu
    }

    private func refresh() {
        guard let button = statusItem.button else { return }
        let isOn = (manager.state() == .on)
        // Keep the filled cup icon in both states; the green dot signals ON.
        button.title = ""
        button.image = symbolImage("cup.and.saucer.fill")
        dotView?.isHidden = !isOn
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

    @objc func showAbout(_ sender: Any) {
        let alert = NSAlert()
        alert.messageText = "Cafeine - Abym - 2026"
        // Show the menu-bar cup as the alert icon for consistency.
        alert.icon = symbolImage("cup.and.saucer.fill")
        alert.informativeText = "Version \(appVersion())\nApplication macOS de barre de menus pour empêcher la mise en veille."
        alert.addButton(withTitle: "GitHub")
        alert.addButton(withTitle: "Fermer")
        let response = alert.runModal()
        if response == .alertFirstButtonReturn {
            NSWorkspace.shared.open(URL(string: "https://github.com/abymoner/cafeine")!)
        }
    }

    private func appVersion() -> String {
        let info = Bundle.main.infoDictionary
        let short = info?["CFBundleShortVersionString"] as? String ?? "1.0"
        return short
    }
}

/// Small green dot drawn on the status-bar button to indicate the ON state.
final class DotView: NSView {
    override var isFlipped: Bool { false }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        let isDark = effectiveAppearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
        // High-contrast ring so the dot stands out on both light and dark menu bars.
        let ringColor: NSColor = isDark
            ? NSColor(white: 0.85, alpha: 1.0)
            : NSColor(white: 0.25, alpha: 1.0)
        let dotColor = NSColor.systemGreen

        let rect = bounds.insetBy(dx: 1, dy: 1)
        let ring = NSBezierPath(ovalIn: rect)
        ring.lineWidth = 1.5
        ringColor.setStroke()
        ring.stroke()

        let dotRect = rect.insetBy(dx: 2.5, dy: 2.5)
        let dot = NSBezierPath(ovalIn: dotRect)
        dotColor.setFill()
        dot.fill()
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
