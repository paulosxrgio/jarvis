#if !APPSTORE
import AppKit
import SwiftUI

// FORK: Jarvis — Spotify and Apple Music in the island (SpotifyController, MusicController).
//
// Spotify gives the track, the artwork, the position, the volume and whether it plays; Apple
// Music gives the title, the artist and the album only (no artwork, no position): the card
// shows what the app really knows. Nothing is polled; the position ticks once a second only
// while the card is on screen and the music plays.

/// What is playing now, from either player.
@MainActor
struct JarvisNowPlaying {
    enum Source { case spotify, appleMusic }
    let source: Source
    let title: String
    let artist: String
    let album: String
    let isPlaying: Bool
    let duration: Double?
    let artwork: NSImage?

    var brand: JarvisBrand { source == .spotify ? .spotify : .appleMusic }

    static func current(spotify: SpotifyController = .shared, music: MusicController = .shared) -> JarvisNowPlaying? {
        if let t = spotify.track, !t.isAd {
            return JarvisNowPlaying(source: .spotify, title: t.title, artist: t.artist, album: t.album,
                                    isPlaying: spotify.isPlaying, duration: t.duration > 0 ? t.duration : nil,
                                    artwork: spotify.artwork)
        }
        if let title = music.trackTitle {
            return JarvisNowPlaying(source: .appleMusic, title: title, artist: music.artist ?? "", album: music.album ?? "",
                                    isPlaying: true, duration: nil, artwork: nil)
        }
        return nil
    }

    func playPause() {
        if source == .spotify { SpotifyController.shared.playPause() } else { MusicController.shared.playPause() }
    }
    func next() {
        if source == .spotify { SpotifyController.shared.nextTrack() } else { MusicController.shared.nextTrack() }
    }
    func previous() {
        if source == .spotify { SpotifyController.shared.previousTrack() } else { MusicController.shared.previousTrack() }
    }
}

/// Album artwork, or the player's icon when there is none.
struct JarvisArtwork: View {
    let nowPlaying: JarvisNowPlaying
    var size: CGFloat

    var body: some View {
        Group {
            if let image = nowPlaying.artwork {
                Image(nsImage: image).resizable().interpolation(.high).aspectRatio(contentMode: .fill)
            } else {
                ZStack {
                    JarvisIslandColor.surfaceHover
                    BrandIcon(brand: nowPlaying.brand, size: size * 0.5)
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: size * 0.16, style: .continuous).strokeBorder(JarvisIslandColor.hairline, lineWidth: 0.5))
    }
}

/// Three bars that move while music plays (only while visible), still when paused.
struct JarvisEqualizer: View {
    let playing: Bool
    var color: Color = JarvisStatusColor.music
    @Environment(\.islandViewActive) var active
    @Environment(\.accessibilityReduceMotion) var reduceMotion

    var body: some View {
        let animate = playing && active && !reduceMotion
        TimelineView(.animation(minimumInterval: 1 / 15, paused: !animate)) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            HStack(alignment: .bottom, spacing: 1.5) {
                ForEach(0..<3, id: \.self) { i in
                    let phase = sin(t * (5 + Double(i) * 1.7) + Double(i))
                    Capsule()
                        .fill(color)
                        .frame(width: 2, height: animate ? 4 + 6 * CGFloat((phase + 1) / 2) : (playing ? 7 : 3))
                }
            }
            .frame(width: 10, height: 10, alignment: .bottom)
        }
        .accessibilityHidden(true)
    }
}

/// The player controls: previous, play/pause, next (forward.fill / backward.fill).
struct JarvisTransportControls: View {
    let nowPlaying: JarvisNowPlaying
    var large = false

    var body: some View {
        HStack(spacing: large ? JarvisSpacing.m : JarvisSpacing.xs) {
            JarvisIconButton(symbol: "backward.fill", help: String(localized: "jarvis.music.previous"), size: large ? 13 : 11) {
                nowPlaying.previous()
            }
            JarvisIconButton(symbol: nowPlaying.isPlaying ? "pause.fill" : "play.fill",
                             help: nowPlaying.isPlaying ? String(localized: "jarvis.music.pause") : String(localized: "jarvis.music.play"),
                             tint: JarvisIslandColor.textPrimary, size: large ? 17 : 13) {
                nowPlaying.playPause()
            }
            JarvisIconButton(symbol: "forward.fill", help: String(localized: "jarvis.music.next"), size: large ? 13 : 11) {
                nowPlaying.next()
            }
        }
    }
}

