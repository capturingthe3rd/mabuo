import XCTest
@testable import RebuildMode

final class RebuildModeTests: XCTestCase {
    func testAppRootViewCanBeReferenced() {
        _ = AppRootView()
    }

    func testTodayQuickActionsMapToExpectedRootRoutes() {
        XCTAssertEqual(AppRootRoute.quickActionRoute(for: .train), .tab(.coach))
        XCTAssertEqual(AppRootRoute.quickActionRoute(for: .mealScan), .tab(.meal))
        XCTAssertEqual(AppRootRoute.quickActionRoute(for: .recovery), .sheet(.recoveryCheckIn))
        XCTAssertEqual(AppRootRoute.quickActionRoute(for: .habits), .sheet(.habitCheckIn))
        XCTAssertEqual(AppRootRoute.quickActionRoute(for: .coachCommand), .tab(.today))
    }

    func testVisibleTabTitlesUseMabuoProductLanguage() {
        XCTAssertEqual(AppRootTab.coach.title, "Train")
        XCTAssertEqual(AppRootTab.meal.title, "Fuel")
        XCTAssertEqual(AppRootTab.progress.title, "Progress")
        XCTAssertFalse(AppRootTab.allCases.contains(.avatar))
    }

    func testPlaceholderSheetsHaveUsefulCopy() {
        for sheet in AppRootSheet.allCases {
            XCTAssertFalse(sheet.title.isEmpty)
            XCTAssertFalse(sheet.message.isEmpty)
            XCTAssertFalse(sheet.symbolName.isEmpty)
        }
    }

    func testPlaceholderSheetsExposeUsefulPrimaryActionsWhereNeeded() {
        XCTAssertEqual(AppRootSheet.versionStatus.primaryRoute, .tab(.progress))
        XCTAssertEqual(AppRootSheet.notifications.primaryRoute, .tab(.today))
        XCTAssertNil(AppRootSheet.coachCommand.primaryRoute)
        XCTAssertEqual(AppRootSheet.recoveryCheckIn.primaryRoute, .tab(.today))
        XCTAssertEqual(AppRootSheet.habitCheckIn.primaryRoute, .tab(.today))
        XCTAssertNil(AppRootSheet.menu.primaryRoute)

        for sheet in AppRootSheet.allCases where sheet != .menu && sheet != .coachCommand {
            XCTAssertFalse(sheet.primaryActionTitle.isEmpty)
        }
    }

    func testHealthDailySnapshotBuildsReadableBetaSignal() {
        let snapshot = HealthDailySnapshot(
            date: Date(timeIntervalSinceReferenceDate: 0),
            activeEnergyCalories: 525,
            stepCount: 8_400,
            sleepHours: 7.25,
            restingHeartRate: 58,
            workoutMinutes: 46
        )

        XCTAssertEqual(snapshot.stepText, "8.4k")
        XCTAssertEqual(snapshot.activeEnergyText, "525")
        XCTAssertEqual(snapshot.sleepText, "7.3h")
        XCTAssertEqual(snapshot.restingHeartRateText, "58")
        XCTAssertEqual(snapshot.workoutMinutesText, "46m")
        XCTAssertGreaterThan(snapshot.readinessScore, 70)
        XCTAssertTrue(snapshot.guardrailText.localizedCaseInsensitiveContains("ready"))
    }

    func testHealthDailySnapshotFallsBackWhenHealthDataIsMissing() {
        let snapshot = HealthDailySnapshot(date: Date(timeIntervalSinceReferenceDate: 0))

        XCTAssertEqual(snapshot.stepText, "--")
        XCTAssertEqual(snapshot.activeEnergyText, "--")
        XCTAssertEqual(snapshot.sleepText, "--")
        XCTAssertEqual(snapshot.restingHeartRateText, "--")
        XCTAssertEqual(snapshot.workoutMinutesText, "--")
        XCTAssertEqual(snapshot.readinessScore, 50)
        XCTAssertTrue(snapshot.guardrailText.localizedCaseInsensitiveContains("connect apple health"))
    }
}
