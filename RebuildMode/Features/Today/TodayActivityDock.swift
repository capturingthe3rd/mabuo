import SwiftUI

struct TodayActivityDock: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let summary: TodayActivityDockSummary
    let quests: [DailyQuest]
    let profile: RebuildProfile
    let nutritionSummary: DailyNutritionSummary?
    let healthSnapshot: HealthDailySnapshot?
    let latestReward: String?
    let onToggleQuest: (DailyQuest) -> Void
    let onDockAction: (TodayActivityDockMode) -> Void

    @State private var selectedMode: TodayActivityDockMode
    @State private var isExpanded = true
    @State private var isShowingQuestBubble = false

    init(
        summary: TodayActivityDockSummary,
        quests: [DailyQuest],
        profile: RebuildProfile,
        nutritionSummary: DailyNutritionSummary?,
        healthSnapshot: HealthDailySnapshot? = nil,
        latestReward: String?,
        onToggleQuest: @escaping (DailyQuest) -> Void,
        onDockAction: @escaping (TodayActivityDockMode) -> Void = { _ in }
    ) {
        self.summary = summary
        self.quests = quests
        self.profile = profile
        self.nutritionSummary = nutritionSummary
        self.healthSnapshot = healthSnapshot
        self.latestReward = latestReward
        self.onToggleQuest = onToggleQuest
        self.onDockAction = onDockAction
        _selectedMode = State(initialValue: summary.mode)
    }

    var body: some View {
        ZStack {
            VStack(spacing: 12) {
                dockModeBar

                if isExpanded {
                    selectedContent
                        .transition(.opacity.combined(with: .scale(scale: 0.985, anchor: .top)))
                }
            }

            if isShowingQuestBubble {
                questPopupBubble
                    .zIndex(5)
            }
        }
        .padding(12)
        .background(AuroraTheme.alabaster.opacity(0.055), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(AuroraTheme.alabaster.opacity(0.10), lineWidth: 1)
        }
        .onChange(of: summary.mode) { _, newMode in
            withAnimation(reduceMotion ? nil : AuroraTheme.motionQuick) {
                selectedMode = newMode
            }
        }
    }

    private var unfinishedQuests: [DailyQuest] {
        quests.filter { $0.isCompleted == false }
    }

    private var dockModeBar: some View {
        HStack(spacing: 6) {
            ForEach(TodayActivityDockMode.allCases) { mode in
                Button {
                    withAnimation(reduceMotion ? nil : AuroraTheme.motionQuick) {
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
                        .background(selectedMode == mode ? AuroraTheme.alabaster.opacity(0.09) : .clear, in: Capsule())
                }
                .buttonStyle(.plain)
            }

            Button {
                withAnimation(reduceMotion ? nil : AuroraTheme.motionQuick) {
                    isExpanded.toggle()
                }
            } label: {
                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                    .font(.caption.weight(.black))
                    .foregroundStyle(AuroraTheme.secondaryText)
                    .frame(width: 38, height: 42)
                    .background(AuroraTheme.alabaster.opacity(0.055), in: Circle())
            }
            .buttonStyle(.plain)
        }
        .padding(5)
        .background(AuroraTheme.alabaster.opacity(0.05), in: Capsule())
        .overlay {
            Capsule()
                .stroke(AuroraTheme.alabaster.opacity(0.10), lineWidth: 1)
        }
    }

    @ViewBuilder
    private var selectedContent: some View {
        switch selectedMode {
        case .health:
            VStack(alignment: .leading, spacing: 10) {
                dockHeader(title: "Health Guardrails", caption: summary.reason, value: "Main")
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    dockMetric("Readiness", "\(healthSnapshot?.readinessScore ?? 50)%", healthSnapshot?.guardrailText ?? "Connect Apple Health", "heart.fill", AuroraTheme.recoveryAccent)
                    dockMetric("Sleep", healthSnapshot?.sleepText ?? "--", "Apple Health", "moon.stars.fill", AuroraTheme.violet)
                    dockMetric("Steps", healthSnapshot?.stepText ?? "--", "Today", "figure.walk", AuroraTheme.cyan)
                    dockMetric("Active", healthSnapshot?.activeEnergyText ?? "--", "Calories", "flame.fill", AuroraTheme.mint)
                }
                dockActionButton("Start Recovery Reset", symbolName: "lungs.fill", mode: .health)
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
        case .quests:
            VStack(alignment: .leading, spacing: 10) {
                dockHeader(title: "Proof Queue", caption: "Secondary checks. Completed proof clears itself from this preview.", value: "\(unfinishedQuests.count) open")

                if unfinishedQuests.isEmpty {
                    allDoneProofState
                } else {
                    VStack(spacing: 8) {
                        ForEach(unfinishedQuests.prefix(2)) { quest in
                            QuestRow(quest: quest) {
                                onToggleQuest(quest)
                            }
                        }
                    }
                    if unfinishedQuests.count > 2 {
                        Text("+\(unfinishedQuests.count - 2) more remaining")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(AuroraTheme.tertiaryText)
                    }
                }

                Button {
                    withAnimation(reduceMotion ? nil : AuroraTheme.motionQuick) {
                        isShowingQuestBubble = true
                    }
                } label: {
                    Label("View All Proof", systemImage: "square.stack.3d.up")
                        .font(.caption.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                        .frame(maxWidth: .infinity)
                        .frame(height: 38)
                        .background(AuroraTheme.alabaster.opacity(0.075), in: Capsule())
                        .overlay {
                            Capsule()
                                .stroke(AuroraTheme.alabaster.opacity(0.10), lineWidth: 1)
                        }
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var allDoneProofState: some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.seal.fill")
                .font(.title3.weight(.black))
                .foregroundStyle(AuroraTheme.mint)
                .frame(width: 42, height: 42)
                .background(AuroraTheme.mint.opacity(0.14), in: Circle())

            VStack(alignment: .leading, spacing: 3) {
                Text("All daily quests done for today")
                    .font(.subheadline.weight(.black))
                    .foregroundStyle(AuroraTheme.primaryText)
                Text("Proof queue is clear. Health and Activity can stay in front.")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AuroraTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
        }
        .padding(12)
        .background(AuroraTheme.mint.opacity(0.08), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(AuroraTheme.mint.opacity(0.20), lineWidth: 1)
        }
    }

    private var questPopupBubble: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 10) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Proof Queue")
                        .font(.headline.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                    Text(unfinishedQuests.isEmpty ? "All daily quests done for today." : "\(unfinishedQuests.count) remaining. Tap any row to check or uncheck.")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AuroraTheme.secondaryText)
                }

                Spacer(minLength: 0)

                Button {
                    withAnimation(reduceMotion ? nil : AuroraTheme.motionQuick) {
                        isShowingQuestBubble = false
                    }
                } label: {
                    Image(systemName: "xmark")
                        .font(.caption.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                        .frame(width: 32, height: 32)
                        .background(AuroraTheme.alabaster.opacity(0.10), in: Circle())
                }
                .buttonStyle(.plain)
            }

            if quests.isEmpty {
                allDoneProofState
            } else {
                TodayQuestStack(quests: quests) { quest in
                    onToggleQuest(quest)
                }
            }
        }
        .padding(14)
        .background(AuroraTheme.obsidian.opacity(0.97), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(AuroraTheme.cyan.opacity(0.24), lineWidth: 1)
        }
        .shadow(color: Color.black.opacity(0.24), radius: 18, y: 10)
        .padding(.horizontal, 6)
        .frame(maxWidth: .infinity)
        .transition(.asymmetric(
            insertion: .opacity.combined(with: .scale(scale: 0.975, anchor: .center)),
            removal: .opacity.combined(with: .scale(scale: 0.985, anchor: .center))
        ))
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
                .background(AuroraTheme.alabaster.opacity(0.07), in: Capsule())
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
        .background(AuroraTheme.alabaster.opacity(0.055), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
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
                .background(AuroraTheme.alabaster.opacity(0.075), in: Capsule())
                .overlay {
                    Capsule()
                        .stroke(AuroraTheme.alabaster.opacity(0.10), lineWidth: 1)
                }
        }
        .buttonStyle(.plain)
    }

    private func symbolName(for mode: TodayActivityDockMode) -> String {
        switch mode {
        case .health: "heart.text.square.fill"
        case .activity: "waveform.path.ecg"
        case .quests: "checklist"
        }
    }
}