/// Spotify is installed but macOS denied Jarvis the right to drive it: how to fix it.
struct JarvisAutomationHint: View {
    var body: some View {
        HStack(spacing: JarvisSpacing.m) {
            Image(systemName: "hand.raised")
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(JarvisStatusColor.waiting)
            VStack(alignment: .leading, spacing: JarvisSpacing.xxs) {
                Text(String(localized: "jarvis.music.automation.title"))
                    .font(JarvisFont.bodyEmphasized).foregroundStyle(JarvisIslandColor.textPrimary)
                Text(String(localized: "jarvis.music.automation.body"))
                    .font(JarvisFont.caption).foregroundStyle(JarvisIslandColor.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: JarvisSpacing.s)
            JarvisActionButton(title: String(localized: "jarvis.music.automation.open"), role: .secondary) {
                SpotifyController.shared.openAutomationSettings()
            }
        }
    }
}

/// The Música section: artwork, title, artist, a seekable bar with times, controls, volume.
struct JarvisMusicPanel: View {
    @ObservedObject var spotify = SpotifyController.shared
    @ObservedObject var music = MusicController.shared
    @Environment(\.islandViewActive) var active
    @State var volume: Double = 50

    var body: some View {
        if spotify.automationDenied {
            JarvisCard { JarvisAutomationHint() }
        } else if let now = JarvisNowPlaying.current(spotify: spotify, music: music) {
            JarvisCard(padding: JarvisSpacing.s) {
                HStack(spacing: JarvisSpacing.m) {
                    JarvisArtwork(nowPlaying: now, size: 74)
                    VStack(alignment: .leading, spacing: JarvisSpacing.xs) {
                        HStack(spacing: JarvisSpacing.xs) {
                            BrandIcon(brand: now.brand, size: 14)
                            Text(now.title).font(JarvisFont.title).foregroundStyle(JarvisIslandColor.textPrimary).lineLimit(1)
                            Spacer(minLength: 0)
                            JarvisEqualizer(playing: now.isPlaying)
                        }
                        Text(now.artist.isEmpty ? now.album : now.artist)
                            .font(JarvisFont.caption).foregroundStyle(JarvisIslandColor.textSecondary).lineLimit(1)
                        if let duration = now.duration {
                            // Ticks once a second, only while the card is shown and the music plays.
                            TimelineView(.animation(minimumInterval: 1, paused: !(active && now.isPlaying))) { context in
                                let position = active && now.isPlaying ? spotify.position(at: context.date) : spotify.position(at: spotify.positionDate)
                                HStack(spacing: JarvisSpacing.s) {
                                    Text(verbatim: JarvisFormat.clock(position)).font(JarvisFont.time).foregroundStyle(JarvisIslandColor.textTertiary)
                                    JarvisScrubber(progress: position / duration) { fraction in
                                        spotify.seek(to: fraction * duration)
                                    }
                                    Text(verbatim: JarvisFormat.clock(duration)).font(JarvisFont.time).foregroundStyle(JarvisIslandColor.textTertiary)
                                }
                            }
                        }
                        HStack(spacing: JarvisSpacing.s) {
                            JarvisTransportControls(nowPlaying: now)
                            Spacer(minLength: JarvisSpacing.s)
                            if now.source == .spotify {
                                Image(systemName: "speaker.fill").font(.system(size: 9)).foregroundStyle(JarvisIslandColor.textTertiary)
                                Slider(value: $volume, in: 0...100, onEditingChanged: { editing in
                                    if !editing { spotify.setVolume(Int(volume.rounded())) }
                                })
                                .controlSize(.mini)
                                .frame(width: 96)
                                .tint(.white)
                                Image(systemName: "speaker.wave.2.fill").font(.system(size: 9)).foregroundStyle(JarvisIslandColor.textTertiary)
                            }
                        }
                    }
                }
            }
            .onAppear { volume = Double(spotify.volume) }
            .onChange(of: spotify.volume) { _, v in volume = Double(v) }
        } else {
            JarvisCard {
                JarvisEmptyState(symbol: "music.note", text: String(localized: "jarvis.music.empty"))
            }
        }
    }
}

/// The music card of Visão geral: smaller, same controls.
struct JarvisMusicMini: View {
    let nowPlaying: JarvisNowPlaying

    var body: some View {
        JarvisCard(padding: JarvisSpacing.s) {
            HStack(spacing: JarvisSpacing.s) {
                JarvisArtwork(nowPlaying: nowPlaying, size: 52)
                VStack(alignment: .leading, spacing: JarvisSpacing.xxs) {
                    HStack(spacing: JarvisSpacing.xs) {
                        Text(nowPlaying.title).font(JarvisFont.bodyEmphasized).foregroundStyle(JarvisIslandColor.textPrimary).lineLimit(1)
                        Spacer(minLength: 0)
                        JarvisEqualizer(playing: nowPlaying.isPlaying)
                    }
                    Text(nowPlaying.artist).font(JarvisFont.caption).foregroundStyle(JarvisIslandColor.textSecondary).lineLimit(1)
                    JarvisTransportControls(nowPlaying: nowPlaying)
                }
            }
        }
    }
}
#endif
