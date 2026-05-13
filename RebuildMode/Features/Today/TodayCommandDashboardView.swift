import SwiftUI

struct TodayCommandDashboardView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let profile: RebuildProfile?
    let quests: [DailyQuest]
    let coachBrief: CoachBrief?
    let nextWorkout: WorkoutSession?
    let nutritionSummary: DailyNutritionSummary?
    let healthSnapshot: HealthDailySnapshot?
    let latestReward: String?
    let dockSummary: TodayActivityDockSummary?
    let pacCue: PACCommandCue
    let isHeroBooting: Bool
    let onQuickAction: (TodayQuickAction) -> Void
    let onCommandIntent: (TodayCommandIntent) -> Void
    let onTopAction: (AppRootSheet) -> Void
    let onHeroBootComplete: () -> Void
    let onToggleQuest: (DailyQuest) -> Void
    @State private var isAopCommandExpanded = false
    @StateObject private var pacVoice = PACVoiceSessionController()
    @StateObject private var pacAudioRoute = PACAudioRouteService()
    @AppStorage("mabuo.pacVoiceMode") private var pacVoiceModeRaw = PACVoiceMode.defaultMode.rawValue
    @AppStorage("mabuo.pacListeningPolicy") private var pacListeningPolicyRaw = PACListeningPolicy.defaultPolicy.rawValue

    var body: some View {
        ZStack {
            Rectangle()
                .fill(AuroraTheme.dashboardBackground)
                .ignoresSafeArea()

            ScrollView {
                ZStack {
                    VStack(alignment: .leading, spacing: 14) {
                        TodayTopControlBar(onAction: onTopAction)

                        if let profile {
                            TodayPACCommandBar(cue: displayedPACCommandCue, coachBrief: coachBrief, isExpanded: isAopCommandExpanded) {
                                withAnimation(reduceMotion ? nil : AuroraTheme.motionStandard) {
                                    isAopCommandExpanded.toggle()
                                }
                                onCommandIntent(.quickAction(.coachCommand))
                            }

                            TodayPACVoiceControlRow(
                                state: pacVoice.presenceState,
                                statusText: pacVoice.statusText,
                                policy: pacListeningPolicy,
                                audioStatus: pacAudioRoute.status,
                                onTap: handlePACTalk
                            )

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
                                    healthSnapshot: healthSnapshot,
                                    latestReward: latestReward,
                                    onToggleQuest: onToggleQuest,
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
                                .auroraGlassCard(cornerRadius: 16, opacity: 0.09)
                                .transition(.opacity.combined(with: .scale(scale: 0.985, anchor: .top)))
                        }
                    }

                    if isAopCommandExpanded {
                        TodayPACInlineCommandPanel(
                            cue: displayedPACCommandCue,
                            coachBrief: coachBrief,
                            onSelectPrompt: { prompt in
                                withAnimation(reduceMotion ? nil : AuroraTheme.motionQuick) {
                                    isAopCommandExpanded = false
                                }
                                onCommandIntent(prompt.intent)
                            },
                            onClose: {
                                withAnimation(reduceMotion ? nil : AuroraTheme.motionQuick) {
                                    isAopCommandExpanded = false
                                }
                            }
                        )
                        .zIndex(5)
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
                .onDisappear {
                    pacVoice.stopTapToTalk()
                }
                .onChange(of: pacAudioRoute.status) { _, status in
                    pacVoice.handleAudioRouteChanged(status)
                }
                .animation(reduceMotion ? nil : AuroraTheme.motionStandard, value: isAopCommandExpanded)
            }

        }
    }

    private func completeBootIfNeeded() {
        guard isHeroBooting else { return }
        onHeroBootComplete()
    }

    private var pacVoiceMode: PACVoiceMode {
        PACVoiceMode(rawValue: pacVoiceModeRaw) ?? PACVoiceMode.defaultMode
    }

    private var pacListeningPolicy: PACListeningPolicy {
        PACListeningPolicy(rawValue: pacListeningPolicyRaw) ?? PACListeningPolicy.defaultPolicy
    }

    private var displayedPACCommandCue: PACCommandCue {
        guard pacVoice.presenceState != .online else { return pacCue }
        return PACCommandCue(
            context: pacCue.context,
            state: pacVoice.presenceState,
            headline: pacCue.headline,
            detail: pacVoice.statusText
        )
    }

    private func handlePACTalk() {
        if pacVoice.presenceState == .listening {
            pacVoice.resolveTapToTalk(
                transcript: pacVoice.lastTranscript,
                baseCue: pacCue,
                voiceMode: pacVoiceMode,
                policy: pacListeningPolicy
            )
        } else {
            pacVoice.startTapToTalk(policy: pacListeningPolicy)
        }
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
        case .coachCommand: "PAC"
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
                rewardText: "PAC ready. Tell Mabuo what is true today.",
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

enum TodayPACCommandPrompt: String, CaseIterable, Identifiable {
    case adjustTraining
    case quickFuel
    case recoveryReset
    case smallestProof

    var id: String { rawValue }

    var title: String {
        switch self {
        case .adjustTraining: "Adjust training"
        case .quickFuel: "Quick fuel"
        case .recoveryReset: "Recovery reset"
        case .smallestProof: "Smallest proof"
        }
    }

    var subtitle: String {
        switch self {
        case .adjustTraining: "Time, equipment, soreness"
        case .quickFuel: "Protein anchor or meal scan"
        case .recoveryReset: "Downshift without losing the day"
        case .smallestProof: "One honest rep for the queue"
        }
    }

    var symbolName: String {
        switch self {
        case .adjustTraining: "figure.strengthtraining.traditional"
        case .quickFuel: "fork.knife"
        case .recoveryReset: "lungs.fill"
        case .smallestProof: "checkmark.seal.fill"
        }
    }

    var intent: TodayCommandIntent {
        switch self {
        case .adjustTraining:
            .quickAction(.train)
        case .quickFuel:
            .quickAction(.mealScan)
        case .recoveryReset:
            .quickAction(.recovery)
        case .smallestProof:
            .quickAction(.habits)
        }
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
                    .background(AuroraTheme.alabaster.opacity(0.09), in: Capsule())
                    .overlay {
                        Capsule()
                            .stroke(AuroraTheme.alabaster.opacity(0.12), lineWidth: 1)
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
                        .background(AuroraTheme.alabaster.opacity(0.08), in: Capsule())
                    Image(systemName: "chevron.down")
                        .font(.caption.weight(.bold))
                }
                .foregroundStyle(AuroraTheme.secondaryText)
                .padding(.horizontal, 14)
                .frame(height: 38)
                .background(AuroraTheme.alabaster.opacity(0.06), in: Capsule())
                .overlay {
                    Capsule()
                        .stroke(AuroraTheme.alabaster.opacity(0.10), lineWidth: 1)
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
                    .background(AuroraTheme.alabaster.opacity(0.06), in: Circle())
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
                    .background(AuroraTheme.alabaster.opacity(0.06), in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Open settings")
        }
        .frame(maxWidth: .infinity)
        .padding(5)
        .background(AuroraTheme.alabaster.opacity(0.045), in: Capsule())
        .overlay {
            Capsule()
                .stroke(AuroraTheme.alabaster.opacity(0.10), lineWidth: 1)
        }
        .padding(.horizontal, 10)
    }
}

private struct TodayPACCommandBar: View {
    let cue: PACCommandCue
    let coachBrief: CoachBrief?
    let isExpanded: Bool
    let onCommand: () -> Void

    var body: some View {
        Button(action: onCommand) {
            HStack(spacing: 10) {
                PACOrbView(state: cue.state, size: 34)

                VStack(alignment: .leading, spacing: 2) {
                    Text("PAC")
                        .font(.caption2.weight(.black))
                        .textCase(.uppercase)
                        .foregroundStyle(AuroraTheme.tertiaryText)
                    Text(coachBrief?.headline ?? cue.headline)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AuroraTheme.primaryText)
                        .lineLimit(1)
                }

                Spacer()

                Image(systemName: isExpanded ? "chevron.up" : "plus")
                    .font(.caption.weight(.black))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .frame(width: 28, height: 28)
                    .background(AuroraTheme.alabaster.opacity(0.08), in: Circle())
            }
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity, minHeight: 54, alignment: .leading)
            .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .buttonStyle(.plain)
        .background(AuroraTheme.alabaster.opacity(0.055), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(AuroraTheme.alabaster.opacity(0.10), lineWidth: 1)
        }
    }
}

private struct TodayPACVoiceControlRow: View {
    let state: PACPresenceState
    let statusText: String
    let policy: PACListeningPolicy
    let audioStatus: PACAudioRouteStatus
    let onTap: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 6) {
                Label(statusLabel, systemImage: state.symbolName)
                    .font(.caption.weight(.black))
                    .foregroundStyle(AuroraTheme.secondaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)

                if policy != .muted {
                    PACAudioStatusPill(status: audioStatus)
                }
            }

            Spacer(minLength: 0)

            Button(action: onTap) {
                Label(buttonTitle, systemImage: buttonSymbolName)
                    .font(.caption.weight(.black))
                    .foregroundStyle(AuroraTheme.onyx)
                    .labelStyle(.titleAndIcon)
                    .padding(.horizontal, 12)
                    .frame(height: 36)
                    .background(AuroraTheme.cyan, in: Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(buttonTitle)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(AuroraTheme.alabaster.opacity(0.045), in: Capsule())
        .overlay {
            Capsule()
                .stroke(AuroraTheme.alabaster.opacity(0.08), lineWidth: 1)
        }
    }

    private var statusLabel: String {
        if policy == .muted { return "PAC muted" }
        return statusText
    }

    private var buttonTitle: String {
        switch state {
        case .listening: "Send"
        case .muted: "Muted"
        default: "Talk to PAC"
        }
    }

    private var buttonSymbolName: String {
        switch state {
        case .listening: "arrow.up.circle.fill"
        case .muted: "speaker.slash.fill"
        default: "mic.fill"
        }
    }
}

private struct TodayPACInlineCommandPanel: View {
    let cue: PACCommandCue
    let coachBrief: CoachBrief?
    let onSelectPrompt: (TodayPACCommandPrompt) -> Void
    let onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 10) {
                PACOrbView(state: cue.state, size: 30)

                VStack(alignment: .leading, spacing: 3) {
                    Text("PAC Command")
                        .font(.headline.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                    Text(coachBrief?.message ?? "Tell PAC what changed: soreness, time, equipment, food, energy, or mood.")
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

            VStack(alignment: .leading, spacing: 10) {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                    ForEach(TodayPACCommandPrompt.allCases) { prompt in
                        promptButton(prompt)
                    }
                }

                HStack(spacing: 10) {
                    Text(coachBrief?.headline ?? "What is true right now?")
                        .font(.subheadline.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                        .lineLimit(2)

                    Spacer(minLength: 0)

                    Image(systemName: "arrow.up.right")
                        .font(.caption.weight(.black))
                        .foregroundStyle(AuroraTheme.onyx)
                        .frame(width: 34, height: 34)
                        .background(AuroraTheme.cyan, in: Circle())
                }
                .padding(12)
                .background(AuroraTheme.alabaster.opacity(0.075), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
        }
        .padding(14)
        .background(AuroraTheme.obsidian.opacity(0.97), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(AuroraTheme.cyan.opacity(0.28), lineWidth: 1)
        }
        .shadow(color: Color.black.opacity(0.24), radius: 18, y: 10)
        .transition(.asymmetric(
            insertion: .opacity.combined(with: .scale(scale: 0.975, anchor: .center)),
            removal: .opacity.combined(with: .scale(scale: 0.985, anchor: .center))
        ))
    }

    private func promptButton(_ prompt: TodayPACCommandPrompt) -> some View {
        Button {
            onSelectPrompt(prompt)
        } label: {
            HStack(spacing: 8) {
                Image(systemName: prompt.symbolName)
                    .font(.caption.weight(.black))
                    .foregroundStyle(AuroraTheme.cyan)
                    .frame(width: 24, height: 24)
                    .background(AuroraTheme.cyan.opacity(0.12), in: Circle())

                VStack(alignment: .leading, spacing: 2) {
                    Text(prompt.title)
                        .font(.caption.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)
                    Text(prompt.subtitle)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(AuroraTheme.tertiaryText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.74)
                }

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 10)
            .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
            .background(AuroraTheme.alabaster.opacity(0.065), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(AuroraTheme.alabaster.opacity(0.10), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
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
                            .background(AuroraTheme.alabaster.opacity(0.055), in: Capsule())
                            .overlay {
                                Capsule()
                                    .stroke(AuroraTheme.alabaster.opacity(0.09), lineWidth: 1)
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
            .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .background(AuroraTheme.alabaster.opacity(0.07), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(AuroraTheme.alabaster.opacity(0.10), lineWidth: 1)
            }
        }
        .buttonStyle(TodayTrainingCardButtonStyle())
        .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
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
