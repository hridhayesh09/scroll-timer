import Foundation

/// Time spent in the tracked app. A short break pauses the timer, a long one restarts it.
struct Session: Codable, Equatable {
    /// Away for at least this long: the next open starts from zero.
    static let resetGap: TimeInterval = 10 * 60
    /// An open this old means the "closed" automation never fired, so it is discarded.
    static let maxOpen: TimeInterval = 4 * 60 * 60

    private(set) var accumulated: TimeInterval = 0
    private(set) var openedAt: Date?
    private(set) var closedAt: Date?

    var isRunning: Bool { openedAt != nil }

    mutating func open(at now: Date) {
        if let openedAt {
            if now.timeIntervalSince(openedAt) < Self.maxOpen { return }
            accumulated = 0
        } else if let closedAt, now.timeIntervalSince(closedAt) >= Self.resetGap {
            accumulated = 0
        }
        openedAt = now
        closedAt = nil
    }

    mutating func close(at now: Date) {
        guard let openedAt else { return }
        accumulated += max(0, now.timeIntervalSince(openedAt))
        self.openedAt = nil
        closedAt = now
    }

    func elapsed(at now: Date) -> TimeInterval {
        accumulated + (openedAt.map { max(0, now.timeIntervalSince($0)) } ?? 0)
    }
}
