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

    /// Coucou's character (Mochi) is protected artwork: Jarvis never shows it, not even as an
    /// option. MochiRenderGate (CoucouKit/BotEngine.swift) stops every drawing of it.
    static let mascotEnabled = false

    /// True in a JARVIS build (for conditions that read better inline than as #if).
    static let isJarvis: Bool = {
        #if JARVIS
        return true
        #else
        return false
        #endif
    }()
}
