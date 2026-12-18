import ActivityKit
import SwiftUI
import WidgetKit

@main
struct TimerWidgetBundle: WidgetBundle {
    var body: some Widget { TimerLiveActivity() }
}

struct TimerLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: TimerAttributes.self) { context in
            let look = Look(context)
            HStack {
                MilestoneBars(start: look.start, height: 8)
                Clock(start: look.start, size: 34, width: 130)
                    .foregroundStyle(look.color)
            }
            .padding()
        } dynamicIsland: { context in
            let look = Look(context)
            return DynamicIsland {
                DynamicIslandExpandedRegion(.center) {
                    Clock(start: look.start, size: 40, width: 170, alignment: .center)
                        .foregroundStyle(look.color)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    MilestoneBars(start: look.start, height: 8)
                }
            } compactLeading: {
                MilestoneBars(start: look.start, height: 5)
                    .frame(width: 40 + CGFloat(look.stage) * 4)
            } compactTrailing: {
                Clock(start: look.start, size: look.compactSize, width: look.compactSize * 3.4)
                    .foregroundStyle(look.color)
            } minimal: {
                Clock(start: look.start, size: 11, width: 34, alignment: .center)
                    .foregroundStyle(look.color)
            }
            .keylineTint(look.color)
        }
    }
}

private let stageColors: [Color] = [.green, .yellow, .orange, .red]

private struct Look {
    let start: Date
    let stage: Int

    init(_ context: ActivityViewContext<TimerAttributes>) {
        start = context.state.start
        // Content goes stale exactly at the next milestone.
        stage = min(Milestones.count, context.state.stage + (context.isStale ? 1 : 0))
    }

    var color: Color { stageColors[stage] }
    var compactSize: CGFloat { 13 + CGFloat(stage) * 1.5 }
}

private struct Clock: View {
    let start: Date
    let size: CGFloat
    let width: CGFloat
    var alignment: Alignment = .trailing

    var body: some View {
        // Timer text takes all the width it is offered, so it needs a fixed frame.
        Text(timerInterval: start...start.addingTimeInterval(8 * 60 * 60), countsDown: false)
            .font(.system(size: size, weight: .semibold, design: .rounded))
            .monospacedDigit()
            .multilineTextAlignment(alignment == .center ? .center : .trailing)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .frame(width: width, alignment: alignment)
    }
}

/// One bar for each ten minutes. The system animates these, so they stay on time without push.
private struct MilestoneBars: View {
    let start: Date
    let height: CGFloat

    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<Milestones.count, id: \.self) { index in
                let from = start.addingTimeInterval(Double(index) * Milestones.step)
                ProgressView(
                    timerInterval: from...from.addingTimeInterval(Milestones.step),
                    countsDown: false,
                    label: { EmptyView() },
                    currentValueLabel: { EmptyView() }
                )
                .progressViewStyle(.linear)
                .tint(stageColors[index + 1])
                .frame(height: height)
            }
        }
    }
}
