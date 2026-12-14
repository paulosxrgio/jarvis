import Foundation

// FORK (Jarvis): the wake phrases of a JARVIS build. Compiled with -D JARVIS.
@main
enum JarvisWakePhraseTests {
    static func main() {
        func cmd(_ s: String) -> String? {
            let r = WakePhrase.split(s)
            return r.matched ? r.command : nil
        }
        precondition(cmd("Ei, Jarvis, toca uma música") == "toca uma música")
        precondition(cmd("ok jarvis pausa") == "pausa")
        precondition(cmd("Oi Jarvis como estão meus agentes?") == "como estão meus agentes?")
        precondition(cmd("hey Jarvis") == "")
        precondition(cmd("ei jarviz abre o Spotify") == "abre o Spotify")          // dictation spelling
        precondition(cmd("hei, Jarvis, próxima") == "próxima")
        precondition(cmd("então ei jarvis desliga") == "desliga")                  // anywhere in the sentence
        precondition(cmd("Jarvis toca") == nil)                                     // needs "ei/ok/oi/hey"
        precondition(cmd("ok coucou play") == nil)                                  // Coucou's phrase is not Jarvis's
        precondition(cmd("") == nil)
        print("Jarvis wake phrase: 10 cases passed")
    }
}
