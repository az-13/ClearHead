import Foundation
import ActivityKit

/// Shared data model for the ClearHead Live Activity.
/// Compiled into BOTH targets:
///   - the main app (which starts / updates / stops the activity)
///   - the widget extension (which renders the Lock Screen + Dynamic Island UI)
///
/// Static data (fixed for the whole session) lives on the attributes;
/// dynamic data (the ticking countdown) lives in `ContentState`.

@available(iOS 16.2, *)
struct FocusActivityAttributes: ActivityAttributes {

    public struct ContentState: Codable, Hashable {
        /// Seconds left when the activity last refreshed.
        var remainingSeconds: Int
        /// Name of the session (e.g. "Maths Revision").
        var sessionName: String
    }

    /// Fixed for the whole activity: the session name.
    public var sessionName: String
    /// Planned total length of the session, in seconds.
    public var totalSeconds: Int
}
