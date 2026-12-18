import ActivityKit
import Foundation

struct TimerAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        /// Now minus the time already spent, so the system can count up from it.
        var start: Date
        /// How many milestones had passed when this state was sent (0 to 3).
        var stage: Int
    }
}

enum Milestones {
    static let step: TimeInterval = 10 * 60
    static let count = 3

    static func stage(elapsed: TimeInterval) -> Int {
        min(count, max(0, Int(elapsed / step)))
    }

    /// When the next milestone is reached, or nil after the last one.
    static func next(after stage: Int, start: Date) -> Date? {
        stage < count ? start.addingTimeInterval(Double(stage + 1) * step) : nil
    }
}
