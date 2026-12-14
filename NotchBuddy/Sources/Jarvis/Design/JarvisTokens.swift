#if !APPSTORE
import AppKit
import SwiftUI

// FORK: Jarvis design system — the tokens. Documented in DESIGN_SYSTEM.md.
//
// Every value a Jarvis view uses comes from here: spacing on a 4 pt grid, radii, type
// styles (SF Pro through .system), motion curves and semantic colours. The island is always
// black, so its colours are fixed dark-appearance values; the window follows light and dark
// mode through the system's dynamic colours.

/// Spacing, 4 pt grid.
enum JarvisSpacing {
    static let xxs: CGFloat = 2
    static let xs: CGFloat = 4
    static let s: CGFloat = 8
    static let m: CGFloat = 12
    static let l: CGFloat = 16
    static let xl: CGFloat = 24
    static let xxl: CGFloat = 32
}

/// Corner radii (continuous corners everywhere).
enum JarvisRadius {
    /// Small controls: segmented items, buttons.
    static let control: CGFloat = 8
    /// Rows and cards inside the island.
    static let card: CGFloat = 12
    /// Large surfaces: settings groups, popovers.
    static let large: CGFloat = 16
    /// App icons and brand tiles: the macOS squircle ratio (radius / side).
    static let iconRatio: CGFloat = 0.225
}

/// Type styles. SF Pro (and SF Mono for commands) through the system font.
enum JarvisFont {
    /// Island section titles, track titles.
    static let title = Font.system(size: 13, weight: .semibold)
    /// Body text and rows.
    static let body = Font.system(size: 12, weight: .regular)
    static let bodyEmphasized = Font.system(size: 12, weight: .medium)
    /// Secondary lines: project, artist.
    static let caption = Font.system(size: 11, weight: .regular)
    /// Counters, badges, the smallest labels.
    static let micro = Font.system(size: 9, weight: .semibold)
    /// Times and durations: tabular digits so they don't jitter.
    static let time = Font.system(size: 10, weight: .medium).monospacedDigit()
    /// Commands and tool input.
    static let code = Font.system(size: 11, weight: .regular, design: .monospaced)
    /// Large numbers (plan usage, statistics).
    static let figure = Font.system(size: 20, weight: .semibold, design: .rounded).monospacedDigit()
}

/// Motion. ~250 ms, no bounce for state changes; a short spring for things that move.
enum JarvisMotion {
    static let standard = Animation.smooth(duration: 0.25)
    static let quick = Animation.smooth(duration: 0.16)
    static let spring = Animation.spring(response: 0.32, dampingFraction: 0.86)
    static let hover = Animation.easeOut(duration: 0.12)

    /// The standard animation, or none when the user asked macOS to reduce motion.
    static func standard(reduceMotion: Bool) -> Animation? { reduceMotion ? nil : standard }
}

/// Colours of the island (always on black).
enum JarvisIslandColor {
    static let background = Color.black
    static let surface = Color.white.opacity(0.06)
    static let surfaceHover = Color.white.opacity(0.10)
    static let surfaceSelected = Color.white.opacity(0.14)
    static let separator = Color.white.opacity(0.08)
    static let hairline = Color.white.opacity(0.12)
    static let textPrimary = Color.white.opacity(0.95)
    static let textSecondary = Color.white.opacity(0.62)
    static let textTertiary = Color.white.opacity(0.38)
}

/// Semantic status colours (the system palette, dark appearance values for the island).
enum JarvisStatusColor {
    static let running = Color(red: 10 / 255, green: 132 / 255, blue: 255 / 255)    // systemBlue
    static let waiting = Color(red: 255 / 255, green: 159 / 255, blue: 10 / 255)    // systemOrange
    static let done = Color(red: 48 / 255, green: 209 / 255, blue: 88 / 255)       // systemGreen
    static let error = Color(red: 255 / 255, green: 69 / 255, blue: 58 / 255)      // systemRed
    static let thinking = Color(red: 191 / 255, green: 90 / 255, blue: 242 / 255)  // systemPurple
    static let idle = Color(red: 142 / 255, green: 142 / 255, blue: 147 / 255)     // systemGray
    static let music = Color(red: 48 / 255, green: 209 / 255, blue: 88 / 255)
}

/// Sizes of the brand icons, so every list and badge lines up.
enum JarvisIconSize {
    static let compact: CGFloat = 14
    static let row: CGFloat = 22
    static let card: CGFloat = 32
    static let standIn: CGFloat = 44
}
#endif
