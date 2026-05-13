import PhotosUI
import SwiftUI
import SwiftData
import UIKit

struct FuelAnalysisSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \FoodMemory.lastUsedAt, order: .reverse) private var foodMemories: [FoodMemory]
    @Binding var selectedItem: PhotosPickerItem?
    @Binding var selectedImageData: Data?
    @Binding var selectedSlot: MealSlot
    let entryMode: MealAnalysisEntryMode
    let summary: FuelDaySummary
    var onSave: (MealScan) -> Void
    var onRetake: () -> Void
    var onReview: (MealScan) -> Void

    @State private var draftMeal: MealScan?
    @State private var isAdjusting = false
    @State private var didSave = false
    @State private var activeVisualEstimate: MealVisualEstimate?
    @State private var analysisStatus: MealAIAnalysisStatus = .localEstimate
    @State private var fallbackReason: String?
    @State private var isAnalyzingAI = false
    @State private var correctedTitle = ""
    @State private var correctedFoodsText = ""
    @State private var correctionNotes = ""
    @State private var previewingPhoto: MealPhotoPreviewPayload?
    @AppStorage("mabuo.aiProviderPreference") private var aiProviderPreferenceRaw = MealAIProviderPreference.auto.rawValue
    @AppStorage("mabuo.aiBackendURL") private var aiBackendURL = "https://mabuo-ai-backend.vercel.app/api/meal-estimate"
    private let service = MealAnalysisService()
    private let coordinator = MealAIAnalysisCoordinator()
    private let foodMemoryService = FoodMemoryService()

    var body: some View {
        ZStack {
            AuroraPageBackground()
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    imageStage
                    slotPicker

                    if let draftMeal {
                        analysisReadout(meal: draftMeal)
                    }

                    actionStack
                }
                .padding(.horizontal, 18)
                .padding(.top, 18)
                .padding(.bottom, 34)
            }
        }
        .background(.ultraThinMaterial)
        .onAppear(perform: refreshDraft)
        .onChange(of: selectedImageData) { _, _ in refreshDraft() }
        .onChange(of: selectedSlot) { _, _ in refreshDraft() }
        .onChange(of: selectedItem) { _, newItem in
            Task {
                selectedImageData = try? await newItem?.loadTransferable(type: Data.self)
            }
        }
        .fullScreenCover(item: $previewingPhoto) { preview in
            MealPhotoPreviewSheet(preview: preview)
        }
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Nutrition Analysis")
                    .font(.title.weight(.black))
                    .foregroundStyle(AuroraTheme.primaryText)
                Text("Next meal target: \(summary.nextMealProteinTarget)g protein.")
                    .font(.subheadline)
                    .foregroundStyle(AuroraTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer()

            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .frame(width: 36, height: 36)
                    .background(.white.opacity(0.10), in: Circle())
            }
            .buttonStyle(.plain)
        }
    }

    private var imageStage: some View {
        VStack(spacing: 12) {
            ZStack {
                if let selectedImageData, let uiImage = UIImage(data: selectedImageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity)
                        .frame(height: 250)
                        .clipped()
                } else {
                    VStack(spacing: 10) {
                        Image(systemName: "camera.macro")
                            .font(.system(size: 44, weight: .semibold))
                        Text(emptyPhotoTitle)
                            .font(.headline.weight(.bold))
                        Text(emptyPhotoCopy)
                            .font(.caption)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                    }
                    .foregroundStyle(AuroraTheme.secondaryText)
                    .frame(maxWidth: .infinity)
                    .frame(height: 250)
                    .background(
                        LinearGradient(
                            colors: [AuroraTheme.violet.opacity(0.24), AuroraTheme.cyan.opacity(0.10)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(.white.opacity(0.13), lineWidth: 1)
            }
            .overlay(alignment: .bottomTrailing) {
                if selectedImageData != nil {
                    Label("Preview", systemImage: "arrow.up.left.and.arrow.down.right")
                        .font(.caption.weight(.black))
                        .foregroundStyle(.black)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .background(AuroraTheme.cyan, in: Capsule())
                        .padding(12)
                }
            }
            .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .onTapGesture {
                guard let selectedImageData else { return }
                previewingPhoto = MealPhotoPreviewPayload(
                    title: draftMeal?.title ?? "Selected meal",
                    imageData: selectedImageData
                )
            }

            PhotosPicker(selection: $selectedItem, matching: .images) {
                Label(selectedImageData == nil ? "Choose Meal Photo" : "Change Meal Photo", systemImage: "photo.on.rectangle")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .frame(maxWidth: .infinity)
                    .frame(height: 46)
                    .background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .buttonStyle(.plain)
        }
        .auroraGlassCard(cornerRadius: 24, opacity: 0.12)
    }

    private var slotPicker: some View {
        Picker("Meal slot", selection: $selectedSlot) {
            ForEach(MealSlot.allCases) { slot in
                Text(slot.displayName).tag(slot)
            }
        }
        .pickerStyle(.segmented)
    }

    private func analysisReadout(meal: MealScan) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Rank \(meal.rank)")
                    .font(.headline.weight(.black))
                    .foregroundStyle(AuroraTheme.primaryText)
                Spacer()
                Text(meal.confidenceLabel)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AuroraTheme.mint)
            }

            aiStatusRow

            aiFoodIdentityRow(meal: meal)

            HStack(spacing: 10) {
                readoutTile(title: "Protein", value: "\(meal.protein)g")
                readoutTile(title: "Calories", value: "\(meal.calories)")
                readoutTile(title: "Macros", value: "\(meal.carbs)C \(meal.fat)F")
            }

            guidanceRow(title: "Recomp read", text: meal.bodyRecompositionGuidance)
            guidanceRow(title: "Improve", text: meal.upgradeSuggestion)
            guidanceRow(title: "Next best meal", text: meal.nextBestMealSuggestion)

            if isAdjusting {
                adjustControls(meal: meal)
            }
        }
        .auroraGlassCard(cornerRadius: 24, opacity: 0.12)
    }

    private var actionStack: some View {
        VStack(spacing: 10) {
            Button {
                guard didSave == false else { return }
                let meal = draftMeal ?? service.analyzeMeal(imageData: selectedImageData, mealSlot: selectedSlot)
                let shouldApplyCorrection = isAdjusting || hasIdentityCorrection(for: meal)
                if shouldApplyCorrection {
                    service.applyManualEdit(
                        to: meal,
                        title: correctedTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? meal.title : correctedTitle,
                        calories: meal.calories,
                        protein: meal.protein,
                        carbs: meal.carbs,
                        fat: meal.fat,
                        notes: correctionNotes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Corrected in Fuel Analysis." : correctionNotes
                    )
                }
                let memory = foodMemoryService.remember(
                    meal: meal,
                    visualEstimate: shouldApplyCorrection ? correctedVisualEstimate(from: meal) : activeVisualEstimate,
                    imageData: selectedImageData,
                    memories: foodMemories
                )
                if foodMemories.contains(where: { $0.id == memory.id }) == false {
                    modelContext.insert(memory)
                }
                didSave = true
                onSave(meal)
                dismiss()
            } label: {
                Label("Save Fuel Log", systemImage: "checkmark.circle.fill")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(AuroraTheme.mint.opacity(0.30), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
            .buttonStyle(.plain)
            .disabled(didSave)

            Button {
                let meal = draftMeal ?? service.analyzeMeal(imageData: selectedImageData, mealSlot: selectedSlot)
                onReview(meal)
                dismiss()
            } label: {
                Label("Review Analysis", systemImage: "doc.text.magnifyingglass")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .frame(maxWidth: .infinity)
                    .frame(height: 46)
                    .background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .buttonStyle(.plain)

            HStack(spacing: 10) {
                Button {
                    withAnimation(.smooth(duration: 0.22, extraBounce: 0.02)) {
                        if isAdjusting == false {
                            primeCorrectionFields()
                        }
                        isAdjusting.toggle()
                    }
                } label: {
                    Label("Correct AI", systemImage: "brain.head.profile")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(AuroraTheme.primaryText)
                        .frame(maxWidth: .infinity)
                        .frame(height: 46)
                        .background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(.plain)

                Button {
                    selectedItem = nil
                    selectedImageData = nil
                    draftMeal = nil
                    didSave = false
                    onRetake()
                } label: {
                    Label("Retake", systemImage: "arrow.counterclockwise")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(AuroraTheme.primaryText)
                        .frame(maxWidth: .infinity)
                        .frame(height: 46)
                        .background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func refreshDraft() {
        activeVisualEstimate = nil
        fallbackReason = nil
        correctedTitle = ""
        correctedFoodsText = ""
        correctionNotes = ""
        analysisStatus = selectedImageData == nil ? .localEstimate : .checkingMemory
        draftMeal = service.analyzeMeal(imageData: selectedImageData, mealSlot: selectedSlot)

        guard selectedImageData != nil else { return }

        Task {
            await refreshAIEstimate()
        }
    }

    @MainActor
    private func refreshAIEstimate() async {
        guard let selectedImageData else { return }
        isAnalyzingAI = true
        let uploadImageData = aiUploadImageData(from: selectedImageData)
        let preference = MealAIProviderPreference(rawValue: aiProviderPreferenceRaw) ?? .auto
        let trimmedURL = aiBackendURL.trimmingCharacters(in: .whitespacesAndNewlines)
        let endpoint = trimmedURL.isEmpty ? nil : URL(string: trimmedURL)
        let client = VercelMealEstimateClient(endpointURL: endpoint)
        let result = await coordinator.analyze(
            imageData: uploadImageData,
            mealSlot: selectedSlot,
            memories: foodMemories,
            preference: preference,
            client: client
        )

        if let estimate = result.estimate {
            activeVisualEstimate = estimate
            draftMeal = service.analyzeMeal(imageData: selectedImageData, mealSlot: selectedSlot, visualEstimate: estimate)
            if isAdjusting == false {
                correctedTitle = estimate.title
                correctedFoodsText = estimate.detectedFoods.joined(separator: ", ")
            }
        }
        analysisStatus = result.status
        fallbackReason = result.fallbackReason
        isAnalyzingAI = false
    }

    private var aiStatusRow: some View {
        HStack(spacing: 10) {
            ProgressView()
                .tint(AuroraTheme.cyan)
                .opacity(isAnalyzingAI ? 1 : 0)
                .frame(width: 18, height: 18)

            VStack(alignment: .leading, spacing: 2) {
                Text(isAnalyzingAI ? MealAIAnalysisStatus.cloudCheck.rawValue : analysisStatus.rawValue)
                    .font(.caption.weight(.black))
                    .foregroundStyle(statusColor)
                Text(statusCaption)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(AuroraTheme.secondaryText)
                    .lineLimit(2)
            }

            Spacer(minLength: 0)
        }
        .padding(10)
        .background(statusColor.opacity(0.10), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var statusColor: Color {
        switch analysisStatus {
        case .rememberedMeal:
            return AuroraTheme.mint
        case .aiEstimate:
            return AuroraTheme.cyan
        case .needsCorrection:
            return AuroraTheme.gold
        case .cloudCheck, .checkingMemory:
            return AuroraTheme.violet
        case .localEstimate:
            return AuroraTheme.tertiaryText
        }
    }

    private var statusCaption: String {
        if let activeVisualEstimate {
            return "\(activeVisualEstimate.provider.label) · \(activeVisualEstimate.providerModel)"
        }
        if let fallbackReason {
            return "Using local fallback. \(fallbackReason)"
        }
        switch analysisStatus {
        case .checkingMemory:
            return "Looking for a saved meal before using cloud."
        case .cloudCheck:
            return "Checking Anthropic first, OpenAI if configured."
        case .localEstimate:
            return "Local estimate is available even without cloud."
        case .needsCorrection:
            return "Review the estimate before saving."
        case .aiEstimate:
            return "Cloud estimate ready."
        case .rememberedMeal:
            return "Matched from Food Memory."
        }
    }

    private var emptyPhotoTitle: String {
        switch entryMode {
        case .photoUpload:
            return "No meal photo selected"
        case .cameraPlaceholder:
            return "Camera coming soon"
        }
    }

    private var emptyPhotoCopy: String {
        switch entryMode {
        case .photoUpload:
            return "Upload a meal photo to make this estimate photo-backed."
        case .cameraPlaceholder:
            return "For now, this opens a nutrition estimate without a photo."
        }
    }

    private func readoutTile(title: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.subheadline.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)
                .minimumScaleFactor(0.7)
            Text(title)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(AuroraTheme.secondaryText)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 58)
        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func guidanceRow(title: String, text: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption.weight(.bold))
                .foregroundStyle(AuroraTheme.tertiaryText)
            Text(text)
                .font(.subheadline)
                .foregroundStyle(AuroraTheme.primaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func aiFoodIdentityRow(meal: MealScan) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text("AI identified")
                    .font(.caption.weight(.black))
                    .foregroundStyle(AuroraTheme.tertiaryText)
                Spacer()
                if activeVisualEstimate?.provider == .foodMemory {
                    Text("memory")
                        .font(.caption2.weight(.black))
                        .foregroundStyle(AuroraTheme.mint)
                }
            }

            Text(meal.title)
                .font(.headline.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)
                .fixedSize(horizontal: false, vertical: true)

            if let foods = activeVisualEstimate?.detectedFoods, foods.isEmpty == false {
                Text(foods.prefix(6).joined(separator: " · "))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AuroraTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(12)
        .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(.white.opacity(0.10), lineWidth: 1)
        }
    }

    private func adjustControls(meal: MealScan) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Teach Mabuo")
                .font(.headline.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)

            correctionField(title: "What was it actually?", text: $correctedTitle, placeholder: "Chicken adobo rice bowl")
            correctionField(title: "Foods in the photo", text: $correctedFoodsText, placeholder: "chicken adobo, rice, egg")
            correctionField(title: "Note for future scans", text: $correctionNotes, placeholder: "Sauce was heavier than it looked")

            VStack(spacing: 8) {
                macroStepper(title: "Calories", value: Binding(get: { meal.calories }, set: { meal.calories = $0 }), range: 0...5_000, step: 25, suffix: "")
                macroStepper(title: "Protein", value: Binding(get: { meal.protein }, set: { meal.protein = $0 }), range: 0...400, step: 5, suffix: "g")
                macroStepper(title: "Carbs", value: Binding(get: { meal.carbs }, set: { meal.carbs = $0 }), range: 0...800, step: 5, suffix: "g")
                macroStepper(title: "Fat", value: Binding(get: { meal.fat }, set: { meal.fat = $0 }), range: 0...300, step: 5, suffix: "g")
            }

            Text("Saving this teaches Food Memory, so similar meals use your corrected baseline next time.")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(AuroraTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .background(AuroraTheme.cyan.opacity(0.08), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(AuroraTheme.cyan.opacity(0.20), lineWidth: 1)
        }
    }

    private func correctionField(title: String, text: Binding<String>, placeholder: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.caption.weight(.black))
                .foregroundStyle(AuroraTheme.tertiaryText)
            TextField(placeholder, text: text, axis: .vertical)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(AuroraTheme.primaryText)
                .lineLimit(1...3)
                .textInputAutocapitalization(.sentences)
                .padding(.horizontal, 10)
                .padding(.vertical, 9)
                .background(.black.opacity(0.18), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }

    private func macroStepper(title: String, value: Binding<Int>, range: ClosedRange<Int>, step: Int, suffix: String) -> some View {
        HStack(spacing: 10) {
            Text(title)
                .font(.caption.weight(.black))
                .foregroundStyle(AuroraTheme.secondaryText)
            Spacer()
            Text("\(value.wrappedValue)\(suffix)")
                .font(.subheadline.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)
                .monospacedDigit()
                .frame(minWidth: 58, alignment: .trailing)
            Stepper(title, value: value, in: range, step: step)
            .labelsHidden()
        }
        .padding(.horizontal, 10)
        .frame(height: 42)
        .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 13, style: .continuous))
    }

    private func primeCorrectionFields() {
        let meal = draftMeal
        correctedTitle = correctedTitle.isEmpty ? (activeVisualEstimate?.title ?? meal?.title ?? "") : correctedTitle
        correctedFoodsText = correctedFoodsText.isEmpty ? (activeVisualEstimate?.detectedFoods.joined(separator: ", ") ?? "") : correctedFoodsText
    }

    private func hasIdentityCorrection(for meal: MealScan) -> Bool {
        let title = correctedTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let foods = correctedFoodsText.trimmingCharacters(in: .whitespacesAndNewlines)
        let notes = correctionNotes.trimmingCharacters(in: .whitespacesAndNewlines)
        return (title.isEmpty == false && title != meal.title)
            || (foods.isEmpty == false && foods != activeVisualEstimate?.detectedFoods.joined(separator: ", "))
            || notes.isEmpty == false
    }

    private func correctedVisualEstimate(from meal: MealScan) -> MealVisualEstimate {
        let foods = correctedFoodsText
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { $0.isEmpty == false }
        var assumptions = activeVisualEstimate?.assumptions ?? []
        let note = correctionNotes.trimmingCharacters(in: .whitespacesAndNewlines)
        if note.isEmpty == false {
            assumptions.insert("User correction: \(note)", at: 0)
        } else {
            assumptions.insert("User corrected the food identity/macros.", at: 0)
        }

        return MealVisualEstimate(
            title: meal.title,
            calories: meal.calories,
            protein: meal.protein,
            carbs: meal.carbs,
            fat: meal.fat,
            confidence: 0.95,
            detectedFoods: foods,
            assumptions: assumptions,
            provider: activeVisualEstimate?.provider ?? .localFallback,
            providerModel: activeVisualEstimate?.providerModel ?? "user-corrected"
        )
    }

    private func aiUploadImageData(from imageData: Data) -> Data {
        guard let image = UIImage(data: imageData) else {
            return imageData
        }

        let longestSide = max(image.size.width, image.size.height)
        let maxSide: CGFloat = 1_280
        let targetImage: UIImage
        if longestSide > maxSide {
            let scale = maxSide / longestSide
            let targetSize = CGSize(width: image.size.width * scale, height: image.size.height * scale)
            let renderer = UIGraphicsImageRenderer(size: targetSize)
            targetImage = renderer.image { _ in
                image.draw(in: CGRect(origin: .zero, size: targetSize))
            }
        } else {
            targetImage = image
        }

        return targetImage.jpegData(compressionQuality: 0.72) ?? imageData
    }
}
