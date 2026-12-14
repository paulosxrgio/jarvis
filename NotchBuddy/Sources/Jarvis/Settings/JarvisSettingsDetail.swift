#if !APPSTORE
import AppKit
import ServiceManagement
import SwiftUI

// FORK: Jarvis — the pages of the Settings window. Jarvis's own pages are native grouped
// forms; Agentes de IA, Voz, Integrações, Memória and Atalhos show Coucou's own sections
// (SettingsView, HubSettingsPage…), unchanged, inside the Jarvis window.

struct JarvisSettingsDetail: View {
    let category: JarvisSettingsCategory

    var body: some View {
        switch category {
        case .general:       JarvisGeneralSettings()
        case .appearance:    JarvisAppearanceSettings()
        case .island:        JarvisIslandSettings()
        case .displays:      JarvisDisplaySettings()
        case .notifications: JarvisNotificationSettings()
        case .agents:
            JarvisSegmentedPage(segments: [
                (String(localized: "jarvis.settings.seg.agents"), AnyView(SettingsView(embeddedSection: "agents"))),
                (String(localized: "jarvis.settings.seg.chat"), AnyView(SettingsView(embeddedSection: "chat"))),
            ])
        case .music:         JarvisMusicSettings()
        case .voice:
            JarvisSegmentedPage(segments: [
                (String(localized: "jarvis.settings.seg.voice"), AnyView(SettingsView(embeddedSection: "voice"))),
                (String(localized: "jarvis.settings.seg.dictation"), AnyView(HubSettingsPage(part: .dictation))),
                (String(localized: "jarvis.settings.seg.meetings"), AnyView(HubSettingsPage(part: .notetaker))),
            ])
        case .integrations:
            JarvisSegmentedPage(segments: [
                (String(localized: "jarvis.settings.seg.services"), AnyView(SettingsView(embeddedSection: "integrations"))),
                (String(localized: "jarvis.settings.seg.pills"), AnyView(SettingsView(embeddedSection: "activepills"))),
            ])
        case .memory:        HubMemorySettingsPage()
        case .shortcuts:     ShortcutsSettingsView()
        case .security:      JarvisSecuritySettings()
        case .performance:   JarvisPerformanceSettings()
        case .updates:       JarvisUpdatesSettings()
        case .about:         JarvisAboutSettings()
        }
    }
}

/// A page made of a few sub-pages, picked with a segmented control at the top.
struct JarvisSegmentedPage: View {
    let segments: [(String, AnyView)]
    @State var index = 0

