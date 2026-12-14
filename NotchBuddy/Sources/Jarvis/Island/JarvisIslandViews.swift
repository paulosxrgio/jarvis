#if !APPSTORE
import AppKit
import SwiftUI

// FORK: Jarvis — the island's views (compact strip, header, sections, approval card).
// Wired into Coucou's IslandRootView / IslandViewContent by small `#if JARVIS` hooks.

// MARK: - Agents

struct JarvisAgentRow: View {
    let session: JarvisSession
    @State var hovered = false

    var body: some View {
        Button { JarvisIslandModel.shared.open(session) } label: {
            HStack(spacing: JarvisSpacing.s) {
                AgentIcon(agent: session.agent, host: session.host, size: JarvisIconSize.row)
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: JarvisSpacing.xs) {
                        Text(verbatim: session.agent.name).font(JarvisFont.bodyEmphasized).foregroundStyle(JarvisIslandColor.textPrimary)
                        Text(verbatim: session.project).font(JarvisFont.caption).foregroundStyle(JarvisIslandColor.textSecondary)
                        if session.sessionCount > 1 {
                            Text(String(format: String(localized: "jarvis.agents.sessions %lld"), session.sessionCount))
                                .font(JarvisFont.micro).foregroundStyle(JarvisIslandColor.textTertiary)
                        }
                    }
                    .lineLimit(1)
                    if let step = session.step {
                        Text(verbatim: step).font(JarvisFont.caption).foregroundStyle(JarvisIslandColor.textTertiary).lineLimit(1)
                    }
                }
                Spacer(minLength: JarvisSpacing.s)
                if let since = session.activeSince, session.status.isActive {
                    TimelineView(.periodic(from: .now, by: 10)) { context in
                        Text(verbatim: JarvisFormat.elapsed(since: since, now: context.date))
                            .font(JarvisFont.time).foregroundStyle(JarvisIslandColor.textTertiary)
                    }
                }
                JarvisStatusLabel(status: session.status)
                Image(systemName: "chevron.right").font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(JarvisIslandColor.textTertiary).opacity(hovered ? 1 : 0)
            }
            .padding(.horizontal, JarvisSpacing.s)
            .frame(height: 30)
            .background(RoundedRectangle(cornerRadius: JarvisRadius.control, style: .continuous)
                .fill(hovered ? JarvisIslandColor.surfaceHover : Color.clear))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(String(localized: "jarvis.agents.open-help"))
        .onHover { h in withAnimation(JarvisMotion.hover) { hovered = h } }
    }
}

struct JarvisOpenAppRow: View {
    let app: JarvisOpenApp

