import XCTest
@testable import RebuildMode

final class MealAnalysisServiceTests: XCTestCase {
    private struct FailingMealEstimateClient: MealEstimateClient {
        func estimateMeal(
            imageData: Data,
            mealSlot: MealSlot,
            preference: MealAIProviderPreference,
            memoryHints: [MealMemoryHint]
        ) async throws -> MealVisualEstimate {
            throw URLError(.cannotConnectToHost)
        }
    }

    private struct RecordingMealEstimateClient: MealEstimateClient {
        let estimate: MealVisualEstimate
        let onCall: (MealAIProviderPreference, [MealMemoryHint]) -> Void

        func estimateMeal(
            imageData: Data,
            mealSlot: MealSlot,
            preference: MealAIProviderPreference,
            memoryHints: [MealMemoryHint]
        ) async throws -> MealVisualEstimate {
            onCall(preference, memoryHints)
            return estimate
        }
    }

    private struct SuccessfulLocalMealEstimateClient: LocalMealEstimateClient {
        let estimate: MealVisualEstimate

        func estimateMeal(imageData: Data?, mealSlot: MealSlot) async throws -> MealVisualEstimate {
            estimate
        }
    }

    private struct MissingLocalMealEstimateClient: LocalMealEstimateClient {
        func estimateMeal(imageData: Data?, mealSlot: MealSlot) async throws -> MealVisualEstimate {
            throw LocalMealEstimateError.modelMissing
        }
    }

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

    func testAnalyzeMealCanUseAIVisionEstimateWhenAvailable() {
        let service = MealAnalysisService()
        let estimate = MealVisualEstimate(
            title: "Chicken Rice Egg Bowl",
            calories: 710,
            protein: 56,
            carbs: 82,
            fat: 18,
            confidence: 0.78,
            detectedFoods: ["chicken", "rice", "egg"],
            assumptions: ["rice portion estimated from bowl area"]
        )

        let result = service.analyzeMeal(
            imageData: Data([7, 7, 7]),
            mealSlot: .lunch,
            visualEstimate: estimate
        )

        XCTAssertEqual(result.title, "Chicken Rice Egg Bowl")
        XCTAssertEqual(result.calories, 710)
        XCTAssertEqual(result.protein, 56)
        XCTAssertEqual(result.carbs, 82)
        XCTAssertEqual(result.fat, 18)
        XCTAssertEqual(result.mealSlot, .lunch)
        XCTAssertEqual(result.confidenceLabel, "ai-estimate 78%")
        XCTAssertTrue(result.upgradeSuggestion.localizedCaseInsensitiveContains("chicken"))
        XCTAssertTrue(result.bodyRecompositionGuidance.localizedCaseInsensitiveContains("AI"))
        XCTAssertTrue(result.nextBestMealSuggestion.localizedCaseInsensitiveContains("correct"))
    }

    func testBackendResponseMapsAnthropicEstimate() {
        let response = MealAIBackendResponse(
            title: "Chicken Adobo Rice Plate",
            detectedFoods: ["chicken adobo", "rice"],
            calories: 680,
            protein: 48,
            carbs: 76,
            fat: 20,
            confidence: 0.84,
            assumptions: ["Rice portion estimated visually."],
            provider: MealEstimateSource.anthropic.rawValue,
            providerModel: "claude-sonnet"
        )

        let estimate = response.visualEstimate()

        XCTAssertEqual(estimate.provider, .anthropic)
        XCTAssertEqual(estimate.providerModel, "claude-sonnet")
        XCTAssertEqual(estimate.title, "Chicken Adobo Rice Plate")
        XCTAssertEqual(estimate.protein, 48)
        XCTAssertEqual(estimate.detectedFoods, ["chicken adobo", "rice"])
    }

    func testBackendResponseMapsOpenAIFallbackEstimate() {
        let response = MealAIBackendResponse(
            title: "Salmon Egg Bowl",
            detectedFoods: ["salmon", "egg", "rice"],
            calories: 730,
            protein: 52,
            carbs: 70,
            fat: 26,
            confidence: 0.79,
            assumptions: ["Sauce calories estimated."],
            provider: MealEstimateSource.openAI.rawValue,
            providerModel: "gpt-4.1-mini"
        )

        let estimate = response.visualEstimate()

        XCTAssertEqual(estimate.provider, .openAI)
        XCTAssertEqual(estimate.providerModel, "gpt-4.1-mini")
        XCTAssertEqual(estimate.calories, 730)
        XCTAssertEqual(estimate.confidence, 0.79, accuracy: 0.001)
    }