    var body: some View {
        VStack(spacing: 0) {
            if segments.count > 1 {
                Picker("", selection: $index) {
                    ForEach(segments.indices, id: \.self) { Text(segments[$0].0).tag($0) }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .fixedSize()
                .padding(.vertical, JarvisSpacing.m)
                Divider()
            }
            segments[min(index, segments.count - 1)].1
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
    }
}

private struct Footnote: View {
    let text: String
    var body: some View {
        Text(text).font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
    }
}

// MARK: - Geral

struct JarvisGeneralSettings: View {
    @ObservedObject var state: AppState = .shared
    @State var launchAtLogin = SMAppService.mainApp.status == .enabled
    @State var showInDock = FlowHubController.showInDock
    @State var loginError: String?

    var body: some View {
        Form {
            Section {
                Toggle(String(localized: "jarvis.settings.general.login"), isOn: $launchAtLogin)
                    .onChange(of: launchAtLogin) { _, on in
                        do {
                            if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
                            loginError = nil
                        } catch {
                            loginError = error.localizedDescription
                            launchAtLogin = SMAppService.mainApp.status == .enabled
                        }
                    }
                if let loginError { Footnote(text: loginError) }
                Toggle(String(localized: "jarvis.settings.general.dock"), isOn: $showInDock)
                    .onChange(of: showInDock) { _, on in FlowHubController.showInDock = on }
                Toggle(String(localized: "jarvis.settings.general.sounds"), isOn: $state.soundEnabled)
            } header: {
                Text(String(localized: "jarvis.settings.general.app"))
            }
            Section {
                LabeledContent(String(localized: "jarvis.settings.general.panel")) {
                    Button(String(localized: "jarvis.settings.general.panel.open")) { FlowHubController.shared.show(.dictation) }
                }
                Footnote(text: String(localized: "jarvis.settings.general.panel.footnote"))
            } header: {
                Text(String(localized: "jarvis.settings.general.tools"))
            }
        }
        .formStyle(.grouped)
    }
}

// MARK: - Segurança e Privacidade

struct JarvisSecuritySettings: View {
    @AppStorage(JarvisNetworkPolicy.strictLocalKey) var strictLocal = false
    @AppStorage(JarvisNetworkPolicy.remoteIntegrationsKey) var remoteIntegrations = false
    @AppStorage(JarvisPermissions.microphoneKey) var microphone = false
    @AppStorage(JarvisPermissions.screenCaptureKey) var screenCapture = false
    @ObservedObject var clipboard: JarvisClipboard = .shared
    @State var askClipboardConsent = false
    @State var system: [JarvisPermissions.Item] = []
    @State var audit: [JarvisAuditLog.Entry] = []

    var body: some View {
        Form {
            Section {
                Toggle(String(localized: "jarvis.security.strict"), isOn: $strictLocal)
                    .onChange(of: strictLocal) { _, on in JarvisAuditLog.shared.record(.network, on ? "modo estritamente local ligado" : "modo estritamente local desligado") }
                Toggle(String(localized: "jarvis.security.remote"), isOn: $remoteIntegrations)
                    .disabled(strictLocal)
                    .onChange(of: remoteIntegrations) { _, on in JarvisAuditLog.shared.record(.network, on ? "integrações remotas liberadas" : "integrações remotas bloqueadas") }
                Footnote(text: String(localized: "jarvis.security.network.footnote"))
            } header: { Text(String(localized: "jarvis.security.network")) }

            Section {
                Toggle(String(localized: "jarvis.security.microphone"), isOn: Binding(
                    get: { microphone }, set: { JarvisPermissions.microphoneAllowed = $0; microphone = $0 }))
                Toggle(String(localized: "jarvis.security.screen"), isOn: Binding(
                    get: { screenCapture }, set: { JarvisPermissions.screenCaptureAllowed = $0; screenCapture = $0; HotKeyCenter.shared.registerAll() }))
                Footnote(text: String(localized: "jarvis.security.features.footnote"))
            } header: { Text(String(localized: "jarvis.security.features")) }

            Section {
                ForEach(system) { item in
                    LabeledContent {
                        HStack(spacing: JarvisSpacing.s) {
                            Text(statusText(item.status)).foregroundStyle(item.status == .granted ? Color.green : .secondary)
                            if let url = item.settingsURL {
                                Button(String(localized: "jarvis.security.open-system")) { NSWorkspace.shared.open(url) }
                            }
                        }
                    } label: {
                        Label(item.title, systemImage: item.symbol)
                    }
                }
                Footnote(text: String(localized: "jarvis.security.system.footnote"))
            } header: { Text(String(localized: "jarvis.security.system")) }

            Section {
                Toggle(String(localized: "jarvis.security.clipboard"), isOn: Binding(
                    get: { clipboard.enabled },
                    set: { on in if on { askClipboardConsent = true } else { clipboard.setEnabled(false) } }))
                Toggle(String(localized: "jarvis.security.clipboard.persist"), isOn: $clipboard.persist)
                    .disabled(!clipboard.enabled)
                if clipboard.enabled || !clipboard.clips.isEmpty {
                    ForEach(clipboard.clips.prefix(8)) { clip in
                        HStack {
                            Text(clip.text).lineLimit(1).truncationMode(.tail)
                            Spacer()
                            Button { clipboard.copy(clip) } label: { Image(systemName: "doc.on.doc") }.buttonStyle(.borderless)
                                .help(String(localized: "jarvis.security.clipboard.copy"))
                            Button { clipboard.remove(clip) } label: { Image(systemName: "xmark") }.buttonStyle(.borderless)
                                .help(String(localized: "jarvis.security.clipboard.remove"))
                        }
                    }
                    if clipboard.skippedSensitive > 0 {
                        Footnote(text: String(format: String(localized: "jarvis.security.clipboard.skipped %lld"), clipboard.skippedSensitive))
                    }
                }
                Button(String(localized: "jarvis.security.clipboard.erase"), role: .destructive) { clipboard.eraseAll() }
                    .disabled(clipboard.clips.isEmpty && clipboard.skippedSensitive == 0)
                Footnote(text: String(localized: "jarvis.security.clipboard.footnote"))
            } header: { Text(String(localized: "jarvis.security.clipboard.title")) }

            Section {
                if audit.isEmpty {
                    Footnote(text: String(localized: "jarvis.security.audit.empty"))
                }
                ForEach(Array(audit.prefix(40).enumerated()), id: \.offset) { _, entry in
                    VStack(alignment: .leading, spacing: 2) {
                        HStack {
                            Text(entry.action).font(.body.weight(.medium))
                            Spacer()
                            Text(entry.date, format: .dateTime.day().month().hour().minute()).foregroundStyle(.secondary).monospacedDigit()
                        }
                        if !entry.detail.isEmpty {
                            Text(entry.detail).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                        }
                    }
                }
                HStack {
                    Button(String(localized: "jarvis.security.audit.reveal")) {
                        NSWorkspace.shared.activateFileViewerSelecting([JarvisAuditLog.shared.fileURL])
                    }
                    Button(String(localized: "jarvis.security.audit.clear"), role: .destructive) {
                        JarvisAuditLog.shared.clear(); audit = []
                    }
                }
                Footnote(text: String(localized: "jarvis.security.audit.footnote"))
            } header: { Text(String(localized: "jarvis.security.audit")) }

            Section {
                ForEach([String(localized: "jarvis.security.promise.approvals"), String(localized: "jarvis.security.promise.keychain"),
                         String(localized: "jarvis.security.promise.telemetry"), String(localized: "jarvis.security.promise.backups"),
                         String(localized: "jarvis.security.promise.coucou")], id: \.self) { text in
                    Label(text, systemImage: "checkmark.shield")
                }
                Footnote(text: String(localized: "jarvis.security.promise.footnote"))
            } header: { Text(String(localized: "jarvis.security.promise")) }
        }
        .formStyle(.grouped)
        .onAppear {
            system = JarvisPermissions.systemItems()
            audit = JarvisAuditLog.shared.recent(limit: 40)
        }
        .alert(String(localized: "jarvis.security.clipboard.consent.title"), isPresented: $askClipboardConsent) {
            Button(String(localized: "jarvis.security.clipboard.consent.accept")) { clipboard.setEnabled(true) }
            Button(String(localized: "jarvis.security.clipboard.consent.cancel"), role: .cancel) {}
        } message: {
            Text(String(localized: "jarvis.security.clipboard.consent.body"))
        }
    }

    private func statusText(_ s: JarvisPermissions.Status) -> String {
        switch s {
        case .granted:  return String(localized: "jarvis.security.status.granted")
        case .denied:   return String(localized: "jarvis.security.status.denied")
        case .notAsked: return String(localized: "jarvis.security.status.not-asked")
        case .unknown:  return String(localized: "jarvis.security.status.per-app")
        }
    }
}

// MARK: - Desempenho

/// Live figures of Jarvis's own process, measured once a second while this page is shown.
struct JarvisPerformanceSettings: View {
    @State var cpu: Double = 0
    @State var memoryMB: Double = 0
    @State var lastCPUTime: Double?
    @State var lastDate: Date?

    var body: some View {
        Form {
            Section {
                TimelineView(.periodic(from: .now, by: 1)) { context in
                    VStack(alignment: .leading, spacing: JarvisSpacing.s) {
                        LabeledContent(String(localized: "jarvis.performance.cpu")) {
                            Text(String(format: "%.1f %%", cpu)).monospacedDigit()
                        }
                        LabeledContent(String(localized: "jarvis.performance.memory")) {
                            Text(String(format: "%.0f MB", memoryMB)).monospacedDigit()
                        }
                    }
                    .onChange(of: context.date) { _, now in sample(now) }
                }
                Footnote(text: String(localized: "jarvis.performance.measure.footnote"))
            } header: { Text(String(localized: "jarvis.performance.now")) }
            Section {
                Label(String(localized: "jarvis.performance.events"), systemImage: "cursorarrow.motionlines")
                Label(String(localized: "jarvis.performance.still"), systemImage: "pause.circle")
                Label(String(localized: "jarvis.performance.music"), systemImage: "music.note")
                Label(String(localized: "jarvis.performance.mission"), systemImage: "rectangle.3.group")
            } header: { Text(String(localized: "jarvis.performance.design")) }
        }
        .formStyle(.grouped)
        .onAppear { sample(Date()) }
    }

    /// CPU from getrusage (user + system time of this process), memory from the task's footprint.
    private func sample(_ now: Date) {
        var usage = rusage()
        getrusage(RUSAGE_SELF, &usage)
        let cpuTime = Double(usage.ru_utime.tv_sec) + Double(usage.ru_utime.tv_usec) / 1e6
            + Double(usage.ru_stime.tv_sec) + Double(usage.ru_stime.tv_usec) / 1e6
        if let lastCPUTime, let lastDate, now.timeIntervalSince(lastDate) > 0.2 {
            cpu = max(0, (cpuTime - lastCPUTime) / now.timeIntervalSince(lastDate) * 100)
        }
        lastCPUTime = cpuTime
        lastDate = now
        var info = task_vm_info_data_t()
        var count = mach_msg_type_number_t(MemoryLayout<task_vm_info_data_t>.size / MemoryLayout<natural_t>.size)
        let kr = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), $0, &count)
            }
        }
        if kr == KERN_SUCCESS { memoryMB = Double(info.phys_footprint) / 1_048_576 }
    }
}

