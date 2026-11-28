import WidgetKit
import SwiftUI
import ActivityKit

/// ClearHead Live Activity UI.
/// This file belongs to the WIDGET EXTENSION target, not the main app:
/// Apple requires `ActivityConfiguration` + `DynamicIsland` views to be
/// compiled inside a WidgetKit extension. The main app only calls
/// ActivityKit to start / update / stop the activity; this extension
/// supplies everything the system renders on the Lock Screen and in the
/// Dynamic Island.

@available(iOS 16.2, *)
struct ClearHeadWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: FocusActivityAttributes.self) { context in
            // MARK: - Lock Screen banner (also used as a banner on devices
            // without a Dynamic Island)
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 6) {
                    Image(systemName: "timer")
                        .foregroundColor(.indigo)
                    Text(context.attributes.sessionName)
                        .font(.headline)
                        .lineLimit(1)
                    Spacer()
                }

                Text(timeString(context.state.remainingSeconds))
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .monospacedDigit()

                ProgressView(
                    value: Double(context.attributes.totalSeconds - context.state.remainingSeconds),
                    total: Double(max(context.attributes.totalSeconds, 1))
                )
                .tint(.indigo)
            }
            .padding()
            .activityBackgroundTint(Color.indigo.opacity(0.12))

        } dynamicIsland: { context in
            // MARK: - Dynamic Island presentations
            DynamicIsland {
                // Expanded: long-press the island
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: "timer")
                        .foregroundColor(.indigo)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(timeString(context.state.remainingSeconds))
                        .font(.callout.monospacedDigit().bold())
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text(context.state.sessionName)
                        .font(.caption)
                        .lineLimit(1)
                }
            } compactLeading: {
                // Compact: idle island, left side
                Image(systemName: "timer")
            } compactTrailing: {
                // Compact: idle island, right side (countdown)
                Text(shortString(context.state.remainingSeconds))
                    .font(.caption2.monospacedDigit().bold())
            } minimal: {
                // Minimal: shown when multiple Live Activities are active
                Image(systemName: "timer")
            }
            .keylineTint(.indigo)
        }
    }

    // MARK: - Formatting helpers

    private func timeString(_ seconds: Int) -> String {
        String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }

    private func shortString(_ seconds: Int) -> String {
        if seconds >= 3600 {
            return "\(seconds / 3600)h"
        } else if seconds >= 60 {
            return "\(seconds / 60)m"
        } else {
            return "\(seconds)s"
        }
    }
}

/// Registers the widget with the extension. The system looks for a
/// `WidgetBundle` in the extension principal binary.
@available(iOS 16.2, *)
struct ClearHeadWidgetBundle: WidgetBundle {
    var body: some Widget {
        ClearHeadWidget()
    }
}
