import Foundation

// FORK: Jarvis Security — which outgoing connections Jarvis's own process may make
// (the decision is Foundation only: tests/JarvisSecurityTests.swift; JarvisNetworkGuard applies it).
//
// Three switches, in Ajustes → Segurança e Privacidade:
// - Modo estritamente local (off by default): only this Mac (loopback) is reachable.
// - Integrações remotas (off by default): GitHub, Vercel, Stripe, Notion, Cal.com, Resend, n8n
//   in the cloud, Telegram, crypto exchanges and chains are blocked unless switched on.
// - AI providers (Anthropic, OpenAI, Google…) are reached only with a key you saved yourself.
//
// What it is NOT: a firewall. It covers the requests Jarvis's own code makes through
// URLSession; helper processes (Claude Code, the coucou-brain CLI, the WhatsApp gateway) and
// raw sockets are outside it. See SECURITY_AUDIT.md.
enum JarvisNetworkPolicy {
    static let strictLocalKey = "jarvis.security.strictLocal"
    static let remoteIntegrationsKey = "jarvis.security.remoteIntegrations"

    enum Decision: Equatable, Sendable { case allow, block }
    enum HostKind: String, Sendable { case local, integration, aiProvider, media, other }

    /// Hosts of the remote integrations inherited from Coucou.
    static let integrationHosts: [String] = [
        "api.github.com", "github.com", "api.vercel.com", "api.stripe.com", "api.resend.com", "api.notion.com",
        "api.cal.com", "api.telegram.org", "api.binance.com", "www.okx.com", "api.bybit.com", "api.kraken.com",
        "api.exchange.coinbase.com", "api.coinbase.com", "blockchain.info", "api.trongrid.io", "xrplcluster.com",
        "rest.cosmos.directory", "rpc.mainnet.near.org", "polygon-rpc.com", "mainnet.base.org", "mainnet.optimism.io",
        "arb1.arbitrum.io", "cloudflare-eth.com", "bsc-dataseed.binance.org", "publicnode.com",
    ]
    static let aiProviderHosts: [String] = [
        "api.anthropic.com", "api.openai.com", "generativelanguage.googleapis.com", "api.deepseek.com",
        "dashscope.aliyuncs.com", "api.moonshot.cn", "api.elevenlabs.io",
    ]
    /// Artwork of the music playing, weather: read-only, no account.
    static let mediaHosts: [String] = ["i.scdn.co", "open.spotify.com", "api.open-meteo.com", "geocoding-api.open-meteo.com"]

    static func kind(of host: String) -> HostKind {
        let h = host.lowercased()
        if h == "localhost" || h == "127.0.0.1" || h == "::1" || h == "[::1]" || h.hasSuffix(".localhost") { return .local }
        func matches(_ list: [String]) -> Bool { list.contains { h == $0 || h.hasSuffix("." + $0) } }
        if matches(integrationHosts) { return .integration }
        if matches(aiProviderHosts) { return .aiProvider }
        if matches(mediaHosts) { return .media }
        return .other
    }

    /// The decision for a request to `host` under the given switches.
    static func decision(host: String?, strictLocal: Bool, remoteIntegrations: Bool) -> Decision {
        guard let host, !host.isEmpty else { return .allow }   // file:, data: and the like
        switch kind(of: host) {
        case .local:       return .allow
        case _ where strictLocal: return .block
        case .integration: return remoteIntegrations ? .allow : .block
        case .aiProvider, .media, .other: return .allow
        }
    }

    static var strictLocal: Bool {
        get { UserDefaults.standard.bool(forKey: strictLocalKey) }
        set { UserDefaults.standard.set(newValue, forKey: strictLocalKey) }
    }

    static var remoteIntegrations: Bool {
        get { UserDefaults.standard.bool(forKey: remoteIntegrationsKey) }
        set { UserDefaults.standard.set(newValue, forKey: remoteIntegrationsKey) }
    }

    /// The decision with the current switches.
    static func decision(for url: URL?) -> Decision {
        guard let url, let scheme = url.scheme?.lowercased(), scheme == "http" || scheme == "https" || scheme == "ws" || scheme == "wss" else {
            return .allow
        }
        return decision(host: url.host, strictLocal: strictLocal, remoteIntegrations: remoteIntegrations)
    }
}
