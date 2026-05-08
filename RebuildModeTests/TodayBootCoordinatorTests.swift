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
