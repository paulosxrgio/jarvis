import Foundation

// FORK (Jarvis): Jarvis Security — secrets, network policy, audit log.
@main
enum JarvisSecurityTests {
    static func main() {
        // Secrets are recognised…
        let secrets = [
            "sk-ant-api03-abcdefghijklmnopqrstuvwxyz0123456789",
            "ghp_abcdefghijklmnopqrstuvwxyz0123456789AB",
            "AKIAIOSFODNN7EXAMPLE",
            "-----BEGIN OPENSSH PRIVATE KEY-----\nabc",
            "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxMjM0NTY3ODkwIn0.dozjgNryP4J3jVmNHl0w5N_XgL0n3I9PlFUP0THsR8U",
            "senha: correcthorse",
            "4111 1111 1111 1111",
            "Xk9pQ2mZ7vL4nR8tW1yB3cD6",
        ]
        for s in secrets { precondition(JarvisSensitiveContent.isSensitive(s), "not caught: \(s)") }
        // …ordinary text is not.
        let ordinary = ["Reunião às 15h com o time", "https://github.com/paulosxrgio/jarvis", "/Users/paulo/Documents/notas.md",
                        "npm install", "1234", "O pedido 12345 chegou"]
        for s in ordinary { precondition(!JarvisSensitiveContent.isSensitive(s), "false positive: \(s)") }
        precondition(!JarvisSensitiveContent.luhn([4, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2]))
        precondition(JarvisSensitiveContent.redacted("chave sk-ant-api03-abcdefghijklmnopqrstuvwxyz ok") == "chave ••• ok")

        // Network policy.
        typealias P = JarvisNetworkPolicy
        precondition(P.decision(host: "localhost", strictLocal: true, remoteIntegrations: false) == .allow)
        precondition(P.decision(host: "127.0.0.1", strictLocal: true, remoteIntegrations: true) == .allow)
        precondition(P.decision(host: "api.anthropic.com", strictLocal: true, remoteIntegrations: true) == .block)
        precondition(P.decision(host: "api.anthropic.com", strictLocal: false, remoteIntegrations: false) == .allow)
        precondition(P.decision(host: "api.github.com", strictLocal: false, remoteIntegrations: false) == .block)
        precondition(P.decision(host: "api.github.com", strictLocal: false, remoteIntegrations: true) == .allow)
        precondition(P.decision(host: "ethereum-rpc.publicnode.com", strictLocal: false, remoteIntegrations: false) == .block)
        precondition(P.decision(host: "i.scdn.co", strictLocal: false, remoteIntegrations: false) == .allow)
        precondition(P.decision(host: nil, strictLocal: true, remoteIntegrations: false) == .allow)
        precondition(P.kind(of: "evilgithub.com") == .other)   // suffix match needs the dot

        // Audit log: written, read back newest first, secrets masked, file 0600.
        let dir = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("jarvis-audit-\(getpid())")
        let log = JarvisAuditLog(directory: dir)
        log.record(.approval, "allow", "Bash: export KEY=sk-ant-api03-abcdefghijklmnopqrstuvwxyz")
        log.record(.network, "conexão bloqueada", "api.github.com")
        log.flush()
        let entries = log.recent()
        precondition(entries.count == 2 && entries[0].category == .network && entries[1].category == .approval)
        precondition(!entries[1].detail.contains("sk-ant"))
        let mode = (try? FileManager.default.attributesOfItem(atPath: log.fileURL.path))?[.posixPermissions] as? Int
        precondition(mode == 0o600)
        log.clear()
        precondition(log.recent().isEmpty)
        try? FileManager.default.removeItem(at: dir)

        print("Jarvis security: 27 cases passed")
    }
}
