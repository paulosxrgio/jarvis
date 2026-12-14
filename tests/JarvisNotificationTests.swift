import Foundation

// FORK (Jarvis): the notification log's rules.
@main
enum JarvisNotificationTests {
    static func s(_ id: String, _ state: String, project: String = "app") -> JarvisObservedSession {
        JarvisObservedSession(id: id, pillId: "integration_claude", state: state, project: project, detail: "linha")
    }

    static func main() {
        let now = Date()
        // A session that finishes gives one entry; one that keeps working gives none.
        var e = JarvisNotificationRules.events(previous: ["a": "working", "b": "working"],
                                               current: [s("a", "finished"), s("b", "working")], now: now)
        precondition(e.count == 1 && e[0].kind == .finished)

        // Errors and questions count; approvals come from the approval itself.
        e = JarvisNotificationRules.events(previous: ["a": "working", "b": "working", "c": "working"],
                                           current: [s("a", "error"), s("b", "question"), s("c", "approval")], now: now)
        precondition(e.map(\.kind) == [.error, .question])

        // At launch (no previous state) nothing is announced.
        precondition(JarvisNotificationRules.events(previous: [:], current: [s("a", "finished")], now: now).isEmpty)

        // The same state again is not a new event.
        precondition(JarvisNotificationRules.events(previous: ["a": "finished"], current: [s("a", "finished")], now: now).isEmpty)

        // Newest first, capped.
        var log: [JarvisNotificationEntry] = []
        for i in 0..<250 {
            log = JarvisNotificationRules.appending(
                [JarvisNotificationEntry(kind: .finished, pillId: "p", project: "x", detail: "\(i)", date: now.addingTimeInterval(Double(i)))], to: log)
        }
        precondition(log.count == JarvisNotificationRules.capacity && log.first?.detail == "249")
        precondition(JarvisNotificationRules.unreadCount(log) == 200)

        // Grouped by project in order of the newest entry.
        let g = JarvisNotificationRules.groupedByProject([
            JarvisNotificationEntry(kind: .finished, pillId: "p", project: "b", detail: "", date: now),
            JarvisNotificationEntry(kind: .error, pillId: "p", project: "a", detail: "", date: now),
            JarvisNotificationEntry(kind: .finished, pillId: "p", project: "b", detail: "", date: now),
        ])
        precondition(g.map(\.project) == ["b", "a"] && g[0].entries.count == 2)

        print("Jarvis notifications: 6 cases passed")
    }
}
