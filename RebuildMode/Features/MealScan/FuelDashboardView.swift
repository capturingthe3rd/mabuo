import SwiftUI

struct FuelDashboardView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let summary: FuelDaySummary
    var onScanMeal: () -> Void
    var onEditMeal: (MealScan) -> Void
    @State private var expandedDetail: NutritionDetail?

    var body: some View {
        ZStack {
            VStack(alignment: .leading, spacing: 10) {
                dailyFuelDashboard
                PACStatusRow(
                    cue: .fuel(
                        nextMove: summary.nextBestMove,
                        proteinRemaining: summary.remainingProtein
                    ),
                    compact: true
                )
                nutritionFillPanel
                detailRows
            }

            if let expandedDetail {
                nutritionDetailBubble(for: expandedDetail)
                    .zIndex(4)
            }
        }
        .animation(reduceMotion ? nil : AuroraTheme.motionStandard, value: expandedDetail)
    }

    private var detailRows: some View {
        HStack(spacing: 8) {
            NutritionDockButton(
                title: "Meal Timeline",
                value: "\(summary.loggedMealCount)/\(summary.expectedMealCount)",
                subtitle: "Timeline",
                symbolName: "list.bullet.clipboard.fill",
                accent: AuroraTheme.mint,
                isActive: expandedDetail == .mealTimeline
            ) {
                toggle(.mealTimeline)
            }

            NutritionDockButton(
                title: "Fuel Strategy",
                value: "\(summary.readiness.score)%",
                subtitle: "Strategy",
                symbolName: "scope",
                accent: AuroraTheme.gold,
                isActive: expandedDetail == .fuelStrategy
            ) {
                toggle(.fuelStrategy)
            }
        }
    }

    private var nutritionFillPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                VStack(alignment: .leading, spacing: 5) {
                    Label(summary.nextBestMealTitle, systemImage: "fork.knife.circle.fill")
                        .font(.caption.weight(.black))
                        .textCase(.uppercase)
                        .foregroundStyle(AuroraTheme.gold)

                    Text(summary.nextBestMealInstruction)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(AuroraTheme.primaryText)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 0)

                VStack(alignment: .trailing, spacing: 4) {
                    Text(summary.mealPaceLabel)
                        .font(.caption.weight(.black))
                        .foregroundStyle(paceAccent)
                    Text("Pace")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(AuroraTheme.tertiaryText)
                }
                .padding(.horizontal, 10)
                .frame(height: 46)
                .background(paceAccent.opacity(0.13), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            }

            MealRhythmStrip(summary: summary)

            HStack(spacing: 8) {
                NutritionSignalTile(
                    title: "Recovery Fuel",
                    text: summary.recoveryFuelSignal,
                    symbolName: "bolt.heart.fill",
                    accent: AuroraTheme.cyan
                )

                NutritionSignalTile(
                    title: "PAC",
                    text: summary.aopMealNudge,
                    symbolName: "sparkles",
                    accent: AuroraTheme.mint
                )
            }
        }
        .padding(12)
        .background(AuroraTheme.alabaster.opacity(0.055), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(AuroraTheme.alabaster.opacity(0.10), lineWidth: 1)
        }
    }

    private var paceAccent: Color {
        switch summary.mealPaceLabel {
        case "On pace", "Closed out":
            return AuroraTheme.mint
        case "Slightly behind":
            return AuroraTheme.gold
        default:
            return AuroraTheme.magenta
        }
    }

    private var dailyFuelDashboard: some View {
        MabuoPrimaryActionCard(
            title: "\(summary.protein)g / \(summary.target.protein)g protein",
            subtitle: "Daily Fuel Dashboard · \(summary.remainingProtein)g left",
            actionTitle: "Scan Meal",
            symbolName: "camera.viewfinder",
            accent: AuroraTheme.gold,
            action: onScanMeal
        ) {
            MetabolicFlowView(summary: summary)

            HStack(spacing: 10) {
                MabuoCompactStatChip(title: "Readiness", value: "\(summary.readiness.score)%", accent: AuroraTheme.mint)
                MabuoCompactStatChip(title: "Next meal", value: "\(summary.nextMealProteinTarget)g P", accent: AuroraTheme.gold)
                MabuoCompactStatChip(title: "Meals", value: "\(summary.loggedMealCount)/\(summary.expectedMealCount)", accent: AuroraTheme.cyan)
            }

            Text(summary.nextBestMove)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AuroraTheme.primaryText)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)

            Text(summary.missingSlotText)
                .font(.caption)
                .foregroundStyle(AuroraTheme.secondaryText)
                .lineLimit(1)
        }
    }

    private func toggle(_ detail: NutritionDetail) {
        expandedDetail = expandedDetail == detail ? nil : detail
    }

    private func nutritionDetailBubble(for detail: NutritionDetail) -> some View {
        NutritionInlineDetailPanel(
            detail: detail,
            summary: summary,
            onEditMeal: onEditMeal,
            onClose: {
                withAnimation(.smooth(duration: 0.24, extraBounce: 0.01)) {
                    expandedDetail = nil
                }
            }
        )
        .padding(.horizontal, 4)
        .transition(.asymmetric(
            insertion: .opacity.combined(with: .scale(scale: 0.975, anchor: .center)),
            removal: .opacity.combined(with: .scale(scale: 0.985, anchor: .center))
        ))
    }
}

