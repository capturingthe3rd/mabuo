import Foundation

struct PACWorkoutActionChip: Identifiable, Equatable {
    let id: String
    let action: PACWorkoutCommandRouter.Action

    init(action: PACWorkoutCommandRouter.Action) {
        self.action = action
        self.id = action.identity
    }

    var title: String {
        switch action {
        case .logSet:
            "Log Set"
        case let .logRPE(value):
            "Log RPE \(value)"
        case .dropLoad:
            "Drop Load"
        case .keepWeight:
            "Keep Weight"
        case .startRest:
            "Start Rest"
        case .openCurrentExercise:
            "Open Controls"
        case .skipExercise:
            "Skip Move"
        case .addNote:
            "Add Note"
        }
    }
}

struct PACWorkoutConversationMessage: Identifiable, Equatable {
    let id: UUID
    let isUser: Bool
    let text: String
    let actions: [PACWorkoutActionChip]

    static func user(_ text: String) -> PACWorkoutConversationMessage {
        PACWorkoutConversationMessage(id: UUID(), isUser: true, text: text, actions: [])
    }

    static func pac(_ text: String, actions: [PACWorkoutActionChip] = []) -> PACWorkoutConversationMessage {
        PACWorkoutConversationMessage(id: UUID(), isUser: false, text: text, actions: actions)
    }
}

extension PACWorkoutCommandRouter.Action {
    var identity: String {
        switch self {
        case .logSet:
            "log-set"
        case let .logRPE(value):
            "log-rpe-\(value)"
        case .dropLoad:
            "drop-load"
        case .keepWeight:
            "keep-weight"
        case .startRest:
            "start-rest"
        case .openCurrentExercise:
            "open-current-exercise"
        case .skipExercise:
            "skip-exercise"
        case .addNote:
            "add-note"
        }
    }
}
