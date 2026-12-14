import Foundation

// FORK: Jarvis — single source of the app's identity.
//
// Everything that tells Jarvis apart from the upstream Coucou install lives here: the
// bundle identifier, the data folders, the socket, the name of the hook script written in
// the agents' settings and the Keychain service. Two apps that shared any of these would
// read each other's sockets or remove each other's hooks, so they must never be literals
// spread across the code again. See docs/jarvis/IDENTIDADE.md.
enum Brand {
    /// Name shown to the user.
    static let displayName = "Jarvis"

    /// Bundle identifier of the Mac app (also set in NotchBuddy/jarvis.yml).
    static let bundleID = "io.github.paulosxrgio.Jarvis"

    /// Keychain service of every secret Jarvis stores. Coucou uses its own bundle id.
    static let keychainService = bundleID

    /// Folder under ~/Library/Application Support (socket, hook script, captures, clips).
    static let supportFolderName = "Jarvis"

    /// File name of the hook script the agents run. It is also the marker Jarvis uses to
    /// recognise its own entries in ~/.claude/settings.json, ~/.codex/hooks.json and the
    /// other agents' files. It must not contain "nb-hook", "coucou" or "NotchBuddy", the
    /// markers Coucou uses, so neither app ever adopts or removes the other's hooks.
    static let hookName = "jarvis-hook"

    /// Environment variable that points the hook relay at another socket (SSH tunnels).
    static let socketEnvironmentVariable = "JARVIS_SOCKET"

    /// File name used for the plugins Jarvis writes for OpenCode, Amp and Hermes.
    static let pluginBaseName = "jarvis"

    /// Prefix of dispatch queue labels and log subsystems.
    static func label(_ suffix: String) -> String { "\(bundleID).\(suffix)" }

    /// ~/Library/Application Support/Jarvis
    static var supportDirectory: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(supportFolderName, isDirectory: true)
    }

    /// True when a hook command found in an agent's settings was written by Jarvis.
    /// Matches the script name only, never Coucou's markers.
    static func isOwnHookCommand(_ command: String) -> Bool {
        command.contains(hookName)
    }
}