private struct NutritionDockButton: View {
    let title: String
    let value: String
    let subtitle: String
    let symbolName: String
    let accent: Color
    let isActive: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 9) {
                Image(systemName: symbolName)
                    .font(.caption.weight(.black))
                    .foregroundStyle(isActive ? AuroraTheme.onyx : accent)
                    .frame(width: 28, height: 28)
                    .background(isActive ? accent : accent.opacity(0.12), in: Circle())

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.caption.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.70)

                    Text(subtitle)
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(AuroraTheme.tertiaryText)
                        .lineLimit(1)
                }

                Spacer(minLength: 0)

                Text(value)
                    .font(.caption.monospacedDigit().weight(.black))
                    .foregroundStyle(isActive ? AuroraTheme.onyx : accent)
                    .lineLimit(1)
                    .minimumScaleFactor(0.76)
            }
            .padding(.horizontal, 10)
            .frame(height: 54)
            .background(AuroraTheme.alabaster.opacity(isActive ? 0.11 : 0.065), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .stroke(isActive ? accent.opacity(0.34) : AuroraTheme.alabaster.opacity(0.10), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
    }
}

private struct MealRhythmStrip: View {
    let summary: FuelDaySummary

    var body: some View {
        HStack(spacing: 7) {
            ForEach(summary.mealSlots) { slot in
                let isLogged = summary.mealsBySlot[slot] != nil
                VStack(spacing: 5) {
                    Circle()
                        .fill(isLogged ? AuroraTheme.mint : AuroraTheme.alabaster.opacity(0.16))
                        .frame(width: 11, height: 11)
                        .overlay {
                            Circle()
                                .stroke(isLogged ? AuroraTheme.mint.opacity(0.45) : AuroraTheme.alabaster.opacity(0.18), lineWidth: 3)
                        }

                    Text(shortLabel(for: slot))
                        .font(.caption2.weight(.black))
                        .foregroundStyle(isLogged ? AuroraTheme.primaryText : AuroraTheme.tertiaryText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 9)
        .background(.black.opacity(0.16), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private func shortLabel(for slot: MealSlot) -> String {
        switch slot {
        case .breakfast: return "B"
        case .lunch: return "L"
        case .dinner: return "D"
        case .snack: return "S"
        case .postWorkout: return "P"
        }
    }
}

private struct NutritionSignalTile: View {
    let title: String
    let text: String
    let symbolName: String
    let accent: Color

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: symbolName)
                .font(.caption.weight(.black))
                .foregroundStyle(accent)
                .frame(width: 24, height: 24)
                .background(accent.opacity(0.12), in: Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption2.weight(.black))
                    .foregroundStyle(AuroraTheme.tertiaryText)
                Text(text)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .lineLimit(3)
                    .minimumScaleFactor(0.82)
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .padding(9)
        .background(accent.opacity(0.09), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

private enum NutritionDetail: Identifiable {
    case mealTimeline
    case fuelStrategy

    var id: Self { self }
}

private struct NutritionInlineDetailPanel: View {
    let detail: NutritionDetail
    let summary: FuelDaySummary
    var onEditMeal: (MealScan) -> Void
    var onClose: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: detail == .mealTimeline ? "list.bullet.clipboard.fill" : "scope")
                    .font(.caption.weight(.black))
                    .foregroundStyle(accent)
                    .frame(width: 30, height: 30)
                    .background(accent.opacity(0.14), in: Circle())

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.headline.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                    Text(subtitle)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AuroraTheme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 0)

                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.caption.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                        .frame(width: 32, height: 32)
                        .background(AuroraTheme.alabaster.opacity(0.10), in: Circle())
                }
                .buttonStyle(.plain)
            }

            switch detail {
            case .mealTimeline:
                MealTimelineView(summary: summary, onEditMeal: onEditMeal)
            case .fuelStrategy:
                FuelStrategyDetailView(summary: summary)
            }
        }
        .padding(14)
        .background(AuroraTheme.obsidian.opacity(0.97), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(accent.opacity(0.28), lineWidth: 1)
        }
        .shadow(color: Color.black.opacity(0.24), radius: 18, y: 10)
    }

