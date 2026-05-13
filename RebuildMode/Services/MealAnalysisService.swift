import Foundation

enum MealEstimateSource: String, Codable, CaseIterable, Identifiable {
    case localFallback
    case foodMemory
    case anthropic
    case openAI

    var id: String { rawValue }

    var label: String {
        switch self {
        case .localFallback: "Local estimate"
        case .foodMemory: "Remembered meal"
        case .anthropic: "Anthropic cloud"
        case .openAI: "OpenAI cloud"
        }
    }
}

enum MealAIProviderPreference: String, Codable, CaseIterable, Identifiable {
    case auto
    case local
    case anthropic
    case openAI

    var id: String { rawValue }

    var title: String {
        switch self {
        case .auto: "Auto"
        case .local: "Local/Gemma"
        case .anthropic: "Anthropic"
        case .openAI: "OpenAI"
        }
    }

    var backendValue: String {
        switch self {
        case .auto: "auto"
        case .local: "local"
        case .anthropic: "anthropic"
        case .openAI: "openAI"
        }
    }

    var cloudOrder: [MealEstimateSource] {
        switch self {
        case .auto:
            return [.anthropic, .openAI]
        case .anthropic:
            return [.anthropic]
        case .openAI:
            return [.openAI]
        case .local:
            return []
        }
    }

    var allowsCloud: Bool {
        self != .local
    }
}

struct MealVisualEstimate: Equatable, Sendable {
    var title: String
    var calories: Int
    var protein: Int
    var carbs: Int
    var fat: Int
    var confidence: Double
    var detectedFoods: [String]
    var assumptions: [String]
    var provider: MealEstimateSource
    var providerModel: String

    init(
        title: String,
        calories: Int,
        protein: Int,
        carbs: Int,
        fat: Int,
        confidence: Double,
        detectedFoods: [String],
        assumptions: [String],
        provider: MealEstimateSource = .localFallback,
        providerModel: String = "local-template"
    ) {
        self.title = title
        self.calories = calories
        self.protein = protein
        self.carbs = carbs
        self.fat = fat
        self.confidence = min(1, max(0, confidence))
        self.detectedFoods = detectedFoods
        self.assumptions = assumptions
        self.provider = provider
        self.providerModel = providerModel
    }
}

enum LocalAIModelStatus: String, Equatable, Codable {
    case ready
    case missingModel
    case runtimeUnavailable

    var title: String {
        switch self {
        case .ready:
            return "Gemma ready"
        case .missingModel:
            return "Model needed"
        case .runtimeUnavailable:
            return "Runtime needed"
        }
    }

    var detail: String {
        switch self {
        case .ready:
            return "A local model file is installed. Mabuo can route local AI before cloud."
        case .missingModel:
            return "Add a supported Gemma/MediaPipe model file before local AI can replace the lightweight fallback."
        case .runtimeUnavailable:
            return "The app needs the on-device runtime package before Gemma can generate estimates."
        }
    }
}

struct LocalAIModelSnapshot: Equatable {
    var status: LocalAIModelStatus
    var modelPath: String?
    var modelName: String
}

struct LocalAIModelManager {
    private let supportedExtensions = ["bin", "task", "litertlm", "tflite", "mlmodelc"]

    func snapshot(fileManager: FileManager = .default) -> LocalAIModelSnapshot {
        if let bundledModel = firstModelFile(in: Bundle.main.resourceURL, fileManager: fileManager) {
            return LocalAIModelSnapshot(
                status: .runtimeUnavailable,
                modelPath: bundledModel.path,
                modelName: bundledModel.lastPathComponent
            )
        }

        if let installedModel = firstModelFile(in: applicationSupportURL(fileManager: fileManager), fileManager: fileManager) {
            return LocalAIModelSnapshot(
                status: .runtimeUnavailable,
                modelPath: installedModel.path,
                modelName: installedModel.lastPathComponent
            )
        }

        return LocalAIModelSnapshot(
            status: .missingModel,
            modelPath: nil,
            modelName: "No local model installed"
        )
    }

