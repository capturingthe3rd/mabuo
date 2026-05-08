import SwiftUI

struct TodayCommandDashboardView: View {
    let profile: RebuildProfile?
    let quests: [DailyQuest]
    let coachBrief: CoachBrief?
    let nextWorkout: WorkoutSession?
    let nutritionSummary: DailyNutritionSummary?
    let latestReward: String?
    let dockSummary: TodayActivityDockSummary?
    let isHeroBooting: Bool
    let onQuickAction: (TodayQuickAction) -> Void
    let onCommandIntent: (TodayCommandIntent) -> Void
    let onTopAction: (AppRootSheet) -> Void
    let onHeroBootComplete: () -> Void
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
                    TodayTopControlBar(onAction: onTopAction)

                    if let profile {
                        TodayCommandBar(coachBrief: coachBrief) {
                            onCommandIntent(.quickAction(.coachCommand))
                        }

                        TodayQuickActionChips(onSelect: onQuickAction)

                        if let nextWorkout {
                            TodayNextTrainingCard(workout: nextWorkout) {
                                onCommandIntent(.nextTrainingPreview(title: nextWorkout.title))
                            }
                        }

                        if let dockSummary {
                            TodayActivityDock(
                                summary: dockSummary,
                                quests: quests,
                                profile: profile,
                                nutritionSummary: nutritionSummary,
                                latestReward: latestReward,
                                onCompleteQuest: onCompleteQuest,
                                onDockAction: { mode in
                                    onCommandIntent(.dockMode(mode))
                                }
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

                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 260)
                .onAppear {
                    completeBootIfNeeded()
                }
                .onChange(of: isHeroBooting) { _, _ in
                    completeBootIfNeeded()
                }
            }

        }
    }

    private func completeBootIfNeeded() {
        guard isHeroBooting else { return }
        onHeroBootComplete()
    }
}

enum TodayQuickAction: String, CaseIterable, Identifiable {
    case train
    case mealScan
    case recovery
    case habits
    case coachCommand

    var id: String { rawValue }

    var title: String {
        switch self {
        case .train: "Train"
        case .mealScan: "Meal scan"
        case .recovery: "Recovery"
        case .habits: "Habits"
        case .coachCommand: "Coach"
        }
    }

    var symbolName: String {
        switch self {
        case .train: "figure.strengthtraining.traditional"
        case .mealScan: "camera.viewfinder"
        case .recovery: "moon.stars.fill"
        case .habits: "checkmark.seal.fill"
        case .coachCommand: "sparkles"
        }
    }
}

struct TodayCommandResponse: Equatable {
    let rewardText: String
    let aopEvent: AopOverlayEvent
    let route: AppRootRoute
}

enum TodayCommandIntent: Equatable {
    case quickAction(TodayQuickAction)
    case nextTrainingPreview(title: String)
    case dockMode(TodayActivityDockMode)

    var response: TodayCommandResponse {
        switch self {
        case let .quickAction(action):
            return response(for: action)
        case let .nextTrainingPreview(title):
            return TodayCommandResponse(
                rewardText: "Opening \(todayDisplayTitle(for: title)) preview. Scan the blocks, then start clean.",
                aopEvent: .nextWorkout,
                route: .tab(.coach)
            )
        case let .dockMode(mode):
            return response(for: mode)
        }
    }

    private func response(for action: TodayQuickAction) -> TodayCommandResponse {
        switch action {
        case .train:
            return TodayCommandResponse(
                rewardText: "Training is queued. Start with the next clean set.",
                aopEvent: .nextWorkout,
                route: AppRootRoute.quickActionRoute(for: action)
            )
        case .mealScan:
            return TodayCommandResponse(
                rewardText: "Fuel check queued. Photo first, precision second.",
                aopEvent: .mealReminder,
                route: AppRootRoute.quickActionRoute(for: action)
            )
        case .recovery:
            return TodayCommandResponse(
                rewardText: "Recovery check queued. Move clean, then load.",
                aopEvent: .recoveryQueued,
                route: AppRootRoute.quickActionRoute(for: action)
            )
        case .habits:
            return TodayCommandResponse(
                rewardText: "Discipline rep queued. Small proof counts.",
                aopEvent: .habitQueued,
                route: AppRootRoute.quickActionRoute(for: action)
            )
        case .coachCommand:
            return TodayCommandResponse(
                rewardText: "Coach command ready. Tell Mabuo what is true today.",
                aopEvent: .coachCommandOpened,
                route: AppRootRoute.quickActionRoute(for: action)
            )
        }
    }

