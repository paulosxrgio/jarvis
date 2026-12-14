#if !APPSTORE
import AppKit
import SwiftUI

// FORK: Jarvis — one place for the icons of agents, apps and services.
//
// Agent, provider and editor are different things: a Claude Code session running in VS Code
// shows the Claude Code mark, with VS Code (or the terminal) only as a small host badge.
// Coucou's pill ids stay what they are (hooks, Keychain and preferences depend on them):
// JarvisBrand.forPill maps them.
//
// Where an icon comes from, in order:
// 1. a file you put in ~/Library/Application Support/Jarvis/Icons/<brand id>.png|pdf|svg;
// 2. the installed app's own icon (NSWorkspace), for brands that are apps;
// 3. the official mark shipped in the asset catalog (simple-icons, CC0), on a tile of its colour;
// 4. an SF Symbol on a neutral tile.
// Everything is drawn on the macOS icon grid (the tile is 80.5 % of the frame, like an app
// icon's body), so app icons and marks line up in a row.

enum JarvisBrandKind: String, Sendable {
    case agent, app, editor, terminal, provider, service
}

struct JarvisBrand: Hashable, Sendable, Identifiable {
    let id: String
    let name: String
    let kind: JarvisBrandKind
    /// Apps whose icon stands for the brand (the first one installed wins).
    var bundleIDs: [String] = []
    /// App names looked up in /Applications when the bundle id is unknown.
    var appNames: [String] = []
    /// Asset catalog mark ("brand.<id>"), when there is one.
    var mark: String? = nil
    /// SF Symbol used when nothing else is available.
    var symbol: String = "app"

    var tileColor: Color {
        if let hex = BrandColors.hex[mark?.replacingOccurrences(of: "brand.", with: "") ?? id] {
            return Color(hex: "#" + hex)
        }
        return Color(red: 0.23, green: 0.23, blue: 0.24)
    }
}

