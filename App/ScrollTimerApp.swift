import ActivityKit
import SwiftUI

@main
struct ScrollTimerApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

struct ContentView: View {
    @ObservedObject private var timer = TimerController.shared
    @State private var error: String?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    TimelineView(.periodic(from: .now, by: 1)) { context in
                        Text(Duration.seconds(timer.session.elapsed(at: context.date)),
                             format: .time(pattern: .hourMinuteSecond))
                            .font(.system(size: 48, weight: .semibold, design: .rounded))
                            .monospacedDigit()
                            .frame(maxWidth: .infinity)
                    }
                    if timer.session.isRunning {
                        Button("Stop") { Task { await timer.close() } }
                    } else {
                        Button("Start") { Task { await start() } }
                    }
                    Button("Reset", role: .destructive) { Task { await timer.reset() } }
                } footer: {
                    Text("To test it, tap Start and go to the Home Screen.")
                }
                if let error {
                    Section("Problem") { Text(error).foregroundStyle(.red) }
                }
                Section("Set up once, in Shortcuts") {
                    Text("1. Automation tab, +, App. Choose the app to time.")
                    Text("2. Select Is Opened and Run Immediately, then Next.")
                    Text("3. Add the action Start Scroll Timer.")
                    Text("4. Make a second automation with Is Closed and Stop Scroll Timer.")
                }
            }
            .navigationTitle("Scroll Timer")
        }
        .task {
            if ProcessInfo.processInfo.arguments.contains("--start") { await start() }
        }
    }

    private func start() async {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            error = "Live Activities are off. Turn them on in Settings, under Scroll Timer."
            return
        }
        do {
            try await timer.open()
            error = nil
        } catch {
            self.error = error.localizedDescription
        }
    }
}
