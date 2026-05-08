import SwiftUI

enum FuelLane: String, CaseIterable, Identifiable {
    case todayFuel = "Today Fuel"
    case mealTimeline = "Meal Timeline"
    case fuelStrategy = "Fuel Strategy"

    var id: String { rawValue }
}

struct FuelDashboardView: View {
    let summary: FuelDaySummary
    @Binding var selectedLane: FuelLane
    var onScanMeal: () -> Void
    var onEditMeal: (MealScan) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Picker("Fuel lane", selection: $selectedLane) {
                ForEach(FuelLane.allCases) { lane in
                    Text(lane.rawValue).tag(lane)
                }
            }
            .pickerStyle(.segmented)

            hero

            laneContent
        }
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top, spacing: 14) {
                VStack(alignment: .leading, spacing: 8) {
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

    @ViewBuilder
    private var laneContent: some View {
        switch selectedLane {
        case .todayFuel:
            todayFuelLane
        case .mealTimeline:
            MealTimelineView(summary: summary, onEditMeal: onEditMeal)
        case .fuelStrategy:
            fuelStrategyLane
        }
    }

    private var todayFuelLane: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Today Fuel")
                .font(.headline.weight(.bold))
                .foregroundStyle(AuroraTheme.primaryText)

            fuelSignalRow(title: "Protein", text: "\(summary.protein)g hit, \(summary.remainingProtein)g remaining")
            fuelSignalRow(title: "Recomp Readiness", text: "\(summary.readiness.score)% · \(summary.readiness.title)")
            fuelSignalRow(title: "Meal discipline", text: "\(summary.loggedMealCount) logged · \(summary.missingSlotText)")
        }
        .auroraGlassCard(cornerRadius: 22, opacity: 0.10)
    }

    private var fuelStrategyLane: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Fuel Strategy")
                .font(.headline.weight(.bold))
                .foregroundStyle(AuroraTheme.primaryText)

            fuelSignalRow(title: "Working", text: summary.protein > 0 ? "Protein signal is active." : "No fuel logged yet. Start with the first protein anchor.")
            fuelSignalRow(title: "Missing", text: summary.missingSlotText)
            fuelSignalRow(title: "Recomp", text: summary.readiness.nextMove)
            fuelSignalRow(title: "Next meal", text: summary.nextBestMove)
        }
        .auroraGlassCard(cornerRadius: 22, opacity: 0.10)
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