extension JarvisBrand {
    // Agents
    static let claudeCode = JarvisBrand(id: "claudecode", name: "Claude Code", kind: .agent, mark: "brand.claudecode", symbol: "terminal")
    static let codex = JarvisBrand(id: "codex", name: "Codex", kind: .agent, bundleIDs: ["com.openai.codex"], appNames: ["Codex"],
                                   symbol: "chevron.left.forwardslash.chevron.right")
    static let geminiCLI = JarvisBrand(id: "gemini", name: "Gemini CLI", kind: .agent, mark: "brand.gemini", symbol: "sparkle")
    static let copilot = JarvisBrand(id: "copilot", name: "Copilot CLI", kind: .agent, mark: "brand.copilot", symbol: "terminal")
    static let openCode = JarvisBrand(id: "opencode", name: "OpenCode", kind: .agent, mark: "brand.opencode", symbol: "terminal")
    static let amp = JarvisBrand(id: "amp", name: "Amp", kind: .agent, appNames: ["Amp"], symbol: "bolt")
    static let hermes = JarvisBrand(id: "hermes", name: "Hermes", kind: .agent, symbol: "paperplane")
    static let muse = JarvisBrand(id: "muse", name: "Muse Code", kind: .agent, symbol: "terminal")
    // Apps
    static let claudeDesktop = JarvisBrand(id: "claude-desktop", name: "Claude", kind: .app,
                                           bundleIDs: ["com.anthropic.claudefordesktop"], appNames: ["Claude"],
                                           mark: "brand.claude", symbol: "bubble.left")
    static let chatGPT = JarvisBrand(id: "chatgpt", name: "ChatGPT", kind: .app, bundleIDs: ["com.openai.chat"],
                                     appNames: ["ChatGPT"], symbol: "bubble.left")
    // Editors
    static let vsCode = JarvisBrand(id: "vscode", name: "VS Code", kind: .editor, bundleIDs: ["com.microsoft.VSCode"],
                                    appNames: ["Visual Studio Code"], symbol: "chevron.left.forwardslash.chevron.right")
    static let cursor = JarvisBrand(id: "cursor", name: "Cursor", kind: .editor, bundleIDs: ["com.todesktop.230313mzl4w4u92"],
                                    appNames: ["Cursor"], mark: "brand.cursor", symbol: "cursorarrow")
    static let antigravity = JarvisBrand(id: "antigravity", name: "Antigravity", kind: .editor, appNames: ["Antigravity"],
                                         symbol: "chevron.left.forwardslash.chevron.right")
    static let windsurf = JarvisBrand(id: "windsurf", name: "Windsurf", kind: .editor, appNames: ["Windsurf"], mark: "brand.windsurf")
    static let zed = JarvisBrand(id: "zed", name: "Zed", kind: .editor, bundleIDs: ["dev.zed.Zed"], appNames: ["Zed"], mark: "brand.zed")
    // Terminals
    static let terminal = JarvisBrand(id: "terminal", name: "Terminal", kind: .terminal, bundleIDs: ["com.apple.Terminal"], symbol: "terminal")
    static let iTerm = JarvisBrand(id: "iterm2", name: "iTerm", kind: .terminal, bundleIDs: ["com.googlecode.iterm2"], mark: "brand.iterm2", symbol: "terminal")
    static let warp = JarvisBrand(id: "warp", name: "Warp", kind: .terminal, bundleIDs: ["dev.warp.Warp-Stable", "dev.warp.Warp"], mark: "brand.warp", symbol: "terminal")
    static let ghostty = JarvisBrand(id: "ghostty", name: "Ghostty", kind: .terminal, bundleIDs: ["com.mitchellh.ghostty"], mark: "brand.ghostty", symbol: "terminal")
    // AI providers (chat)
    static let anthropic = JarvisBrand(id: "anthropic", name: "Anthropic", kind: .provider, mark: "brand.anthropic", symbol: "sparkle")
    static let openAI = JarvisBrand(id: "openai", name: "OpenAI", kind: .provider, bundleIDs: ["com.openai.chat"], symbol: "sparkle")
    static let googleAI = JarvisBrand(id: "google-ai", name: "Google AI", kind: .provider, mark: "brand.gemini", symbol: "sparkle")
    static let ollama = JarvisBrand(id: "ollama", name: "Ollama", kind: .provider, bundleIDs: ["com.electron.ollama"], appNames: ["Ollama"],
                                    mark: "brand.ollama", symbol: "cpu")
    static let lmStudio = JarvisBrand(id: "lmstudio", name: "LM Studio", kind: .provider, bundleIDs: ["ai.elementlabs.lmstudio"],
                                      appNames: ["LM Studio"], symbol: "cpu")
    // Services
    static let spotify = JarvisBrand(id: "spotify", name: "Spotify", kind: .service, bundleIDs: ["com.spotify.client"], mark: "brand.spotify", symbol: "music.note")
    static let appleMusic = JarvisBrand(id: "applemusic", name: "Música", kind: .service, bundleIDs: ["com.apple.Music"], mark: "brand.applemusic", symbol: "music.note")
    static let yandexMusic = JarvisBrand(id: "yandexmusic", name: "Yandex Music", kind: .service, appNames: ["Yandex Music"], symbol: "music.note")
    static let github = JarvisBrand(id: "github", name: "GitHub", kind: .service, mark: "brand.github", symbol: "chevron.left.forwardslash.chevron.right")
    static let vercel = JarvisBrand(id: "vercel", name: "Vercel", kind: .service, mark: "brand.vercel", symbol: "triangle.fill")
    static let notion = JarvisBrand(id: "notion", name: "Notion", kind: .service, bundleIDs: ["notion.id"], mark: "brand.notion", symbol: "doc.text")
    static let stripe = JarvisBrand(id: "stripe", name: "Stripe", kind: .service, mark: "brand.stripe", symbol: "creditcard")
    static let n8n = JarvisBrand(id: "n8n", name: "n8n", kind: .service, mark: "brand.n8n", symbol: "point.3.connected.trianglepath.dotted")
    static let calcom = JarvisBrand(id: "calcom", name: "Cal.com", kind: .service, mark: "brand.calcom", symbol: "calendar")
    static let resend = JarvisBrand(id: "resend", name: "Resend", kind: .service, mark: "brand.resend", symbol: "envelope")
    static let obsidian = JarvisBrand(id: "obsidian", name: "Obsidian", kind: .app, bundleIDs: ["md.obsidian"], appNames: ["Obsidian"],
                                      mark: "brand.obsidian", symbol: "doc.text")
    static let mail = JarvisBrand(id: "mail", name: "Mail", kind: .app, bundleIDs: ["com.apple.mail"], symbol: "envelope")
    static let telegram = JarvisBrand(id: "telegram", name: "Telegram", kind: .service, bundleIDs: ["ru.keepcoder.Telegram"], mark: "brand.telegram", symbol: "paperplane")
    static let whatsapp = JarvisBrand(id: "whatsapp", name: "WhatsApp", kind: .service, bundleIDs: ["net.whatsapp.WhatsApp"], mark: "brand.whatsapp", symbol: "message")
    static let crypto = JarvisBrand(id: "crypto", name: "Cripto", kind: .service, mark: "brand.bitcoin", symbol: "bitcoinsign.circle")
    static let pomodoro = JarvisBrand(id: "pomodoro", name: "Pomodoro", kind: .service, symbol: "timer")
    static let portfolio = JarvisBrand(id: "portfolio", name: "Portfólio", kind: .service, symbol: "chart.line.uptrend.xyaxis")
    static let unknown = JarvisBrand(id: "unknown", name: "App", kind: .app, symbol: "app")

