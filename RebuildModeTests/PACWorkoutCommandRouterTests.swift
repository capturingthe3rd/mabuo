import XCTest
@testable import RebuildMode

final class PACWorkoutCommandRouterTests: XCTestCase {
    func testSetsLeftResponseUsesRemainingSetCount() {
        let result = PACWorkoutCommandRouter.response(
            for: .setsLeft,
            context: .init(completedSets: 4, targetSets: 12, suggestedRestSeconds: 90)
        )

        XCTAssertEqual(result, .speak("8 sets left."))
    }

    func testEndSessionRequestsConfirmationInsteadOfCompletingImmediately() {
        let result = PACWorkoutCommandRouter.response(
            for: .endSession,
            context: .init(completedSets: 4, targetSets: 12, suggestedRestSeconds: 90)
        )

        XCTAssertEqual(result, .requestEndSessionConfirmation("Confirm on screen to end and bank this session."))
    }

    func testStartRestTimerCarriesSuggestedSeconds() {
        let result = PACWorkoutCommandRouter.response(
            for: .startRestTimer,
            context: .init(completedSets: 4, targetSets: 12, suggestedRestSeconds: 75)
        )

        XCTAssertEqual(result, .startRest(seconds: 75, spokenText: "Rest timer started for 75 seconds."))
    }

    func testWhatsNextResponseUsesCurrentAndNextExerciseNames() {
        let result = PACWorkoutCommandRouter.response(
            for: .whatsNext,
            context: .init(
                completedSets: 2,
                targetSets: 8,
                suggestedRestSeconds: 90,
                currentExerciseName: "Back Squat",
                nextExerciseName: "Bench Press"
            )
        )

        XCTAssertEqual(
            result,
            .speakWithActions(
                text: "Current move is Back Squat. Next up is Bench Press.",
                actions: [.openCurrentExercise, .startRest]
            )
        )
    }

    func testFeelingHeavyOffersRPEAndLoadActions() {
        let result = PACWorkoutCommandRouter.response(
            for: .feelingHeavy,
            context: .init(
                completedSets: 1,
                targetSets: 8,
                suggestedRestSeconds: 90,
                currentExerciseName: "Back Squat",
                nextExerciseName: "Bench Press"
            )
        )

        XCTAssertEqual(
            result,
            .speakWithActions(
                text: "Got it. I can bank this as a heavier set and lower the next attempt slightly.",
                actions: [.logRPE(8), .dropLoad, .keepWeight, .startRest]
            )
        )
    }

    func testPainSignalOffersSaferActions() {
        let result = PACWorkoutCommandRouter.response(
            for: .painSignal,
            context: .init(
                completedSets: 1,
                targetSets: 8,
                suggestedRestSeconds: 90,
                currentExerciseName: "Back Squat",
                nextExerciseName: "Bench Press"
            )
        )

        XCTAssertEqual(
            result,
            .speakWithActions(
                text: "I heard a pain signal. Stop the set, keep it safe, and choose the next move deliberately.",
                actions: [.skipExercise, .openCurrentExercise, .addNote]
            )
        )
    }
}
