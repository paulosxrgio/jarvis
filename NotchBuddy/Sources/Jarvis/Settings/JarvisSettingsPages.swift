#if !APPSTORE
import AppKit
import SwiftUI

// FORK: Jarvis — the settings pages Coucou doesn't have (Aparência, Dynamic Island, Monitores,
// Música, Notificações), in native grouped forms. The other categories reuse Coucou's pages;
// HubSettingsGroup.jarvis arranges all of them in Jarvis's twelve categories.

/// A footnote under a control, in the system's secondary style.
private struct JarvisFootnote: View {
    let text: String
    var body: some View {
        Text(text).font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
    }
}

// MARK: - Aparência

struct JarvisAppearanceSettings: View {
    var body: some View {
        Form {
            Section {
                LabeledContent(String(localized: "jarvis.settings.appearance.mode")) {
                    Text(String(localized: "jarvis.settings.appearance.mode.value")).foregroundStyle(.secondary)
                }
                LabeledContent(String(localized: "jarvis.settings.appearance.accent")) {
                    Text(String(localized: "jarvis.settings.appearance.accent.value")).foregroundStyle(.secondary)
                }
                LabeledContent(String(localized: "jarvis.settings.appearance.motion")) {
                    Text(String(localized: "jarvis.settings.appearance.motion.value")).foregroundStyle(.secondary)
                }
                LabeledContent(String(localized: "jarvis.settings.appearance.transparency")) {
                    Text(String(localized: "jarvis.settings.appearance.transparency.value")).foregroundStyle(.secondary)
                }
            } header: {
                Text(String(localized: "jarvis.settings.appearance.system"))
            }
        }
        .formStyle(.grouped)
    }
}

// MARK: - Dynamic Island

struct JarvisIslandSettings: View {
    @ObservedObject var state: AppState = .shared
    @ObservedObject var behavior: JarvisIslandBehavior = .shared
    @AppStorage(JarvisCompactKey.agents) var showAgents = true
    @AppStorage(JarvisCompactKey.activity) var showActivity = true
    @AppStorage(JarvisCompactKey.music) var showMusic = true
    @AppStorage(JarvisCompactKey.approvals) var showApprovals = true
    @AppStorage(JarvisCompactKey.notifications) var showNotifications = true

    var body: some View {
        Form {
            Section {
                Toggle(String(localized: "jarvis.settings.island.hover"), isOn: $state.openOnHover)
                Picker(String(localized: "jarvis.settings.island.speed"), selection: Binding(
                    get: { behavior.speed?.rawValue ?? "custom" },
                    set: { if let s = JarvisIslandBehavior.Speed(rawValue: $0) { behavior.apply(s) } })) {
                    ForEach(JarvisIslandBehavior.Speed.allCases) { Text($0.title).tag($0.rawValue) }
                    if behavior.speed == nil { Text(String(localized: "jarvis.island.speed.custom")).tag("custom") }
                }
                .pickerStyle(.segmented)
                .disabled(!state.openOnHover)
                LabeledContent(String(localized: "jarvis.settings.island.open-delay")) {
                    HStack {
                        Slider(value: $behavior.hoverOpenDelayMs, in: JarvisIslandBehavior.openDelayRange, step: 5)
                            .frame(width: 200)
                        Text(verbatim: "\(Int(behavior.hoverOpenDelayMs)) ms").monospacedDigit().frame(width: 64, alignment: .trailing)
                    }
                }
                .disabled(!state.openOnHover)
                LabeledContent(String(localized: "jarvis.settings.island.close-delay")) {
                    HStack {
                        Slider(value: $behavior.hoverCloseDelayMs, in: JarvisIslandBehavior.closeDelayRange, step: 25)
                            .frame(width: 200)
                        Text(verbatim: "\(Int(behavior.hoverCloseDelayMs)) ms").monospacedDigit().frame(width: 64, alignment: .trailing)
                    }
                }
                LabeledContent(String(localized: "jarvis.settings.island.approach")) {
                    HStack {
                        Slider(value: $behavior.approachPt, in: JarvisIslandBehavior.approachRange, step: 2)
                            .frame(width: 200)
                        Text(verbatim: "\(Int(behavior.approachPt)) pt").monospacedDigit().frame(width: 64, alignment: .trailing)
                    }
                }
                .disabled(!state.openOnHover)
                JarvisIslandPreview()
                JarvisFootnote(text: String(localized: "jarvis.settings.island.hover.footnote"))
                Button(String(localized: "jarvis.settings.island.reset")) { behavior.resetDefaults() }
            } header: {
                Text(String(localized: "jarvis.settings.island.behavior"))
            }
            Section {
                Toggle(String(localized: "jarvis.settings.compact.agents"), isOn: $showAgents)
                Toggle(String(localized: "jarvis.settings.compact.activity"), isOn: $showActivity)
                Toggle(String(localized: "jarvis.settings.compact.music"), isOn: $showMusic)
                Toggle(String(localized: "jarvis.settings.compact.notifications"), isOn: $showNotifications)
                Toggle(String(localized: "jarvis.settings.compact.approvals"), isOn: $showApprovals)
                JarvisFootnote(text: String(localized: "jarvis.settings.compact.footnote"))
            } header: {
                Text(String(localized: "jarvis.settings.compact"))
            }
        }
        .formStyle(.grouped)
    }
}

