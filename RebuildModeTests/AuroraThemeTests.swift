import XCTest
import SwiftUI
@testable import RebuildMode

final class AuroraThemeTests: XCTestCase {
    func testAuroraThemeExposesDashboardTokens() {
        _ = AuroraTheme.backgroundBase
        _ = AuroraTheme.primaryText
        _ = AuroraTheme.secondaryText
        _ = AuroraTheme.trainingAccent
        _ = AuroraTheme.fuelAccent
        _ = AuroraTheme.recoveryAccent
        _ = AuroraTheme.disciplineAccent
    }

    func testAuroraThemeMapsStatsToReadableAccents() {
        for stat in AthleteStat.allCases {
            _ = AuroraTheme.accent(for: stat)
        }
    }
}
