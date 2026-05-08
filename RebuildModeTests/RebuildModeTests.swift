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
        XCTAssertEqual(AppRootRoute.quickActionRoute(for: .coachCommand), .sheet(.coachCommand))
    }

    func testVisibleTabTitlesUseMabuoProductLanguage() {
        XCTAssertEqual(AppRootTab.coach.title, "Train")
        XCTAssertEqual(AppRootTab.meal.title, "Nutrition")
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
        XCTAssertEqual(AppRootSheet.coachCommand.primaryRoute, .tab(.coach))
        XCTAssertEqual(AppRootSheet.recoveryCheckIn.primaryRoute, .tab(.today))
        XCTAssertEqual(AppRootSheet.habitCheckIn.primaryRoute, .tab(.today))
        XCTAssertNil(AppRootSheet.menu.primaryRoute)

        for sheet in AppRootSheet.allCases where sheet != .menu {
            XCTAssertFalse(sheet.primaryActionTitle.isEmpty)
        }
    }
}
