import Foundation

// FORK: Jarvis — what the fork turns off, in one place.
//
// The upstream code stays in the tree (deleting it would conflict at every upstream merge);
// these switches keep it from running. Compile-time constants: the optimizer drops the
// guarded code.
enum JarvisFeatures {
    /// Coucou's self-updater downloads Coucou's releases from Louis-CFM/coucou: it would
    /// replace Jarvis with Coucou. Jarvis is updated from this repository (scripts/jarvis).
    static let upstreamUpdater = false

    /// Services run by Coucou's author: Coucou Cloud (paid), Plans, the Botan accessory, the
    /// community Mochis feed, the contributors page and the iPhone push relay.
    static let authorServices = false

    /// UserDefaults key of the optional mascot (Settings → Aparência). Off by default.
    static let mascotKey = "jarvis.mascot.enabled"

    /// The animated character in the island and the window. Off by default: the island then
    /// shows the activity of the agents and of the music instead of a character.
    static var mascotEnabled: Bool {
        UserDefaults.standard.object(forKey: mascotKey) as? Bool ?? false
    }
}
