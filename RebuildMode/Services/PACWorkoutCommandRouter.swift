import Foundation

enum PACWorkoutCommandRouter {
    struct Context: Equatable {
        var completedSets: Int
        var targetSets: Int
        var suggestedRestSeconds: Int

        var remainingSets: Int {
            max(0, targetSets - completedSets)
        }
    }

    enum Response: Equatable {
        case startRest(seconds: Int, spokenText: String)
        case logSet
        case speak(String)
        case openAdjustment(String)
        case resolveWhatsNext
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
            return .resolveWhatsNext
        case .adjustWorkout:
            return .openAdjustment("Opening the next adjustable exercise.")
        case let .unknown(transcript):
            return .unknown(transcript)
        }
    }
}
