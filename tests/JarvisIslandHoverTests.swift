import Foundation

// FORK (Jarvis): the hover behaviour Jarvis turns on — open after 120 ms, fold 400 ms after
// the pointer leaves, stay while pinned or held, never flash on a pass-through.
@main
enum JarvisIslandHoverTests {
    @MainActor
    static func jarvis() -> IslandStateMachine {
        let m = IslandStateMachine()
        m.openOnHover = true
        m.hoverOpenDelay = 0.12
        m.hoverCloseDelay = 0.4
        m.closesOnLeave = true
        m.homeToPetitDelay = 30
        return m
    }

    @MainActor
    static func main() async throws {
        // Opens after the delay, not before.
        let a = jarvis()
        a.mouseEntered()
        precondition(a.state == .hidden)
        try await Task.sleep(for: .milliseconds(60))
        precondition(a.state == .hidden)
        try await Task.sleep(for: .milliseconds(140))
        precondition(a.state == .home && a.openedByHover)

        // A pass-through shorter than the delay opens nothing.
        let b = jarvis()
        b.mouseEntered()
        try await Task.sleep(for: .milliseconds(50))
        b.mouseLeft()
        try await Task.sleep(for: .milliseconds(200))
        precondition(b.state == .hidden)

        // Leaving folds it after ~400 ms; coming back in time cancels the fold.
        let c = jarvis()
        c.mouseEntered()
        try await Task.sleep(for: .milliseconds(200))
        c.mouseLeft()
        try await Task.sleep(for: .milliseconds(200))
        precondition(c.state == .home)
        c.mouseEntered()
        try await Task.sleep(for: .milliseconds(500))
        precondition(c.state == .home)
        c.mouseLeft()
        try await Task.sleep(for: .milliseconds(550))
        precondition(c.state == .petit)

        // A click inside does not make it sticky: it still folds when the pointer leaves.
        let d = jarvis()
        d.mouseEntered()
        try await Task.sleep(for: .milliseconds(200))
        d.userInteracted()
        d.mouseLeft()
        try await Task.sleep(for: .milliseconds(550))
        precondition(d.state == .petit)

        // Pinned (held): stays open; unpinned with the pointer away: folds.
        var pinned = true
        let e = jarvis()
        e.isHeldOpen = { pinned }
        e.click()
        e.mouseEntered(); e.mouseLeft()
        try await Task.sleep(for: .milliseconds(550))
        precondition(e.state == .home)
        pinned = false
        e.holdChanged()
        try await Task.sleep(for: .milliseconds(550))
        precondition(e.state == .petit)

        // An alert opened the island: untouched, it waits for the normal delay…
        let f = jarvis()
        f.openedExternally(autoClose: true)
        try await Task.sleep(for: .milliseconds(550))
        precondition(f.state == .home)
        // …and once the pointer visited it, leaving folds it quickly.
        f.mouseEntered(); f.mouseLeft()
        try await Task.sleep(for: .milliseconds(550))
        precondition(f.state == .petit)

        // A collapse while the open is pending cancels it.
        let g = jarvis()
        g.mouseEntered()
        g.collapse()
        g.cancelTimers()
        try await Task.sleep(for: .milliseconds(200))
        precondition(g.state == .hidden)

        print("Jarvis island hover: 7 cases passed")
    }
}
