#if !APPSTORE
import AppKit
import SwiftUI

// FORK: Jarvis design system — reusable components (island and window).
// Everything uses JarvisTokens; nothing here animates on its own while nobody looks at it.

// MARK: - Agent status

/// What an agent is really doing, from what its hooks reported. Never guessed from an app
/// being open: an open app with no session is `.appOpen`, not `.running`.
enum JarvisAgentStatus: Equatable, Sendable {
    case appOpen, running, thinking, waitingApproval, waitingAnswer, finished, error, rateLimited, idle

    init(_ state: BotState) {
        switch state {
        case .working, .searching: self = .running
        case .thinking:            self = .thinking
        case .approval:            self = .waitingApproval
        case .question:            self = .waitingAnswer
        case .finished:            self = .finished
        case .error, .dizzy:       self = .error
        case .ratelimit:           self = .rateLimited
        case .idle, .sleeping:     self = .idle
        }
    }

    var label: String {
        switch self {
        case .appOpen:         return String(localized: "jarvis.status.app-open")
        case .running:         return String(localized: "jarvis.status.running")
        case .thinking:        return String(localized: "jarvis.status.thinking")
        case .waitingApproval: return String(localized: "jarvis.status.waiting-approval")
        case .waitingAnswer:   return String(localized: "jarvis.status.waiting-answer")
        case .finished:        return String(localized: "jarvis.status.finished")
        case .error:           return String(localized: "jarvis.status.error")
        case .rateLimited:     return String(localized: "jarvis.status.rate-limited")
        case .idle:            return String(localized: "jarvis.status.idle")
        }
    }

    var color: Color {
        switch self {
        case .running:                         return JarvisStatusColor.running
        case .thinking:                        return JarvisStatusColor.thinking
        case .waitingApproval, .waitingAnswer,
             .rateLimited:                     return JarvisStatusColor.waiting
        case .finished:                        return JarvisStatusColor.done
        case .error:                           return JarvisStatusColor.error
        case .appOpen, .idle:                  return JarvisStatusColor.idle
        }
    }

    var symbol: String {
        switch self {
        case .appOpen:         return "app"
        case .running:         return "circle.dotted"
        case .thinking:        return "ellipsis"
        case .waitingApproval: return "shield.lefthalf.filled"
        case .waitingAnswer:   return "questionmark.bubble"
        case .finished:        return "checkmark.circle.fill"
        case .error:           return "exclamationmark.triangle.fill"
        case .rateLimited:     return "hourglass"
        case .idle:            return "moon.zzz"
        }
    }

    /// Needs the user: shown first, in orange.
    var needsUser: Bool { self == .waitingApproval || self == .waitingAnswer }
    /// Something is happening right now.
    var isActive: Bool { self == .running || self == .thinking || needsUser }
}

/// A small status dot. Static: a soft ring marks activity instead of an endless pulse.
struct JarvisStatusDot: View {
    let status: JarvisAgentStatus
    var size: CGFloat = 7

    var body: some View {
        Circle()
            .fill(status.color)
            .frame(width: size, height: size)
            .overlay(
                Circle()
                    .stroke(status.color.opacity(status.isActive ? 0.35 : 0), lineWidth: 2)
                    .frame(width: size + 4, height: size + 4)
            )
            .accessibilityLabel(Text(status.label))
    }
}

/// A status as a small capsule: dot + label ("Executando").
struct JarvisStatusLabel: View {
    let status: JarvisAgentStatus

    var body: some View {
        HStack(spacing: JarvisSpacing.xs) {
            JarvisStatusDot(status: status, size: 6)
            Text(status.label)
                .font(JarvisFont.caption)
                .foregroundStyle(status.needsUser ? status.color : JarvisIslandColor.textSecondary)
                .lineLimit(1)
        }
    }
}

// MARK: - Buttons

