import Foundation

// FORK: Jarvis — the island's own settings for each screen (Ajustes → Monitores).
//
// Keyed by the display's UUID (stable across reboots and reconnections). On a screen without
// a notch (an external monitor, an ultrawide), Jarvis sets the resting island's width, height
// and scale, and moves it left or right from the centre; on any screen it can be hidden.
// A screen with a physical notch keeps the notch's size: only visibility and nothing else.
// Foundation only: tests/JarvisDisplayProfileTests.swift.

struct JarvisDisplayProfile: Codable, Equatable, Sendable {
    /// Show the island on this screen. Approvals still show (never missed).
    var visible = true
    /// Horizontal offset of the island from the screen's centre, in points.
    var offsetX: Double = 0
    /// Width of the resting island's middle (the "notch" part), points, before scale.
    var width: Double = 80
    /// Height of the resting island, points, before scale.
    var height: Double = 24
    /// Multiplies width and height (a 4K or ultrawide screen may want 1.2–1.4).
    var scale: Double = 1

    /// 320 × 1.6 + 160 (the ears) stays inside the 720 pt island panel.
    static let widthRange: ClosedRange<Double> = 60...320
    static let heightRange: ClosedRange<Double> = 20...40
    static let scaleRange: ClosedRange<Double> = 0.8...1.6

    /// The same profile with every value inside its range.
    var clamped: JarvisDisplayProfile {
        var p = self
        p.width = min(max(width, Self.widthRange.lowerBound), Self.widthRange.upperBound)
        p.height = min(max(height, Self.heightRange.lowerBound), Self.heightRange.upperBound)
        p.scale = min(max(scale, Self.scaleRange.lowerBound), Self.scaleRange.upperBound)
        return p
    }
}

enum JarvisDisplayProfiles {
    static let defaultsKey = "jarvis.displays.profiles"
    /// Posted after a profile changes (IslandWindowController re-lays the island out).
    static let changedNotification = Notification.Name("jarvis.displays.profilesChanged")

    static func all(_ defaults: UserDefaults = .standard) -> [String: JarvisDisplayProfile] {
        guard let data = defaults.data(forKey: defaultsKey),
              let map = try? JSONDecoder().decode([String: JarvisDisplayProfile].self, from: data) else { return [:] }
        return map
    }

    static func profile(for uuid: String?, _ defaults: UserDefaults = .standard) -> JarvisDisplayProfile {
        guard let uuid else { return JarvisDisplayProfile() }
        return (all(defaults)[uuid] ?? JarvisDisplayProfile()).clamped
    }

    static func save(_ profile: JarvisDisplayProfile, for uuid: String, _ defaults: UserDefaults = .standard) {
        var map = all(defaults)
        map[uuid] = profile.clamped
        if let data = try? JSONEncoder().encode(map) { defaults.set(data, forKey: defaultsKey) }
        NotificationCenter.default.post(name: changedNotification, object: uuid)
    }

    /// The resting island's size on a screen, from Coucou's geometry and the screen's profile.
    /// Screens with a notch keep the notch's size.
    static func restingSize(hasNotch: Bool, width: CGFloat, height: CGFloat,
                            profile: JarvisDisplayProfile) -> (width: CGFloat, height: CGFloat) {
        guard !hasNotch else { return (width, height) }
        let p = profile.clamped
        return (CGFloat(p.width * p.scale), CGFloat(p.height * p.scale))
    }

    /// The panel's x origin for a top-centred island moved by the profile's offset, kept so that
    /// the whole resting island (`islandWidth`) stays on the screen.
    static func panelOriginX(screenMinX: CGFloat, screenWidth: CGFloat, panelWidth: CGFloat,
                             islandWidth: CGFloat, offsetX: Double) -> CGFloat {
        let half = islandWidth / 2
        let lo = screenMinX + half, hi = screenMinX + screenWidth - half
        let centre = screenMinX + screenWidth / 2 + CGFloat(offsetX)
        let clampedCentre = lo <= hi ? min(max(centre, lo), hi) : screenMinX + screenWidth / 2
        return clampedCentre - panelWidth / 2
    }
}

extension IslandScreenGeometry {
    /// FORK: Coucou's geometry with a Jarvis screen profile applied.
    init(_ base: IslandScreenGeometry, profile: JarvisDisplayProfile) {
        let size = JarvisDisplayProfiles.restingSize(hasNotch: base.hasNotch, width: base.width,
                                                     height: base.height, profile: profile)
        self.hasNotch = base.hasNotch
        self.width = size.width
        self.height = size.height
    }
}
