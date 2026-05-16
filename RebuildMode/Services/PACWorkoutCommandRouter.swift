import Foundation

enum PACWorkoutCommandRouter {
    struct Context: Equatable {
        var completedSets: Int
        var targetSets: Int
        var suggestedRestSeconds: Int
        var currentExerciseName: String = "the current move"
        var nextExerciseName: String? = nil

        var remainingSets: Int {
            max(0, targetSets - completedSets)
        }
    }

    enum Action: Equatable {
        case logSet
        case logRPE(Int)
        case dropLoad
        case keepWeight
        case startRest
        case openCurrentExercise
        case skipExercise
        case addNote
    }

    enum Response: Equatable {
        case startRest(seconds: Int, spokenText: String)
        case logSet
        case speak(String)
        case speakWithActions(text: String, actions: [Action])
        case openAdjustment(String)
        case requestEndSessionConfirmation(String)
        case unknown(String)
    }

    static func response(for command: PACWorkoutVoiceCommand, context: Context) -> Response {
        switch command {
        case .startRestTimer:
            return .startRest(
                seconds: context.suggestedRestSeconds,
                spokenText: "Rest timer started for \(context.suggestedRestSeconds) seconds."
            )
        case .logSet:
            return .logSet
        case .setsLeft:
            let setWord = context.remainingSets == 1 ? "set" : "sets"
            return .speak("\(context.remainingSets) \(setWord) left.")
        case .endSession:
            return .requestEndSessionConfirmation("Confirm on screen to end and bank this session.")
        case .whatsNext:
            let nextText = context.nextExerciseName.map { " Next up is \($0)." } ?? " I do not see another planned movement after this."
            return .speakWithActions(
                text: "Current move is \(context.currentExerciseName).\(nextText)",
                actions: [.openCurrentExercise, .startRest]
            )
        case .adjustWorkout:
            return .openAdjustment("Opening the next adjustable exercise.")
        case .feelingHeavy:
            return .speakWithActions(
                text: "Got it. I can bank this as a heavier set and lower the next attempt slightly.",
                actions: [.logRPE(8), .dropLoad, .keepWeight, .startRest]
            )
        case .painSignal:
            return .speakWithActions(
                text: "I heard a pain signal. Stop the set, keep it safe, and choose the next move deliberately.",
                actions: [.skipExercise, .openCurrentExercise, .addNote]
            )
        case .lowerLoad:
            return .speakWithActions(
                text: "I can lower the next attempt and keep the session moving.",
                actions: [.dropLoad, .startRest]
            )
        case .keepWeight:
            return .speakWithActions(
                text: "Staying at the planned load. Keep the next rep clean.",
                actions: [.keepWeight, .startRest]
            )
        case let .unknown(transcript):
            return .unknown(transcript)
        }
    }
}
