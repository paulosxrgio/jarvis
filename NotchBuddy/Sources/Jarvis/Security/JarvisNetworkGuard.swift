#if !APPSTORE
import Foundation

// FORK: Jarvis Security — applies JarvisNetworkPolicy to the requests Jarvis's own code makes.
//
// A URLProtocol registered at launch: URLSession.shared (and sessions created from the default
// configuration after registration) ask it first. Allowed requests go on untouched (the guard
// only notes the host in the audit log, once an hour); blocked ones fail at once with
// "not connected to internet", so callers take their usual offline path.
final class JarvisNetworkGuard: URLProtocol, @unchecked Sendable {
    private static let lock = NSLock()
    nonisolated(unsafe) private static var lastLogged: [String: Date] = [:]

    /// Registers the guard for the whole process (AppDelegate, at launch).
    static func install() {
        URLProtocol.registerClass(JarvisNetworkGuard.self)
        JarvisAuditLog.shared.record(.network, "política ativa",
                                     "estritamente local: \(JarvisNetworkPolicy.strictLocal ? "sim" : "não"), integrações remotas: \(JarvisNetworkPolicy.remoteIntegrations ? "sim" : "não")")
    }

    override class func canInit(with request: URLRequest) -> Bool {
        let decision = JarvisNetworkPolicy.decision(for: request.url)
        if let host = request.url?.host, JarvisNetworkPolicy.kind(of: host) != .local {
            note(host: host, blocked: decision == .block)
        }
        return decision == .block   // only blocked requests are handled (and failed) here
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        let error = URLError(.notConnectedToInternet, userInfo: [
            NSLocalizedDescriptionKey: String(localized: "jarvis.security.network.blocked"),
            NSURLErrorFailingURLErrorKey: request.url as Any,
        ])
        client?.urlProtocol(self, didFailWithError: error)
    }

    override func stopLoading() {}

    /// One audit line per host and outcome per hour.
    private static func note(host: String, blocked: Bool) {
        let key = (blocked ? "b:" : "a:") + host
        let now = Date()
        lock.lock()
        let last = lastLogged[key]
        let fresh = last == nil || now.timeIntervalSince(last!) > 3600
        if fresh { lastLogged[key] = now }
        lock.unlock()
        guard fresh else { return }
        JarvisAuditLog.shared.record(.network, blocked ? "conexão bloqueada" : "conexão", host)
    }
}
#endif
