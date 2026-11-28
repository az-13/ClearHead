import Foundation
import ActivityKit

/// Thin wrapper around the current Live Activity:
/// start on session begin, refresh the countdown each tick,
/// end when the session finishes or exits early.
///
/// Lives in the MAIN app target. The actual visual (Lock Screen banner +
/// Dynamic Island) lives in the ClearHeadWidget extension — Apple requires
/// the ActivityConfiguration UI to live in a Widget Extension, not the app.

@available(iOS 16.2, *)
enum LiveActivityManager {
    private static var activity: Activity<FocusActivityAttributes>?

    static func start(name: String, totalSeconds: Int) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }

        let attributes = FocusActivityAttributes(
            sessionName: name,
            totalSeconds: totalSeconds
        )
        let state = FocusActivityAttributes.ContentState(
            remainingSeconds: totalSeconds,
            sessionName: name
        )

        do {
            activity = try Activity.request(
                attributes: attributes,
                content: ActivityContent(
                    state: state,
                    staleDate: Date().addingTimeInterval(30)
                )
            )
        } catch {
            print("ClearHead: could not start Live Activity: \(error.localizedDescription)")
        }
    }

    static func update(remainingSeconds: Int, name: String) {
        guard let activity = activity else { return }

        let state = FocusActivityAttributes.ContentState(
            remainingSeconds: remainingSeconds,
            sessionName: name
        )

        Task {
            await activity.update(
                ActivityContent(
                    state: state,
                    staleDate: Date().addingTimeInterval(5)
                )
            )
        }
    }

    static func stop() {
        guard let activity = activity else { return }

        let finalState = FocusActivityAttributes.ContentState(
            remainingSeconds: 0,
            sessionName: "Session complete"
        )

        Task {
            await activity.end(
                ActivityContent(state: finalState, staleDate: nil),
                dismissalPolicy: .immediate
            )
        }
        self.activity = nil
    }
}
