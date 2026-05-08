import PhotosUI
import SwiftUI
import SwiftData

struct MealScanView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \MealScan.createdAt, order: .reverse) private var meals: [MealScan]
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImageData: Data?
    @State private var result: MealScan?
    @State private var isAnalyzing = false
    @State private var profile: RebuildProfile?
    @State private var editingMeal: MealScan?
    @State private var selectedLane: FuelLane = .todayFuel
    @State private var selectedSlot: MealSlot = .snack
    @State private var isShowingFuelAnalysis = false
    var onAopEvent: (AopOverlayEvent) -> Void = { _ in }
    var onAopAnchorVisibilityChanged: (Bool) -> Void = { _ in }
    var onFocusedModeChanged: (Bool) -> Void = { _ in }
    private let service = MealAnalysisService()
    private let rewardEngine = RewardEngine()

    var body: some View {
        NavigationStack {
            ZStack {
                AuroraPageBackground()

                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        AuroraPageHeader(
                            eyebrow: "Fuel OS",
                            title: "Daily Fuel Dashboard",
                            subtitle: "Protein first, recomp readiness second, every meal slot handled without shame.",
                            symbolName: "bolt.heart.fill"
                        )
                        .padding(.top, 6)

                        MealAopOperatorCard(
                            profile: activeProfile,
                            onAopAnchorVisibilityChanged: onAopAnchorVisibilityChanged
                        )

                        FuelDashboardView(
                            summary: fuelSummary,
                            selectedLane: $selectedLane,
                            onScanMeal: openFuelAnalysis,
                            onEditMeal: { editingMeal = $0 }
                        )

                        if let result {
                            MealResultCard(meal: result, onEdit: { editingMeal = result })
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 34)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .onAppear {
            profile = PersistenceController.fetchOrCreateProfile(in: modelContext)
        }
        .sheet(item: $editingMeal) { meal in
            MealEditorSheet(meal: meal) {
                try? modelContext.save()
                result = meal
            }
            .presentationDetents([.medium])
            .presentationDragIndicator(.visible)
        }
        .fullScreenCover(isPresented: $isShowingFuelAnalysis) {
            FuelAnalysisSheet(
                selectedItem: $selectedItem,
                selectedImageData: $selectedImageData,
                selectedSlot: $selectedSlot,
                summary: fuelSummary,
                onSave: saveFuelLog,
                onRetake: {
                    result = nil
                    onAopEvent(.mealPhotoSelected)
                }
            )
        }
        .onChange(of: isShowingFuelAnalysis) { _, isPresented in
            onFocusedModeChanged(isPresented)
        }
        .onChange(of: selectedItem) { _, newItem in
            Task {
                selectedImageData = try? await newItem?.loadTransferable(type: Data.self)
                if selectedImageData != nil {
                    onAopEvent(.mealPhotoSelected)
                }
            }
        }
    }

    private func openFuelAnalysis() {
        onAopEvent(.mealPhotoAnalyzing)
        isShowingFuelAnalysis = true
    }

    private func saveFuelLog(_ scan: MealScan) {
        isAnalyzing = true
        modelContext.insert(scan)
        let currentProfile = profile ?? PersistenceController.fetchOrCreateProfile(in: modelContext)
        let delta = rewardEngine.awardMeal(scan, to: currentProfile)
        profile = currentProfile
        try? modelContext.save()
        result = scan
        isAnalyzing = false
        onAopEvent(.mealAwarded(xp: delta.awardedXP, rank: scan.rank))
        selectedLane = .todayFuel
    }

    private var activeProfile: RebuildProfile {
        profile ?? SampleData.makeProfile()
    }

    private var fuelSummary: FuelDaySummary {
        service.fuelSummary(for: meals, target: .defaultRecomp)
    }
}

private struct DailyMacroProgressCard: View {
    let summary: DailyNutritionSummary

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Today fuel", systemImage: "chart.pie.fill")
                    .font(.headline)
                    .foregroundStyle(AuroraTheme.primaryText)
                Spacer()
                Text(summary.mealText)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AuroraTheme.secondaryText)
            }

            progressRow(title: "Protein", value: summary.proteinText, progress: summary.proteinProgress, tint: AuroraTheme.mint)
            progressRow(title: "Calories", value: "\(summary.calories)", progress: summary.calorieProgress, tint: AuroraTheme.gold)
            progressRow(title: "Carbs", value: "\(summary.carbs)g", progress: summary.carbsProgress, tint: AuroraTheme.cyan)
        }
        .auroraGlassCard(cornerRadius: 24, opacity: 0.10)
    }

    private func progressRow(title: String, value: String, progress: Double, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text(title)
                    .font(.caption.weight(.bold))
                Spacer()
                Text(value)
                    .font(.caption.weight(.bold))
            }
            .foregroundStyle(AuroraTheme.secondaryText)

            SwiftUI.ProgressView(value: progress)
                .tint(tint)
        }
    }
}

