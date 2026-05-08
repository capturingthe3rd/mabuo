import Foundation

struct MealAnalysisService {
    func analyzeMeal(imageData: Data?, mealSlot: MealSlot = .snack) -> MealScan {
        let hasImage = imageData?.isEmpty == false
        let macros = mockMacros(hasImage: hasImage)
        let score = macroScore(for: macros, hasImage: hasImage)
        let decision = analysisDecision(score: score, hasImage: hasImage)

        return MealScan(
            title: hasImage ? "Balanced Power Bowl" : "Sample Recovery Plate",
            calories: macros.calories,
            protein: macros.protein,
            carbs: macros.carbs,
            fat: macros.fat,
            rank: decision.rank,
            upgradeSuggestion: decision.upgradeSuggestion,
            proteinEstimate: "\(macros.protein)g protein estimated from the visible portion.",
            macroEstimate: "\(macros.calories) cal estimate: \(macros.protein)g protein, \(macros.carbs)g carbs, \(macros.fat)g fat.",
            bodyRecompositionGuidance: decision.bodyRecompositionGuidance,
            nextBestMealSuggestion: decision.nextBestMealSuggestion,
            fuelXP: decision.fuelXP,
            mealSlot: mealSlot,
            photoData: hasImage ? imageData : nil,
            confidenceLabel: hasImage ? "photo-backed" : "template"
        )
    }

    func applyManualEdit(
        to meal: MealScan,
        title: String,
        calories: Int,
        protein: Int,
        carbs: Int,
        fat: Int,
        notes: String
    ) {
        let macros = MockMacros(
            calories: max(0, min(5_000, calories)),
            protein: max(0, min(400, protein)),
            carbs: max(0, min(800, carbs)),
            fat: max(0, min(300, fat))
        )
        let score = macroScore(for: macros, hasImage: true)
        let decision = analysisDecision(score: score, hasImage: true)

        meal.title = title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Edited Meal" : title
        meal.calories = macros.calories
        meal.protein = macros.protein
        meal.carbs = macros.carbs
        meal.fat = macros.fat
        meal.rank = decision.rank
        meal.upgradeSuggestion = decision.upgradeSuggestion
        meal.proteinEstimate = "\(macros.protein)g protein manually adjusted from the original scan."
        meal.macroEstimate = "\(macros.calories) cal estimate: \(macros.protein)g protein, \(macros.carbs)g carbs, \(macros.fat)g fat."
        meal.bodyRecompositionGuidance = decision.bodyRecompositionGuidance
        meal.nextBestMealSuggestion = decision.nextBestMealSuggestion
        meal.isManuallyEdited = true
        meal.notes = notes
        meal.confidenceLabel = "\(meal.confidenceLabel) · edited"
        meal.updatedAt = .now
    }

    func fuelSummary(for meals: [MealScan], target: NutritionTarget = .defaultRecomp, date: Date = .now, calendar: Calendar = .current) -> FuelDaySummary {
        MabuoV2DashboardService(calendar: calendar).fuelSummary(for: meals, target: target, date: date)
    }

    func nextMealTarget(summary: FuelDaySummary) -> Int {
        summary.nextMealProteinTarget
    }

    func recompReadiness(summary: FuelDaySummary, isTrainingDay: Bool) -> RecompReadiness {
        let proteinProgress = summary.target.protein > 0 ? min(1, max(0, Double(summary.protein) / Double(summary.target.protein))) : 0
        let mealProgress = summary.expectedMealCount > 0 ? min(1, Double(summary.loggedMealCount) / Double(summary.expectedMealCount)) : 0
        var score = Int((proteinProgress * 70 + mealProgress * 30).rounded())

        let title: String
        let nextMove: String
        if proteinProgress < 0.65 {
            title = "Protein needs an anchor"
            nextMove = "Anchor the next meal with protein and keep the day moving."
        } else if mealProgress < 0.75 {
            title = "Good direction"
            nextMove = "Complete another meal slot so the day has enough fuel."
        } else {
            title = "Recomp signal is steady"
            nextMove = "Hold the line and close the remaining slot cleanly."
        }

        if isTrainingDay {
            score = min(100, score + (summary.mealsBySlot[.postWorkout] == nil ? 4 : 8))
        }

        return RecompReadiness(
            score: score,
            title: title,
            nextMove: isTrainingDay ? "Training day carbs are useful today. \(nextMove)" : "Rest day fuel still starts with protein. \(nextMove)",
            proteinProgress: proteinProgress,
            mealCompletionProgress: mealProgress
        )
    }
}

