import XCTest
@testable import RebuildMode

final class MealAnalysisServiceTests: XCTestCase {
    func testAnalyzeMealScoresPresentImageAsPhotoBackedPowerBowl() {
        let service = MealAnalysisService()

        let result = service.analyzeMeal(imageData: Data([1, 2, 3]))

        XCTAssertEqual(result.title, "Balanced Power Bowl")
        XCTAssertEqual(result.calories, 620)
        XCTAssertEqual(result.protein, 42)
        XCTAssertEqual(result.carbs, 68)
        XCTAssertEqual(result.fat, 18)
        XCTAssertEqual(result.rank, "A")
        XCTAssertEqual(result.fuelXP, 45)
        XCTAssertTrue(result.upgradeSuggestion.localizedCaseInsensitiveContains("colorful produce"))
        XCTAssertTrue(result.proteinEstimate.contains("42g"))
        XCTAssertTrue(result.macroEstimate.contains("620 cal"))
        XCTAssertTrue(result.bodyRecompositionGuidance.localizedCaseInsensitiveContains("recomp"))
        XCTAssertTrue(result.bodyRecompositionGuidance.localizedCaseInsensitiveContains("photo-backed"))
        XCTAssertTrue(result.nextBestMealSuggestion.localizedCaseInsensitiveContains("lean protein"))
    }

    func testAnalyzeMealScoresMissingImageAsTemplateRecoveryPlate() {
        let service = MealAnalysisService()

        let result = service.analyzeMeal(imageData: nil)

        XCTAssertEqual(result.title, "Sample Recovery Plate")
        XCTAssertEqual(result.calories, 540)
        XCTAssertEqual(result.protein, 36)
        XCTAssertEqual(result.carbs, 52)
        XCTAssertEqual(result.fat, 16)
        XCTAssertEqual(result.rank, "B")
        XCTAssertEqual(result.fuelXP, 32)
        XCTAssertTrue(result.upgradeSuggestion.localizedCaseInsensitiveContains("scan a meal photo"))
        XCTAssertTrue(result.proteinEstimate.contains("36g"))
        XCTAssertTrue(result.macroEstimate.contains("540 cal"))
        XCTAssertTrue(result.bodyRecompositionGuidance.localizedCaseInsensitiveContains("template"))
        XCTAssertTrue(result.nextBestMealSuggestion.localizedCaseInsensitiveContains("next meal"))
    }

    func testAnalyzeMealTreatsEmptyImageDataAsMissingImage() {
        let service = MealAnalysisService()

        let missingImageResult = service.analyzeMeal(imageData: nil)
        let emptyImageResult = service.analyzeMeal(imageData: Data())

        XCTAssertEqual(emptyImageResult.title, missingImageResult.title)
        XCTAssertEqual(emptyImageResult.rank, missingImageResult.rank)
        XCTAssertEqual(emptyImageResult.fuelXP, missingImageResult.fuelXP)
        XCTAssertEqual(emptyImageResult.upgradeSuggestion, missingImageResult.upgradeSuggestion)
        XCTAssertEqual(emptyImageResult.bodyRecompositionGuidance, missingImageResult.bodyRecompositionGuidance)
    }
}
