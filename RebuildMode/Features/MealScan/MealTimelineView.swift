import SwiftUI

struct MealTimelineView: View {
    let summary: FuelDaySummary
    var onEditMeal: (MealScan) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            timelineRibbon

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 138), spacing: 10)], spacing: 10) {
                ForEach(summary.mealSlots) { slot in
                    timelineTile(slot: slot, meal: summary.mealsBySlot[slot])
                }
            }
        }
    }

    private var timelineRibbon: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 0) {
                ForEach(Array(summary.mealSlots.enumerated()), id: \.element.id) { index, slot in
                    let meal = summary.mealsBySlot[slot]
                    ribbonNode(slot: slot, meal: meal)

                    if index < summary.mealSlots.count - 1 {
                        Capsule(style: .continuous)
                            .fill(meal == nil ? AuroraTheme.tertiaryText.opacity(0.20) : AuroraTheme.mint.opacity(0.52))
                            .frame(width: 26, height: 4)
                            .padding(.horizontal, 3)
                    }
                }
            }
            .padding(.vertical, 2)
        }
    }

    private func ribbonNode(slot: MealSlot, meal: MealScan?) -> some View {
        Button {
            if let meal {
                onEditMeal(meal)
            }
        } label: {
            VStack(spacing: 6) {
                ZStack {
                    Circle()
                        .fill((meal == nil ? AuroraTheme.tertiaryText : AuroraTheme.mint).opacity(meal == nil ? 0.14 : 0.24))
                    Image(systemName: meal == nil ? "plus" : "checkmark")
                        .font(.caption.weight(.black))
                        .foregroundStyle(meal == nil ? AuroraTheme.tertiaryText : AuroraTheme.mint)
                }
                .frame(width: 34, height: 34)

                Text(slot.shortName)
                    .font(.caption2.weight(.black))
                    .foregroundStyle(meal == nil ? AuroraTheme.secondaryText : AuroraTheme.primaryText)
                    .lineLimit(1)
            }
            .frame(width: 58)
        }
        .buttonStyle(.plain)
        .disabled(meal == nil)
    }

    private func timelineTile(slot: MealSlot, meal: MealScan?) -> some View {
        Button {
            if let meal {
                onEditMeal(meal)
            }
        } label: {
            VStack(alignment: .leading, spacing: 9) {
                HStack(spacing: 8) {
                    Image(systemName: meal == nil ? "circle.dashed" : "checkmark.circle.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(meal == nil ? AuroraTheme.tertiaryText : AuroraTheme.mint)

                    Text(slot.displayName)
                        .font(.caption.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                        .lineLimit(1)

                    Spacer(minLength: 4)

                    if let meal {
                        Text(meal.rank)
                            .font(.caption2.weight(.black))
                            .foregroundStyle(AuroraTheme.primaryText)
                            .frame(width: 24, height: 24)
                            .background(.white.opacity(0.10), in: Circle())
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    if let meal {
                        Text("\(meal.protein)g protein")
                            .font(.subheadline.weight(.black))
                            .foregroundStyle(AuroraTheme.primaryText)
                        Text("\(meal.mealStateLabel) · \(meal.fuelXPStatusText)")
                            .font(.caption)
                            .foregroundStyle(AuroraTheme.secondaryText)
                            .fixedSize(horizontal: false, vertical: true)
                    } else {
                        Text("Open slot")
                            .font(.subheadline.weight(.black))
                            .foregroundStyle(AuroraTheme.primaryText)
                        Text("Complete the signal.")
                            .font(.caption)
                            .foregroundStyle(AuroraTheme.secondaryText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .padding(12)
            .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
        .disabled(meal == nil)
    }
}

private extension MealSlot {
    var shortName: String {
        switch self {
        case .breakfast: "AM"
        case .lunch: "Lunch"
        case .dinner: "PM"
        case .snack: "Snack"
        case .postWorkout: "Post"
        }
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