    private func response(for mode: TodayActivityDockMode) -> TodayCommandResponse {
        switch mode {
        case .quests:
            return TodayCommandResponse(
                rewardText: "Proof queue ready. Choose the smallest honest rep.",
                aopEvent: .habitQueued,
                route: .sheet(.habitCheckIn)
            )
        case .activity:
            return TodayCommandResponse(
                rewardText: "Opening progress board. Keep the signal visible.",
                aopEvent: .coachBriefReady,
                route: .tab(.progress)
            )
        case .health:
            return TodayCommandResponse(
                rewardText: "Recovery reset ready. Downshift before more load.",
                aopEvent: .recoveryQueued,
                route: .sheet(.recoveryCheckIn)
            )
        }
    }

    private func todayDisplayTitle(for title: String) -> String {
        title.replacingOccurrences(of: "Rebuild", with: "Mabuo")
    }
}

private struct TodayTopControlBar: View {
    let onAction: (AppRootSheet) -> Void

    var body: some View {
        HStack(spacing: 8) {
            Button {
                onAction(.menu)
            } label: {
                Label("Menu", systemImage: "line.3.horizontal")
                    .font(.caption.weight(.black))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .labelStyle(.titleAndIcon)
                    .padding(.horizontal, 12)
                    .frame(height: 38)
                    .background(.white.opacity(0.14), in: Capsule())
                    .overlay {
                        Capsule()
                            .stroke(AuroraTheme.cyan.opacity(0.28), lineWidth: 1)
                    }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Open menu")

            Button {
                onAction(.versionStatus)
            } label: {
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
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Open version status")

            Button {
                onAction(.notifications)
            } label: {
                Image(systemName: "bell.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AuroraTheme.secondaryText)
                    .frame(width: 38, height: 38)
                    .background(.white.opacity(0.08), in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Open notifications")

            Button {
                onAction(.menu)
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AuroraTheme.secondaryText)
                    .frame(width: 38, height: 38)
                    .background(.white.opacity(0.08), in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Open settings")
        }
        .frame(maxWidth: .infinity)
        .padding(5)
        .background(.black.opacity(0.24), in: Capsule())
        .overlay {
            Capsule()
                .stroke(.white.opacity(0.10), lineWidth: 1)
        }
        .padding(.horizontal, 10)
    }
}

private struct TodayCommandBar: View {
    let coachBrief: CoachBrief?
    let onCommand: () -> Void

    var body: some View {
        Button(action: onCommand) {
            HStack(spacing: 10) {
                Image(systemName: "sparkles")
                    .foregroundStyle(AuroraTheme.cyan)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Coach Command")
                        .font(.caption2.weight(.black))
                        .textCase(.uppercase)
                        .foregroundStyle(AuroraTheme.tertiaryText)
                    Text(coachBrief?.headline ?? "Ask Mabuo or log what is true now")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AuroraTheme.primaryText)
                        .lineLimit(1)
                }

                Spacer()

                Image(systemName: "plus")
                    .font(.caption.weight(.black))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .frame(width: 28, height: 28)
                    .background(.white.opacity(0.16), in: Circle())
            }
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity, minHeight: 54, alignment: .leading)
            .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .buttonStyle(.plain)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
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
    let onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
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
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .background(.white.opacity(0.13), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(.white.opacity(0.16), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.26), radius: 28, y: 16)
        }
        .buttonStyle(TodayTrainingCardButtonStyle())
        .contentShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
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

private struct TodayTrainingCardButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.985 : 1)
            .opacity(configuration.isPressed ? 0.82 : 1)
            .animation(.snappy(duration: 0.16), value: configuration.isPressed)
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
