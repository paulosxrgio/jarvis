import Foundation

// FORK: Jarvis Security — the microphone switch, readable from every build and file
// (JarvisPermissions is Mac-app only). Always open outside a JARVIS build.
enum JarvisMicrophoneGate {
    static var allowed: Bool {
        #if JARVIS
        return UserDefaults.standard.bool(forKey: "jarvis.permissions.microphone")
        #else
        return true
        #endif
    }

    static var screenCaptureAllowed: Bool {
        #if JARVIS
        return UserDefaults.standard.bool(forKey: "jarvis.permissions.screenCapture")
        #else
        return true
        #endif
    }
}