    /// The brand of a pill. Coucou's "integration_claude" pill is named after VS Code (where
    /// you code) but carries Claude Code sessions: the agent is what the icon shows.
    static func forPill(_ pillId: String) -> JarvisBrand {
        switch PillCatalog.basePillId(pillId) {
        case "integration_claude":       return .claudeCode
        case "agent_cursor":             return .cursor
        case "agent_antigravity":        return .antigravity
        case "agent_codex":              return .codex
        case "agent_gemini":             return .geminiCLI
        case "agent_copilot":            return .copilot
        case "agent_muse":               return .muse
        case "agent_opencode":           return .openCode
        case "agent_amp":                return .amp
        case "agent_hermes":             return .hermes
        case "agent_claude-desktop":     return .claudeDesktop
        case "ai_anthropic":             return .anthropic
        case "ai_google":                return .googleAI
        case "ai_openai":                return .openAI
        case "ai_ollama":                return .ollama
        case "ai_lmstudio":              return .lmStudio
        case "integration_resend":       return .resend
        case "integration_n8n":          return .n8n
        case "integration_vercel":       return .vercel
        case "integration_github":       return .github
        case "integration_notion":       return .notion
        case "integration_calcom":       return .calcom
        case "integration_stripe":       return .stripe
        case "integration_music":        return .appleMusic
        case "integration_spotify":      return .spotify
        case "integration_yandex_music": return .yandexMusic
        case "integration_mail":         return .mail
        case "integration_whatsapp":     return .whatsapp
        case "integration_crypto":       return .crypto
        case "integration_coucoudoro":   return .pomodoro
        case "integration_portfolio":    return .portfolio
        default:                         return .unknown
        }
    }

    /// Where a session runs, from the app the hook reported (terminal or editor).
    /// nil when unknown. A Claude Code session with no host app runs in VS Code.
    static func host(bundleID: String?, pillId: String) -> JarvisBrand? {
        guard let bundleID else {
            return PillCatalog.basePillId(pillId) == "integration_claude" ? .vsCode : nil
        }
        let all: [JarvisBrand] = [.terminal, .iTerm, .warp, .ghostty, .vsCode, .cursor, .zed, .windsurf, .antigravity]
        if let known = all.first(where: { $0.bundleIDs.contains(bundleID) }) { return known }
        return JarvisBrand(id: bundleID, name: bundleID, kind: .terminal, bundleIDs: [bundleID], symbol: "terminal")
    }
}

// MARK: - Resolution

/// Finds and caches the image of each brand. App icons come from NSWorkspace once per
/// launch (and again when an app is installed or removed).
@MainActor
final class BrandIconStore {
    static let shared = BrandIconStore()

    enum Resolved {
        /// A full icon (an app's, or a file you provided): drawn as it is.
        case icon(NSImage)
        /// A monochrome mark from the asset catalog, drawn white on its tile.
        case mark(String)
        /// An SF Symbol on a neutral tile.
        case symbol(String)
    }

    private var cache: [String: Resolved] = [:]
    private var observers: [NSObjectProtocol] = []

    static var overridesDirectory: URL {
        Brand.supportDirectory.appendingPathComponent("Icons", isDirectory: true)
    }

    private init() {
        let nc = NSWorkspace.shared.notificationCenter
        for name in [NSWorkspace.didLaunchApplicationNotification, NSWorkspace.didTerminateApplicationNotification] {
            observers.append(nc.addObserver(forName: name, object: nil, queue: .main) { _ in
                MainActor.assumeIsolated { BrandIconStore.shared.cache.removeAll() }
            })
        }
    }

