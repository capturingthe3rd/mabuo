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

@Model
final class FoodMemory {
    var id: UUID
    var createdAt: Date
    var updatedAt: Date
    var lastUsedAt: Date
    var title: String
    var normalizedTitle: String
    var calories: Int
    var protein: Int
    var carbs: Int
    var fat: Int
    var confidence: Double
    var providerRawValue: String
    var providerModel: String
    var correctedCount: Int
    var detectedFoodsData: Data
    var assumptionsData: Data
    var imageSignature: String

    init(
        id: UUID = UUID(),
        createdAt: Date = .now,
        updatedAt: Date = .now,
        lastUsedAt: Date = .now,
        title: String,
        calories: Int,
        protein: Int,
        carbs: Int,
        fat: Int,
        confidence: Double,
        provider: MealEstimateSource,
        providerModel: String,
        correctedCount: Int = 0,
        detectedFoods: [String] = [],
        assumptions: [String] = [],
        imageSignature: String = ""
    ) {
        self.id = id
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.lastUsedAt = lastUsedAt
        self.title = title
        self.normalizedTitle = FoodMemory.normalized(title)
        self.calories = calories
        self.protein = protein
        self.carbs = carbs
        self.fat = fat
        self.confidence = min(1, max(0, confidence))
        self.providerRawValue = provider.rawValue
        self.providerModel = providerModel
        self.correctedCount = max(0, correctedCount)
        self.detectedFoodsData = (try? JSONEncoder().encode(detectedFoods.map(FoodMemory.normalized))) ?? Data()
        self.assumptionsData = (try? JSONEncoder().encode(assumptions)) ?? Data()
        self.imageSignature = imageSignature
    }

    var detectedFoods: [String] {
        get { (try? JSONDecoder().decode([String].self, from: detectedFoodsData)) ?? [] }
        set { detectedFoodsData = (try? JSONEncoder().encode(newValue.map(FoodMemory.normalized))) ?? Data() }
    }

    var assumptions: [String] {
        get { (try? JSONDecoder().decode([String].self, from: assumptionsData)) ?? [] }
        set { assumptionsData = (try? JSONEncoder().encode(newValue)) ?? Data() }
    }

    var provider: MealEstimateSource {
        get { MealEstimateSource(rawValue: providerRawValue) ?? .localFallback }
        set { providerRawValue = newValue.rawValue }
    }

    func visualEstimate() -> MealVisualEstimate {
        MealVisualEstimate(
            title: title,
            calories: calories,
            protein: protein,
            carbs: carbs,
            fat: fat,
            confidence: confidence,
            detectedFoods: detectedFoods,
            assumptions: assumptions.isEmpty ? ["Matched from your saved Food Memory. Adjust portion if this plate is larger or smaller."] : assumptions,
            provider: .foodMemory,
            providerModel: providerModel.isEmpty ? "on-device-memory" : providerModel
        )
    }

    func update(from meal: MealScan, detectedFoods: [String], assumptions: [String], provider: MealEstimateSource, providerModel: String, imageSignature: String) {
        title = meal.title
        normalizedTitle = FoodMemory.normalized(meal.title)
        calories = meal.calories
        protein = meal.protein
        carbs = meal.carbs
        fat = meal.fat
        confidence = meal.isManuallyEdited ? 0.95 : max(confidence, 0.78)
        self.provider = provider
        self.providerModel = providerModel
        correctedCount += meal.isManuallyEdited ? 1 : 0
        self.detectedFoods = detectedFoods
        self.assumptions = assumptions
        if imageSignature.isEmpty == false {
            self.imageSignature = imageSignature
        }
        updatedAt = .now
        lastUsedAt = .now
    }

    static func normalized(_ value: String) -> String {
        value
            .lowercased()
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { $0.isEmpty == false }
            .joined(separator: " ")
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
