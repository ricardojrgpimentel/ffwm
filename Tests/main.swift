var hover = Hover<String>(delay: 0.16)
assert(!hover.sample("A", at: 0))
assert(!hover.sample("B", at: 0.1))
assert(!hover.sample("B", at: 0.2))
assert(hover.sample("B", at: 0.3))
assert(!hover.sample("B", at: 1))
assert(!hover.sample(nil, at: 1.1))
assert(!hover.sample("B", at: 1.2))
hover.clear()
assert(!hover.sample("B", at: 1.5))
assert(hover.sample("B", at: 1.7))
for delay in FocusDelay.allCases {
    hover.clear()
    hover.delay = delay.seconds
    let threshold = Double(delay.rawValue) / 1000
    assert(!hover.sample("A", at: 0))
    assert(!hover.sample("A", at: threshold - 0.001))
    assert(hover.sample("A", at: threshold))
}
print("Hover tests passed")
