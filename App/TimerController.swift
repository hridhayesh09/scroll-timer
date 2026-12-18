import ActivityKit
import Foundation

@MainActor
final class TimerController: ObservableObject {
    static let shared = TimerController()
    private static let key = "session"

    @Published private(set) var session: Session

    private init() {
        session = UserDefaults.standard.data(forKey: Self.key)
            .flatMap { try? JSONDecoder().decode(Session.self, from: $0) } ?? Session()
    }

    func open() async throws {
        let now = Date()
        session.open(at: now)
        save()

        let elapsed = session.elapsed(at: now)
        let start = now.addingTimeInterval(-elapsed)
        let stage = Milestones.stage(elapsed: elapsed)
        // Without push, the one redraw iOS will do by itself is when the content goes stale,
        // so that is set to the next milestone.
        let content = ActivityContent(
            state: TimerAttributes.ContentState(start: start, stage: stage),
            staleDate: Milestones.next(after: stage, start: start)
        )

        let live = Activity<TimerAttributes>.activities.first {
            $0.activityState == .active || $0.activityState == .stale
        }
        if let live {
            await live.update(content)
        } else {
            _ = try Activity.request(attributes: TimerAttributes(), content: content)
        }
    }

    func close() async {
        session.close(at: Date())
        save()
        for activity in Activity<TimerAttributes>.activities {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
    }

    func reset() async {
        await close()
        session = Session()
        save()
    }

    private func save() {
        UserDefaults.standard.set(try? JSONEncoder().encode(session), forKey: Self.key)
    }
}