    func resolve(_ brand: JarvisBrand) -> Resolved {
        if let hit = cache[brand.id] { return hit }
        let result = lookUp(brand)
        cache[brand.id] = result
        return result
    }

    private func lookUp(_ brand: JarvisBrand) -> Resolved {
        // 1. Your own file.
        for ext in ["png", "pdf", "svg", "icns"] {
            let url = Self.overridesDirectory.appendingPathComponent("\(brand.id).\(ext)")
            if FileManager.default.fileExists(atPath: url.path), let image = NSImage(contentsOf: url) {
                return .icon(image)
            }
        }
        // 2. The installed app.
        if let url = installedApp(brand) {
            return .icon(NSWorkspace.shared.icon(forFile: url.path))
        }
        // 3. The shipped mark.
        if let mark = brand.mark, NSImage(named: mark) != nil {
            return .mark(mark)
        }
        // 4. A symbol.
        return .symbol(brand.symbol)
    }

    private func installedApp(_ brand: JarvisBrand) -> URL? {
        for id in brand.bundleIDs {
            if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: id) { return url }
        }
        for name in brand.appNames {
            for base in ["/Applications", NSHomeDirectory() + "/Applications"] {
                let path = "\(base)/\(name).app"
                if FileManager.default.fileExists(atPath: path) { return URL(fileURLWithPath: path) }
            }
        }
        return nil
    }
}

// MARK: - View

/// The icon of an agent, app or service, at any size, on the macOS icon grid.
struct BrandIcon: View {
    let brand: JarvisBrand
    var size: CGFloat = JarvisIconSize.row

    var body: some View {
        let tile = size * 0.805
        let radius = tile * JarvisRadius.iconRatio
        Group {
            switch BrandIconStore.shared.resolve(brand) {
            case .icon(let image):
                Image(nsImage: image)
                    .resizable()
                    .interpolation(.high)
                    .aspectRatio(contentMode: .fit)
            case .mark(let name):
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(brand.tileColor)
                    .overlay(
                        RoundedRectangle(cornerRadius: radius, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.12), lineWidth: 0.5)
                    )
                    .overlay(
                        Image(name)
                            .renderingMode(.template)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .foregroundStyle(.white)
                            .frame(width: tile * 0.56, height: tile * 0.56)
                    )
                    .frame(width: tile, height: tile)
            case .symbol(let symbol):
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(Color(red: 0.23, green: 0.23, blue: 0.24))
                    .overlay(
                        Image(systemName: symbol)
                            .font(.system(size: tile * 0.48, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.9))
                    )
                    .frame(width: tile, height: tile)
            }
        }
        .frame(width: size, height: size)
        .accessibilityLabel(Text(verbatim: brand.name))
    }
}

/// An agent's icon with the app it runs in as a small badge (bottom right).
struct AgentIcon: View {
    let agent: JarvisBrand
    var host: JarvisBrand? = nil
    var size: CGFloat = JarvisIconSize.card

    var body: some View {
        BrandIcon(brand: agent, size: size)
            .overlay(alignment: .bottomTrailing) {
                if let host, host.id != agent.id {
                    BrandIcon(brand: host, size: size * 0.5)
                        .background(Circle().fill(Color.black).frame(width: size * 0.46, height: size * 0.46))
                        .offset(x: size * 0.08, y: size * 0.08)
                }
            }
    }
}

/// Agents stacked with a slight overlap, and "+N" for the rest (the compact island).
struct AgentIconStack: View {
    let brands: [JarvisBrand]
    var size: CGFloat = JarvisIconSize.compact
    var maxVisible: Int = 3

    var body: some View {
        let shown = Array(brands.prefix(maxVisible))
        let extra = brands.count - shown.count
        HStack(spacing: -size * 0.28) {
            ForEach(Array(shown.enumerated()), id: \.offset) { index, brand in
                BrandIcon(brand: brand, size: size)
                    .background(Circle().fill(Color.black).frame(width: size * 0.9, height: size * 0.9))
                    .zIndex(Double(shown.count - index))
            }
            if extra > 0 {
                Text(verbatim: "+\(extra)")
                    .font(JarvisFont.micro)
                    .foregroundStyle(JarvisIslandColor.textSecondary)
                    .padding(.leading, size * 0.36)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(brands.map(\.name).joined(separator: ", ")))
    }
}
#endif