/// An SF Symbol button for the island: 26 pt hit area, hover and pressed states, a tooltip.
struct JarvisIconButton: View {
    let symbol: String
    let help: String
    var isOn: Bool = false
    var tint: Color? = nil
    var size: CGFloat = 13
    let action: () -> Void
    @State var hovered = false

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: size, weight: .medium))
                .foregroundStyle(tint ?? (isOn || hovered ? JarvisIslandColor.textPrimary : JarvisIslandColor.textSecondary))
                .frame(width: 26, height: 26)
                .background(
                    Circle().fill(isOn ? JarvisIslandColor.surfaceSelected
                                  : hovered ? JarvisIslandColor.surfaceHover : Color.clear)
                )
                .contentShape(Circle())
        }
        .buttonStyle(JarvisPressStyle())
        .help(help)
        .accessibilityLabel(Text(help))
        .onHover { h in withAnimation(JarvisMotion.hover) { hovered = h } }
    }
}

/// Slight shrink while pressed, like system controls.
struct JarvisPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.92 : 1)
            .animation(JarvisMotion.quick, value: configuration.isPressed)
    }
}

/// A primary or secondary text button for cards (Permitir / Negar).
struct JarvisActionButton: View {
    enum Role { case primary, secondary, destructive }
    let title: String
    var symbol: String? = nil
    var role: Role = .secondary
    var shortcut: KeyEquivalent? = nil
    let action: () -> Void
    @State var hovered = false

    var body: some View {
        let fill: Color = {
            switch role {
            case .primary:     return Color.white.opacity(hovered ? 1 : 0.92)
            case .secondary:   return hovered ? JarvisIslandColor.surfaceSelected : JarvisIslandColor.surfaceHover
            case .destructive: return JarvisStatusColor.error.opacity(hovered ? 0.32 : 0.22)
            }
        }()
        let text: Color = role == .primary ? .black : (role == .destructive ? JarvisStatusColor.error : JarvisIslandColor.textPrimary)
        let button = Button(action: action) {
            HStack(spacing: JarvisSpacing.xs) {
                if let symbol { Image(systemName: symbol).font(.system(size: 11, weight: .semibold)) }
                Text(title).font(JarvisFont.bodyEmphasized)
            }
            .foregroundStyle(text)
            .padding(.horizontal, JarvisSpacing.m)
            .frame(height: 26)
            .background(Capsule().fill(fill))
            .contentShape(Capsule())
        }
        .buttonStyle(JarvisPressStyle())
        .onHover { h in withAnimation(JarvisMotion.hover) { hovered = h } }
        if let shortcut {
            button.keyboardShortcut(shortcut, modifiers: [])
        } else {
            button
        }
    }
}

// MARK: - Containers

/// A card inside the island.
struct JarvisCard<Content: View>: View {
    var padding: CGFloat = JarvisSpacing.m
    @ViewBuilder let content: () -> Content

    var body: some View {
        content()
            .padding(padding)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(
                RoundedRectangle(cornerRadius: JarvisRadius.card, style: .continuous)
                    .fill(JarvisIslandColor.surface)
            )
    }
}

/// A small uppercase-free section label ("Agentes", "Tocando agora").
struct JarvisSectionLabel: View {
    let text: String
    var trailing: String? = nil

    var body: some View {
        HStack(spacing: JarvisSpacing.xs) {
            Text(text)
                .font(JarvisFont.caption.weight(.semibold))
                .foregroundStyle(JarvisIslandColor.textTertiary)
            Spacer(minLength: 0)
            if let trailing {
                Text(trailing)
                    .font(JarvisFont.caption)
                    .foregroundStyle(JarvisIslandColor.textTertiary)
            }
        }
    }
}

/// Centered symbol + one line, for empty sections.
struct JarvisEmptyState: View {
    let symbol: String
    let text: String