    func applicationSupportURL(fileManager: FileManager = .default) -> URL? {
        guard let root = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
            return nil
        }
        return root.appendingPathComponent("Mabuo/LocalModels", isDirectory: true)
    }

    private func firstModelFile(in directory: URL?, fileManager: FileManager) -> URL? {
        guard let directory else { return nil }
        guard let urls = try? fileManager.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil) else {
            return nil
        }
        return urls.first { supportedExtensions.contains($0.pathExtension.lowercased()) }
    }
}

protocol LocalMealEstimateClient {
    func estimateMeal(imageData: Data?, mealSlot: MealSlot) async throws -> MealVisualEstimate
}

enum LocalMealEstimateError: Error, LocalizedError {
    case modelMissing
    case runtimeUnavailable

    var errorDescription: String? {
        switch self {
        case .modelMissing:
            return "Local Gemma model is not installed."
        case .runtimeUnavailable:
            return "Local Gemma runtime is not linked in this build."
        }
    }
}

struct GemmaLocalMealEstimateClient: LocalMealEstimateClient {
    var modelManager = LocalAIModelManager()

    func estimateMeal(imageData: Data?, mealSlot: MealSlot) async throws -> MealVisualEstimate {
        let snapshot = modelManager.snapshot()
        switch snapshot.status {
        case .missingModel:
            throw LocalMealEstimateError.modelMissing
        case .runtimeUnavailable, .ready:
            throw LocalMealEstimateError.runtimeUnavailable
        }
    }
}