// MARK: - Monitores

struct JarvisDisplaySettings: View {
    @ObservedObject var state: AppState = .shared
    @AppStorage(JarvisWindowBehavior.hideInMissionControlKey) var hideInMissionControl = true
    @State var screens: [JarvisScreenInfo] = []

    var body: some View {
        Form {
            Section {
                Picker(String(localized: "jarvis.settings.displays.screen"), selection: $state.islandDisplay) {
                    Text(String(localized: "jarvis.settings.displays.main")).tag(IslandDisplayChoice.menuBar)
                    Text(String(localized: "jarvis.settings.displays.follow")).tag(IslandDisplayChoice.followMouse)
                    Text(String(localized: "jarvis.settings.displays.notch")).tag(IslandDisplayChoice.notch)
                    Divider()
                    ForEach(screens) { screen in
                        Text(verbatim: screen.name).tag(IslandDisplayChoice.display(uuid: screen.id))
                    }
                }
                Picker(String(localized: "jarvis.settings.displays.position"), selection: $state.islandPlacement) {
                    Text(String(localized: "jarvis.settings.displays.top-center")).tag(IslandPlacement.notch)
                    Divider()
                    Text("island.position.top-left").tag(IslandPlacement.topLeft)
                    Text("island.position.top-right").tag(IslandPlacement.topRight)
                    Text("island.position.bottom-left").tag(IslandPlacement.bottomLeft)
                    Text("island.position.bottom-right").tag(IslandPlacement.bottomRight)
                }
                JarvisFootnote(text: String(localized: "jarvis.settings.displays.footnote"))
            } header: {
                Text(String(localized: "jarvis.settings.displays.where"))
            }
            Section {
                Toggle(String(localized: "jarvis.settings.displays.mission-control"), isOn: $hideInMissionControl)
                    .onChange(of: hideInMissionControl) { _, on in JarvisWindowBehavior.hideInMissionControl = on }
                JarvisFootnote(text: String(localized: "jarvis.settings.displays.mission-control.footnote"))
            } header: {
                Text(String(localized: "jarvis.settings.displays.spaces"))
            }
            ForEach(screens) { screen in
                JarvisScreenProfileSection(screen: screen)
            }
        }
        .formStyle(.grouped)
        .onAppear { screens = JarvisScreenInfo.all() }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didChangeScreenParametersNotification)) { _ in
            screens = JarvisScreenInfo.all()
        }
    }
}

/// One screen's island settings: visible, position, size and scale (JarvisDisplayProfiles).
struct JarvisScreenProfileSection: View {
    let screen: JarvisScreenInfo
    @State var profile = JarvisDisplayProfile()
    @State var loaded = false

    var body: some View {
        Section {
            Toggle(String(localized: "jarvis.settings.displays.visible"), isOn: $profile.visible)
            LabeledContent(String(localized: "jarvis.settings.displays.offset")) {
                HStack {
                    Slider(value: $profile.offsetX, in: -Double(screen.points.width / 2)...Double(screen.points.width / 2), step: 10)
                        .frame(width: 200)
                    Text(verbatim: "\(Int(profile.offsetX)) pt").monospacedDigit().frame(width: 64, alignment: .trailing)
                    Button(String(localized: "jarvis.settings.displays.center")) { profile.offsetX = 0 }
                        .disabled(profile.offsetX == 0)
                }
            }
            if !screen.hasNotch {
                LabeledContent(String(localized: "jarvis.settings.displays.width")) {
                    HStack {
                        Slider(value: $profile.width, in: JarvisDisplayProfile.widthRange, step: 4).frame(width: 200)
                        Text(verbatim: "\(Int(profile.width)) pt").monospacedDigit().frame(width: 64, alignment: .trailing)
                    }
                }
                LabeledContent(String(localized: "jarvis.settings.displays.height")) {
                    HStack {
                        Slider(value: $profile.height, in: JarvisDisplayProfile.heightRange, step: 1).frame(width: 200)
                        Text(verbatim: "\(Int(profile.height)) pt").monospacedDigit().frame(width: 64, alignment: .trailing)
                    }
                }
                LabeledContent(String(localized: "jarvis.settings.displays.scale")) {
                    HStack {
                        Slider(value: $profile.scale, in: JarvisDisplayProfile.scaleRange, step: 0.05).frame(width: 200)
                        Text(verbatim: "\(Int((profile.scale * 100).rounded())) %").monospacedDigit().frame(width: 64, alignment: .trailing)
                    }
                }
            } else {
                JarvisFootnote(text: String(localized: "jarvis.settings.displays.notch-size"))
            }
            Button(String(localized: "jarvis.settings.displays.reset")) { profile = JarvisDisplayProfile() }
        } header: {
            HStack(spacing: 6) {
                Image(systemName: screen.hasNotch ? "laptopcomputer" : "display")
                Text(verbatim: screen.name)
                Spacer()
                Text(verbatim: screen.summary).foregroundStyle(.secondary).monospacedDigit()
            }
        }
        .onAppear {
            profile = JarvisDisplayProfiles.profile(for: screen.id)
            loaded = true
        }
        .onChange(of: profile) { _, new in
            guard loaded else { return }
            JarvisDisplayProfiles.save(new, for: screen.id)
        }
    }
}

