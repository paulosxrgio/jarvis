#if !APPSTORE
import AppKit
import SwiftUI

// FORK: Jarvis — its own Settings window, replacing the settings pages of Coucou's window.
//
// A native NavigationSplitView: a fixed sidebar in three groups (Personalização,
// Funcionalidades, Sistema) with System Settings–style icons, a search field that finds a
// category by its name or by the controls it holds, and one grouped form per category. On
// macOS 26 the sidebar takes the system's Liquid Glass by itself.

enum JarvisSettingsGroup: String, CaseIterable, Identifiable {
    case personalization, features, system
    var id: String { rawValue }
    var title: String {
        switch self {
        case .personalization: return String(localized: "jarvis.settings.group2.personalization")
        case .features:        return String(localized: "jarvis.settings.group2.features")
        case .system:          return String(localized: "jarvis.settings.group2.system")
        }
    }
}

enum JarvisSettingsCategory: String, CaseIterable, Identifiable, Hashable {
    case general, appearance, island, displays, notifications
    case agents, music, voice, integrations, memory, shortcuts
    case security, performance, updates, about
    var id: String { rawValue }

    var group: JarvisSettingsGroup {
        switch self {
        case .general, .appearance, .island, .displays, .notifications: return .personalization
        case .agents, .music, .voice, .integrations, .memory, .shortcuts: return .features
        case .security, .performance, .updates, .about: return .system
        }
    }

    var title: String {
        switch self {
        case .general: return String(localized: "jarvis.settings.cat.general")
        case .appearance: return String(localized: "jarvis.settings.cat.appearance")
        case .island: return String(localized: "jarvis.settings.cat.island")
        case .displays: return String(localized: "jarvis.settings.cat.displays")
        case .notifications: return String(localized: "jarvis.settings.cat.notifications")
        case .agents: return String(localized: "jarvis.settings.cat.agents")
        case .music: return String(localized: "jarvis.settings.cat.music")
        case .voice: return String(localized: "jarvis.settings.cat.voice")
        case .integrations: return String(localized: "jarvis.settings.cat.integrations")
        case .memory: return String(localized: "jarvis.settings.cat.memory")
        case .shortcuts: return String(localized: "jarvis.settings.cat.shortcuts")
        case .security: return String(localized: "jarvis.settings.cat.security")
        case .performance: return String(localized: "jarvis.settings.cat.performance")
        case .updates: return String(localized: "jarvis.settings.cat.updates")
        case .about: return String(localized: "jarvis.settings.cat.about")
        }
    }

    var symbol: String {
        switch self {
        case .general:       return "gearshape"
        case .appearance:    return "paintbrush"
        case .island:        return "capsule"
        case .displays:      return "display.2"
        case .notifications: return "bell"
        case .agents:        return "sparkles"
        case .music:         return "music.note"
        case .voice:         return "mic"
        case .integrations:  return "puzzlepiece.extension"
        case .memory:        return "brain"
        case .shortcuts:     return "keyboard"
        case .security:      return "hand.raised"
        case .performance:   return "gauge.with.dots.needle.33percent"
        case .updates:       return "arrow.triangle.2.circlepath"
        case .about:         return "info.circle"
        }
    }

    /// The tile colour behind the symbol (System Settings style, system palette).
    var tint: Color {
        switch self {
        case .general, .updates, .about: return Color(nsColor: .systemGray)
        case .appearance:    return Color(nsColor: .systemIndigo)
        case .island:        return Color(nsColor: .labelColor)
        case .displays:      return Color(nsColor: .systemBlue)
        case .notifications: return Color(nsColor: .systemRed)
        case .agents:        return Color(nsColor: .systemOrange)
        case .music:         return Color(nsColor: .systemPink)
        case .voice:         return Color(nsColor: .systemPurple)
        case .integrations:  return Color(nsColor: .systemTeal)
        case .memory:        return Color(nsColor: .systemBrown)
        case .shortcuts:     return Color(nsColor: .systemGray)
        case .security:      return Color(nsColor: .systemBlue)
        case .performance:   return Color(nsColor: .systemGreen)
        }
    }

