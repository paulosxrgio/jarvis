#if !APPSTORE
import AppKit
import Combine

// FORK: Jarvis — how the island answers the pointer (Ajustes → Dynamic Island).
//
// The timing lives in IslandStateMachine (one set of work items, no second timer system);
// this object only stores the user's delays and tells the machine when a menu or a popover
// opened from the island must keep it open.
@MainActor
final class JarvisIslandBehavior: ObservableObject {
    static let shared = JarvisIslandBehavior()

    static let openDelayKey = "jarvis.island.hoverOpenDelayMs"
    static let closeDelayKey = "jarvis.island.hoverCloseDelayMs"
    static let defaultOpenDelayMs: Double = 120
    static let defaultCloseDelayMs: Double = 400
    static let openDelayRange: ClosedRange<Double> = 0...600
    static let closeDelayRange: ClosedRange<Double> = 150...2000

    /// Pointer over the island this long before it opens (ms).
    @Published var hoverOpenDelayMs: Double {
        didSet { UserDefaults.standard.set(hoverOpenDelayMs, forKey: Self.openDelayKey) }
    }
    /// Pointer away from the open island this long before it folds (ms).
    @Published var hoverCloseDelayMs: Double {
        didSet { UserDefaults.standard.set(hoverCloseDelayMs, forKey: Self.closeDelayKey) }
    }
    /// A menu of the app is open (a Picker or a context menu of the island, the menu bar menu).
    @Published private(set) var menuTracking = false

    private var observers: [NSObjectProtocol] = []

    private init() {
        let d = UserDefaults.standard
        hoverOpenDelayMs = Self.clamp(d.object(forKey: Self.openDelayKey) as? Double ?? Self.defaultOpenDelayMs,
                                      Self.openDelayRange)
        hoverCloseDelayMs = Self.clamp(d.object(forKey: Self.closeDelayKey) as? Double ?? Self.defaultCloseDelayMs,
                                       Self.closeDelayRange)
        let nc = NotificationCenter.default
        observers.append(nc.addObserver(forName: NSMenu.didBeginTrackingNotification, object: nil, queue: .main) { _ in
            MainActor.assumeIsolated { JarvisIslandBehavior.shared.menuTracking = true }
        })
        observers.append(nc.addObserver(forName: NSMenu.didEndTrackingNotification, object: nil, queue: .main) { _ in
            MainActor.assumeIsolated { JarvisIslandBehavior.shared.menuTracking = false }
        })
    }

    /// A popover shown by the app (SwiftUI `.popover` uses NSPopover windows).
    var popoverShown: Bool {
        NSApp.windows.contains { $0.isVisible && String(describing: type(of: $0)).contains("Popover") }
    }

    /// A menu or a popover is open: the pointer is in it, not "away" from the island.
    var interactionHolds: Bool { menuTracking || popoverShown }

    func resetDefaults() {
        hoverOpenDelayMs = Self.defaultOpenDelayMs
        hoverCloseDelayMs = Self.defaultCloseDelayMs
    }

    private static func clamp(_ v: Double, _ r: ClosedRange<Double>) -> Double { min(max(v, r.lowerBound), r.upperBound) }
}
extension Notification.Name {
    /// FORK: the island's pin button (IslandWindowController.togglePin).
    static let jarvisTogglePin = Notification.Name("jarvis.island.togglePin")
}
#endif