private struct MealEditorSheet: View {
    @Environment(\.dismiss) private var dismiss
    let meal: MealScan
    let onSave: () -> Void
    @State private var title: String
    @State private var calories: Int
    @State private var protein: Int
    @State private var carbs: Int
    @State private var fat: Int
    @State private var notes: String
    private let service = MealAnalysisService()

    init(meal: MealScan, onSave: @escaping () -> Void) {
        self.meal = meal
        self.onSave = onSave
        _title = State(initialValue: meal.title)
        _calories = State(initialValue: meal.calories)
        _protein = State(initialValue: meal.protein)
        _carbs = State(initialValue: meal.carbs)
        _fat = State(initialValue: meal.fat)
        _notes = State(initialValue: meal.notes)
    }

    var body: some View {
        ZStack {
            AuroraPageBackground()
            VStack(alignment: .leading, spacing: 14) {
                Text("Adjust Meal")
                    .font(.title.weight(.black))
                    .foregroundStyle(AuroraTheme.primaryText)

                TextField("Meal name", text: $title)
                    .textFieldStyle(.roundedBorder)

                Stepper("Calories \(calories)", value: $calories, in: 0...5000, step: 25)
                Stepper("Protein \(protein)g", value: $protein, in: 0...400, step: 5)
                Stepper("Carbs \(carbs)g", value: $carbs, in: 0...800, step: 5)
                Stepper("Fat \(fat)g", value: $fat, in: 0...300, step: 5)

                TextField("Notes", text: $notes, axis: .vertical)
                    .textFieldStyle(.roundedBorder)

                Button {
                    service.applyManualEdit(to: meal, title: title, calories: calories, protein: protein, carbs: carbs, fat: fat, notes: notes)
                    onSave()
                    dismiss()
                } label: {
                    Text("Save Meal")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(AuroraTheme.primaryText)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(AuroraTheme.violet.opacity(0.34), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
                .buttonStyle(.plain)
            }
            .padding(24)
        }
    }
}

private struct MealAopOperatorCard: View {
    let profile: RebuildProfile
    let onAopAnchorVisibilityChanged: (Bool) -> Void

    var body: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Aop checks the plate")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(AuroraTheme.primaryText)
                Text("Snap first. Mabuo turns the meal into useful fuel feedback and Fuel XP.")
                    .font(.caption)
                    .foregroundStyle(AuroraTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer()

            AopSpritePod(
                pose: .mealCheckin,
                label: "Fuel",
                size: 58,
                onVisibilityChanged: onAopAnchorVisibilityChanged
            )
        }
        .auroraGlassCard(cornerRadius: 24, opacity: 0.10)
    }
}

private struct MealPhotoStage: View {
    let imageData: Data?

    var body: some View {
        ZStack {
            if let imageData, let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 176)
                    .clipped()
            } else {
                VStack(spacing: 10) {
                    Image(systemName: "camera.viewfinder")
                        .font(.system(size: 42, weight: .semibold))
                    Text("Drop in tonight's meal")
                        .font(.subheadline.weight(.bold))
                }
                .foregroundStyle(AuroraTheme.secondaryText)
                .frame(maxWidth: .infinity)
                .frame(height: 176)
                .background(
                    LinearGradient(
                        colors: [AuroraTheme.violet.opacity(0.24), AuroraTheme.cyan.opacity(0.10)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(.white.opacity(0.13), lineWidth: 1)
        }
    }
}

#Preview {
    MealScanView()
}
