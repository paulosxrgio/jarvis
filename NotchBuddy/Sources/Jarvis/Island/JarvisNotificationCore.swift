import Foundation

// FORK: Jarvis — the notification log's rules, Foundation only (tests/JarvisNotificationTests).

/// One thing worth telling the user about, kept in the island's Notificações section.
struct JarvisNotificationEntry: Codable, Equatable, Identifiable, Sendable {
    enum Kind: String, Codable, Sendable {
        case finished, error, approval, question
    }
    var id: UUID = UUID()
    let kind: Kind
    /// Pill of the session (brand and grouping by agent).
    let pillId: String
    /// Project folder or session name (grouping by project).
    let project: String
    /// One line: the agent's last message, the tool asking for permission…
    let detail: String
    let date: Date
    var read: Bool = false
}

/// A session as the rules see it: id, pill, state name, project, last line.
struct JarvisObservedSession: Equatable, Sendable {
    let id: String
    let pillId: String
    /// BotState raw value ("working", "finished", "error", "approval", "question"…).
    let state: String
    let project: String
    let detail: String
}

/// Notifications of one project.
struct JarvisNotificationGroup: Identifiable, Equatable, Sendable {
    let project: String
    let entries: [JarvisNotificationEntry]
    var id: String { project }
}

enum JarvisNotificationRules {
    static let capacity = 200

    /// Entries for the sessions that just entered a state worth a notification.
    /// `previous` maps session id → its last state; a session seen for the first time in a
    /// final state (the app just launched) gives nothing.
    static func events(previous: [String: String], current: [JarvisObservedSession], now: Date) -> [JarvisNotificationEntry] {
        current.compactMap { s in
            guard let before = previous[s.id], before != s.state else { return nil }
            let kind: JarvisNotificationEntry.Kind
            switch s.state {
            case "finished": kind = .finished
            case "error":    kind = .error
            case "question": kind = .question
            // Approvals are logged from the approval itself (tool and command), not from here.
            default:         return nil
            }
            return JarvisNotificationEntry(kind: kind, pillId: s.pillId, project: s.project, detail: s.detail, date: now)
        }
    }

    /// Newest first, at most `capacity`.
    static func appending(_ new: [JarvisNotificationEntry], to log: [JarvisNotificationEntry]) -> [JarvisNotificationEntry] {
        Array((new.sorted { $0.date > $1.date } + log).prefix(capacity))
    }

    static func unreadCount(_ log: [JarvisNotificationEntry]) -> Int { log.lazy.filter { !$0.read }.count }

    /// Grouped by project (then newest first), for the Notificações section.
    static func groupedByProject(_ log: [JarvisNotificationEntry]) -> [JarvisNotificationGroup] {
        var order: [String] = []
        var groups: [String: [JarvisNotificationEntry]] = [:]
        for e in log {
            if groups[e.project] == nil { order.append(e.project) }
            groups[e.project, default: []].append(e)
        }
        return order.map { JarvisNotificationGroup(project: $0, entries: groups[$0] ?? []) }
    }
}
