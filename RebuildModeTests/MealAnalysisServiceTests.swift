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

    func testAnalyzeMealStoresMealSlotPhotoDataAndConfidenceLabel() {
        let service = MealAnalysisService()
        let imageData = Data([9, 8, 7])

        let result = service.analyzeMeal(imageData: imageData, mealSlot: .postWorkout)

        XCTAssertEqual(result.mealSlot, .postWorkout)
        XCTAssertEqual(result.photoData, imageData)
        XCTAssertEqual(result.confidenceLabel, "photo-backed")
    }

    func testFuelSummaryShowsProteinRemainingAndNextMealTarget() {
        let calendar = Calendar(identifier: .gregorian)
        let day = calendar.date(from: DateComponents(year: 2026, month: 5, day: 8, hour: 12))!
        let target = NutritionTarget(calories: 2_400, protein: 170, carbs: 240, fat: 75)
        let meals = [
            makeMeal(slot: .breakfast, protein: 42, date: day),
            makeMeal(slot: .lunch, protein: 38, date: day)
        ]

        let summary = MealAnalysisService().fuelSummary(for: meals, target: target, date: day, calendar: calendar)

        XCTAssertEqual(summary.protein, 80)
        XCTAssertEqual(summary.remainingProtein, 90)
        XCTAssertEqual(summary.nextMealProteinTarget, 45)
        XCTAssertTrue(summary.nextBestMove.localizedCaseInsensitiveContains("45g protein"))
    }

    func testRecompReadinessUsesProteinMealsAndTrainingDay() {
        let calendar = Calendar(identifier: .gregorian)
        let day = calendar.date(from: DateComponents(year: 2026, month: 5, day: 8, hour: 12))!
        let service = MealAnalysisService()
        let summary = service.fuelSummary(
            for: [
                makeMeal(slot: .breakfast, protein: 45, date: day),
                makeMeal(slot: .lunch, protein: 45, date: day),
                makeMeal(slot: .postWorkout, protein: 40, date: day)
            ],
            target: NutritionTarget(calories: 2_400, protein: 170, carbs: 240, fat: 75),
            date: day,
            calendar: calendar
        )

        let trainingDayReadiness = service.recompReadiness(summary: summary, isTrainingDay: true)
        let restDayReadiness = service.recompReadiness(summary: summary, isTrainingDay: false)

        XCTAssertGreaterThan(trainingDayReadiness.score, restDayReadiness.score)
        XCTAssertTrue(trainingDayReadiness.nextMove.localizedCaseInsensitiveContains("training"))
        XCTAssertEqual(trainingDayReadiness.proteinProgress, 130.0 / 170.0, accuracy: 0.001)
    }

    func testMealSlotsIncludeBreakfastLunchDinnerSnackAndPostWorkout() {
        let summary = MealAnalysisService().fuelSummary(for: [], target: .defaultRecomp, date: .now)

        XCTAssertEqual(summary.mealSlots, [.breakfast, .lunch, .dinner, .snack, .postWorkout])
        XCTAssertEqual(summary.missingSlots, [.breakfast, .lunch, .dinner, .snack, .postWorkout])
        XCTAssertEqual(summary.missingSlotText, "Breakfast not logged yet. Complete the signal.")
    }

    func testSavedMealStoresSlotPhotoConfidenceAndGuidance() {
        let imageData = Data([4, 2, 4, 2])

        let meal = MealAnalysisService().analyzeMeal(imageData: imageData, mealSlot: .dinner)

        XCTAssertEqual(meal.mealSlot, .dinner)
        XCTAssertEqual(meal.photoData, imageData)
        XCTAssertEqual(meal.confidenceLabel, "photo-backed")
        XCTAssertTrue(meal.bodyRecompositionGuidance.localizedCaseInsensitiveContains("recomp"))
        XCTAssertTrue(meal.nextBestMealSuggestion.localizedCaseInsensitiveContains("next meal"))
    }

    func testEditingMealDoesNotReawardFuelXP() {
        let profile = RebuildProfile()
        let meal = MealAnalysisService().analyzeMeal(imageData: Data([1, 2, 3]))
        let rewardEngine = RewardEngine()

        let firstAward = rewardEngine.awardMeal(meal, to: profile)
        MealAnalysisService().applyManualEdit(
            to: meal,
            title: "Adjusted Fuel Bowl",
            calories: 710,
            protein: 58,
            carbs: 70,
            fat: 20,
            notes: "Corrected after weighing."
        )
        let secondAward = rewardEngine.awardMeal(meal, to: profile)

        XCTAssertEqual(firstAward.awardedXP, 45)
        XCTAssertEqual(secondAward.awardedXP, 0)
        XCTAssertEqual(profile.fuelXP, 45)
        XCTAssertTrue(meal.hasAwardedFuelXP)
        XCTAssertTrue(meal.isManuallyEdited)
    }

    func testNutritionSummaryUsesLocalCalendarDayAndClampsProgress() {
        let calendar = Calendar(identifier: .gregorian)
        let day = calendar.date(from: DateComponents(year: 2026, month: 5, day: 7, hour: 12))!
        let todayMeal = MealAnalysisService().analyzeMeal(imageData: Data([1]))
        todayMeal.createdAt = day
        let yesterdayMeal = MealAnalysisService().analyzeMeal(imageData: nil)
        yesterdayMeal.createdAt = calendar.date(byAdding: .day, value: -1, to: day)!

        let summary = NutritionSummaryService(calendar: calendar).summary(
            for: [todayMeal, yesterdayMeal],
            on: day,
            target: .defaultRecomp
        )

        XCTAssertEqual(summary.mealCount, 1)
        XCTAssertEqual(summary.protein, 42)
        XCTAssertEqual(summary.calories, 620)
        XCTAssertEqual(summary.proteinProgress, 42.0 / 170.0, accuracy: 0.001)
        XCTAssertEqual(summary.calorieProgress, 620.0 / 2400.0, accuracy: 0.001)
    }

    func testManualMealEditUpdatesGuidanceWithoutChangingAwardedFuelXP() {
        let meal = MealAnalysisService().analyzeMeal(imageData: Data([1, 2, 3]))
        let originalXP = meal.fuelXP

        MealAnalysisService().applyManualEdit(
            to: meal,
            title: "Edited Chicken Rice Bowl",
            calories: 700,
            protein: 55,
            carbs: 78,
            fat: 16,
            notes: "Bigger post training meal"
        )

        XCTAssertEqual(meal.title, "Edited Chicken Rice Bowl")
        XCTAssertEqual(meal.protein, 55)
        XCTAssertEqual(meal.fuelXP, originalXP)
        XCTAssertTrue(meal.isManuallyEdited)
        XCTAssertTrue(meal.notes.localizedCaseInsensitiveContains("post training"))
        XCTAssertTrue(meal.macroEstimate.contains("700 cal"))
        XCTAssertTrue(meal.proteinEstimate.contains("55g"))
    }

    private func makeMeal(slot: MealSlot, protein: Int, date: Date) -> MealScan {
        MealScan(
            createdAt: date,
            title: slot.displayName,
            calories: 500,
            protein: protein,
            carbs: 45,
            fat: 18,
            rank: "B",
            upgradeSuggestion: "Add a protein anchor.",
            proteinEstimate: "\(protein)g protein",
            macroEstimate: "500 cal",
            bodyRecompositionGuidance: "Useful recomp fuel.",
            nextBestMealSuggestion: "Keep stacking protein.",
            fuelXP: 25,
            mealSlot: slot,
            confidenceLabel: "photo-backed"
        )
    }
}