// MARK: - Atualizações

struct JarvisUpdatesSettings: View {
    private func info(_ key: String) -> String { Bundle.main.object(forInfoDictionaryKey: key) as? String ?? "—" }

    var body: some View {
        Form {
            Section {
                LabeledContent(String(localized: "jarvis.updates.version")) { Text(info("CFBundleShortVersionString")).monospacedDigit() }
                LabeledContent(String(localized: "jarvis.updates.build")) { Text(info("JarvisGitHash")).monospaced() }
                LabeledContent(String(localized: "jarvis.updates.upstream")) { Text("Coucou " + info("JarvisUpstreamVersion")).monospacedDigit() }
            } header: { Text(String(localized: "jarvis.updates.installed")) }
            Section {
                Footnote(text: String(localized: "jarvis.updates.how"))
                Text(verbatim: "./scripts/jarvis/install.sh").font(.system(.body, design: .monospaced)).textSelection(.enabled)
                Button(String(localized: "jarvis.updates.repo")) {
                    if let url = URL(string: "https://github.com/paulosxrgio/jarvis") { NSWorkspace.shared.open(url) }
                }
            } header: { Text(String(localized: "jarvis.updates.title")) }
        }
        .formStyle(.grouped)
    }
}

// MARK: - Sobre

struct JarvisAboutSettings: View {
    var body: some View {
        Form {
            Section {
                HStack(spacing: JarvisSpacing.l) {
                    Image(nsImage: NSApp.applicationIconImage).resizable().frame(width: 64, height: 64)
                    VStack(alignment: .leading, spacing: JarvisSpacing.xs) {
                        Text(verbatim: Brand.displayName).font(.title2.weight(.semibold))
                        Text(String(format: String(localized: "jarvis.about.version %@"),
                                    Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "—"))
                            .foregroundStyle(.secondary)
                        Text(String(localized: "jarvis.about.tagline")).foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, JarvisSpacing.s)
            }
            Section {
                Footnote(text: String(localized: "jarvis.about.credits"))
            } header: { Text(String(localized: "jarvis.about.credits.title")) }
        }
        .formStyle(.grouped)
    }
}
#endif