extension FuelDaySummary {
    var mealSlots: [MealSlot] {
        MealSlot.allCases
    }

    var nextMealProteinTarget: Int {
        guard remainingProtein > 0 else { return 0 }
        return min(55, max(25, Int((Double(remainingProtein) * 0.5).rounded())))
    }

    var missingSlots: [MealSlot] {
        mealSlots.filter { mealsBySlot[$0] == nil }
    }

    var missingSlotText: String {
        guard let slot = missingSlots.first else { return "Fuel slots complete. Hold the signal." }
        return "\(slot.displayName) not logged yet. Complete the signal."
    }

    var nextBestMove: String {
        if nextMealProteinTarget > 0 {
            return "Build the next meal around \(nextMealProteinTarget)g protein."
        }
        return "Protein target is covered. Keep the next plate clean and useful."
    }

    var fuelXPEarned: Int {
        mealsBySlot.values.reduce(0) { $0 + ($1.hasAwardedFuelXP ? $1.fuelXP : 0) }
    }
}

struct NutritionSummaryService {
    var calendar: Calendar = .current

    func summary(for meals: [MealScan], on date: Date = .now, target: NutritionTarget = .defaultRecomp) -> DailyNutritionSummary {
        let dayMeals = meals.filter { calendar.isDate($0.createdAt, inSameDayAs: date) }

        return DailyNutritionSummary(
            mealCount: dayMeals.count,
            calories: dayMeals.reduce(0) { $0 + $1.calories },
            protein: dayMeals.reduce(0) { $0 + $1.protein },
            carbs: dayMeals.reduce(0) { $0 + $1.carbs },
            fat: dayMeals.reduce(0) { $0 + $1.fat },
            target: target
        )
    }
}

private extension MealAnalysisService {
    private func mockMacros(hasImage: Bool) -> MockMacros {
        hasImage
            ? MockMacros(calories: 620, protein: 42, carbs: 68, fat: 18)
            : MockMacros(calories: 540, protein: 36, carbs: 52, fat: 16)
    }

    private func macroScore(for macros: MockMacros, hasImage: Bool) -> Int {
        var score = 0

        score += min(macros.protein, 40)
        score += (450...750).contains(macros.calories) ? 12 : 6
        score += (35...80).contains(macros.carbs) ? 10 : 5
        score += (10...25).contains(macros.fat) ? 6 : 3
        score += hasImage ? 22 : 0

        return score
    }

    private func analysisDecision(score: Int, hasImage: Bool) -> AnalysisDecision {
        let rank: String
        switch score {
        case 90...:
            rank = "A"
        case 60..<90:
            rank = "B"
        case 40..<60:
            rank = "C"
        default:
            rank = "D"
        }

        let fuelXP = max(12, min(50, score / 2))

        if hasImage {
            return AnalysisDecision(
                rank: rank,
                fuelXP: fuelXP,
                upgradeSuggestion: "Add colorful produce to round out micronutrients and keep this at an A-rank rhythm.",
                bodyRecompositionGuidance: "Photo-backed recomp read: strong protein, useful training carbs, and moderate fats make this a solid rebuild meal.",
                nextBestMealSuggestion: "Next meal: lean protein with vegetables first, then add carbs based on training demand."
            )
        }

        return AnalysisDecision(
            rank: rank,
            fuelXP: fuelXP,
            upgradeSuggestion: "Scan a meal photo for sharper scoring; for now, use a lean protein, a slow carb, and something colorful.",
            bodyRecompositionGuidance: "Template recomp plate: palm-plus lean protein, slow carb, colorful produce, and enough fat to stay satisfied.",
            nextBestMealSuggestion: "Next meal: anchor with lean protein, a slow carb, and a colorful side so the day keeps stacking."
        )
    }
}

private struct MockMacros {
    let calories: Int
    let protein: Int
    let carbs: Int
    let fat: Int
}

private struct AnalysisDecision {
    let rank: String
    let fuelXP: Int
    let upgradeSuggestion: String
    let bodyRecompositionGuidance: String
    let nextBestMealSuggestion: String
}