struct MealAnalysisService {
    func analyzeMeal(imageData: Data?, mealSlot: MealSlot = .snack, visualEstimate: MealVisualEstimate? = nil) -> MealScan {
        let hasImage = imageData?.isEmpty == false
        let macros = visualEstimate.map {
            MockMacros(calories: $0.calories, protein: $0.protein, carbs: $0.carbs, fat: $0.fat)
        } ?? mockMacros(hasImage: hasImage)
        let score = macroScore(for: macros, hasImage: hasImage)
        let decision = analysisDecision(score: score, hasImage: hasImage, visualEstimate: visualEstimate)

        return MealScan(
            title: visualEstimate?.title ?? (hasImage ? "Balanced Power Bowl" : "Sample Recovery Plate"),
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
            confidenceLabel: confidenceLabel(hasImage: hasImage, visualEstimate: visualEstimate)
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

struct MealMemoryHint: Codable, Equatable {
    var title: String
    var detectedFoods: [String]
    var calories: Int
    var protein: Int
    var carbs: Int
    var fat: Int
}

struct MealAIBackendRequest: Codable, Equatable {
    var imageBase64: String
    var mealSlot: String
    var preferredProvider: String
    var memoryHints: [MealMemoryHint]
}

struct MealAIBackendResponse: Codable, Equatable {
    var title: String
    var detectedFoods: [String]
    var calories: Int
    var protein: Int
    var carbs: Int
    var fat: Int
    var confidence: Double
    var assumptions: [String]
    var provider: String
    var providerModel: String

    func visualEstimate() -> MealVisualEstimate {
        MealVisualEstimate(
            title: title,
            calories: calories,
            protein: protein,
            carbs: carbs,
            fat: fat,
            confidence: confidence,
            detectedFoods: detectedFoods,
            assumptions: assumptions,
            provider: MealEstimateSource(rawValue: provider) ?? .localFallback,
            providerModel: providerModel
        )
    }
}

enum MealAIAnalysisStatus: String, Equatable {
    case checkingMemory = "Checking memory"
    case cloudCheck = "Cloud check"
    case aiEstimate = "AI estimate"
    case needsCorrection = "Needs correction"
    case rememberedMeal = "Remembered meal"
    case localEstimate = "Local estimate"
}

struct MealAIAnalysisResult: Equatable {
    var estimate: MealVisualEstimate?
    var status: MealAIAnalysisStatus
    var fallbackReason: String?
    var matchedMemoryID: UUID?
    var localModelStatus: LocalAIModelStatus?
}

protocol MealEstimateClient {
    func estimateMeal(imageData: Data, mealSlot: MealSlot, preference: MealAIProviderPreference, memoryHints: [MealMemoryHint]) async throws -> MealVisualEstimate
}

struct VercelMealEstimateClient: MealEstimateClient {
    var endpointURL: URL?
    var session: URLSession = .shared

    func estimateMeal(imageData: Data, mealSlot: MealSlot, preference: MealAIProviderPreference, memoryHints: [MealMemoryHint]) async throws -> MealVisualEstimate {
        guard let endpointURL else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: endpointURL)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 30
        request.httpBody = try JSONEncoder().encode(MealAIBackendRequest(
            imageBase64: imageData.base64EncodedString(),
            mealSlot: mealSlot.rawValue,
            preferredProvider: preference.backendValue,
            memoryHints: memoryHints
        ))

        let (data, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse, (200..<300).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }

        return try JSONDecoder().decode(MealAIBackendResponse.self, from: data).visualEstimate()
    }
}

struct MealAIAnalysisCoordinator {
    var service = MealAnalysisService()

    func analyze(
        imageData: Data?,
        mealSlot: MealSlot,
        memories: [FoodMemory],
        preference: MealAIProviderPreference,
        client: MealEstimateClient?,
        localClient: LocalMealEstimateClient? = GemmaLocalMealEstimateClient()
    ) async -> MealAIAnalysisResult {
        let localMeal = service.analyzeMeal(imageData: imageData, mealSlot: mealSlot)
        let localEstimate = MealVisualEstimate(
            title: localMeal.title,
            calories: localMeal.calories,
            protein: localMeal.protein,
            carbs: localMeal.carbs,
            fat: localMeal.fat,
            confidence: imageData == nil ? 0.42 : 0.50,
            detectedFoods: [],
            assumptions: ["Local estimate used until cloud or Food Memory has a stronger read."],
            provider: .localFallback,
            providerModel: "mabuo-local-template"
        )

        if preference == .local {
            do {
                if let localClient {
                    let localAI = try await localClient.estimateMeal(imageData: imageData, mealSlot: mealSlot)
                    return MealAIAnalysisResult(
                        estimate: localAI,
                        status: localAI.confidence >= 0.70 ? .aiEstimate : .needsCorrection,
                        localModelStatus: .ready
                    )
                }
            } catch {
                return MealAIAnalysisResult(
                    estimate: localEstimate,
                    status: .localEstimate,
                    fallbackReason: error.localizedDescription,
                    localModelStatus: LocalAIModelManager().snapshot().status
                )
            }
        }

        if let memory = FoodMemoryService().bestMatch(for: localEstimate, imageData: imageData, in: memories) {
            memory.lastUsedAt = .now
            return MealAIAnalysisResult(estimate: memory.visualEstimate(), status: .rememberedMeal, matchedMemoryID: memory.id)
        }

        if preference == .auto, let localClient {
            do {
                let localAI = try await localClient.estimateMeal(imageData: imageData, mealSlot: mealSlot)
                if localAI.confidence >= 0.80 {
                    return MealAIAnalysisResult(
                        estimate: localAI,
                        status: .aiEstimate,
                        localModelStatus: .ready
                    )
                }
            } catch {
                // Local Gemma is optional in auto mode. If it is unavailable, Mabuo continues to cloud or lightweight local fallback.
            }
        }

        guard let imageData, preference.allowsCloud, let client else {
            return MealAIAnalysisResult(estimate: nil, status: .localEstimate, fallbackReason: "Cloud check unavailable.")
        }

        do {
            let estimate = try await client.estimateMeal(
                imageData: imageData,
                mealSlot: mealSlot,
                preference: preference,
                memoryHints: FoodMemoryService().hints(from: memories)
            )
            let status: MealAIAnalysisStatus = estimate.confidence >= 0.70 ? .aiEstimate : .needsCorrection
            return MealAIAnalysisResult(estimate: estimate, status: status)
        } catch {
            return MealAIAnalysisResult(estimate: nil, status: .localEstimate, fallbackReason: cloudFallbackReason(for: error))
        }
    }

    private func cloudFallbackReason(for error: Error) -> String {
        if let urlError = error as? URLError {
            switch urlError.code {
            case .timedOut:
                return "Cloud check timed out. The local estimate is still saveable."
            case .notConnectedToInternet, .networkConnectionLost:
                return "Network connection dropped. The local estimate is still saveable."
            case .badServerResponse:
                return "Meal AI backend returned an error. The local estimate is still saveable."
            case .badURL, .unsupportedURL, .cannotFindHost, .cannotConnectToHost:
                return "Meal AI backend could not be reached. Check the endpoint in Meal AI settings."
            default:
                return "Cloud check failed (\(urlError.code.rawValue)). The local estimate is still saveable."
            }
        }
        return error.localizedDescription
    }
}

struct FoodMemoryService {
    func bestMatch(for estimate: MealVisualEstimate, imageData: Data?, in memories: [FoodMemory]) -> FoodMemory? {
        let signature = imageData.map(imageSignature) ?? ""
        if signature.isEmpty == false,
           let exactImageMatch = memories.first(where: { $0.imageSignature == signature && $0.confidence >= 0.70 }) {
            return exactImageMatch
        }

        let normalizedTitle = FoodMemory.normalized(estimate.title)
        let foods = Set(estimate.detectedFoods.map(FoodMemory.normalized))
        return memories
            .map { memory in (memory, score(memory: memory, normalizedTitle: normalizedTitle, foods: foods)) }
            .filter { $0.1 >= 0.72 && $0.0.confidence >= 0.65 }
            .sorted { $0.1 > $1.1 }
            .first?.0
    }

    func remember(meal: MealScan, visualEstimate: MealVisualEstimate?, imageData: Data?, memories: [FoodMemory]) -> FoodMemory {
        let detectedFoods = visualEstimate?.detectedFoods ?? []
        let assumptions = visualEstimate?.assumptions ?? []
        let provider = visualEstimate?.provider ?? .localFallback
        let providerModel = visualEstimate?.providerModel ?? "manual"
        let signature = imageData.map(imageSignature) ?? ""
        let lookupEstimate = visualEstimate ?? MealVisualEstimate(
            title: meal.title,
            calories: meal.calories,
            protein: meal.protein,
            carbs: meal.carbs,
            fat: meal.fat,
            confidence: meal.isManuallyEdited ? 0.95 : 0.76,
            detectedFoods: detectedFoods,
            assumptions: assumptions,
            provider: provider,
            providerModel: providerModel
        )

        if let existing = bestMatch(for: lookupEstimate, imageData: imageData, in: memories) {
            existing.update(
                from: meal,
                detectedFoods: detectedFoods,
                assumptions: assumptions,
                provider: provider,
                providerModel: providerModel,
                imageSignature: signature
            )
            return existing
        }

        return FoodMemory(
            title: meal.title,
            calories: meal.calories,
            protein: meal.protein,
            carbs: meal.carbs,
            fat: meal.fat,
            confidence: meal.isManuallyEdited ? 0.95 : max(visualEstimate?.confidence ?? 0.76, 0.76),
            provider: provider,
            providerModel: providerModel,
            correctedCount: meal.isManuallyEdited ? 1 : 0,
            detectedFoods: detectedFoods,
            assumptions: assumptions,
            imageSignature: signature
        )
    }

    func hints(from memories: [FoodMemory]) -> [MealMemoryHint] {
        memories.prefix(8).map {
            MealMemoryHint(
                title: $0.title,
                detectedFoods: $0.detectedFoods,
                calories: $0.calories,
                protein: $0.protein,
                carbs: $0.carbs,
                fat: $0.fat
            )
        }
    }

    func imageSignature(for data: Data) -> String {
        guard data.isEmpty == false else { return "" }
        let hash = data.reduce(UInt64(14_695_981_039_346_656_037)) { partial, byte in
            (partial ^ UInt64(byte)).multipliedReportingOverflow(by: 1_099_511_628_211).partialValue
        }
        return String(hash, radix: 16)
    }

    private func score(memory: FoodMemory, normalizedTitle: String, foods: Set<String>) -> Double {
        var value = 0.0
        if memory.normalizedTitle == normalizedTitle {
            value += 0.70
        } else if memory.normalizedTitle.contains(normalizedTitle) || normalizedTitle.contains(memory.normalizedTitle) {
            value += 0.42
        }

        let memoryFoods = Set(memory.detectedFoods)
        if memoryFoods.isEmpty == false && foods.isEmpty == false {
            let overlap = memoryFoods.intersection(foods).count
            let union = memoryFoods.union(foods).count
            value += union == 0 ? 0 : Double(overlap) / Double(union) * 0.45
        }

        return min(1, value)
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

    var nextBestMealTitle: String {
        "Next Best Meal"
    }

    var nextBestMealInstruction: String {
        if nextMealProteinTarget > 0 {
            return "\(nextMealProteinTarget)g protein anchor, vegetables first, carbs based on training demand."
        }
        return "Protein is covered. Keep the next plate light, clean, and easy to digest."
    }

    var mealPaceLabel: String {
        let expectedNow = expectedMealCountByNow
        if loggedMealCount >= expectedMealCount {
            return "Closed out"
        }
        if loggedMealCount >= expectedNow {
            return "On pace"
        }
        if loggedMealCount + 1 == expectedNow {
            return "Slightly behind"
        }
        return "Behind pace"
    }

    var recoveryFuelSignal: String {
        if proteinProgress < 0.45 {
            return "Protein first. Do not chase carbs until the anchor is handled."
        }
        if carbs < Int(Double(target.carbs) * 0.35) {
            return "Carbs are useful if training is still ahead today."
        }
        if readiness.score >= 80 {
            return "Recovery fuel is steady. Keep the next slot simple."
        }
        return "Fuel is moving. Finish the next slot without overthinking it."
    }

    var aopMealNudge: String {
        if nextMealProteinTarget > 0 {
            return "PAC can build a fast plate around \(nextMealProteinTarget)g protein."
        }
        return "PAC can help choose a light closeout meal."
    }

    var fuelXPEarned: Int {
        mealsBySlot.values.reduce(0) { $0 + ($1.hasAwardedFuelXP ? $1.fuelXP : 0) }
    }

    private var expectedMealCountByNow: Int {
        let hour = Calendar.current.component(.hour, from: date)
        switch hour {
        case ..<10:
            return min(expectedMealCount, 1)
        case ..<14:
            return min(expectedMealCount, 2)
        case ..<19:
            return min(expectedMealCount, 3)
        default:
            return expectedMealCount
        }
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

    private func analysisDecision(score: Int, hasImage: Bool, visualEstimate: MealVisualEstimate? = nil) -> AnalysisDecision {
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

        if let visualEstimate {
            let foods = visualEstimate.detectedFoods.isEmpty
                ? "the visible plate"
                : visualEstimate.detectedFoods.prefix(3).joined(separator: ", ")
            let assumption = visualEstimate.assumptions.first ?? "Portions are estimated from the image and should be corrected if needed."
            return AnalysisDecision(
                rank: rank,
                fuelXP: fuelXP,
                upgradeSuggestion: "AI saw \(foods). \(assumption)",
                bodyRecompositionGuidance: "AI photo read: \(visualEstimate.protein)g protein against \(visualEstimate.calories) calories. Use this as a fast estimate, then correct portions when the plate is unusual.",
                nextBestMealSuggestion: "Tap correct if portions are off; Mabuo will use your edited macros for the day."
            )
        }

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

    private func confidenceLabel(hasImage: Bool, visualEstimate: MealVisualEstimate?) -> String {
        if let visualEstimate {
            let percent = Int((min(1, max(0, visualEstimate.confidence)) * 100).rounded())
            switch visualEstimate.provider {
            case .foodMemory:
                return "remembered \(percent)%"
            case .anthropic:
                return "anthropic \(percent)%"
            case .openAI:
                return "openai \(percent)%"
            case .localFallback:
                return "ai-estimate \(percent)%"
            }
        }
        return hasImage ? "photo-backed" : "template"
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
