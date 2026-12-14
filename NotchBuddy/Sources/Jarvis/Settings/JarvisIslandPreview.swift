#if !APPSTORE
import SwiftUI

// FORK: Jarvis — a live preview of the island's hover settings (Ajustes → Dynamic Island).
//
// A small top-of-screen scene with a resting island and its approach zone drawn as a dashed
// outline. Moving the pointer in it opens and folds the mock island with the same rules and
// timing as the real one (JarvisApproach, JarvisIslandBehavior), so a change of speed or
// distance can be felt before leaving the settings.
struct JarvisIslandPreview: View {
    @ObservedObject var behavior: JarvisIslandBehavior = .shared
    @Environment(\.accessibilityReduceMotion) var reduceMotion

    @State var open = false
    @State var lastPoint: CGPoint?
    @State var inZone = false
    @State var pending: Task<Void, Never>?

    private let compact = CGSize(width: 180, height: 26)
    private let expanded = CGSize(width: 340, height: 96)

    var body: some View {
        GeometryReader { geo in
            let size = open ? expanded : compact
            let island = CGRect(x: (geo.size.width - size.width) / 2, y: 0, width: size.width, height: size.height)
            let restingIsland = CGRect(x: (geo.size.width - compact.width) / 2, y: 0, width: compact.width, height: compact.height)
            let zone = CGFloat(behavior.approachPt)
            ZStack(alignment: .top) {
                // The "screen".
                RoundedRectangle(cornerRadius: JarvisRadius.card, style: .continuous)
                    .fill(Color(nsColor: .windowBackgroundColor).opacity(0.6))
                // The approach zone around the resting island.
                if !open && zone > 0 {
                    RoundedRectangle(cornerRadius: (compact.height + zone) / 2, style: .continuous)
                        .strokeBorder(Color.accentColor.opacity(0.55), style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                        .frame(width: compact.width + zone * 2, height: compact.height + zone)
                }
                // The island.
                RoundedRectangle(cornerRadius: open ? 22 : compact.height / 2, style: .continuous)
                    .fill(Color.black)
                    .frame(width: size.width, height: size.height)
                    .overlay {
                        if open {
                            HStack(spacing: JarvisSpacing.s) {
                                RoundedRectangle(cornerRadius: 6, style: .continuous).fill(Color.white.opacity(0.15)).frame(width: 44, height: 44)
                                VStack(alignment: .leading, spacing: 4) {
                                    Capsule().fill(Color.white.opacity(0.8)).frame(width: 120, height: 6)
                                    Capsule().fill(Color.white.opacity(0.35)).frame(width: 80, height: 6)
                                }
                                Spacer(minLength: 0)
                            }
                            .padding(.horizontal, JarvisSpacing.l)
                            .transition(.opacity)
                        } else {
                            HStack {
                                Circle().fill(JarvisStatusColor.running).frame(width: 6, height: 6)
                                Spacer()
                                Capsule().fill(JarvisStatusColor.music).frame(width: 3, height: 8)
                            }
                            .padding(.horizontal, JarvisSpacing.m)
                        }
                    }
            }
            .contentShape(Rectangle())
            .onContinuousHover(coordinateSpace: .local) { phase in
                switch phase {
                case .active(let p): pointer(at: p, island: island, resting: restingIsland, zone: zone)
                case .ended:         pointer(at: nil, island: island, resting: restingIsland, zone: zone)
                }
            }
            .animation(open ? JarvisIslandBehavior.openAnimation(reduceMotion: reduceMotion)
                            : JarvisIslandBehavior.closeAnimation(reduceMotion: reduceMotion), value: open)
        }
        .frame(height: 150)
        .accessibilityElement()
        .accessibilityLabel(Text(String(localized: "jarvis.settings.island.preview")))
    }

    /// The real island's rules, in SwiftUI coordinates (y down: the island is at the top).
    private func pointer(at p: CGPoint?, island: CGRect, resting: CGRect, zone: CGFloat) {
        defer { lastPoint = p }
        let now: Bool
        if let p {
            if open { now = island.insetBy(dx: -6, dy: -6).contains(p) }
            else if inZone { now = JarvisApproach.isStaying(pointer: p, island: resting, distance: zone) }
            else { now = JarvisApproach.isArriving(pointer: p, previous: lastPoint, island: resting, distance: zone) }
        } else {
            now = false
        }
        guard now != inZone else { return }
        inZone = now
        pending?.cancel()
        let delay = now ? behavior.hoverOpenDelayMs : behavior.hoverCloseDelayMs
        pending = Task { @MainActor in
            if delay > 0 { try? await Task.sleep(for: .milliseconds(Int(delay))) }
            guard !Task.isCancelled else { return }
            open = now
        }
    }
}
#endif
