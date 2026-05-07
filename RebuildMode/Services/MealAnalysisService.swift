import Foundation

struct MealAnalysisService {
    func analyzeMeal(imageData: Data?) -> MealScan {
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
            fuelXP: decision.fuelXP
        )
    }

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
