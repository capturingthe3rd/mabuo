import SwiftUI

struct TodayActivityDock: View {
    let summary: TodayActivityDockSummary
    let quests: [DailyQuest]
    let profile: RebuildProfile
    let nutritionSummary: DailyNutritionSummary?
    let latestReward: String?
    let onCompleteQuest: (DailyQuest) -> Void
    let onDockAction: (TodayActivityDockMode) -> Void

    @State private var selectedMode: TodayActivityDockMode
    @State private var isExpanded = true

    init(
        summary: TodayActivityDockSummary,
        quests: [DailyQuest],
        profile: RebuildProfile,
        nutritionSummary: DailyNutritionSummary?,
        latestReward: String?,
        onCompleteQuest: @escaping (DailyQuest) -> Void,
        onDockAction: @escaping (TodayActivityDockMode) -> Void = { _ in }
    ) {
        self.summary = summary
        self.quests = quests
        self.profile = profile
        self.nutritionSummary = nutritionSummary
        self.latestReward = latestReward
        self.onCompleteQuest = onCompleteQuest
        self.onDockAction = onDockAction
        _selectedMode = State(initialValue: summary.mode)
    }

    var body: some View {
        VStack(spacing: 12) {
            dockModeBar

            if isExpanded {
                selectedContent
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(12)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(.white.opacity(0.12), lineWidth: 1)
        }
        .onChange(of: summary.mode) { _, newMode in
            withAnimation(.snappy) {
                selectedMode = newMode
            }
        }
    }

    private var dockModeBar: some View {
        HStack(spacing: 6) {
            ForEach(TodayActivityDockMode.allCases) { mode in
                Button {
                    withAnimation(.snappy) {
                        selectedMode = mode
                        isExpanded = true
                    }
                } label: {
                    Label(mode.rawValue, systemImage: symbolName(for: mode))
                        .font(.caption.weight(.black))
                        .foregroundStyle(selectedMode == mode ? AuroraTheme.primaryText : AuroraTheme.secondaryText)
                        .labelStyle(.titleAndIcon)
                        .frame(maxWidth: .infinity)
                        .frame(height: 42)
                        .background(selectedMode == mode ? .white.opacity(0.14) : .clear, in: Capsule())
                }
                .buttonStyle(.plain)
            }

            Button {
                withAnimation(.snappy) {
                    isExpanded.toggle()
                }
            } label: {
                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                    .font(.caption.weight(.black))
                    .foregroundStyle(AuroraTheme.secondaryText)
                    .frame(width: 38, height: 42)
                    .background(.white.opacity(0.08), in: Circle())
            }
            .buttonStyle(.plain)
        }
        .padding(5)
        .background(.white.opacity(0.08), in: Capsule())
        .overlay {
            Capsule()
                .stroke(.white.opacity(0.13), lineWidth: 1)
        }
    }

    @ViewBuilder
    private var selectedContent: some View {
        switch selectedMode {
        case .quests:
            VStack(alignment: .leading, spacing: 10) {
                dockHeader(title: "Proof Queue", caption: summary.reason, value: "\(summary.unfinishedQuestCount) open")
                TodayQuestStack(quests: quests, onComplete: onCompleteQuest)
                dockActionButton("Open Habit Check-In", symbolName: "checkmark.seal.fill", mode: .quests)
            }
        case .activity:
            VStack(alignment: .leading, spacing: 10) {
                dockHeader(title: "Activity Signal", caption: latestReward ?? summary.activitySignal, value: "\(profile.currentStreak) streak")
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    dockMetric("XP", "\(profile.totalXP)", "Total rebuild", "bolt.fill", AuroraTheme.gold)
                    dockMetric("Fuel", nutritionSummary?.proteinText ?? "\(profile.fuelXP)", nutritionSummary?.mealText ?? "Nutrition XP", "fork.knife", AuroraTheme.fuelAccent)
                    dockMetric("Rank", profile.rank, "\(profile.bodyRebuiltPercent)% rebuilt", "shield.lefthalf.filled", AuroraTheme.cyan)
                    dockMetric("Signal", summary.activitySignal, "Latest proof", "sparkles", AuroraTheme.magenta)
                }
                dockActionButton("Open Progress Board", symbolName: "chart.line.uptrend.xyaxis", mode: .activity)
            }
        case .health:
            VStack(alignment: .leading, spacing: 10) {
                dockHeader(title: "Health Guardrails", caption: summary.reason, value: "Local")
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    dockMetric("Readiness", "72%", "Scaffold", "heart.fill", AuroraTheme.recoveryAccent)
                    dockMetric("Sleep", "7h", "Target lane", "moon.stars.fill", AuroraTheme.violet)
                    dockMetric("Hydration", "2/4", "Water checks", "drop.fill", AuroraTheme.cyan)
                    dockMetric("Reset", "Ready", "Breath + posture", "lungs.fill", AuroraTheme.mint)
                }
                dockActionButton("Start Recovery Reset", symbolName: "lungs.fill", mode: .health)
            }
        }
    }

    private func dockHeader(title: String, caption: String, value: String) -> some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(AuroraTheme.primaryText)
                Text(caption)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AuroraTheme.secondaryText)
                    .lineLimit(2)
            }

            Spacer()

            Text(value)
                .font(.caption.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)
                .padding(.horizontal, 10)
                .frame(height: 28)
                .background(.white.opacity(0.10), in: Capsule())
        }
    }

    private func dockMetric(_ title: String, _ value: String, _ caption: String, _ symbolName: String, _ accent: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: symbolName)
                .font(.caption.weight(.bold))
                .foregroundStyle(accent)
            Text(value)
                .font(.headline.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(title)
                .font(.caption.weight(.bold))
                .foregroundStyle(AuroraTheme.secondaryText)
            Text(caption)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(AuroraTheme.tertiaryText)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func dockActionButton(_ title: String, symbolName: String, mode: TodayActivityDockMode) -> some View {
        Button {
            onDockAction(mode)
        } label: {
            Label(title, systemImage: symbolName)
                .font(.caption.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)
                .frame(maxWidth: .infinity)
                .frame(height: 38)
                .background(.white.opacity(0.10), in: Capsule())
                .overlay {
                    Capsule()
                        .stroke(.white.opacity(0.14), lineWidth: 1)
                }
        }
        .buttonStyle(.plain)
    }

    private func symbolName(for mode: TodayActivityDockMode) -> String {
        switch mode {
        case .quests: "checklist"
        case .activity: "waveform.path.ecg"
        case .health: "heart.text.square.fill"
        }
    }
}
