import PhotosUI
import SwiftUI

struct FuelAnalysisSheet: View {
    @Environment(\.dismiss) private var dismiss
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
    private let service = MealAnalysisService()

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
                if isAdjusting {
                    service.applyManualEdit(
                        to: meal,
                        title: meal.title,
                        calories: meal.calories,
                        protein: meal.protein,
                        carbs: meal.carbs,
                        fat: meal.fat,
                        notes: "Adjusted in Fuel Analysis."
                    )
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
                    isAdjusting.toggle()
                } label: {
                    Label("Adjust Estimate", systemImage: "slider.horizontal.3")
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
        draftMeal = service.analyzeMeal(imageData: selectedImageData, mealSlot: selectedSlot)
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

    private func adjustControls(meal: MealScan) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Stepper("Calories \(meal.calories)", value: Binding(get: { meal.calories }, set: { meal.calories = $0 }), in: 0...5_000, step: 25)
            Stepper("Protein \(meal.protein)g", value: Binding(get: { meal.protein }, set: { meal.protein = $0 }), in: 0...400, step: 5)
            Stepper("Carbs \(meal.carbs)g", value: Binding(get: { meal.carbs }, set: { meal.carbs = $0 }), in: 0...800, step: 5)
            Stepper("Fat \(meal.fat)g", value: Binding(get: { meal.fat }, set: { meal.fat = $0 }), in: 0...300, step: 5)
        }
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(AuroraTheme.primaryText)
        .padding(12)
        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
