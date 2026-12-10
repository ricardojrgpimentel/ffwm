import AppKit
import ApplicationServices

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let monitor = FocusMonitor()
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let focusItem = NSMenuItem(title: NSLocalizedString("menu.focus", comment: "Toggle focus on hover"), action: #selector(toggleFocus), keyEquivalent: "")
    private let accessibilityItem = NSMenuItem(title: NSLocalizedString("menu.accessibility", comment: "Open Accessibility settings"), action: #selector(openAccessibilitySettings), keyEquivalent: "")
    private let delayMenu = NSMenu(title: NSLocalizedString("menu.focusDelay", comment: "Delay before focusing a window"))
    private var focusDelay = FocusDelay(rawValue: UserDefaults.standard.integer(forKey: "focusDelayMilliseconds")) ?? .standard
    private var focusEnabled = !UserDefaults.standard.bool(forKey: "paused")
    private var trusted = false
    private var menuOpen = false

    func applicationDidFinishLaunching(_ notification: Notification) {
        let menu = NSMenu()
        menu.delegate = self
        focusItem.target = self
        menu.addItem(focusItem)
        let delayItem = menu.addItem(withTitle: delayMenu.title, action: nil, keyEquivalent: "")
        for delay in FocusDelay.allCases {
            let option = delayMenu.addItem(withTitle: "\(delay.rawValue) ms", action: #selector(selectDelay(_:)), keyEquivalent: "")
            option.target = self
            option.tag = delay.rawValue
            option.state = delay == focusDelay ? .on : .off
        }
        delayItem.submenu = delayMenu
        accessibilityItem.target = self
        menu.addItem(accessibilityItem)
        menu.addItem(.separator())
        menu.addItem(withTitle: NSLocalizedString("menu.about", comment: "Show the About panel"), action: #selector(showAbout), keyEquivalent: "").target = self
        menu.addItem(withTitle: NSLocalizedString("menu.quit", comment: "Quit the app"), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q").target = NSApp
        item.button?.title = "FFWM"
        item.menu = menu
        refresh()
        if !trusted {
            let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
            _ = AXIsProcessTrustedWithOptions(options as CFDictionary)
        }
        let check = Timer(timeInterval: 2, repeats: true) { [weak self] _ in
            self?.refresh()
        }
        check.tolerance = 0.5
        RunLoop.main.add(check, forMode: .common)
    }

    func menuWillOpen(_ menu: NSMenu) {
        menuOpen = true
        refresh()
    }

    func menuDidClose(_ menu: NSMenu) {
        menuOpen = false
        refresh()
    }

    @objc private func toggleFocus() {
        focusEnabled.toggle()
        UserDefaults.standard.set(!focusEnabled, forKey: "paused")
        refresh()
    }

    @objc private func selectDelay(_ sender: NSMenuItem) {
        guard let delay = FocusDelay(rawValue: sender.tag) else { return }
        focusDelay = delay
        UserDefaults.standard.set(delay.rawValue, forKey: "focusDelayMilliseconds")
        for option in delayMenu.items {
            option.state = option == sender ? .on : .off
        }
        refresh()
    }

    @objc private func openAccessibilitySettings() {
        let settings = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!
        NSWorkspace.shared.open(settings)
    }

    @objc private func showAbout() {
        let website = URL(string: "https://ricardopimen.tel")!
        let credits = NSAttributedString(string: "ricardopimen.tel", attributes: [.link: website])
        if #available(macOS 14, *) {
            NSApp.activate()
        } else {
            NSApp.activate(ignoringOtherApps: true)
        }
        // AppKit reads the marketing version and build number from Info.plist.
        NSApp.orderFrontStandardAboutPanel(options: [.credits: credits])
    }

    private func refresh() {
        trusted = AXIsProcessTrusted()
        focusItem.state = focusEnabled ? .on : .off
        accessibilityItem.state = trusted ? .on : .off
        item.button?.appearsDisabled = !focusEnabled || !trusted
        item.button?.toolTip = !trusted ? NSLocalizedString("status.permission", comment: "Status when Accessibility permission is missing") :
            (focusEnabled ? NSLocalizedString("status.active", comment: "Status while hover focus is enabled") : NSLocalizedString("status.paused", comment: "Status while hover focus is paused"))
        if focusEnabled && trusted && !menuOpen { monitor.start(delay: focusDelay) } else { monitor.stop() }
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