    func testProviderPreferenceAutoChoosesAnthropicBeforeOpenAI() {
        XCTAssertEqual(MealAIProviderPreference.auto.cloudOrder, [.anthropic, .openAI])
        XCTAssertEqual(MealAIProviderPreference.anthropic.cloudOrder, [.anthropic])
        XCTAssertEqual(MealAIProviderPreference.openAI.cloudOrder, [.openAI])
        XCTAssertEqual(MealAIProviderPreference.local.cloudOrder, [])
        XCTAssertTrue(MealAIProviderPreference.auto.allowsCloud)
        XCTAssertFalse(MealAIProviderPreference.local.allowsCloud)
    }

    func testFoodMemoryMatchesRepeatedMealAndAvoidsCloud() async {
        let imageData = Data([1, 3, 5, 7])
        let signature = FoodMemoryService().imageSignature(for: imageData)
        let memory = FoodMemory(
            title: "Paolo Usual Chicken Bowl",
            calories: 690,
            protein: 54,
            carbs: 78,
            fat: 18,
            confidence: 0.88,
            provider: .anthropic,
            providerModel: "claude-sonnet",
            detectedFoods: ["chicken", "rice"],
            imageSignature: signature
        )
        var didCallCloud = false
        let client = RecordingMealEstimateClient(
            estimate: MealVisualEstimate(
                title: "Should Not Run",
                calories: 1,
                protein: 1,
                carbs: 1,
                fat: 1,
                confidence: 0.90,
                detectedFoods: [],
                assumptions: [],
                provider: .anthropic,
                providerModel: "cloud"
            ),
            onCall: { _, _ in didCallCloud = true }
        )

        let result = await MealAIAnalysisCoordinator().analyze(
            imageData: imageData,
            mealSlot: .lunch,
            memories: [memory],
            preference: .auto,
            client: client
        )

        XCTAssertEqual(result.status, .rememberedMeal)
        XCTAssertEqual(result.estimate?.provider, .foodMemory)
        XCTAssertEqual(result.estimate?.protein, 54)
        XCTAssertFalse(didCallCloud)
    }

    func testCloudFailureReturnsLocalFallbackWithoutBlockingSave() async {
        let result = await MealAIAnalysisCoordinator().analyze(
            imageData: Data([9, 9, 9]),
            mealSlot: .dinner,
            memories: [],
            preference: .auto,
            client: FailingMealEstimateClient(),
            localClient: nil
        )

        XCTAssertEqual(result.status, .localEstimate)
        XCTAssertNil(result.estimate)
        XCTAssertNotNil(result.fallbackReason)
        XCTAssertFalse(result.fallbackReason?.contains("NSURLErrorDomain") == true)
        XCTAssertTrue(result.fallbackReason?.localizedCaseInsensitiveContains("backend") == true)
    }

    func testLocalGemmaPreferenceUsesLocalEstimateWhenAvailable() async {
        let estimate = MealVisualEstimate(
            title: "Local Gemma Chicken Bowl",
            calories: 700,
            protein: 55,
            carbs: 80,
            fat: 18,
            confidence: 0.82,
            detectedFoods: ["chicken", "rice"],
            assumptions: ["Generated on-device."],
            provider: .localFallback,
            providerModel: "gemma-local"
        )

        let result = await MealAIAnalysisCoordinator().analyze(
            imageData: Data([3, 3, 3]),
            mealSlot: .lunch,
            memories: [],
            preference: .local,
            client: FailingMealEstimateClient(),
            localClient: SuccessfulLocalMealEstimateClient(estimate: estimate)
        )

        XCTAssertEqual(result.status, .aiEstimate)
        XCTAssertEqual(result.estimate?.title, "Local Gemma Chicken Bowl")
        XCTAssertEqual(result.localModelStatus, .ready)
    }

