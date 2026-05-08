import SwiftUI

struct FuelDashboardView: View {
    let summary: FuelDaySummary
    var onScanMeal: () -> Void
    var onEditMeal: (MealScan) -> Void
    @State private var openPanel: NutritionPanel = .todayFuel

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            dailyFuelDashboard
            dropdownPanels
        }
    }

    private var dropdownPanels: some View {
        VStack(spacing: 10) {
            NutritionDropdownPanel(
                title: "Today Fuel",
                symbolName: "chart.pie.fill",
                isOpen: openPanel == .todayFuel,
                onTap: { toggle(.todayFuel) }
            ) {
                todayFuelLane
            }

            NutritionDropdownPanel(
                title: "Meal Timeline",
                symbolName: "list.bullet.clipboard.fill",
                isOpen: openPanel == .mealTimeline,
                onTap: { toggle(.mealTimeline) }
            ) {
                MealTimelineView(summary: summary, onEditMeal: onEditMeal)
            }

            NutritionDropdownPanel(
                title: "Fuel Strategy",
                symbolName: "scope",
                isOpen: openPanel == .fuelStrategy,
                onTap: { toggle(.fuelStrategy) }
            ) {
                fuelStrategyLane
            }
        }
    }

    private var dailyFuelDashboard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top, spacing: 14) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Daily Fuel Dashboard")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(AuroraTheme.tertiaryText)
                        .textCase(.uppercase)
                    Text("\(summary.protein)g / \(summary.target.protein)g protein")
                        .font(.title2.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                    Text("\(summary.remainingProtein)g left")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(AuroraTheme.mint)
                }

                Spacer()

                readinessBadge
            }

            SwiftUI.ProgressView(value: summary.proteinProgress)
                .tint(AuroraTheme.mint)

            HStack(spacing: 10) {
                fuelMetric(title: "Meals", value: "\(summary.loggedMealCount)/\(summary.expectedMealCount)")
                fuelMetric(title: "Next", value: "\(summary.nextMealProteinTarget)g P")
                fuelMetric(title: "Fuel XP", value: "\(summary.fuelXPEarned)")
            }

            Text(summary.nextBestMove)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AuroraTheme.primaryText)

            Text(summary.missingSlotText)
                .font(.caption)
                .foregroundStyle(AuroraTheme.secondaryText)

            Button(action: onScanMeal) {
                Label("Scan Meal", systemImage: "camera.viewfinder")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(
                        LinearGradient(
                            colors: [AuroraTheme.gold.opacity(0.94), AuroraTheme.magenta.opacity(0.84)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                    )
            }
            .buttonStyle(.plain)
        }
        .auroraGlassCard(cornerRadius: 24, opacity: 0.12)
    }

    private var todayFuelLane: some View {
        VStack(alignment: .leading, spacing: 12) {
            fuelSignalRow(title: "Protein", text: "\(summary.protein)g hit, \(summary.remainingProtein)g remaining")
            fuelSignalRow(title: "Recomp Readiness", text: "\(summary.readiness.score)% · \(summary.readiness.title)")
            fuelSignalRow(title: "Meal discipline", text: "\(summary.loggedMealCount) logged · \(summary.missingSlotText)")
        }
    }

    private var fuelStrategyLane: some View {
        VStack(alignment: .leading, spacing: 12) {
            fuelSignalRow(title: "Working", text: summary.protein > 0 ? "Protein signal is active." : "No fuel logged yet. Start with the first protein anchor.")
            fuelSignalRow(title: "Missing", text: summary.missingSlotText)
            fuelSignalRow(title: "Recomp", text: summary.readiness.nextMove)
            fuelSignalRow(title: "Next meal", text: summary.nextBestMove)
        }
    }

    private func toggle(_ panel: NutritionPanel) {
        withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
            openPanel = panel
        }
    }

    private var readinessBadge: some View {
        VStack(spacing: 2) {
            Text("\(summary.readiness.score)%")
                .font(.headline.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)
            Text("Readiness")
                .font(.caption2.weight(.bold))
                .foregroundStyle(AuroraTheme.secondaryText)
        }
        .frame(width: 86, height: 58)
        .background(.white.opacity(0.09), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(.white.opacity(0.12), lineWidth: 1)
        }
    }

    private func fuelMetric(title: String, value: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(AuroraTheme.primaryText)
                .minimumScaleFactor(0.75)
            Text(title)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(AuroraTheme.secondaryText)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 54)
        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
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

private enum NutritionPanel {
    case todayFuel
    case mealTimeline
    case fuelStrategy
}

private struct NutritionDropdownPanel<Content: View>: View {
    let title: String
    let symbolName: String
    let isOpen: Bool
    var onTap: () -> Void
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: isOpen ? 12 : 0) {
            Button(action: onTap) {
                HStack(spacing: 10) {
                    Image(systemName: symbolName)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(AuroraTheme.mint)
                        .frame(width: 24)

                    Text(title)
                        .font(.headline.weight(.bold))
                        .foregroundStyle(AuroraTheme.primaryText)

                    Spacer()

                    Image(systemName: "chevron.down")
                        .font(.caption.weight(.black))
                        .foregroundStyle(AuroraTheme.secondaryText)
                        .rotationEffect(.degrees(isOpen ? 180 : 0))
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if isOpen {
                content()
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .auroraGlassCard(cornerRadius: 22, opacity: 0.10)
    }
}
