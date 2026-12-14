import Foundation

// FORK (Jarvis): the approach zone (y up, like AppKit: the island sits at the top).
@main
enum JarvisApproachTests {
    static func main() {
        let island = CGRect(x: 1600, y: 1416, width: 240, height: 24)   // top centre of a 3440×1440 screen
        func arriving(_ p: CGPoint, from q: CGPoint?) -> Bool {
            JarvisApproach.isArriving(pointer: p, previous: q, island: island, distance: 30)
        }
        // In the island: always.
        precondition(arriving(CGPoint(x: 1700, y: 1430), from: nil))
        // Coming up toward it inside the zone: yes, before touching it.
        precondition(arriving(CGPoint(x: 1700, y: 1400), from: CGPoint(x: 1700, y: 1390)))
        // Coming diagonally toward it: yes.
        precondition(arriving(CGPoint(x: 1580, y: 1400), from: CGPoint(x: 1570, y: 1390)))
        // Moving away (down) inside the zone: no.
        precondition(!arriving(CGPoint(x: 1700, y: 1400), from: CGPoint(x: 1700, y: 1410)))
        // Sliding along the top of the screen beside the island, away from it: no.
        precondition(!arriving(CGPoint(x: 1580, y: 1430), from: CGPoint(x: 1590, y: 1430)))
        // Stopped in the zone (no direction): no.
        precondition(!arriving(CGPoint(x: 1700, y: 1400), from: CGPoint(x: 1700, y: 1400)))
        // Outside the zone, even heading to it: no.
        precondition(!arriving(CGPoint(x: 1700, y: 1350), from: CGPoint(x: 1700, y: 1340)))
        // Zone off (0 pt): only the island itself.
        precondition(!JarvisApproach.isArriving(pointer: CGPoint(x: 1700, y: 1400), previous: CGPoint(x: 1700, y: 1390), island: island, distance: 0))
        // Staying: anywhere in the zone, whatever the heading.
        precondition(JarvisApproach.isStaying(pointer: CGPoint(x: 1700, y: 1400), island: island, distance: 30))
        precondition(!JarvisApproach.isStaying(pointer: CGPoint(x: 1700, y: 1380), island: island, distance: 30))
        print("Jarvis approach zone: 10 cases passed")
    }
}
