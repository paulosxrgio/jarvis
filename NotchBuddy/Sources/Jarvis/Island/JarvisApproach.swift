import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

// FORK: Jarvis — the approach zone around the resting island (Foundation only,
// tests/JarvisApproachTests.swift).
//
// The island opens before the pointer reaches it: inside a band of `distance` points around
// it, a pointer *heading toward* the island counts as arriving. One moving along the top of
// the screen, or away from the island, does not. The zone only decides opening: clicks are
// taken by the island itself, never by the band around it.
enum JarvisApproach {
    /// Minimum movement between two events for a direction to mean something (pt).
    static let minimumStep: CGFloat = 0.5
    /// cos(angle) between the movement and the way to the island: 0.5 = within 60°.
    static let headingCosine: CGFloat = 0.5

    /// True when the pointer is in the island, or in its approach zone and moving toward it.
    static func isArriving(pointer p: CGPoint, previous: CGPoint?, island: CGRect, distance: CGFloat) -> Bool {
        if island.contains(p) { return true }
        guard distance > 0, island.insetBy(dx: -distance, dy: -distance).contains(p),
              let previous else { return false }
        let move = (dx: p.x - previous.x, dy: p.y - previous.y)
        let moveLength = hypot(move.dx, move.dy)
        guard moveLength >= minimumStep else { return false }
        // The way to the island: to its nearest point.
        let nearest = CGPoint(x: min(max(p.x, island.minX), island.maxX), y: min(max(p.y, island.minY), island.maxY))
        let way = (dx: nearest.x - p.x, dy: nearest.y - p.y)
        let wayLength = hypot(way.dx, way.dy)
        guard wayLength > 0 else { return true }
        let cosine = (move.dx * way.dx + move.dy * way.dy) / (moveLength * wayLength)
        return cosine >= headingCosine
    }

    /// Still "with" the island once it is arriving: anywhere in the zone, whatever the heading
    /// (a pointer slowing down next to the island must not cancel the opening).
    static func isStaying(pointer p: CGPoint, island: CGRect, distance: CGFloat) -> Bool {
        island.insetBy(dx: -max(0, distance), dy: -max(0, distance)).contains(p)
    }
}
