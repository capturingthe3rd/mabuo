import Foundation
import SwiftData

@Model
final class MealScan {
    var id: UUID
    var createdAt: Date
    var updatedAt: Date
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
    var hasAwardedFuelXP: Bool
    var isManuallyEdited: Bool
    var notes: String
    var mealSlotRawValue: String
    var photoData: Data?
    var confidenceLabel: String

    init(
        id: UUID = UUID(),
        createdAt: Date = .now,
        updatedAt: Date = .now,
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
        fuelXP: Int,
        hasAwardedFuelXP: Bool = false,
        isManuallyEdited: Bool = false,
        notes: String = "",
        mealSlot: MealSlot = .snack,
        photoData: Data? = nil,
        confidenceLabel: String = "template"
    ) {
        self.id = id
        self.createdAt = createdAt
        self.updatedAt = updatedAt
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
        self.hasAwardedFuelXP = hasAwardedFuelXP
        self.isManuallyEdited = isManuallyEdited
        self.notes = notes
        self.mealSlotRawValue = mealSlot.rawValue
        self.photoData = photoData
        self.confidenceLabel = confidenceLabel
    }

    var mealSlot: MealSlot {
        get { MealSlot(rawValue: mealSlotRawValue) ?? .snack }
        set { mealSlotRawValue = newValue.rawValue }
    }
}

enum MealSlot: String, CaseIterable, Codable, Identifiable {
    case breakfast
    case lunch
    case dinner
    case snack
    case postWorkout

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .breakfast: "Breakfast"
        case .lunch: "Lunch"
        case .dinner: "Dinner"
        case .snack: "Snack"
        case .postWorkout: "Post-workout"
        }
    }
}

struct NutritionTarget: Equatable {
    static let defaultRecomp = NutritionTarget(calories: 2_400, protein: 170, carbs: 240, fat: 75)

    var calories: Int
    var protein: Int
    var carbs: Int
    var fat: Int
}

struct DailyNutritionSummary: Equatable {
    var mealCount: Int
    var calories: Int
    var protein: Int
    var carbs: Int
    var fat: Int
    var target: NutritionTarget

    var calorieProgress: Double { progress(calories, target.calories) }
    var proteinProgress: Double { progress(protein, target.protein) }
    var carbsProgress: Double { progress(carbs, target.carbs) }
    var fatProgress: Double { progress(fat, target.fat) }

    var proteinText: String {
        "\(protein)g"
    }

    var mealText: String {
        "\(mealCount) meals · \(Int(proteinProgress * 100))% protein"
    }

    private func progress(_ value: Int, _ target: Int) -> Double {
        guard target > 0 else { return 0 }
        return min(1, max(0, Double(value) / Double(target)))
    }
}
