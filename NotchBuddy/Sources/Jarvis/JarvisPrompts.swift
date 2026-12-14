import Foundation

// FORK: Jarvis — language and name used in the prompts sent to the AI models.
// Coucou's prompts say "English" and "Coucou"/"Mochi"; Jarvis answers in pt-BR as Jarvis.
enum JarvisPrompts {
    #if JARVIS
    /// The language every AI answer must be in.
    static let replyLanguage = "Brazilian Portuguese"
    /// How the assistant introduces itself.
    static let assistantName = "Jarvis"
    /// Where the app lives on screen, for the prompts.
    static let place = "the island at the top of the user's Mac screen"
    #else
    static let replyLanguage = "English"
    static let assistantName = "Coucou"
    static let place = "the notch of the user's Mac"
    #endif
}
