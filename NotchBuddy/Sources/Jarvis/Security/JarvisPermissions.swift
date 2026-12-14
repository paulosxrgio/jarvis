#if !APPSTORE
import AppKit
import AVFoundation
import Speech

// FORK: Jarvis Security — one place for what Jarvis may use, and what macOS granted.
//
// Two layers, kept apart on purpose:
// 1. Jarvis's own switches (off by default): microphone features (voice, dictation, meeting
//    notes) and screen capture features (⌘⇧S, ⌘⇧2). While off, Jarvis refuses to start them,
//    even if macOS would allow it. These are checked where the feature starts (VoiceSettings,
//    FlowDictation, NoteTaker, the capture shortcuts).
// 2. macOS privacy permissions (TCC): read-only here; only macOS grants or revokes them, in
//    Ajustes do Sistema → Privacidade e Segurança. Jarvis shows their state and links there.
enum JarvisPermissions {
    static let microphoneKey = "jarvis.permissions.microphone"
    static let screenCaptureKey = "jarvis.permissions.screenCapture"

    /// Voice, dictation and meeting notes may use the microphone (off by default).
    static var microphoneAllowed: Bool {
        get { UserDefaults.standard.bool(forKey: microphoneKey) }
        set {
            UserDefaults.standard.set(newValue, forKey: microphoneKey)
            JarvisAuditLog.shared.record(.permission, newValue ? "microfone liberado no Jarvis" : "microfone bloqueado no Jarvis")
            if !newValue {
                // Switch off what was using it.
                UserDefaults.standard.set(false, forKey: VoiceSettings.enabledKey)
                UserDefaults.standard.set(false, forKey: "flowDictationEnabled") // FlowDictation.enabledKey
            }
        }
    }

    /// The screen capture shortcuts may capture the screen (off by default).
    static var screenCaptureAllowed: Bool {
        get { UserDefaults.standard.bool(forKey: screenCaptureKey) }
        set {
            UserDefaults.standard.set(newValue, forKey: screenCaptureKey)
            JarvisAuditLog.shared.record(.permission, newValue ? "captura de tela liberada no Jarvis" : "captura de tela bloqueada no Jarvis")
        }
    }

    // MARK: macOS (TCC), read-only

    enum Status: Equatable { case granted, denied, notAsked, unknown }

    struct Item: Identifiable {
        let id: String
        let title: String
        let symbol: String
        let status: Status
        /// The pane of Ajustes do Sistema where macOS manages it.
        let settingsURL: URL?
    }

    @MainActor
    static func systemItems() -> [Item] {
        func pane(_ anchor: String) -> URL? {
            URL(string: "x-apple.systempreferences:com.apple.preference.security?\(anchor)")
        }
        let mic: Status = {
            switch AVCaptureDevice.authorizationStatus(for: .audio) {
            case .authorized: return .granted
            case .denied, .restricted: return .denied
            case .notDetermined: return .notAsked
            @unknown default: return .unknown
            }
        }()
        let speech: Status = {
            switch SFSpeechRecognizer.authorizationStatus() {
            case .authorized: return .granted
            case .denied, .restricted: return .denied
            case .notDetermined: return .notAsked
            @unknown default: return .unknown
            }
        }()
        return [
            Item(id: "microphone", title: String(localized: "jarvis.permissions.microphone"), symbol: "mic",
                 status: mic, settingsURL: pane("Privacy_Microphone")),
            Item(id: "speech", title: String(localized: "jarvis.permissions.speech"), symbol: "waveform",
                 status: speech, settingsURL: pane("Privacy_SpeechRecognition")),
            Item(id: "screen", title: String(localized: "jarvis.permissions.screen"), symbol: "rectangle.dashed",
                 status: CGPreflightScreenCaptureAccess() ? .granted : .notAsked, settingsURL: pane("Privacy_ScreenCapture")),
            Item(id: "accessibility", title: String(localized: "jarvis.permissions.accessibility"), symbol: "accessibility",
                 status: AXIsProcessTrusted() ? .granted : .notAsked, settingsURL: pane("Privacy_Accessibility")),
            Item(id: "automation", title: String(localized: "jarvis.permissions.automation"), symbol: "gearshape.2",
                 status: .unknown, settingsURL: pane("Privacy_Automation")),
        ]
    }
}
#endif