    var body: some View {
        Button { JarvisIslandModel.shared.activate(app) } label: {
            HStack(spacing: JarvisSpacing.s) {
                BrandIcon(brand: app.brand, size: JarvisIconSize.row)
                Text(verbatim: app.brand.name).font(JarvisFont.bodyEmphasized).foregroundStyle(JarvisIslandColor.textPrimary)
                Spacer(minLength: JarvisSpacing.s)
                JarvisStatusLabel(status: .appOpen)
            }
            .padding(.horizontal, JarvisSpacing.s)
            .frame(height: 28)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Plan limits, only when the app has real figures for them.
struct JarvisPlanUsageColumn: View {
    @ObservedObject var state: AppState

    var body: some View {
        let claude = state.claudePlanUsage
        let codex = state.codexPlanUsage
        if claude?.fiveHour != nil || claude?.sevenDay != nil || codex?.fiveHour != nil || codex?.sevenDay != nil {
            VStack(alignment: .leading, spacing: JarvisSpacing.s) {
                JarvisSectionLabel(text: String(localized: "jarvis.agents.limits"))
                if let w = claude?.fiveHour { JarvisUsageBar(title: String(localized: "jarvis.agents.claude-5h"), percent: w.usedPct) }
                if let w = claude?.sevenDay { JarvisUsageBar(title: String(localized: "jarvis.agents.claude-week"), percent: w.usedPct) }
                if let w = codex?.sevenDay ?? codex?.fiveHour { JarvisUsageBar(title: "Codex", percent: w.usedPct) }
            }
            .frame(width: 150)
        }
    }
}

struct JarvisAgentsPanel: View {
    @ObservedObject var state: AppState
    @ObservedObject var model = JarvisIslandModel.shared

    var body: some View {
        HStack(alignment: .top, spacing: JarvisSpacing.m) {
            JarvisCard(padding: JarvisSpacing.xs) {
                let sessions = model.sortedSessions
                if sessions.isEmpty && model.openApps.isEmpty {
                    JarvisEmptyState(symbol: "sparkles", text: String(localized: "jarvis.agents.empty"))
                } else {
                    ScrollView(.vertical) {
                        VStack(spacing: 0) {
                            ForEach(sessions) { JarvisAgentRow(session: $0) }
                            ForEach(model.openApps) { JarvisOpenAppRow(app: $0) }
                        }
                    }
                    .scrollIndicators(.never)
                }
            }
            JarvisPlanUsageColumn(state: state)
        }
    }
}

// MARK: - Notifications

struct JarvisNotificationRow: View {
    let entry: JarvisNotificationEntry

    private var symbol: String {
        switch entry.kind {
        case .finished: return "checkmark.circle.fill"
        case .error:    return "exclamationmark.triangle.fill"
        case .approval: return "shield.lefthalf.filled"
        case .question: return "questionmark.bubble"
        }
    }
    private var color: Color {
        switch entry.kind {
        case .finished: return JarvisStatusColor.done
        case .error:    return JarvisStatusColor.error
        case .approval, .question: return JarvisStatusColor.waiting
        }
    }

    var body: some View {
        HStack(spacing: JarvisSpacing.s) {
            BrandIcon(brand: JarvisBrand.forPill(entry.pillId), size: 18)
            Image(systemName: symbol).font(.system(size: 10, weight: .semibold)).foregroundStyle(color)
            Text(verbatim: entry.detail).font(JarvisFont.caption)
                .foregroundStyle(entry.read ? JarvisIslandColor.textSecondary : JarvisIslandColor.textPrimary)
                .lineLimit(1)
            Spacer(minLength: JarvisSpacing.s)
            Text(verbatim: JarvisFormat.relative(entry.date)).font(JarvisFont.time).foregroundStyle(JarvisIslandColor.textTertiary)
        }
        .frame(height: 22)
        .padding(.horizontal, JarvisSpacing.s)
    }
}

struct JarvisNotificationsPanel: View {
    @ObservedObject var log = JarvisNotificationLog.shared

    var body: some View {
        JarvisCard(padding: JarvisSpacing.xs) {
            if log.entries.isEmpty {
                JarvisEmptyState(symbol: "bell", text: String(localized: "jarvis.notifications.empty"))
            } else {
                ScrollView(.vertical) {
                    LazyVStack(alignment: .leading, spacing: 0) {
                        ForEach(JarvisNotificationRules.groupedByProject(log.entries)) { group in
                            Text(verbatim: group.project)
                                .font(JarvisFont.micro).foregroundStyle(JarvisIslandColor.textTertiary)
                                .padding(.horizontal, JarvisSpacing.s).padding(.top, JarvisSpacing.xs)
                            ForEach(group.entries.prefix(20)) { JarvisNotificationRow(entry: $0) }
                        }
                    }
                }
                .scrollIndicators(.never)
            }
        }
        .contextMenu {
            Button(String(localized: "jarvis.notifications.clear")) { log.clear() }
        }
    }
}

// MARK: - Overview

struct JarvisOverviewSection: View {
    @ObservedObject var state: AppState
    @ObservedObject var model = JarvisIslandModel.shared
    @ObservedObject var spotify = SpotifyController.shared
    @ObservedObject var music = MusicController.shared
    @ObservedObject var log = JarvisNotificationLog.shared

    var body: some View {
        HStack(spacing: JarvisSpacing.m) {
            if let now = JarvisNowPlaying.current(spotify: spotify, music: music) {
                JarvisMusicMini(nowPlaying: now)
                    .frame(width: 236)
                    .onTapGesture(count: 2) { model.section = .music }
            }
            JarvisCard(padding: JarvisSpacing.xs) {
                let sessions = model.sortedSessions
                if sessions.isEmpty {
                    if let last = log.entries.first {
                        VStack(alignment: .leading, spacing: JarvisSpacing.xs) {
                            JarvisSectionLabel(text: String(localized: "jarvis.overview.latest"))
                                .padding(.horizontal, JarvisSpacing.s).padding(.top, JarvisSpacing.xs)
                            JarvisNotificationRow(entry: last)
                        }
                    } else {
                        JarvisEmptyState(symbol: "checkmark.circle", text: String(localized: "jarvis.overview.quiet"))
                    }
                } else {
                    VStack(spacing: 0) {
                        ForEach(sessions.prefix(3)) { JarvisAgentRow(session: $0) }
                        if sessions.count > 3 {
                            Button { model.section = .agents } label: {
                                Text(String(format: String(localized: "jarvis.overview.more %lld"), sessions.count - 3))
                                    .font(JarvisFont.caption).foregroundStyle(JarvisIslandColor.textSecondary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }
}

/// The open island's home (Coucou's `.overview`): one of the four sections.
struct JarvisOverviewPanel: View {
    @ObservedObject var state: AppState
    @ObservedObject var model = JarvisIslandModel.shared
    @Environment(\.accessibilityReduceMotion) var reduceMotion

    var body: some View {
        Group {
            switch model.section {
            case .overview:      JarvisOverviewSection(state: state)
            case .music:         JarvisMusicPanel()
            case .agents:        JarvisAgentsPanel(state: state)
            case .notifications: JarvisNotificationsPanel()
            }
        }
        .padding(.horizontal, JarvisSpacing.xs)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .transition(.opacity)
        .animation(JarvisMotion.standard(reduceMotion: reduceMotion), value: model.section)
    }
}

// MARK: - Header

struct JarvisSectionTab: View {
    let section: JarvisIslandSection
    let selected: Bool
    var badge: Int = 0
    let action: () -> Void
    @State var hovered = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: JarvisSpacing.xs) {
                Image(systemName: section.symbol).font(.system(size: 12, weight: .medium))
                if selected {
                    Text(section.title).font(JarvisFont.caption.weight(.medium)).lineLimit(1).fixedSize()
                }
            }
            .foregroundStyle(selected || hovered ? JarvisIslandColor.textPrimary : JarvisIslandColor.textSecondary)
            .padding(.horizontal, selected ? JarvisSpacing.s + 2 : JarvisSpacing.s)
            .frame(height: 24)
            .background(Capsule().fill(selected ? JarvisIslandColor.surfaceSelected : hovered ? JarvisIslandColor.surfaceHover : .clear))
            .overlay(alignment: .topTrailing) {
                if badge > 0 && !selected {
                    Circle().fill(JarvisStatusColor.waiting).frame(width: 6, height: 6).offset(x: -3, y: 3)
                }
            }
            .contentShape(Capsule())
        }
        .buttonStyle(JarvisPressStyle())
        .help(section.title)
        .onHover { h in withAnimation(JarvisMotion.hover) { hovered = h } }
    }
}

/// Coucou's IslandHeader, the Jarvis way: the four sections on the left, the chat and a new
/// session next to them, then pin, settings and close on the right.
struct JarvisIslandHeader: View {
    @ObservedObject var state: AppState
    @ObservedObject var model = JarvisIslandModel.shared
    @ObservedObject var log = JarvisNotificationLog.shared
    @Environment(\.accessibilityReduceMotion) var reduceMotion

    private var heldOpen: Bool { state.pendingApproval != nil || state.voiceMailDraft != nil }

    var body: some View {
        HStack(spacing: JarvisSpacing.xs) {
            HStack(spacing: JarvisSpacing.xxs) {
                ForEach(JarvisIslandSection.allCases) { section in
                    JarvisSectionTab(section: section,
                                     selected: state.view == .overview && model.section == section,
                                     badge: section == .notifications ? log.unread : 0) {
                        withAnimation(JarvisMotion.standard(reduceMotion: reduceMotion)) {
                            model.section = section
                            state.view = .overview
                        }
                    }
                }
            }
            Rectangle().fill(JarvisIslandColor.separator).frame(width: 1, height: 14).padding(.horizontal, JarvisSpacing.xs)
            JarvisIconButton(symbol: "bubble.left", help: String(localized: "jarvis.header.chat"), isOn: state.view == .prompt) {
                if state.promptContext == nil {
                    state.promptContext = WindowContextCapture.captureActive(from: state.lastExternalApp)
                }
                withAnimation(JarvisMotion.standard(reduceMotion: reduceMotion)) { state.view = .prompt }
            }
            JarvisIconButton(symbol: "terminal", help: String(localized: "jarvis.header.new-session"), isOn: state.view == .launch) {
                withAnimation(JarvisMotion.standard(reduceMotion: reduceMotion)) { state.view = .launch }
            }

            Spacer(minLength: JarvisSpacing.s)

            if let status = model.overallStatus, status.isActive {
                JarvisStatusLabel(status: status).padding(.trailing, JarvisSpacing.xs)
            }
            JarvisIconButton(symbol: state.isPinned ? "pin.fill" : "pin",
                             help: state.isPinned ? String(localized: "jarvis.header.unpin") : String(localized: "jarvis.header.pin"),
                             isOn: state.isPinned) {
                NotificationCenter.default.post(name: .jarvisTogglePin, object: nil)
            }
            JarvisIconButton(symbol: "gearshape", help: String(localized: "jarvis.header.settings")) {
                NotificationCenter.default.post(name: .openFullSettings, object: nil)
            }
            if !heldOpen {
                JarvisIconButton(symbol: "xmark", help: String(localized: "Close")) {
                    NotificationCenter.default.post(name: .islandCollapse, object: nil)
                }
            }
        }
        .padding(.horizontal, JarvisSpacing.m)
        .frame(maxHeight: .infinity)
    }
}

// MARK: - Approval

/// The permission card: who asks (official logo), for which project, what exactly, and
/// Permitir / Negar. Decisions go through Coucou's HookServer for the request on screen only.
/// Nothing is ever approved without a click.
struct JarvisApprovalCard: View {
    @ObservedObject var state: AppState

    var body: some View {
        let approval = state.pendingApproval
        let shownId = approval?.id
        let pill = PillCatalog.basePillId(approval?.pillId ?? "")
        let agent = JarvisBrand.forPill(pill)
        let isPlan = approval?.tool == "ExitPlanMode"
        let detail: String = {
            guard let approval else { return "…" }
            return approval.command.isEmpty ? approval.tool : approval.command
        }()
        VStack(alignment: .leading, spacing: JarvisSpacing.s) {
            HStack(spacing: JarvisSpacing.s) {
                Image(systemName: "shield.lefthalf.filled").font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(JarvisStatusColor.waiting)
                Text(verbatim: agent.name).font(JarvisFont.title).foregroundStyle(JarvisIslandColor.textPrimary)
                if let project = approval?.projectName, !project.isEmpty {
                    Text(verbatim: project).font(JarvisFont.caption).foregroundStyle(JarvisIslandColor.textSecondary)
                }
                Text(isPlan ? String(localized: "jarvis.approval.plan") : String(localized: "jarvis.approval.asks"))
                    .font(JarvisFont.caption).foregroundStyle(JarvisIslandColor.textSecondary)
                Spacer(minLength: JarvisSpacing.s)
                if let count = approval?.queueCount, count > 1 {
                    Text(String(format: String(localized: "jarvis.approval.pending %lld"), count))
                        .font(JarvisFont.caption.weight(.medium)).foregroundStyle(JarvisStatusColor.waiting)
                }
            }
            HStack(alignment: .top, spacing: JarvisSpacing.s) {
                if let tool = approval?.tool, !isPlan {
                    Text(verbatim: tool).font(JarvisFont.micro).foregroundStyle(JarvisIslandColor.textSecondary)
                        .padding(.horizontal, 6).frame(height: 18)
                        .background(Capsule().fill(JarvisIslandColor.surfaceHover))
                }
                Text(verbatim: detail)
                    .font(JarvisFont.code).foregroundStyle(JarvisIslandColor.textPrimary)
                    .lineLimit(2).truncationMode(.middle)
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(JarvisSpacing.s)
            .background(RoundedRectangle(cornerRadius: JarvisRadius.control, style: .continuous).fill(Color.white.opacity(0.05)))
            HStack(spacing: JarvisSpacing.s) {
                if isPlan {
                    JarvisActionButton(title: String(localized: "jarvis.approval.change-plan")) {
                        HookServer.shared.sendApprovalDecision("plan_change", for: shownId)
                    }
                    JarvisActionButton(title: String(localized: "jarvis.approval.manual")) {
                        HookServer.shared.sendApprovalDecision("plan_default", for: shownId)
                    }
                    JarvisActionButton(title: String(localized: "jarvis.approval.auto"), role: .primary) {
                        HookServer.shared.sendApprovalDecision("plan_auto", for: shownId)
                    }
                } else {
                    JarvisActionButton(title: String(localized: "jarvis.approval.deny"), symbol: "xmark", role: .destructive) {
                        HookServer.shared.sendApprovalDecision("deny", for: shownId)
                    }
                    if pill == "agent_antigravity" {
                        JarvisActionButton(title: String(localized: "jarvis.approval.terminal")) {
                            HookServer.shared.sendApprovalDecision("ask", for: shownId)
                        }
                    } else if pill != "agent_codex" && pill != "agent_copilot" && pill != "agent_muse" {
                        // Codex, Copilot CLI and Muse Code have no "always" rule.
                        JarvisActionButton(title: String(localized: "jarvis.approval.always")) {
                            HookServer.shared.sendApprovalDecision("always", for: shownId)
                        }
                    }
                    Spacer(minLength: 0)
                    JarvisActionButton(title: String(localized: "jarvis.approval.allow"), symbol: "checkmark", role: .primary) {
                        HookServer.shared.sendApprovalDecision("allow", for: shownId)
                    }
                }
            }
        }
        .padding(.leading, 104)   // the requesting agent's icon stands where the mascot was
        .padding(.trailing, JarvisSpacing.l)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}

// MARK: - Compact island

/// What the compact island shows (Ajustes → Dynamic Island → Ilha compacta).
enum JarvisCompactKey {
    static let agents = "jarvis.compact.agents"
    static let activity = "jarvis.compact.activity"
    static let music = "jarvis.compact.music"
    static let approvals = "jarvis.compact.approvals"
    static let notifications = "jarvis.compact.notifications"
}

/// The resting island: agents on the left, indicators on the right, nothing that moves.
struct JarvisCompactStrip: View {
    @ObservedObject var state: AppState
    let width: CGFloat
    let height: CGFloat
    @ObservedObject var model = JarvisIslandModel.shared
    @ObservedObject var spotify = SpotifyController.shared
    @ObservedObject var music = MusicController.shared
    @ObservedObject var log = JarvisNotificationLog.shared
    @AppStorage(JarvisCompactKey.agents) var showAgents = true
    @AppStorage(JarvisCompactKey.activity) var showActivity = true
    @AppStorage(JarvisCompactKey.music) var showMusic = true
    @AppStorage(JarvisCompactKey.approvals) var showApprovals = true
    @AppStorage(JarvisCompactKey.notifications) var showNotifications = true

    var body: some View {
        let icon = min(JarvisIconSize.compact + 2, max(10, height - 12))
        let agents = model.compactAgents
        let now = JarvisNowPlaying.current(spotify: spotify, music: music)
        let approvals = state.pendingApproval?.queueCount ?? 0
        HStack(spacing: 0) {
            // Left ear: who is working.
            HStack(spacing: JarvisSpacing.xs) {
                if showAgents && !agents.isEmpty {
                    AgentIconStack(brands: agents, size: icon)
                }
                if showActivity, let status = model.overallStatus, status != .idle {
                    JarvisStatusDot(status: status, size: 6)
                }
            }
            .frame(width: 80, alignment: .leading)
            .padding(.leading, JarvisSpacing.m)

            // Middle: over a physical notch, nothing; on a plain screen, one short line.
            Group {
                if !state.hasNotch, let line = middleLine(now: now) {
                    Text(verbatim: line).font(JarvisFont.micro).foregroundStyle(JarvisIslandColor.textSecondary).lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity)

            // Right ear: what waits for you.
            HStack(spacing: JarvisSpacing.s) {
                if showMusic, let now {
                    JarvisEqualizerStatic(playing: now.isPlaying)
                }
                if showNotifications && log.unread > 0 {
                    Image(systemName: "bell.fill").font(.system(size: icon * 0.7))
                        .foregroundStyle(JarvisIslandColor.textSecondary)
                        .overlay(alignment: .topTrailing) {
                            Circle().fill(JarvisStatusColor.waiting).frame(width: 5, height: 5).offset(x: 2, y: -1)
                        }
                }
                // Always shown while an approval waits, whatever the settings: never missed.
                if approvals > 0 || state.pendingApproval != nil || (showApprovals && state.pendingQuestion != nil) {
                    HStack(spacing: 2) {
                        Image(systemName: "shield.lefthalf.filled").font(.system(size: icon * 0.72, weight: .semibold))
                        if approvals > 1 { Text(verbatim: "\(approvals)").font(JarvisFont.micro) }
                    }
                    .foregroundStyle(JarvisStatusColor.waiting)
                }
            }
            .frame(width: 80, alignment: .trailing)
            .padding(.trailing, JarvisSpacing.m)
        }
        .frame(width: width, height: height)
        .accessibilityElement(children: .combine)
    }

    private func middleLine(now: JarvisNowPlaying?) -> String? {
        if state.pendingApproval != nil { return String(localized: "jarvis.status.waiting-approval") }
        if let s = model.activeSessions.first { return s.project }
        if let now, now.isPlaying { return now.title }
        return nil
    }
}

/// The compact island's music mark: three still bars, green while playing.
struct JarvisEqualizerStatic: View {
    let playing: Bool
    var body: some View {
        HStack(alignment: .bottom, spacing: 1.5) {
            ForEach([5.0, 9.0, 6.0], id: \.self) { h in
                Capsule().fill(playing ? JarvisStatusColor.music : JarvisIslandColor.textTertiary)
                    .frame(width: 2, height: playing ? h : 3)
            }
        }
        .frame(width: 10, height: 10, alignment: .bottom)
        .accessibilityLabel(Text(String(localized: "jarvis.section.music")))
    }
}

// MARK: - Mascot stand-in

/// Where Coucou draws Mochi in the open island's other views (approval, question, finished…),
/// Jarvis shows the official icon of the agent in focus.
struct JarvisAgentStandIn: View {
    @ObservedObject var state: AppState
    let islandW: CGFloat
    let islandH: CGFloat

    var body: some View {
        let (cx, cy, diameter, opacity) = botPosition(mode: state.mode, view: state.view, islandW: islandW, islandH: islandH,
                                                      uploadProgress: state.uploadProgress, hasNotch: state.hasNotch)
        let pill = state.pendingApproval?.pillId ?? state.focusTask?.pill ?? state.mainPillId
        let shows = state.mode == .expanded && state.view != .overview && state.view != .greeting
            && state.view != .uploading && diameter > 20
        if shows {
            let task = state.focusTask
            AgentIcon(agent: JarvisBrand.forPill(pill),
                      host: JarvisBrand.host(bundleID: task?.hostApp ?? task?.sessionBundleId, pillId: pill),
                      size: min(JarvisIconSize.standIn, diameter * 0.8))
                .opacity(opacity)
                .position(x: cx, y: cy)
                .transition(.opacity)
                .allowsHitTesting(false)
        }
    }
}
// MARK: - Corner tile

/// The island in a screen corner (IslandPlacement), resting: who works, or what waits.
/// Replaces Coucou's corner Mochi; nothing animates.
struct JarvisCornerTile: View {
    @ObservedObject var state: AppState
    @ObservedObject var model = JarvisIslandModel.shared
    @ObservedObject var log = JarvisNotificationLog.shared

    var body: some View {
        let tile = IslandPlacement.tile
        Group {
            if state.mode != .expanded {
                ZStack {
                    if state.pendingApproval != nil {
                        Image(systemName: "shield.lefthalf.filled")
                            .font(.system(size: tile * 0.34, weight: .semibold))
                            .foregroundStyle(JarvisStatusColor.waiting)
                    } else if !model.compactAgents.isEmpty {
                        AgentIconStack(brands: model.compactAgents, size: tile * 0.42, maxVisible: 2)
                    } else {
                        Capsule().fill(JarvisIslandColor.textTertiary).frame(width: tile * 0.36, height: tile * 0.12)
                    }
                }
                .frame(width: tile, height: tile)
                .overlay(alignment: .topTrailing) {
                    if log.unread > 0 {
                        Circle().fill(JarvisStatusColor.waiting).frame(width: 6, height: 6).padding(tile * 0.16)
                    }
                }
                .transition(.opacity)
            }
        }
        .allowsHitTesting(false)
    }
}
#endif
