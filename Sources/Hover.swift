enum FocusDelay: Int, CaseIterable {
    case fast = 50
    case standard = 160
    case medium = 300
    case slow = 500
    case verySlow = 1000

    var seconds: Double { Double(rawValue) / 1000 }
}

// A target must stay under the pointer for the dwell interval. Once handled,
// leave it alone until the pointer moves, so keyboard switching still works.
struct Hover<Target: Equatable> {
    var delay: Double
    private(set) var target: Target?
    private(set) var isPending = false
    private var enteredAt: Double = 0

    init(delay: Double) {
        self.delay = delay
    }

    mutating func clear() {
        target = nil
        isPending = false
    }

    mutating func sample(_ current: Target?, at time: Double) -> Bool {
        guard let current else {
            clear()
            return false
        }
        if current != target {
            target = current
            enteredAt = time
            isPending = true
        }
        guard isPending, time - enteredAt >= delay else { return false }
        isPending = false
        return true
    }
}