    /// Words the search matches besides the title (the controls of the page).
    var keywords: String {
        switch self {
        case .general: return String(localized: "jarvis.settings.cat.general.keywords")
        case .appearance: return String(localized: "jarvis.settings.cat.appearance.keywords")
        case .island: return String(localized: "jarvis.settings.cat.island.keywords")
        case .displays: return String(localized: "jarvis.settings.cat.displays.keywords")
        case .notifications: return String(localized: "jarvis.settings.cat.notifications.keywords")
        case .agents: return String(localized: "jarvis.settings.cat.agents.keywords")
        case .music: return String(localized: "jarvis.settings.cat.music.keywords")
        case .voice: return String(localized: "jarvis.settings.cat.voice.keywords")
        case .integrations: return String(localized: "jarvis.settings.cat.integrations.keywords")
        case .memory: return String(localized: "jarvis.settings.cat.memory.keywords")
        case .shortcuts: return String(localized: "jarvis.settings.cat.shortcuts.keywords")
        case .security: return String(localized: "jarvis.settings.cat.security.keywords")
        case .performance: return String(localized: "jarvis.settings.cat.performance.keywords")
        case .updates: return String(localized: "jarvis.settings.cat.updates.keywords")
        case .about: return String(localized: "jarvis.settings.cat.about.keywords")
        }
    }

    /// Coucou's settings section names ("agents", "voice"…) → a category, for old links.
    static func from(section: String?) -> JarvisSettingsCategory {
        switch section?.split(separator: ".").first.map(String.init) {
        case "agents", "chat": return .agents
        case "integrations", "activepills": return .integrations
        case "voice": return .voice
        case "shortcuts": return .shortcuts
        default: return .general
        }
    }

    /// Accent- and case-insensitive search over title and keywords.
    func matches(_ query: String) -> Bool {
        let q = query.trimmingCharacters(in: .whitespaces).folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
        guard !q.isEmpty else { return true }
        let hay = (title + " " + keywords).folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
        return q.split(separator: " ").allSatisfy { hay.contains($0) }
    }
}

@MainActor
final class JarvisSettingsModel: ObservableObject {
    @Published var selection: JarvisSettingsCategory? = .general
    @Published var query = ""
}

/// The System Settings–style icon of a category.
struct JarvisSettingsIcon: View {
    let category: JarvisSettingsCategory
    var body: some View {
        Image(systemName: category.symbol)
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: 22, height: 22)
            .background(RoundedRectangle(cornerRadius: 5, style: .continuous).fill(category.tint.gradient))
    }
}

struct JarvisSettingsRoot: View {
    @ObservedObject var model: JarvisSettingsModel

    var body: some View {
        NavigationSplitView {
            List(selection: $model.selection) {
                ForEach(JarvisSettingsGroup.allCases) { group in
                    let items = JarvisSettingsCategory.allCases.filter { $0.group == group && $0.matches(model.query) }
                    if !items.isEmpty {
                        Section(group.title) {
                            ForEach(items) { category in
                                NavigationLink(value: category) {
                                    Label { Text(category.title) } icon: { JarvisSettingsIcon(category: category) }
                                }
                            }
                        }
                    }
                }
            }
            .listStyle(.sidebar)
            .searchable(text: $model.query, placement: .sidebar, prompt: Text(String(localized: "jarvis.settings.search")))
            .navigationSplitViewColumnWidth(min: 210, ideal: 230, max: 280)
        } detail: {
            Group {
                if let category = model.selection {
                    JarvisSettingsDetail(category: category)
                        .id(category)
                        .navigationTitle(category.title)
                } else {
                    ContentUnavailableView(String(localized: "jarvis.settings.empty"), systemImage: "magnifyingglass")
                }
            }
            .frame(minWidth: 520, maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .onChange(of: model.query) { _, q in
            // The first match is shown while typing.
            if let current = model.selection, current.matches(q) { return }
            model.selection = JarvisSettingsCategory.allCases.first { $0.matches(q) }
        }
    }
}

/// Opens and keeps the one Settings window.
@MainActor
final class JarvisSettingsWindowController {
    static let shared = JarvisSettingsWindowController()
    let model = JarvisSettingsModel()
    private var window: NSWindow?

    func show(_ category: JarvisSettingsCategory? = nil) {
        if let category { model.selection = category; model.query = "" }
        if let window {
            window.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }
        let win = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 920, height: 640),
                           styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
                           backing: .buffered, defer: false)
        win.title = String(localized: "jarvis.settings.window")
        win.titlebarAppearsTransparent = true
        win.toolbarStyle = .unified
        win.contentViewController = NSHostingController(rootView: JarvisSettingsRoot(model: model))
        win.contentMinSize = NSSize(width: 820, height: 560)
        win.isReleasedWhenClosed = false
        win.setFrameAutosaveName("JarvisSettings")
        if !win.setFrameUsingName("JarvisSettings") { win.center() }
        window = win
        win.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}
#endif
