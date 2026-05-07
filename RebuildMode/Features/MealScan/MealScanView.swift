import PhotosUI
import SwiftUI
import SwiftData

struct MealScanView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImageData: Data?
    @State private var result: MealScan?
    @State private var isAnalyzing = false
    @State private var profile: RebuildProfile?
    var onAopEvent: (AopOverlayEvent) -> Void = { _ in }
    var onAopAnchorVisibilityChanged: (Bool) -> Void = { _ in }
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
                            title: "Meal Scan",
                            subtitle: "Photo-first nutrition guidance for recomp: protein, macros, next best meal, and no shame spiral.",
                            symbolName: "camera.viewfinder"
                        )
                        .padding(.top, 6)

                        MealAopOperatorCard(
                            profile: activeProfile,
                            onAopAnchorVisibilityChanged: onAopAnchorVisibilityChanged
                        )

                        VStack(spacing: 14) {
                            MealPhotoStage(imageData: selectedImageData)

                            PhotosPicker(selection: $selectedItem, matching: .images) {
                                Label("Choose Meal Photo", systemImage: "photo.on.rectangle")
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(AuroraTheme.primaryText)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 46)
                                    .background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 17, style: .continuous))
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 17, style: .continuous)
                                            .stroke(.white.opacity(0.14), lineWidth: 1)
                                    }
                            }
                            .buttonStyle(.plain)

                            Button {
                                analyze()
                            } label: {
                                Label(isAnalyzing ? "Analyzing" : "Analyze Meal", systemImage: "sparkles")
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(AuroraTheme.primaryText)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 48)
                                    .background(
                                        LinearGradient(
                                            colors: [AuroraTheme.gold.opacity(0.92), AuroraTheme.magenta.opacity(0.82)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    )
                            }
                            .buttonStyle(.plain)
                            .disabled(isAnalyzing)
                            .opacity(isAnalyzing ? 0.62 : 1)
                        }
                        .auroraGlassCard(cornerRadius: 24, opacity: 0.12)

                        if let result {
                            MealResultCard(meal: result)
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
        .onChange(of: selectedItem) { _, newItem in
            Task {
                selectedImageData = try? await newItem?.loadTransferable(type: Data.self)
                if selectedImageData != nil {
                    onAopEvent(.mealPhotoSelected)
                }
            }
        }
    }

    private func analyze() {
        onAopEvent(.mealPhotoAnalyzing)
        isAnalyzing = true
        let scan = service.analyzeMeal(imageData: selectedImageData)
        modelContext.insert(scan)
        let currentProfile = profile ?? PersistenceController.fetchOrCreateProfile(in: modelContext)
        rewardEngine.awardMeal(scan, to: currentProfile)
        profile = currentProfile
        try? modelContext.save()
        result = scan
        isAnalyzing = false
        onAopEvent(.mealAwarded(xp: scan.fuelXP, rank: scan.rank))
    }

    private var activeProfile: RebuildProfile {
        profile ?? SampleData.makeProfile()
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
