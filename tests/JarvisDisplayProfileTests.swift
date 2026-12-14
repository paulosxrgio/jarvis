import Foundation

// FORK (Jarvis): per-screen island profiles.
@main
enum JarvisDisplayProfileTests {
    static func main() {
        let d = UserDefaults(suiteName: "jarvis-display-tests-\(getpid())")!
        // Unknown screen: defaults (Coucou's bar: 80 × 24).
        precondition(JarvisDisplayProfiles.profile(for: "A", d) == JarvisDisplayProfile())

        // Saved and read back, clamped.
        JarvisDisplayProfiles.save(JarvisDisplayProfile(visible: false, offsetX: 300, width: 9999, height: 1, scale: 5), for: "A", d)
        let p = JarvisDisplayProfiles.profile(for: "A", d)
        precondition(!p.visible && p.offsetX == 300 && p.width == 320 && p.height == 20 && p.scale == 1.6)

        // Without a notch, width/height/scale apply; with one, the notch's size stays.
        let plain = JarvisDisplayProfiles.restingSize(hasNotch: false, width: 80, height: 24,
                                                     profile: JarvisDisplayProfile(width: 100, height: 30, scale: 1.2))
        precondition(plain.width == 120 && plain.height == 36)
        let notch = JarvisDisplayProfiles.restingSize(hasNotch: true, width: 184, height: 32, profile: p)
        precondition(notch.width == 184 && notch.height == 32)
        // The widest compact island (+160 for the ears) fits the 720 pt panel.
        precondition(JarvisDisplayProfile(width: 9999, scale: 9).clamped.width * 1.6 + 160 <= 720)

        // Centred by default on a 3440 pt ultrawide; offset moves it; it never leaves the screen.
        let centred = JarvisDisplayProfiles.panelOriginX(screenMinX: 0, screenWidth: 3440, panelWidth: 720, islandWidth: 240, offsetX: 0)
        precondition(centred == 1720 - 360)
        let moved = JarvisDisplayProfiles.panelOriginX(screenMinX: 0, screenWidth: 3440, panelWidth: 720, islandWidth: 240, offsetX: -500)
        precondition(moved == 1220 - 360)
        let edge = JarvisDisplayProfiles.panelOriginX(screenMinX: 0, screenWidth: 3440, panelWidth: 720, islandWidth: 240, offsetX: -5000)
        precondition(edge == 120 - 360)   // island's left edge on the screen's left edge
        // A second screen to the right: measured from its own origin.
        let second = JarvisDisplayProfiles.panelOriginX(screenMinX: 3440, screenWidth: 1920, panelWidth: 720, islandWidth: 240, offsetX: 0)
        precondition(second == 3440 + 960 - 360)

        // Coucou's geometry with a profile.
        let g = IslandScreenGeometry(screenWidth: 3440, safeAreaTop: 0, auxiliaryLeftWidth: nil, auxiliaryRightWidth: nil, menuBarHeight: 24)
        let j = IslandScreenGeometry(g, profile: JarvisDisplayProfile(width: 120, height: 28, scale: 1))
        precondition(!j.hasNotch && j.width == 120 && j.height == 28)

        d.removePersistentDomain(forName: "jarvis-display-tests-\(getpid())")
        print("Jarvis display profiles: 9 cases passed")
    }
}
