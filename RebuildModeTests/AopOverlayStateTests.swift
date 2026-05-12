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
        XCTAssertEqual(state.edge, .topTrailing)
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
        XCTAssertEqual(state.edge, .topTrailing)
        XCTAssertNil(state.bubble)
        XCTAssertNil(state.expiresAt)
        XCTAssertEqual(state.priority, .quiet)
        XCTAssertEqual(state.lastEvent, .idle)
        XCTAssertNil(state.animation)
    }

    func testTodayPageChangeUsesCleanIdleOverlayAnimation() {
        var state = AopOverlayState()

        state.react(to: .pageChanged(.today), now: start)

        XCTAssertEqual(state.pose, .idle)
        XCTAssertEqual(state.animation, .idleEdge)
        XCTAssertNil(state.expiresAt)
        XCTAssertTrue(state.isVisuallyActive)
    }

    func testPageChangeIdleCompanionDoesNotExpire() {
        var state = AopOverlayState()

        state.react(to: .pageChanged(.progress), now: start)
        state.tick(now: start.addingTimeInterval(AopOverlayState.defaultEventTTL + 10))

        XCTAssertEqual(state.animation, .idleEdge)
        XCTAssertTrue(state.isVisuallyActive)
    }

    func testWorkoutStartedUsesCleanMovementOverlayAnimation() {
        var state = AopOverlayState()

        state.react(to: .workoutStarted(title: "Push Day"), now: start)

        XCTAssertEqual(state.pose, .strengthTraining)
        XCTAssertEqual(state.animation, .edgeWalk)
    }

    func testAnchoredPresenceClearsTransientOverlayAnimation() {
        var state = AopOverlayState()

        state.react(to: .workoutStarted(title: "Push Day"), now: start)
        state.setAnchoredPresenceVisible(true)

        XCTAssertEqual(state.pose, .idle)
        XCTAssertNil(state.animation)
        XCTAssertTrue(state.isAnchoredPresenceVisible)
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

    func testHabitAndCoachCommandEventsStayUsefulAndEdgeBased() {
        var habitState = AopOverlayState()
        habitState.react(to: .habitQueued, now: start)

        XCTAssertEqual(habitState.pose, .powerUp)
        XCTAssertEqual(habitState.edge, .bottomTrailing)
        XCTAssertEqual(habitState.bubble, "Habit queued. One small proof.")
        XCTAssertFalse(habitState.blocksPrimaryControls)

        var coachState = AopOverlayState()
        coachState.react(to: .coachCommandOpened, now: start)

        XCTAssertEqual(coachState.pose, .coach)
        XCTAssertEqual(coachState.edge, .bottomTrailing)
        XCTAssertEqual(coachState.bubble, "AI Aop open. Pick the next move.")
        XCTAssertFalse(coachState.blocksPrimaryControls)
    }

    func testUnlockEarnedAndFormAdvancedUseCelebrationWithoutCentering() {
        var state = AopOverlayState()

        state.react(to: .unlockEarned(name: "Training Wraps"), now: start)

        XCTAssertEqual(state.pose, .celebrate)
        XCTAssertEqual(state.edge, .bottomTrailing)
        XCTAssertEqual(state.bubble, "Training Wraps unlocked. Aop upgraded.")

        state.react(to: .formAdvanced(form: .training), now: start.addingTimeInterval(AopOverlayState.defaultEventTTL + 1))

        XCTAssertEqual(state.pose, .powerUp)
        XCTAssertEqual(state.edge, .bottomTrailing)
        XCTAssertEqual(state.bubble, "Training Mode online. The work is showing.")
    }

    func testAopOverlayIgnoresDuplicateAnchoredPresence() {
        var state = AopOverlayState()

        state.setAnchoredPresenceVisible(true)
        state.react(to: .pageChanged(.avatar), now: start)
        state.react(to: .unlockEarned(name: "Fuel Scout"), now: start)

        XCTAssertEqual(state.pose, .idle)
        XCTAssertEqual(state.edge, .topTrailing)
        XCTAssertNil(state.bubble)
        XCTAssertEqual(state.priority, .quiet)
        XCTAssertTrue(state.isAnchoredPresenceVisible)

        state.setAnchoredPresenceVisible(false)
        state.react(to: .unlockEarned(name: "Fuel Scout"), now: start)

        XCTAssertEqual(state.pose, .celebrate)
        XCTAssertEqual(state.bubble, "Fuel Scout unlocked. Aop upgraded.")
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
            .recoveryQueued,
            .habitQueued,
            .coachCommandOpened,
            .unlockEarned(name: "Fuel Aura"),
            .formAdvanced(form: .training)
        ]

        for event in events {
            var state = AopOverlayState()
            state.react(to: event, now: start)

            XCTAssertTrue(AopOverlayEdge.allCases.contains(state.edge), "\(event) used an unsupported edge")
            XCTAssertFalse(state.blocksPrimaryControls, "\(event) should not block primary controls")
        }
    }

    func testAopOverlayPositionsKeepAvatarFullyOnScreen() {
        let iPhone15ProMaxSize = CGSize(width: 430, height: 932)
        let avatarSize = AopOverlayView.avatarSize
        let halfAvatar = avatarSize / 2

        for edge in AopOverlayEdge.allCases {
            let position = AopOverlayView.avatarPosition(for: edge, in: iPhone15ProMaxSize)

            XCTAssertGreaterThanOrEqual(position.x - halfAvatar, 0, "\(edge) clips off the leading edge")
            XCTAssertLessThanOrEqual(position.x + halfAvatar, iPhone15ProMaxSize.width, "\(edge) clips off the trailing edge")
            XCTAssertGreaterThanOrEqual(position.y - halfAvatar, 0, "\(edge) clips above the screen")
            XCTAssertLessThanOrEqual(position.y + halfAvatar, iPhone15ProMaxSize.height, "\(edge) clips below the screen")
        }
    }

    func testQuietPageChangeKeepsAopVisibleAsCompanion() {
        var state = AopOverlayState()
        state.react(to: .pageChanged(.today), now: start)

        XCTAssertTrue(state.isVisuallyActive)

        state.react(to: .coachCommandOpened, now: start.addingTimeInterval(AopOverlayState.defaultEventTTL + 1))

        XCTAssertTrue(state.isVisuallyActive)
    }
}
