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
}
