import Foundation

// FORK: Jarvis Security — recognising secrets in text (Foundation only,
// tests/JarvisSecurityTests.swift).
//
// Used before anything copied is kept (JarvisClipboard) and before a line is written to the
// audit log. A heuristic, not a guarantee: it catches the common shapes of API keys, tokens,
// private keys, card numbers and "password: …" lines. Password managers mark what they copy
// as concealed; JarvisClipboard honours those marks first (org.nspasteboard conventions).
enum JarvisSensitiveContent {
    enum Kind: String, Sendable {
        case apiKey, token, privateKey, jwt, cardNumber, password, highEntropy
    }

    private static let patterns: [(Kind, String)] = [
        (.apiKey, #"sk-ant-[A-Za-z0-9_\-]{20,}"#),
        (.apiKey, #"\bsk-(?:proj-)?[A-Za-z0-9_\-]{20,}"#),
        (.apiKey, #"\bAKIA[0-9A-Z]{16}\b"#),
        (.apiKey, #"\bAIza[0-9A-Za-z_\-]{35}\b"#),
        (.apiKey, #"\b(?:sk|rk|pk)_(?:live|test)_[0-9A-Za-z]{16,}"#),
        (.token, #"\b(?:ghp|gho|ghu|ghs|ghr)_[A-Za-z0-9]{30,}"#),
        (.token, #"\bgithub_pat_[A-Za-z0-9_]{40,}"#),
        (.token, #"\bxox[abposr]-[A-Za-z0-9\-]{10,}"#),
        (.token, #"\b(?:glpat|npm)_[A-Za-z0-9_\-]{20,}"#),
        (.privateKey, #"-----BEGIN (?:[A-Z ]+ )?PRIVATE KEY-----"#),
        (.jwt, #"\beyJ[A-Za-z0-9_\-]{8,}\.eyJ[A-Za-z0-9_\-]{8,}\.[A-Za-z0-9_\-]{8,}"#),
        (.password, #"(?i)\b(?:password|passwd|senha|secret|api[_-]?key|token)\s*[:=]\s*\S{4,}"#),
    ]

    private static let compiled: [(Kind, NSRegularExpression)] = patterns.compactMap { kind, p in
        (try? NSRegularExpression(pattern: p)).map { (kind, $0) }
    }

    /// The first kind of secret found in `text`, nil when it looks harmless.
    static func detect(_ text: String) -> Kind? {
        let range = NSRange(text.startIndex..., in: text)
        for (kind, regex) in compiled where regex.firstMatch(in: text, range: range) != nil {
            return kind
        }
        if containsCardNumber(text) { return .cardNumber }
        if isHighEntropyToken(text) { return .highEntropy }
        return nil
    }

    static func isSensitive(_ text: String) -> Bool { detect(text) != nil }

    /// `text` with every recognised secret replaced by "•••" (for logs).
    static func redacted(_ text: String) -> String {
        var out = text
        for (_, regex) in compiled {
            out = regex.stringByReplacingMatches(in: out, range: NSRange(out.startIndex..., in: out), withTemplate: "•••")
        }
        return out
    }

    // MARK: Heuristics

    /// 13–19 digits (spaces or dashes allowed) passing the Luhn check.
    static func containsCardNumber(_ text: String) -> Bool {
        guard let regex = try? NSRegularExpression(pattern: #"\b(?:\d[ \-]?){13,19}\b"#) else { return false }
        for m in regex.matches(in: text, range: NSRange(text.startIndex..., in: text)) {
            guard let r = Range(m.range, in: text) else { continue }
            let digits = text[r].compactMap { $0.wholeNumberValue }
            if (13...19).contains(digits.count) && luhn(digits) { return true }
        }
        return false
    }

    static func luhn(_ digits: [Int]) -> Bool {
        var sum = 0
        for (i, d) in digits.reversed().enumerated() {
            if i % 2 == 1 { let x = d * 2; sum += x > 9 ? x - 9 : x } else { sum += d }
        }
        return sum % 10 == 0
    }

    /// A single "word" of 24+ characters mixing upper case, lower case and digits, the way
    /// generated keys and passwords look (no spaces, not a URL or a path).
    static func isHighEntropyToken(_ text: String) -> Bool {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard t.count >= 24, t.count <= 256, !t.contains(" "), !t.contains("\n"),
              !t.hasPrefix("http"), !t.hasPrefix("/"), !t.hasPrefix("~") else { return false }
        let hasUpper = t.contains { $0.isUppercase }, hasLower = t.contains { $0.isLowercase }
        let hasDigit = t.contains { $0.isNumber }
        return hasUpper && hasLower && hasDigit
    }
}
