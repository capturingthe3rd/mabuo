import XCTest
@testable import RebuildMode

final class AopOverlayStateTests: XCTestCase {
    private let start = Date(timeIntervalSinceReferenceDate: 1_000)

    func testQuestCompletionMovesAopToCelebrationWithoutCenteringHim() {
        var state = AopOverlayState()

        state.react(to: .questCompleted(stat: .strength, xp: 35))

        XCTAssertEqual(state.pose, .powerUp)
        XCTAssertEqual(state.edge, .bottomTrailing)
        XCTAssertEqual(state.bubble, "+35 Strength XP. Stack it.")
        XCTAssertEqual(state.blocksPrimaryControls, false)
    }

    func testMealReminderUsesFuelPoseAndLeadingEdge() {
        var state = AopOverlayState()

        state.react(to: .mealReminder)

        XCTAssertEqual(state.pose, .mealCheckin)
        XCTAssertEqual(state.edge, .midTrailing)
        XCTAssertEqual(state.bubble, "Photo first. I’ll help clean it up.")
    }

    func testRecoveryWarningUsesRecoveryPose() {
        var state = AopOverlayState()

        state.react(to: .recoveryWarning)

        XCTAssertEqual(state.pose, .recoveryTired)
        XCTAssertEqual(state.edge, .midLeading)
        XCTAssertEqual(state.bubble, "Move clean today. No ego reps.")
    }

    func testTickReturnsExpiredEventToQuietIdle() {
        var state = AopOverlayState()

        state.react(to: .mealPhotoAnalyzing, now: start)
        state.tick(now: start.addingTimeInterval(AopOverlayState.defaultEventTTL - 0.1))

        XCTAssertEqual(state.pose, .coach)
        XCTAssertNotNil(state.bubble)

        state.tick(now: start.addingTimeInterval(AopOverlayState.defaultEventTTL))

        XCTAssertEqual(state.pose, .idle)
        XCTAssertEqual(state.edge, .midTrailing)
        XCTAssertNil(state.bubble)
        XCTAssertNil(state.expiresAt)
        XCTAssertEqual(state.priority, .quiet)
        XCTAssertEqual(state.lastEvent, .idle)
    }

    func testHigherPriorityEventOverridesActiveLowerPriorityEvent() {
        var state = AopOverlayState()

        state.react(to: .pageChanged(.meals), now: start)
        state.react(to: .mealAwarded(xp: 25, rank: "A"), now: start.addingTimeInterval(1))

        XCTAssertEqual(state.pose, .powerUp)
        XCTAssertEqual(state.edge, .bottomTrailing)
        XCTAssertEqual(state.bubble, "+25 Fuel XP. A plate logged.")
        XCTAssertEqual(state.priority, .celebration)
        XCTAssertEqual(state.lastEvent, .mealAwarded(xp: 25, rank: "A"))
    }

    func testLowerPriorityEventDoesNotOverrideActiveHigherPriorityEvent() {
        var state = AopOverlayState()

        state.react(to: .workoutCompleted(title: "Push Day", xp: 40), now: start)
        state.react(to: .pageChanged(.coach), now: start.addingTimeInterval(1))

        XCTAssertEqual(state.pose, .celebrate)
        XCTAssertEqual(state.edge, .bottomTrailing)
        XCTAssertEqual(state.bubble, "Push Day complete. +40 Strength XP.")
        XCTAssertEqual(state.priority, .celebration)
        XCTAssertEqual(state.lastEvent, .workoutCompleted(title: "Push Day", xp: 40))
    }

    func testMealPhotoFlowMovesFromSelectedToAnalyzingToAwarded() {
        var state = AopOverlayState()

        state.react(to: .mealPhotoSelected, now: start)

        XCTAssertEqual(state.pose, .mealCheckin)
        XCTAssertEqual(state.edge, .midTrailing)
        XCTAssertEqual(state.bubble, "Got the plate. Let's read it clean.")
        XCTAssertEqual(state.priority, .normal)

        state.react(to: .mealPhotoAnalyzing, now: start.addingTimeInterval(1))

        XCTAssertEqual(state.pose, .coach)
        XCTAssertEqual(state.edge, .midTrailing)
        XCTAssertEqual(state.bubble, "Analyzing fuel, protein, and easy upgrades.")
        XCTAssertEqual(state.priority, .high)

        state.react(to: .mealAwarded(xp: 18, rank: nil), now: start.addingTimeInterval(2))

        XCTAssertEqual(state.pose, .powerUp)
        XCTAssertEqual(state.edge, .bottomTrailing)
        XCTAssertEqual(state.bubble, "+18 Fuel XP. Meal logged.")
        XCTAssertEqual(state.priority, .celebration)
    }

    func testRecoveryQueuedStaysNonBlockingAndDoesNotOverrideWorkoutCompletion() {
        var state = AopOverlayState()

        state.react(to: .recoveryQueued, now: start)

        XCTAssertEqual(state.pose, .recoveryTired)
        XCTAssertEqual(state.edge, .midLeading)
        XCTAssertEqual(state.bubble, "Recovery queued. Keep it gentle.")
        XCTAssertFalse(state.blocksPrimaryControls)
        XCTAssertEqual(state.priority, .low)

        state.react(to: .workoutCompleted(title: nil, xp: 30), now: start.addingTimeInterval(1))
        state.react(to: .recoveryQueued, now: start.addingTimeInterval(2))

        XCTAssertEqual(state.pose, .celebrate)
        XCTAssertEqual(state.edge, .bottomTrailing)
        XCTAssertEqual(state.bubble, "Workout complete. +30 Strength XP.")
        XCTAssertFalse(state.blocksPrimaryControls)
    }

    func testMVPEventsNeverUseCenterPlacement() {
        let events: [AopOverlayEvent] = [
            .pageChanged(.today),
            .pageChanged(.meals),
            .pageChanged(.workouts),
            .pageChanged(.coach),
            .mealPhotoSelected,
            .mealPhotoAnalyzing,
            .mealAwarded(xp: 12, rank: "B"),
            .workoutStarted(title: "Leg Day"),
            .workoutCompleted(title: "Leg Day", xp: 50),
            .streakChanged(days: 7),
            .coachBriefReady,
            .recoveryQueued
        ]

        for event in events {
            var state = AopOverlayState()
            state.react(to: event, now: start)

            XCTAssertTrue(AopOverlayEdge.allCases.contains(state.edge), "\(event) used an unsupported edge")
            XCTAssertFalse(state.blocksPrimaryControls, "\(event) should not block primary controls")
        }
    }
}
