import SwiftUI

struct TodayCommandDashboardView: View {
    let profile: RebuildProfile?
    let quests: [DailyQuest]
    let coachBrief: CoachBrief?
    let nextWorkout: WorkoutSession?
    let latestReward: String?
    let onQuickAction: (TodayQuickAction) -> Void
    let onCompleteQuest: (DailyQuest) -> Void

    var body: some View {
        ZStack {
            Rectangle()
                .fill(AuroraTheme.dashboardBackground)
                .ignoresSafeArea()

            Rectangle()
                .fill(AuroraTheme.auroraWash)
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    TodayTopControlBar()

                    if let profile {
                        TodayHeroStatusView(profile: profile, nextAction: nextActionText)

                        TodayCommandBar(coachBrief: coachBrief)

                        TodayQuickActionChips(onSelect: onQuickAction)

                        if let nextWorkout {
                            TodayNextTrainingCard(workout: nextWorkout)
                        }

                        TodaySectionHeader(title: "Your Activity", trailing: "Live")

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            TodayMetricTile(
                                title: "Training",
                                value: "\(profile.strengthXP)",
                                caption: "Strength XP",
                                symbolName: "figure.strengthtraining.traditional",
                                accent: AuroraTheme.trainingAccent
                            )

                            TodayMetricTile(
                                title: "Fuel",
                                value: "\(profile.fuelXP)",
                                caption: "Nutrition XP",
                                symbolName: "fork.knife",
                                accent: AuroraTheme.fuelAccent
                            )

                            TodayMetricTile(
                                title: "Engine",
                                value: "\(profile.engineXP)",
                                caption: "Hybrid XP",
                                symbolName: "figure.run",
                                accent: AuroraTheme.engineAccent
                            )

                            TodayMetricTile(
                                title: "Recovery",
                                value: "\(profile.recoveryXP)",
                                caption: "Recovery XP",
                                symbolName: "moon.stars.fill",
                                accent: AuroraTheme.recoveryAccent
                            )

                            TodayMetricTile(
                                title: "Discipline",
                                value: "\(profile.disciplineXP)",
                                caption: "Consistency XP",
                                symbolName: "checkmark.seal.fill",
                                accent: AuroraTheme.disciplineAccent
                            )
                        }
                    }

                    if let latestReward {
                        Label(latestReward, systemImage: "sparkles")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(AuroraTheme.gold)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .auroraGlassCard(cornerRadius: 18, opacity: 0.12)
                            .transition(.move(edge: .top).combined(with: .opacity))
                    }

                    TodaySectionHeader(title: "Daily Quests", trailing: "\(quests.filter(\.isCompleted).count)/\(quests.count)")

                    TodayQuestStack(quests: quests, onComplete: onCompleteQuest)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 260)
            }

        }
    }

    private var nextActionText: String {
        quests.first(where: { !$0.isCompleted })?.title ?? "Recover, review, and keep the streak alive."
    }
}

enum TodayQuickAction: String, CaseIterable, Identifiable {
    case train
    case mealScan
    case recovery
    case habit

    var id: String { rawValue }

    var title: String {
        switch self {
        case .train: "Train"
        case .mealScan: "Meal scan"
        case .recovery: "Recovery"
        case .habit: "Habit"
        }
    }

    var symbolName: String {
        switch self {
        case .train: "figure.strengthtraining.traditional"
        case .mealScan: "camera.viewfinder"
        case .recovery: "moon.stars.fill"
        case .habit: "checkmark.seal.fill"
        }
    }
}

private struct TodayTopControlBar: View {
    var body: some View {
        HStack {
            Button {} label: {
                Image(systemName: "line.3.horizontal")
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .frame(width: 38, height: 38)
                    .background(.white.opacity(0.08), in: Circle())
            }
            .buttonStyle(.plain)

            Spacer()

            HStack(spacing: 7) {
                Text("Mabuo 0.1")
                    .font(.subheadline.weight(.semibold))
                Text("MVP")
                    .font(.caption2.weight(.black))
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(AuroraTheme.violet.opacity(0.30), in: Capsule())
                Image(systemName: "chevron.down")
                    .font(.caption.weight(.bold))
            }
            .foregroundStyle(AuroraTheme.secondaryText)
            .padding(.horizontal, 14)
            .frame(height: 38)
            .background(.white.opacity(0.08), in: Capsule())
            .overlay {
                Capsule()
                    .stroke(.white.opacity(0.12), lineWidth: 1)
            }

            Spacer()

            Button {} label: {
                Image(systemName: "bell.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AuroraTheme.secondaryText)
                    .frame(width: 38, height: 38)
                    .background(.white.opacity(0.08), in: Circle())
            }
            .buttonStyle(.plain)
        }
    }
}

private struct TodayCommandBar: View {
    let coachBrief: CoachBrief?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Image(systemName: "sparkles")
                    .foregroundStyle(AuroraTheme.cyan)

                Text(coachBrief?.headline ?? "Ask coach or log a win")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .lineLimit(1)

                Spacer()

                Image(systemName: "plus")
                    .font(.caption.weight(.black))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .frame(width: 28, height: 28)
                    .background(.white.opacity(0.16), in: Circle())
            }

            if let coachBrief {
                Text(coachBrief.message)
                    .font(.caption)
                    .foregroundStyle(AuroraTheme.secondaryText)
                    .lineLimit(2)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(.white.opacity(0.14), lineWidth: 1)
        }
    }
}

private struct TodayQuickActionChips: View {
    let onSelect: (TodayQuickAction) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(TodayQuickAction.allCases) { action in
                    Button {
                        onSelect(action)
                    } label: {
                        Label(action.title, systemImage: action.symbolName)
                            .font(.caption.weight(.bold))
                            .foregroundStyle(AuroraTheme.secondaryText)
                            .padding(.horizontal, 12)
                            .frame(height: 36)
                            .background(.white.opacity(0.08), in: Capsule())
                            .overlay {
                                Capsule()
                                    .stroke(.white.opacity(0.10), lineWidth: 1)
                            }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

private struct TodayNextTrainingCard: View {
    let workout: WorkoutSession

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Next Training")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(AuroraTheme.tertiaryText)
                    Text(workout.title.replacingOccurrences(of: "Rebuild", with: "Mabuo"))
                        .font(.title3.weight(.bold))
                        .foregroundStyle(AuroraTheme.primaryText)
                }

                Spacer()

                Image(systemName: "arrow.up.right")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .frame(width: 34, height: 34)
                    .background(.white.opacity(0.12), in: Circle())
            }

            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("\(workout.plannedExercises.count)")
                        .font(.system(size: 42, weight: .black, design: .rounded))
                        .foregroundStyle(AuroraTheme.primaryText)
                    Text("blocks ready")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AuroraTheme.secondaryText)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 6) {
                    ForEach(workout.plannedExercises.prefix(3)) { planned in
                        Text(planned.exercise.name)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(AuroraTheme.secondaryText)
                            .lineLimit(1)
                    }
                }
            }
        }
        .auroraGlassCard(cornerRadius: 24, opacity: 0.13)
        .background {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [AuroraTheme.violet.opacity(0.32), AuroraTheme.cyan.opacity(0.12), .clear],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
    }
}

private struct TodaySectionHeader: View {
    let title: String
    let trailing: String

    var body: some View {
        HStack {
            Text(title)
                .font(.headline.weight(.bold))
                .foregroundStyle(AuroraTheme.primaryText)
            Spacer()
            Text(trailing)
                .font(.caption.weight(.bold))
                .foregroundStyle(AuroraTheme.tertiaryText)
        }
        .padding(.top, 4)
    }
}
