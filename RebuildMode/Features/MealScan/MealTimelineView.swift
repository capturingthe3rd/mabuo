import SwiftUI

struct MealTimelineView: View {
    let summary: FuelDaySummary
    var onEditMeal: (MealScan) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Meal Timeline")
                .font(.headline.weight(.bold))
                .foregroundStyle(AuroraTheme.primaryText)

            ForEach(summary.mealSlots) { slot in
                timelineRow(slot: slot, meal: summary.mealsBySlot[slot])
            }
        }
        .auroraGlassCard(cornerRadius: 22, opacity: 0.10)
    }

    private func timelineRow(slot: MealSlot, meal: MealScan?) -> some View {
        Button {
            if let meal {
                onEditMeal(meal)
            }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: meal == nil ? "circle" : "checkmark.circle.fill")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(meal == nil ? AuroraTheme.tertiaryText : AuroraTheme.mint)
                    .frame(width: 28)

                VStack(alignment: .leading, spacing: 4) {
                    Text(slot.displayName)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(AuroraTheme.primaryText)

                    if let meal {
                        Text("\(meal.mealStateLabel) · \(meal.protein)g protein · \(meal.fuelXPStatusText)")
                            .font(.caption)
                            .foregroundStyle(AuroraTheme.secondaryText)
                            .fixedSize(horizontal: false, vertical: true)
                    } else {
                        Text("\(slot.displayName) not logged yet. Complete the signal.")
                            .font(.caption)
                            .foregroundStyle(AuroraTheme.secondaryText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                Spacer()

                if let meal {
                    Text(meal.rank)
                        .font(.caption.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                        .frame(width: 30, height: 30)
                        .background(.white.opacity(0.10), in: Circle())
                }
            }
            .padding(12)
            .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
        .disabled(meal == nil)
    }
}

private extension MealScan {
    var mealStateLabel: String {
        if isManuallyEdited { return "edited" }
        if photoData != nil { return "scanned" }
        return "manual"
    }

    var fuelXPStatusText: String {
        hasAwardedFuelXP ? "Fuel XP claimed" : "Fuel XP pending"
    }
}