/// A connected screen, as the Monitores page lists it.
struct JarvisScreenInfo: Identifiable, Equatable {
    let id: String
    let name: String
    let points: CGSize
    let scale: CGFloat
    let hasNotch: Bool

    /// 21:9 and wider.
    var isUltrawide: Bool { points.height > 0 && points.width / points.height >= 2.2 }

    /// "3440 × 1440 pt · 1x · ultrawide"
    var summary: String {
        var parts = ["\(Int(points.width)) × \(Int(points.height)) pt", "\(Int(scale))x"]
        if hasNotch { parts.append(String(localized: "jarvis.settings.displays.has-notch")) }
        if isUltrawide { parts.append(String(localized: "jarvis.settings.displays.ultrawide")) }
        return parts.joined(separator: " · ")
    }

    @MainActor
    static func all() -> [JarvisScreenInfo] {
        NSScreen.screens.compactMap { s in
            guard let uuid = IslandWindowController.displayUUID(s) else { return nil }
            return JarvisScreenInfo(id: uuid, name: s.localizedName, points: s.frame.size,
                                    scale: s.backingScaleFactor, hasNotch: s.safeAreaInsets.top > 0)
        }
    }
}

// MARK: - Música

struct JarvisMusicSettings: View {
    @ObservedObject var spotify: SpotifyController = .shared
    @AppStorage(JarvisMusicSources.spotifyKey) var spotifyOn = true
    @AppStorage(JarvisMusicSources.appleMusicKey) var appleMusicOn = true

    private func binding(_ value: Binding<Bool>) -> Binding<Bool> {
        Binding(get: { value.wrappedValue },
                set: { value.wrappedValue = $0
                       NotificationCenter.default.post(name: JarvisMusicSources.changedNotification, object: nil) })
    }

    var body: some View {
        Form {
            Section {
                Toggle(isOn: binding($spotifyOn)) {
                    HStack(spacing: 8) { BrandIcon(brand: .spotify, size: 20); Text(verbatim: "Spotify") }
                }
                .disabled(!spotify.isInstalled)
                Toggle(isOn: binding($appleMusicOn)) {
                    HStack(spacing: 8) { BrandIcon(brand: .appleMusic, size: 20); Text(String(localized: "jarvis.settings.music.apple")) }
                }
                JarvisFootnote(text: String(localized: "jarvis.settings.music.footnote"))
            } header: {
                Text(String(localized: "jarvis.settings.music.players"))
            }
            if spotify.automationDenied {
                Section {
                    JarvisFootnote(text: String(localized: "jarvis.music.automation.body"))
                    Button(String(localized: "jarvis.music.automation.open")) { spotify.openAutomationSettings() }
                } header: {
                    Text(String(localized: "jarvis.music.automation.title"))
                }
            }
        }
        .formStyle(.grouped)
    }
}

// MARK: - Notificações

struct JarvisNotificationSettings: View {
    @ObservedObject var log: JarvisNotificationLog = .shared
    @AppStorage(JarvisCompactKey.notifications) var showBadge = true

    var body: some View {
        Form {
            Section {
                Toggle(String(localized: "jarvis.settings.notifications.badge"), isOn: $showBadge)
                LabeledContent(String(localized: "jarvis.settings.notifications.kept")) {
                    Text(verbatim: "\(log.entries.count) / \(JarvisNotificationRules.capacity)").monospacedDigit().foregroundStyle(.secondary)
                }
                Button(String(localized: "jarvis.notifications.clear"), role: .destructive) { log.clear() }
                    .disabled(log.entries.isEmpty)
                JarvisFootnote(text: String(localized: "jarvis.settings.notifications.footnote"))
            } header: {
                Text(String(localized: "jarvis.settings.notifications.island"))
            }
        }
        .formStyle(.grouped)
    }
}
#endif
