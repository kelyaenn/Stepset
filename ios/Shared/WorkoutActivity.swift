import ActivityKit
import AppIntents
import Foundation

/// The workout on the Lock Screen and in the Dynamic Island.
struct WorkoutActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        /// Nil once every exercise is done.
        var exerciseName: String?
        /// "Set 2 of 4", already localized by the app.
        var step: String
        /// "82.5 kg × 12".
        var target: String
        var rest: ClosedRange<Date>?
        /// False when the reps can only come from the user, who then has to open the app.
        var canCompleteSet: Bool
    }

    var sessionName: String
}

/// What the Live Activity's buttons ask of the app. The system runs these intents in the app's
/// process, launching it in the background if needed; the app sets the handler at launch.
enum WorkoutAction: Sendable {
    case completeSet, skipRest

    @MainActor static var handler: (@MainActor (WorkoutAction) async -> Void)?
}

struct CompleteSetIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "session_set_done"
    static let isDiscoverable = false

    func perform() async throws -> some IntentResult {
        await WorkoutAction.handler?(.completeSet)
        return .result()
    }
}

struct SkipRestIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "rest_skip"
    static let isDiscoverable = false

    func perform() async throws -> some IntentResult {
        await WorkoutAction.handler?(.skipRest)
        return .result()
    }
}
