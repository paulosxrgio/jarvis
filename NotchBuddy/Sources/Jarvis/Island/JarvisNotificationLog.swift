#if !APPSTORE
import Combine
import Foundation

// FORK: Jarvis — the log behind the island's Notificações section and its unread dot.
//
// Fed by what the agents' hooks already report (AppState): a session that finishes, fails or
// asks a question, and every permission request. Kept on this Mac only, in
// ~/Library/Application Support/Jarvis/notifications.json (200 entries at most).
@MainActor
final class JarvisNotificationLog: ObservableObject {
    static let shared = JarvisNotificationLog()

    @Published private(set) var entries: [JarvisNotificationEntry] = []
    @Published private(set) var unread = 0

    private var lastStates: [String: String] = [:]
    private var lastApprovalID: UUID?
    private var cancellables = Set<AnyCancellable>()
    private var started = false
    private var saveWork: DispatchWorkItem?

    nonisolated private static var fileURL: URL { Brand.supportDirectory.appendingPathComponent("notifications.json") }

    private init() {}

    func start() {
        guard !started else { return }
        started = true
        load()
        let state = AppState.shared
        state.$tasks
            .receive(on: RunLoop.main)
            .sink { [weak self] tasks in self?.observe(tasks) }
            .store(in: &cancellables)
        state.$pendingApproval
            .receive(on: RunLoop.main)
            .sink { [weak self] approval in self?.observe(approval) }
            .store(in: &cancellables)
    }

    private func observe(_ tasks: [AgentTask]) {
        let current = tasks.filter { !$0.isIntegration }.map { t in
            JarvisObservedSession(
                id: t.id, pillId: t.pill, state: t.state.rawValue,
                project: t.sessionCwd.map { URL(fileURLWithPath: $0).lastPathComponent } ?? t.name,
                detail: t.finalLine ?? t.steps.last ?? t.name)
        }
        let new = JarvisNotificationRules.events(previous: lastStates, current: current, now: Date())
        lastStates = Dictionary(current.map { ($0.id, $0.state) }, uniquingKeysWith: { _, b in b })
        if !new.isEmpty { add(new) }
    }

    private func observe(_ approval: ApprovalInfo?) {
        guard let approval, !approval.isPretend, approval.id != lastApprovalID else { return }
        lastApprovalID = approval.id
        let detail = approval.command.isEmpty ? approval.tool : "\(approval.tool): \(approval.command)"
        add([JarvisNotificationEntry(kind: .approval, pillId: approval.pillId,
                                     project: approval.projectName.isEmpty ? JarvisBrand.forPill(approval.pillId).name : approval.projectName,
                                     detail: String(detail.prefix(300)), date: Date())])
    }

    private func add(_ new: [JarvisNotificationEntry]) {
        entries = JarvisNotificationRules.appending(new, to: entries)
        if JarvisIslandModel.shared.section == .notifications && AppState.shared.mode == .expanded {
            markAllRead()
        } else {
            unread = JarvisNotificationRules.unreadCount(entries)
        }
        scheduleSave()
    }

    func markAllRead() {
        guard unread > 0 else { return }
        for i in entries.indices { entries[i].read = true }
        unread = 0
        scheduleSave()
    }

    func clear() {
        entries = []
        unread = 0
        scheduleSave()
    }

    // MARK: Persistence

    private func load() {
        guard let data = try? Data(contentsOf: Self.fileURL),
              let saved = try? JSONDecoder().decode([JarvisNotificationEntry].self, from: data) else { return }
        entries = Array(saved.prefix(JarvisNotificationRules.capacity))
        unread = JarvisNotificationRules.unreadCount(entries)
    }

    /// Written a second after the last change, off the main thread.
    private func scheduleSave() {
        saveWork?.cancel()
        let snapshot = entries
        let item = DispatchWorkItem {
            let url = JarvisNotificationLog.fileURL
            try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            if let data = try? JSONEncoder().encode(snapshot) {
                try? data.write(to: url, options: [.atomic])
            }
        }
        saveWork = item
        DispatchQueue.global(qos: .utility).asyncAfter(deadline: .now() + 1, execute: item)
    }
}
#endif
