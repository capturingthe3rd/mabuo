import XCTest
@testable import RebuildMode

final class TodayBootCoordinatorTests: XCTestCase {
    func testColdLaunchRequestsBoot() {
        var coordinator = TodayBootCoordinator()

        XCTAssertTrue(coordinator.shouldBootOnAppear(now: date(0)))
    }

    func testTabSwitchDoesNotReplayBoot() {
        var coordinator = TodayBootCoordinator()

        XCTAssertTrue(coordinator.shouldBootOnAppear(now: date(0)))
        coordinator.markBootComplete()

        XCTAssertFalse(coordinator.shouldBootOnAppear(now: date(10)))
    }

    func testForegroundReturnBeforeThresholdDoesNotReplayBoot() {
        var coordinator = TodayBootCoordinator()
        _ = coordinator.shouldBootOnAppear(now: date(0))
        coordinator.markBootComplete()
        coordinator.didEnterBackground(at: date(10))

        XCTAssertFalse(coordinator.shouldBootOnForeground(at: date(30)))
    }

    func testForegroundReturnAfterThresholdRequestsBoot() {
        var coordinator = TodayBootCoordinator()
        _ = coordinator.shouldBootOnAppear(now: date(0))
        coordinator.markBootComplete()
        coordinator.didEnterBackground(at: date(10))

        XCTAssertTrue(coordinator.shouldBootOnForeground(at: date(56)))
    }

    func testBootCompletionSettlesIntoActiveCommandState() {
        var coordinator = TodayBootCoordinator()

        XCTAssertTrue(coordinator.shouldBootOnAppear(now: date(0)))
        coordinator.markBootComplete()

        XCTAssertTrue(coordinator.hasBootedThisSession)
        XCTAssertNil(coordinator.backgroundedAt)
        XCTAssertFalse(coordinator.shouldBootOnAppear(now: date(1)))
    }

    private func date(_ seconds: TimeInterval) -> Date {
        Date(timeIntervalSince1970: seconds)
    }
}

final class TodayCommandIntentTests: XCTestCase {
    func testNextTrainingPreviewRoutesToCoachWithPreviewCopy() {
        let response = TodayCommandIntent.nextTrainingPreview(title: "Rebuild Upper Strength").response

        XCTAssertEqual(response.route, .tab(.coach))
        XCTAssertEqual(response.aopEvent, .nextWorkout)
        XCTAssertTrue(response.rewardText.contains("Mabuo Upper Strength"))
        XCTAssertTrue(response.rewardText.contains("preview"))
    }

    func testCoachCommandStaysInlineWithReadyCopy() {
        let response = TodayCommandIntent.quickAction(.coachCommand).response

        XCTAssertEqual(response.route, .tab(.today))
        XCTAssertEqual(response.aopEvent, .coachCommandOpened)
        XCTAssertTrue(response.rewardText.contains("PAC ready"))
    }

    func testInlinePACCommandPaletteOffersContextualPrompts() {
        let prompts = TodayPACCommandPrompt.allCases

        XCTAssertEqual(prompts.map(\.title), ["Adjust training", "Quick fuel", "Recovery reset", "Smallest proof"])
        XCTAssertTrue(prompts.allSatisfy { $0.intent.response.route != .sheet(.coachCommand) })
    }

    func testDockActivityAndHealthModesHaveActionableRoutes() {
        XCTAssertEqual(TodayCommandIntent.dockMode(.activity).response.route, .tab(.progress))
        XCTAssertEqual(TodayCommandIntent.dockMode(.health).response.route, .sheet(.recoveryCheckIn))
    }
}