    var body: some View {
        VStack(spacing: JarvisSpacing.s) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .light))
                .foregroundStyle(JarvisIslandColor.textTertiary)
            Text(text)
                .font(JarvisFont.caption)
                .foregroundStyle(JarvisIslandColor.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// A count in a capsule (approvals waiting, unread notifications).
struct JarvisBadge: View {
    let count: Int
    var color: Color = JarvisStatusColor.waiting

    var body: some View {
        Text(verbatim: count > 99 ? "99+" : "\(count)")
            .font(JarvisFont.micro)
            .foregroundStyle(.black)
            .padding(.horizontal, 4)
            .frame(minWidth: 14, minHeight: 14)
            .background(Capsule().fill(color))
    }
}

// MARK: - Progress

/// A playback bar you can drag to seek: thin at rest, thicker under the pointer.
struct JarvisScrubber: View {
    /// 0…1
    let progress: Double
    var tint: Color = .white
    var onSeek: ((Double) -> Void)? = nil
    @State var hovered = false
    @State var dragValue: Double? = nil

    var body: some View {
        GeometryReader { geo in
            let value = min(max(dragValue ?? progress, 0), 1)
            let height: CGFloat = hovered || dragValue != nil ? 6 : 4
            ZStack(alignment: .leading) {
                Capsule().fill(Color.white.opacity(0.18))
                Capsule().fill(tint).frame(width: max(height, geo.size.width * value))
            }
            .frame(height: height)
            .frame(maxHeight: .infinity)
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0)
                .onChanged { g in
                    guard onSeek != nil else { return }
                    dragValue = Double(g.location.x / max(1, geo.size.width))
                }
                .onEnded { g in
                    guard let onSeek else { return }
                    let v = min(max(Double(g.location.x / max(1, geo.size.width)), 0), 1)
                    dragValue = nil
                    onSeek(v)
                })
            .onHover { h in withAnimation(JarvisMotion.hover) { hovered = h } }
            .animation(JarvisMotion.quick, value: height)
        }
        .frame(height: 12)
        .accessibilityElement()
        .accessibilityValue(Text(verbatim: "\(Int((progress * 100).rounded())) %"))
    }
}

/// A small usage gauge (plan limits): a bar with its percentage. Shown only with real data.
struct JarvisUsageBar: View {
    let title: String
    /// 0…100
    let percent: Double

    var body: some View {
        let color: Color = percent >= 90 ? JarvisStatusColor.error : percent >= 70 ? JarvisStatusColor.waiting : JarvisStatusColor.running
        VStack(alignment: .leading, spacing: JarvisSpacing.xxs) {
            HStack {
                Text(title).font(JarvisFont.caption).foregroundStyle(JarvisIslandColor.textSecondary)
                Spacer(minLength: JarvisSpacing.xs)
                Text(verbatim: "\(Int(percent.rounded())) %").font(JarvisFont.time).foregroundStyle(JarvisIslandColor.textPrimary)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.12))
                    Capsule().fill(color).frame(width: geo.size.width * min(max(percent / 100, 0), 1))
                }
            }
            .frame(height: 4)
        }
    }
}

// MARK: - Formatting

enum JarvisFormat {
    /// 3:07, 1:02:15
    static func clock(_ seconds: Double) -> String {
        guard seconds.isFinite, seconds >= 0 else { return "0:00" }
        let s = Int(seconds.rounded(.down))
        let h = s / 3600, m = (s % 3600) / 60, sec = s % 60
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, sec) : String(format: "%d:%02d", m, sec)
    }

    /// "agora", "há 5 min", "há 2 h", "ontem"
    static func relative(_ date: Date, now: Date = .now) -> String {
        let f = RelativeDateTimeFormatter()
        f.locale = Locale(identifier: "pt_BR")
        f.unitsStyle = .short
        if now.timeIntervalSince(date) < 30 { return String(localized: "jarvis.time.now") }
        return f.localizedString(for: date, relativeTo: now)
    }

    /// Running time of a session: "12 s", "4 min", "1 h 05".
    static func elapsed(since start: Date, now: Date = .now) -> String {
        let s = max(0, Int(now.timeIntervalSince(start)))
        if s < 60 { return "\(s) s" }
        if s < 3600 { return "\(s / 60) min" }
        return String(format: "%d h %02d", s / 3600, (s % 3600) / 60)
    }
}
// MARK: - App mark

/// Jarvis's icon and name, for the window's sidebar and the about box.
struct JarvisAppMark: View {
    var iconSize: CGFloat = 26

    var body: some View {
        HStack(spacing: JarvisSpacing.s) {
            Image(nsImage: NSApp.applicationIconImage)
                .resizable()
                .interpolation(.high)
                .frame(width: iconSize, height: iconSize)
            Text(verbatim: Brand.displayName)
                .font(.system(size: 17, weight: .semibold))
                .lineLimit(1)
                .fixedSize()
        }
        .accessibilityElement(children: .combine)
    }
}
#endif
