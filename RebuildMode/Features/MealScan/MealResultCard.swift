import SwiftUI

struct MealResultCard: View {
    let meal: MealScan
    var isCompact = false
    var onEdit: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(meal.title)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(AuroraTheme.primaryText)
                    Text("\(meal.mealSlot.displayName) · rank \(meal.rank) · \(meal.confidenceLabel)")
                        .font(.subheadline)
                        .foregroundStyle(AuroraTheme.secondaryText)
                }

                Spacer()

                HStack(spacing: 8) {
                    Text(meal.hasAwardedFuelXP ? "Fuel XP claimed" : "+\(meal.fuelXP) Fuel XP")
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(AuroraTheme.mint.opacity(0.16), in: Capsule())
                        .foregroundStyle(AuroraTheme.mint)

                    if let onEdit {
                        Button(action: onEdit) {
                            Image(systemName: "slider.horizontal.3")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(AuroraTheme.primaryText)
                                .frame(width: 30, height: 30)
                                .background(.white.opacity(0.10), in: Circle())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            HStack(spacing: 8) {
                macroPill(title: "Cal", value: "\(meal.calories)")
                macroPill(title: "Protein", value: "\(meal.protein)g")
                macroPill(title: "Carbs", value: "\(meal.carbs)g")
                macroPill(title: "Fat", value: "\(meal.fat)g")
            }

            if isCompact == false {
                VStack(alignment: .leading, spacing: 10) {
                    guidanceRow(title: "Estimate", text: meal.macroEstimate)
                    guidanceRow(title: "Protein", text: meal.proteinEstimate)
                    guidanceRow(title: "Upgrade", text: meal.upgradeSuggestion)
                    guidanceRow(title: "Recomp", text: meal.bodyRecompositionGuidance)
                    guidanceRow(title: "Next meal", text: meal.nextBestMealSuggestion)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(.white.opacity(0.10), lineWidth: 1)
                }
            }
        }
        .auroraGlassCard(cornerRadius: 24, opacity: 0.12)
    }

    private func macroPill(title: String, value: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AuroraTheme.primaryText)
            Text(title)
                .font(.caption)
                .foregroundStyle(AuroraTheme.secondaryText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func guidanceRow(title: String, text: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(AuroraTheme.tertiaryText)
            Text(text)
                .font(.subheadline)
                .foregroundStyle(AuroraTheme.primaryText)
        }
    }
}

#Preview {
    MealResultCard(meal: MealAnalysisService().analyzeMeal(imageData: nil))
        .padding()
}
