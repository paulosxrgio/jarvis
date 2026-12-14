import AppKit

// FORK: Jarvis — how Jarvis's floating windows behave with Spaces and Mission Control.
//
// Coucou's panels use `.stationary`: "unaffected by Exposé, stays visible like the desktop
// window", so the island stays on top of Mission Control. Jarvis uses `.transient` instead:
// "floats in Spaces and is hidden by Exposé" (NSWindow.CollectionBehavior). The system then
// hides every panel during Mission Control, keeps them out of the window thumbnails, and gives
// them no clicks there; they come back by themselves when it closes. Public AppKit only.
//
// While the island panel is hidden that way (its occlusion state leaves `.visible`), the
// controller also ignores the pointer, so the island doesn't open on hover behind Mission
// Control. Notifications, sessions and approvals are kept: only the window is hidden.
enum JarvisWindowBehavior {
    /// Ajustes → Monitores → "Ocultar durante o Mission Control" (on by default).
    static let hideInMissionControlKey = "jarvis.window.hideInMissionControl"

    static var hideInMissionControl: Bool {
        get { UserDefaults.standard.object(forKey: hideInMissionControlKey) as? Bool ?? true }
        set {
            UserDefaults.standard.set(newValue, forKey: hideInMissionControlKey)
            MainActor.assumeIsolated { reapplyToAllWindows() }
        }
    }

    /// The collection behaviour for one of Jarvis's floating panels: Coucou's `base`, with
    /// `.stationary` swapped for `.transient` when Mission Control should hide it.
    static func overlay(_ base: NSWindow.CollectionBehavior) -> NSWindow.CollectionBehavior {
        #if JARVIS
        var b = base
        b.remove([.stationary, .transient])
        b.insert(hideInMissionControl ? .transient : .stationary)
        return b
        #else
        return base
        #endif
    }

    /// The setting changed: apply it to every floating panel already on screen.
    @MainActor
    static func reapplyToAllWindows() {
        for window in NSApp.windows where window.collectionBehavior.contains(.canJoinAllSpaces) {
            window.collectionBehavior = overlay(window.collectionBehavior)
        }
    }

    /// True when the system hides the window (Mission Control, display asleep): its occlusion
    /// state is not visible although it is ordered in.
    @MainActor
    static func isHiddenBySystem(_ window: NSWindow) -> Bool {
        #if JARVIS
        guard hideInMissionControl, window.isVisible else { return false }
        return !window.occlusionState.contains(.visible)
        #else
        return false
        #endif
    }
}
