#if !APPSTORE
import AppKit
import Combine
import SwiftUI

// FORK: Jarvis — what the island shows, derived from what the app really knows.
//
// Sessions come from AppState.tasks (filled by the agents' hooks). Nothing is polled: the
// model follows AppState through Combine and the running apps through NSWorkspace
// notifications. Statuses are never invented: an app that is open with no session is
// "Aberto", and no percentage is shown when the agent did not send one.

enum JarvisIslandSection: String, CaseIterable, Identifiable, Sendable {
    case overview, music, agents, notifications
    var id: String { rawValue }

    var title: String {
        switch self {
        case .overview:      return String(localized: "jarvis.section.overview")
        case .music:         return String(localized: "jarvis.section.music")
        case .agents:        return String(localized: "jarvis.section.agents")
        case .notifications: return String(localized: "jarvis.section.notifications")
        }
    }

    var symbol: String {
        switch self {
        case .overview:      return "square.grid.2x2"
        case .music:         return "music.note"
        case .agents:        return "sparkles"
        case .notifications: return "bell"
        }
    }
}

/// One agent session as the island shows it.
struct JarvisSession: Identifiable, Equatable {
    let id: String
    let pillId: String
    let agent: JarvisBrand
    let host: JarvisBrand?
    let project: String
    let title: String
    let step: String?
    let status: JarvisAgentStatus
    /// When the session last became active (nil while idle).
    let activeSince: Date?
    /// Sessions sharing the pill (≥ 1).
    let sessionCount: Int
    let bundleID: String?
}

/// An app that is open on the Mac without a session behind it (ChatGPT, Claude, Codex).
struct JarvisOpenApp: Identifiable, Equatable {
    let brand: JarvisBrand
    var id: String { brand.id }
}

@MainActor
final class JarvisIslandModel: ObservableObject {
    static let shared = JarvisIslandModel()

    @Published var section: JarvisIslandSection = .overview {
        didSet { if section == .notifications { JarvisNotificationLog.shared.markAllRead() } }
    }
    @Published private(set) var sessions: [JarvisSession] = []
    @Published private(set) var openApps: [JarvisOpenApp] = []

    /// Apps whose being open is worth showing (never as "running").
    static let watchedApps: [JarvisBrand] = [.chatGPT, .claudeDesktop, .codex]

    private var activeSince: [String: Date] = [:]
    private var cancellables = Set<AnyCancellable>()
    private var workspaceObservers: [NSObjectProtocol] = []

    private init() {
        let state = AppState.shared
        state.$tasks
            .receive(on: RunLoop.main)
            .sink { [weak self] tasks in self?.rebuild(tasks) }
            .store(in: &cancellables)
        let nc = NSWorkspace.shared.notificationCenter
        for name in [NSWorkspace.didLaunchApplicationNotification, NSWorkspace.didTerminateApplicationNotification] {
            workspaceObservers.append(nc.addObserver(forName: name, object: nil, queue: .main) { _ in
                MainActor.assumeIsolated { JarvisIslandModel.shared.refreshOpenApps() }
            })
        }
        refreshOpenApps()
        JarvisNotificationLog.shared.start()
    }

    // MARK: Derived

    /// Sessions that need the user first, then the active ones, then the rest.
    var sortedSessions: [JarvisSession] {
        sessions.sorted { a, b in
            func rank(_ s: JarvisSession) -> Int { s.status.needsUser ? 0 : s.status.isActive ? 1 : s.status == .error ? 2 : 3 }
            return rank(a) == rank(b) ? (a.activeSince ?? .distantPast) > (b.activeSince ?? .distantPast) : rank(a) < rank(b)
        }
    }

    var activeSessions: [JarvisSession] { sortedSessions.filter { $0.status.isActive } }

    /// Agents to show in the compact island: the active ones, else the last ones seen.
    var compactAgents: [JarvisBrand] {
        let source = activeSessions.isEmpty ? sortedSessions : activeSessions
        var seen = Set<String>()
        return source.compactMap { seen.insert($0.agent.id).inserted ? $0.agent : nil }
    }

    var overallStatus: JarvisAgentStatus? {
        if AppState.shared.pendingApproval != nil { return .waitingApproval }
        if AppState.shared.pendingQuestion != nil { return .waitingAnswer }
        return sortedSessions.first?.status
    }

    // MARK: Building

    private func rebuild(_ tasks: [AgentTask]) {
        let now = Date()
        var next: [JarvisSession] = []
        for task in tasks where !task.isIntegration {
            let def = PillCatalog.definition(for: task.pill)
            guard def == nil || def?.category == .workspace || def?.category == .agent else { continue }
            let status = JarvisAgentStatus(task.state)
            if status.isActive {
                if activeSince[task.id] == nil { activeSince[task.id] = now }
            } else if status == .idle {
                activeSince[task.id] = nil
            }
            let project = task.sessionCwd.map { URL(fileURLWithPath: $0).lastPathComponent }
                .flatMap { $0.isEmpty ? nil : $0 } ?? task.name
            let step = task.steps.indices.contains(task.stepIndex) ? task.steps[task.stepIndex] : task.steps.last
            next.append(JarvisSession(
                id: task.id, pillId: task.pill,
                agent: JarvisBrand.forPill(task.pill),
                host: JarvisBrand.host(bundleID: task.hostApp ?? task.sessionBundleId, pillId: task.pill),
                project: project, title: task.name, step: step?.isEmpty == false ? step : nil,
                status: status, activeSince: activeSince[task.id],
                sessionCount: max(1, task.sessionLines.count), bundleID: task.sessionBundleId))
        }
        let ids = Set(next.map(\.id))
        activeSince = activeSince.filter { ids.contains($0.key) }
        if next != sessions { sessions = next }
        refreshOpenApps()
    }

    func refreshOpenApps() {
        let running = Set(NSWorkspace.shared.runningApplications.compactMap(\.bundleIdentifier))
        let withSession = Set(sessions.map(\.agent.id))
        let open = Self.watchedApps
            .filter { brand in brand.bundleIDs.contains { running.contains($0) } && !withSession.contains(brand.id) }
            .map(JarvisOpenApp.init(brand:))
        if open != openApps { openApps = open }
    }

    // MARK: Actions

    /// Brings the session's terminal or editor forward (Coucou's TerminalTarget logic).
    func open(_ session: JarvisSession) {
        TerminalTarget.activate(sessionBundleId: session.bundleID ?? session.host?.bundleIDs.first)
    }

    /// Opens an app that is running. Not NSRunningApplication.activate(): macOS ignores it
    /// from an app that is not active, and the island never is.
    func activate(_ app: JarvisOpenApp) {
        for id in app.brand.bundleIDs {
            if let url = NSRunningApplication.runningApplications(withBundleIdentifier: id).first?.bundleURL {
                NSWorkspace.shared.openApplication(at: url, configuration: .init(), completionHandler: nil)
                return
            }
        }
    }
}
#endif
