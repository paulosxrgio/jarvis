#if !APPSTORE
import AppKit
import Combine
import SwiftUI

// FORK: Jarvis — how the island answers the pointer (Ajustes → Dynamic Island).
//
// The timing lives in IslandStateMachine (one set of work items, no second timer system);
// this object stores the user's choices and tells the machine when a menu or a popover opened
// from the island must keep it open. The pointer itself arrives by mouse-moved events
// (IslandWindowController), never by a timer.
@MainActor
final class JarvisIslandBehavior: ObservableObject {
    static let shared = JarvisIslandBehavior()

    // v2 keys: the 0.1 defaults (120 ms / 400 ms) felt slow; the new ones start fresh.
    static let openDelayKey = "jarvis.island.v2.openDelayMs"
    static let closeDelayKey = "jarvis.island.v2.closeDelayMs"
    static let approachKey = "jarvis.island.v2.approachPt"
    static let defaultOpenDelayMs: Double = 15
    static let defaultCloseDelayMs: Double = 300
    static let defaultApproachPt: Double = 30
    static let openDelayRange: ClosedRange<Double> = 0...300
    static let closeDelayRange: ClosedRange<Double> = 100...1000
    static let approachRange: ClosedRange<Double> = 0...60

    /// Ready-made speeds (open delay, close delay), the first one being Jarvis's default.
    enum Speed: String, CaseIterable, Identifiable {
        case fast, instant, balanced, calm
        var id: String { rawValue }
        var delays: (open: Double, close: Double) {
            switch self {
            case .instant:  return (0, 200)
            case .fast:     return (15, 300)
            case .balanced: return (80, 450)
            case .calm:     return (200, 800)
            }
        }
        var title: String {
            switch self {
            case .instant:  return String(localized: "jarvis.island.speed.instant")
            case .fast:     return String(localized: "jarvis.island.speed.fast")
            case .balanced: return String(localized: "jarvis.island.speed.balanced")
            case .calm:     return String(localized: "jarvis.island.speed.calm")
            }
        }
    }

    /// Pointer near the island this long before it opens (ms).
    @Published var hoverOpenDelayMs: Double {
        didSet { UserDefaults.standard.set(hoverOpenDelayMs, forKey: Self.openDelayKey) }
    }
    /// Pointer away from the open island this long before it folds (ms).
    @Published var hoverCloseDelayMs: Double {
        didSet { UserDefaults.standard.set(hoverCloseDelayMs, forKey: Self.closeDelayKey) }
    }
    /// Width of the approach zone around the resting island (pt): coming toward the island
    /// inside it opens the island before the pointer touches it. Clicks are never taken there.
    @Published var approachPt: Double {
        didSet { UserDefaults.standard.set(approachPt, forKey: Self.approachKey) }
    }
    /// A menu of the app is open (a Picker or a context menu of the island, the menu bar menu).
    @Published private(set) var menuTracking = false

    /// The preset matching the current delays, if any.
    var speed: Speed? {
        Speed.allCases.first { $0.delays.open == hoverOpenDelayMs && $0.delays.close == hoverCloseDelayMs }
    }

    func apply(_ speed: Speed) {
        hoverOpenDelayMs = speed.delays.open
        hoverCloseDelayMs = speed.delays.close
    }

    private var observers: [NSObjectProtocol] = []

    private init() {
        let d = UserDefaults.standard
        hoverOpenDelayMs = Self.clamp(d.object(forKey: Self.openDelayKey) as? Double ?? Self.defaultOpenDelayMs, Self.openDelayRange)
        hoverCloseDelayMs = Self.clamp(d.object(forKey: Self.closeDelayKey) as? Double ?? Self.defaultCloseDelayMs, Self.closeDelayRange)
        approachPt = Self.clamp(d.object(forKey: Self.approachKey) as? Double ?? Self.defaultApproachPt, Self.approachRange)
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
        approachPt = Self.defaultApproachPt
    }

    private static func clamp(_ v: Double, _ r: ClosedRange<Double>) -> Double { min(max(v, r.lowerBound), r.upperBound) }

    // MARK: Motion

    /// Opening: 200 ms, a touch of spring. Springs retarget mid-flight, so an opening that
    /// turns into a closing reverses smoothly from where it is.
    static func openAnimation(reduceMotion: Bool = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion) -> Animation {
        reduceMotion ? .easeOut(duration: 0.12) : .spring(duration: 0.2, bounce: 0.12)
    }

    /// Closing: 180 ms, no bounce.
    static func closeAnimation(reduceMotion: Bool = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion) -> Animation {
        reduceMotion ? .easeOut(duration: 0.1) : .spring(duration: 0.18, bounce: 0)
    }
}

extension Notification.Name {
    /// FORK: the island's pin button (IslandWindowController.togglePin).
    static let jarvisTogglePin = Notification.Name("jarvis.island.togglePin")
}
#endif