    func testLocalGemmaPreferenceFallsBackWhenModelMissing() async {
        let result = await MealAIAnalysisCoordinator().analyze(
            imageData: Data([4, 4, 4]),
            mealSlot: .snack,
            memories: [],
            preference: .local,
            client: nil,
            localClient: MissingLocalMealEstimateClient()
        )

        XCTAssertEqual(result.status, .localEstimate)
        XCTAssertEqual(result.estimate?.provider, .localFallback)
        XCTAssertEqual(result.localModelStatus, .missingModel)
        XCTAssertTrue(result.fallbackReason?.localizedCaseInsensitiveContains("gemma") == true)
    }

    func testManualMealCorrectionUpdatesFoodMemoryBaseline() {
        let imageData = Data([2, 4, 6, 8])
        let service = MealAnalysisService()
        let meal = service.analyzeMeal(
            imageData: imageData,
            mealSlot: .postWorkout,
            visualEstimate: MealVisualEstimate(
                title: "Chicken Rice Bowl",
                calories: 650,
                protein: 46,
                carbs: 75,
                fat: 17,
                confidence: 0.76,
                detectedFoods: ["chicken", "rice"],
                assumptions: ["Initial visual estimate."],
                provider: .anthropic,
                providerModel: "claude-sonnet"
            )
        )
        let memoryService = FoodMemoryService()
        let memory = memoryService.remember(
            meal: meal,
            visualEstimate: nil,
            imageData: imageData,
            memories: []
        )

        service.applyManualEdit(
            to: meal,
            title: "Chicken Rice Bowl",
            calories: 720,
            protein: 58,
            carbs: 82,
            fat: 18,
            notes: "Weighed after scan."
        )
        let updated = memoryService.remember(
            meal: meal,
            visualEstimate: MealVisualEstimate(
                title: "Chicken Rice Bowl",
                calories: 650,
                protein: 46,
                carbs: 75,
                fat: 17,
                confidence: 0.76,
                detectedFoods: ["chicken", "rice"],
                assumptions: ["Initial visual estimate."],
                provider: .anthropic,
                providerModel: "claude-sonnet"
            ),
            imageData: imageData,
            memories: [memory]
        )

        XCTAssertEqual(updated.id, memory.id)
        XCTAssertEqual(updated.calories, 720)
        XCTAssertEqual(updated.protein, 58)
        XCTAssertEqual(updated.correctedCount, 1)
        XCTAssertEqual(updated.confidence, 0.95, accuracy: 0.001)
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

    func testFuelSummaryBuildsNextMealPaceAndPACNudge() {
        let calendar = Calendar(identifier: .gregorian)
        let day = calendar.date(from: DateComponents(year: 2026, month: 5, day: 8, hour: 15))!
        let target = NutritionTarget(calories: 2_400, protein: 170, carbs: 240, fat: 75)
        let meals = [
            makeMeal(slot: .breakfast, protein: 36, date: day)
        ]

        let summary = MealAnalysisService().fuelSummary(for: meals, target: target, date: day, calendar: calendar)

        XCTAssertEqual(summary.nextBestMealTitle, "Next Best Meal")
        XCTAssertTrue(summary.nextBestMealInstruction.localizedCaseInsensitiveContains("55g protein"))
        XCTAssertEqual(summary.mealPaceLabel, "Behind pace")
        XCTAssertTrue(summary.recoveryFuelSignal.localizedCaseInsensitiveContains("protein"))
        XCTAssertTrue(summary.aopMealNudge.localizedCaseInsensitiveContains("PAC"))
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

    func testNutritionSourceKeepsOnePrimaryFuelDashboard() throws {
        let sourceRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let mealScanSource = try String(
            contentsOf: sourceRoot.appendingPathComponent("RebuildMode/Features/MealScan/MealScanView.swift"),
            encoding: .utf8
        )
        let dashboardSource = try String(
            contentsOf: sourceRoot.appendingPathComponent("RebuildMode/Features/MealScan/FuelDashboardView.swift"),
            encoding: .utf8
        )

        XCTAssertFalse(mealScanSource.contains("Today fuel"))
        XCTAssertFalse(mealScanSource.contains("DailyMacroProgressCard"))
        XCTAssertFalse(dashboardSource.contains("Today Fuel"))
        XCTAssertFalse(dashboardSource.contains("NutritionDropdownPanel"))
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
