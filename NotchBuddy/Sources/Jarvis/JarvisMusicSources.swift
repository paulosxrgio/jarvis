#if !APPSTORE
import AppKit
import Combine

// FORK: Jarvis — which music players the island follows (Ajustes → Música).
//
// In Coucou, SpotifyController and MusicController read nothing unless the player's pill is one
// of the (at most four) active integrations: with Spotify open but not pinned as a pill, the
// island never showed it. Jarvis follows the players on their own switch, on by default, and
// shows the music in the island whatever the pills are. Reading what plays is local: Spotify's
// and Music's own distributed notifications, and AppleScript (macOS asks for Automation once).
enum JarvisMusicSources {
    static let spotifyKey = "jarvis.music.spotify"
    static let appleMusicKey = "jarvis.music.appleMusic"
    /// Posted when a player is switched on or off.
    static let changedNotification = Notification.Name("jarvis.music.sourcesChanged")

    static var spotifyEnabled: Bool {
        get { UserDefaults.standard.object(forKey: spotifyKey) as? Bool ?? true }
        set { UserDefaults.standard.set(newValue, forKey: spotifyKey); NotificationCenter.default.post(name: changedNotification, object: nil) }
    }

    static var appleMusicEnabled: Bool {
        get { UserDefaults.standard.object(forKey: appleMusicKey) as? Bool ?? true }
        set { UserDefaults.standard.set(newValue, forKey: appleMusicKey); NotificationCenter.default.post(name: changedNotification, object: nil) }
    }

    /// Something to show in the resting island: a track is loaded in either player.
    @MainActor
    static var hasNowPlaying: Bool {
        (spotifyEnabled && SpotifyController.shared.track != nil)
            || (appleMusicEnabled && MusicController.shared.trackTitle != nil)
    }

    /// Creates both controllers at launch, so a player that is already open is read at once
    /// and no notification is missed before the island first draws.
    @MainActor
    static func start() {
        _ = SpotifyController.shared
        _ = MusicController.shared
        JarvisMusicPresence.shared.start()
    }
}

/// Keeps the resting island in step with the music: a track appears → the island shows (if it
/// was hidden); the last track goes → the island may hide again (AppState.syncMode).
@MainActor
final class JarvisMusicPresence {
    static let shared = JarvisMusicPresence()
    private var cancellables = Set<AnyCancellable>()

    func start() {
        guard cancellables.isEmpty else { return }
        SpotifyController.shared.$track.map { $0 != nil }
            .combineLatest(MusicController.shared.$trackTitle.map { $0 != nil })
            .map { $0 || $1 }
            .removeDuplicates()
            .receive(on: RunLoop.main)
            .sink { _ in AppState.shared.syncMode() }
            .store(in: &cancellables)
    }
}
#endif
