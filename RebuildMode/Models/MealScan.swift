import Foundation
import SwiftData

@Model
final class MealScan {
    var id: UUID
    var createdAt: Date
    var title: String
    var calories: Int
    var protein: Int
    var carbs: Int
    var fat: Int
    var rank: String
    var upgradeSuggestion: String
    var proteinEstimate: String
    var macroEstimate: String
    var bodyRecompositionGuidance: String
    var nextBestMealSuggestion: String
    var fuelXP: Int

    init(
        id: UUID = UUID(),
        createdAt: Date = .now,
        title: String,
        calories: Int,
        protein: Int,
        carbs: Int,
        fat: Int,
        rank: String,
        upgradeSuggestion: String,
        proteinEstimate: String,
        macroEstimate: String,
        bodyRecompositionGuidance: String,
        nextBestMealSuggestion: String,
        fuelXP: Int
    ) {
        self.id = id
        self.createdAt = createdAt
        self.title = title
        self.calories = calories
        self.protein = protein
        self.carbs = carbs
        self.fat = fat
        self.rank = rank
        self.upgradeSuggestion = upgradeSuggestion
        self.proteinEstimate = proteinEstimate
        self.macroEstimate = macroEstimate
        self.bodyRecompositionGuidance = bodyRecompositionGuidance
        self.nextBestMealSuggestion = nextBestMealSuggestion
        self.fuelXP = fuelXP
    }
}
