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

    func testPlaceholderSheetsHaveUsefulCopy() {
        for sheet in AppRootSheet.allCases {
            XCTAssertFalse(sheet.title.isEmpty)
            XCTAssertFalse(sheet.message.isEmpty)
            XCTAssertFalse(sheet.symbolName.isEmpty)
        }
    }
}