    private var accent: Color {
        detail == .mealTimeline ? AuroraTheme.mint : AuroraTheme.gold
    }

    private var title: String {
        switch detail {
        case .mealTimeline:
            return "Meal Timeline"
        case .fuelStrategy:
            return "Fuel Strategy"
        }
    }

    private var subtitle: String {
        switch detail {
        case .mealTimeline:
            return "\(summary.loggedMealCount) of \(summary.expectedMealCount) meal slots logged today."
        case .fuelStrategy:
            return summary.readiness.title
        }
    }
}

private struct MetabolicFlowView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let summary: FuelDaySummary
    @State private var isFlowing = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            GeometryReader { proxy in
                let width = proxy.size.width
                let proteinWidth = max(12, width * summary.proteinProgress)
                let mealWidth = max(12, width * summary.readiness.mealCompletionProgress)

                ZStack(alignment: .leading) {
                    Capsule(style: .continuous)
                        .fill(.white.opacity(0.08))

                    Capsule(style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    AuroraTheme.mint.opacity(0.95),
                                    AuroraTheme.cyan.opacity(0.92),
                                    AuroraTheme.gold.opacity(0.82)
                                ],
                                startPoint: isFlowing ? .leading : .trailing,
                                endPoint: isFlowing ? .trailing : .leading
                            )
                        )
                        .frame(width: proteinWidth)
                        .shadow(color: AuroraTheme.mint.opacity(0.28), radius: 10, y: 4)

                    Capsule(style: .continuous)
                        .fill(AuroraTheme.gold.opacity(0.24))
                        .frame(width: mealWidth, height: 9)
                        .offset(y: 10)
                }
            }
            .frame(height: 22)

            HStack(spacing: 8) {
                flowLegend(title: "Protein flow", value: "\(Int(summary.proteinProgress * 100))%", accent: AuroraTheme.mint)
                flowLegend(title: "Meal rhythm", value: "\(Int(summary.readiness.mealCompletionProgress * 100))%", accent: AuroraTheme.gold)
            }
        }
        .onAppear {
            if reduceMotion {
                isFlowing = true
            } else {
                withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) {
                    isFlowing = true
                }
            }
        }
    }

    private func flowLegend(title: String, value: String, accent: Color) -> some View {
        HStack(spacing: 6) {
            Circle()
                .fill(accent)
                .frame(width: 7, height: 7)
            Text(title)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(AuroraTheme.secondaryText)
            Spacer(minLength: 4)
            Text(value)
                .font(.caption2.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 9)
        .padding(.vertical, 7)
        .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

private struct FuelStrategyDetailView: View {
    let summary: FuelDaySummary

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                strategyTile(title: "Working", text: summary.protein > 0 ? "Protein signal active" : "First anchor open", accent: AuroraTheme.mint)
                strategyTile(title: "Readiness", text: "\(summary.readiness.score)% · \(summary.readiness.title)", accent: AuroraTheme.cyan)
            }
            fuelSignalRow(title: "Missing", text: summary.missingSlotText)
            fuelSignalRow(title: "Next meal", text: summary.nextBestMove)
        }
        .auroraGlassCard(cornerRadius: 22, opacity: 0.10)
    }

    private func strategyTile(title: String, text: String, accent: Color) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.caption2.weight(.bold))
                .foregroundStyle(AuroraTheme.tertiaryText)
            Text(text)
                .font(.caption.weight(.bold))
                .foregroundStyle(AuroraTheme.primaryText)
                .lineLimit(2)
                .minimumScaleFactor(0.82)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func fuelSignalRow(title: String, text: String) -> some View {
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
}
