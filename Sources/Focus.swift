import AppKit
import ApplicationServices

private func attribute(_ element: AXUIElement, _ name: String) -> CFTypeRef? {
    var value: CFTypeRef?
    guard AXUIElementCopyAttributeValue(element, name as CFString, &value) == .success else { return nil }
    return value
}

private func elementAttribute(_ element: AXUIElement, _ name: String) -> AXUIElement? {
    guard let value = attribute(element, name), CFGetTypeID(value) == AXUIElementGetTypeID() else { return nil }
    return (value as! AXUIElement)
}

struct WindowTarget: Equatable {
    let window: AXUIElement
    let app: NSRunningApplication

    static func == (lhs: Self, rhs: Self) -> Bool {
        CFEqual(lhs.window, rhs.window)
    }

    func focus() {
        let owner = AXUIElementCreateApplication(app.processIdentifier)
        let focused = elementAttribute(owner, kAXFocusedWindowAttribute)
        if app.isActive, let focused, CFEqual(focused, window) { return }

        // Select the exact window first, including when its app is already active.
        AXUIElementSetAttributeValue(window, kAXMainAttribute as CFString, kCFBooleanTrue)
        if !app.isActive {
            AXUIElementSetAttributeValue(owner, kAXFrontmostAttribute as CFString, kCFBooleanTrue)
        }
        AXUIElementPerformAction(window, kAXRaiseAction as CFString)
    }
}

final class FocusMonitor {
    private let system = AXUIElementCreateSystemWide()
    private var hover = Hover<WindowTarget>(delay: FocusDelay.standard.seconds)
    private var lastPoint: CGPoint?
    private var timer: Timer?

    init() {
        AXUIElementSetMessagingTimeout(system, 0.15)
    }

    func start(delay: FocusDelay) {
        hover.delay = delay.seconds
        guard timer == nil else { return }
        lastPoint = NSEvent.mouseLocation
        let tick = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            self?.poll()
        }
        tick.tolerance = 0.01
        timer = tick
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        hover.clear()
    }

    private func poll() {
        let point = NSEvent.mouseLocation
        defer { lastPoint = point }
        guard NSEvent.pressedMouseButtons == 0 else {
            hover.clear()
            return
        }
        guard point != lastPoint || hover.isPending else { return }
        // AppKit measures y from the bottom of the primary screen. AX measures
        // it from the top of that same screen, including on secondary displays.
        let y = CGDisplayBounds(CGMainDisplayID()).height - point.y
        let target = windowAt(x: Float(point.x), y: Float(y))
        if hover.sample(target, at: ProcessInfo.processInfo.systemUptime),
           NSEvent.pressedMouseButtons == 0 {
            target?.focus()
        }
    }

    private func windowAt(x: Float, y: Float) -> WindowTarget? {
        var hit: AXUIElement?
        guard AXUIElementCopyElementAtPosition(system, x, y, &hit) == .success, let hit else { return nil }
        let role = attribute(hit, kAXRoleAttribute) as? String
        let window = role == kAXWindowRole ? hit : elementAttribute(hit, kAXWindowAttribute)
        guard let window,
              let subrole = attribute(window, kAXSubroleAttribute) as? String,
              [kAXStandardWindowSubrole, kAXDialogSubrole, kAXSystemDialogSubrole,
               kAXFloatingWindowSubrole].contains(subrole) else { return nil }

        var pid: pid_t = 0
        guard AXUIElementGetPid(window, &pid) == .success,
              pid != ProcessInfo.processInfo.processIdentifier,
              let app = NSRunningApplication(processIdentifier: pid),
              app.activationPolicy == .regular else { return nil }
        return WindowTarget(window: window, app: app)
    }
}
