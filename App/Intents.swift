import AppIntents

// LiveActivityIntent lets these start a Live Activity while the app is in the background.

struct StartTimerIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Start Scroll Timer"
    static let description = IntentDescription("Run this when the app you are timing is opened.")

    func perform() async throws -> some IntentResult {
        try await TimerController.shared.open()
        return .result()
    }
}

struct StopTimerIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Stop Scroll Timer"
    static let description = IntentDescription("Run this when the app you are timing is closed.")

    func perform() async throws -> some IntentResult {
        await TimerController.shared.close()
        return .result()
    }
}

struct ScrollTimerShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: StartTimerIntent(),
            phrases: ["Start \(.applicationName)"],
            shortTitle: "Start Timer",
            systemImageName: "play.fill"
        )
        AppShortcut(
            intent: StopTimerIntent(),
            phrases: ["Stop \(.applicationName)"],
            shortTitle: "Stop Timer",
            systemImageName: "stop.fill"
        )
    }
}
