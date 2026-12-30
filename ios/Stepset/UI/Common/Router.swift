import SwiftUI

enum AppTab: Hashable { case programs, stats, history, settings }

/// Where the app is, so a finished workout or an opened file can move it from anywhere.
@MainActor @Observable
final class Router {
    /// What the "Add a program" sheet opens on.
    enum ImportRequest: Identifiable {
        case new
        case text(String)
        case edit(ProgramRecord)

        var id: String {
            switch self {
            case .new: "new"
            case .text(let text): text
            case .edit(let program): program.id.uuidString
            }
        }
    }

    var tab = AppTab.programs
    var programsPath: [ProgramRecord] = []
    var historyPath: [WorkoutRecord] = []
    var importRequest: ImportRequest?
    var isSessionShown = false
    var isBusyAlertShown = false
    var isFileErrorShown = false

    func start(_ session: SessionPlan, of program: ProgramRecord?, with controller: WorkoutController) {
        guard controller.state == nil else {
            isBusyAlertShown = true
            return
        }
        guard controller.start(session, program: program) else { return }
        isSessionShown = true
        // The workout does not wait for the answer.
        Task { await RestAlerts.requestNotifications() }
    }

    func showProgram(_ program: ProgramRecord) {
        importRequest = nil
        tab = .programs
        programsPath = [program]
    }

    /// Leaves the session for its record in the history, if it was kept.
    func closeSession(showing workout: WorkoutRecord?) {
        isSessionShown = false
        guard let workout else { return }
        tab = .history
        historyPath = [workout]
    }

    func open(_ url: URL) {
        do {
            importRequest = .text(try url.readUserFile())
        } catch {
            isFileErrorShown = true
        }
    }
}
