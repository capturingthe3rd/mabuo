import SwiftUI

struct WorkoutCardView: View {
    @State private var workout: WorkoutSession
    @State private var rewardMessage: String?
    @State private var timer = WorkoutTimerState(phase: .idle, remainingSeconds: 0, workSeconds: 180)
    private let coachService: CoachService
    private let rewardEngine = RewardEngine()
    private let profile: RebuildProfile?
    private let onAopEvent: (AopOverlayEvent) -> Void
    private let onWorkoutChanged: () -> Void
    private let onStartWorkout: (() -> Void)?

    init(
        workout: WorkoutSession,
        coachService: CoachService = CoachService(),
        profile: RebuildProfile? = nil,
        onAopEvent: @escaping (AopOverlayEvent) -> Void = { _ in },
        onWorkoutChanged: @escaping () -> Void = {},
        onStartWorkout: (() -> Void)? = nil
    ) {
        _workout = State(initialValue: workout)
        self.coachService = coachService
        self.profile = profile
        self.onAopEvent = onAopEvent
        self.onWorkoutChanged = onWorkoutChanged
        self.onStartWorkout = onStartWorkout
    }

    var body: some View {
        if onStartWorkout != nil {
            compactPreviewCard
        } else {
            focusedWorkoutCard
        }
    }

    private var compactPreviewCard: some View {
        MabuoPrimaryActionCard(
            title: workout.title.replacingOccurrences(of: "Rebuild", with: "Mabuo"),
            subtitle: protocolSummary,
            actionTitle: "Start Workout",
            symbolName: "figure.strengthtraining.traditional",
            accent: AuroraTheme.trainingAccent,
            action: {
                onAopEvent(.workoutStarted(title: workout.title.replacingOccurrences(of: "Rebuild", with: "Mabuo")))
                onStartWorkout?()
            },
            content: {
                if workout.plannedExercises.isEmpty {
                    fallbackWorkoutRow
                } else {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Label("Workout Preview", systemImage: "doc.text.magnifyingglass")
                                .font(.caption.weight(.black))
                                .textCase(.uppercase)
                                .foregroundStyle(AuroraTheme.tertiaryText)

                            Spacer()

                            Text("Timer off")
                                .font(.caption2.weight(.black))
                                .foregroundStyle(AuroraTheme.mint)
                                .padding(.horizontal, 8)
                                .frame(height: 22)
                                .background(AuroraTheme.mint.opacity(0.14), in: Capsule())
                        }

                        ForEach(workout.plannedExercises) { plannedExercise in
                            CompactMovementPreviewRow(plannedExercise: plannedExercise)
                        }
                    }
                }
            }
        )
        .onAppear {
            workout.recordPreviewOpened()
        }
    }

    private var focusedWorkoutCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Next Training")
                        .font(.caption.weight(.black))
                        .foregroundStyle(AuroraTheme.tertiaryText)
                    Text(workout.title.replacingOccurrences(of: "Rebuild", with: "Mabuo"))
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(AuroraTheme.primaryText)
                    Text("\(workout.completedSetTotal)/\(workout.targetSetTotal) sets logged · \(Int(workout.completionRatio * 100))% complete")
                        .font(.subheadline)
                        .foregroundStyle(AuroraTheme.secondaryText)
                }

                Spacer()

                Image(systemName: isComplete ? "checkmark.seal.fill" : "flame.fill")
                    .font(.title2)
                    .foregroundStyle(isComplete ? AuroraTheme.mint : AuroraTheme.gold)
            }

            if workout.plannedExercises.isEmpty {
                fallbackWorkoutRow
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(workout.plannedExercises) { plannedExercise in
                        ExerciseSetRow(
                            plannedExercise: plannedExercise,
                            completedSets: coachService.completedSetCount(for: plannedExercise, in: workout),
                            showsLogButton: true
                        ) {
                            coachService.logNextSet(
                                for: plannedExercise,
                                in: workout,
                                reps: plannedExercise.targetReps,
                                weight: plannedExercise.suggestedWeight,
                                effort: .good
                            )
                            onAopEvent(.workoutStarted(title: workout.title.replacingOccurrences(of: "Rebuild", with: "Mabuo")))
                            timer.startRest(seconds: plannedExercise.restSeconds)
                            onWorkoutChanged()
                        }
                    }
                }
            }

            WorkoutTimerPanel(timer: $timer, workoutTitle: workout.title.replacingOccurrences(of: "Rebuild", with: "Mabuo"), onAopEvent: onAopEvent)

            Button {
                withAnimation(.smooth(duration: 0.34, extraBounce: 0)) {
                    if workout.completedAt == nil {
                        workout.markComplete()
                    }
                    if let profile {
                        rewardEngine.awardWorkout(workout, to: profile)
                    }
                    let strengthXP = 20 + workout.loggedSets.values.flatMap { $0 }.filter(\.isComplete).count * 3
                    rewardMessage = workout.hasAwardedWorkoutXP ? "+Strength XP · Discipline combo moved" : "Workout already banked"
                    onAopEvent(.workoutCompleted(title: workout.title.replacingOccurrences(of: "Rebuild", with: "Mabuo"), xp: strengthXP))
                    onWorkoutChanged()
                }
            } label: {
                Label(primaryButtonTitle, systemImage: "flag.checkered")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(
                        LinearGradient(
                            colors: [AuroraTheme.violet, AuroraTheme.magenta.opacity(0.86)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                    )
            }
            .buttonStyle(.plain)
            .disabled(workout.hasAwardedWorkoutXP)
            .opacity(workout.hasAwardedWorkoutXP ? 0.58 : 1)

            if let rewardMessage {
                Label(rewardMessage, systemImage: "sparkles")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AuroraTheme.gold)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .auroraGlassCard(cornerRadius: 24, opacity: 0.12)
    }

    private var isComplete: Bool {
        workout.completedAt != nil
    }

    private var primaryButtonTitle: String {
        if workout.hasAwardedWorkoutXP {
            return "Workout Logged"
        }
        return isComplete ? "Claim Workout XP" : "Finish Workout"
    }

    private var protocolSummary: String {
        let movementCount = workout.plannedExercises.count
        let averageRPE = workout.plannedExercises.map(\.targetRPE).max() ?? 7
        let durationMinutes = max(30, min(65, workout.plannedExercises.reduce(10) { total, exercise in
            total + max(1, exercise.targetSets * 3) + ((exercise.targetDurationSeconds ?? 0) / 60)
        }))
        let adjustment = workout.adjustmentSummary.isEmpty ? "No AI adjustment applied yet." : "AI adjustment: \(workout.adjustmentSummary)"
        return "\(durationMinutes) min · \(movementCount) movements · Target RPE \(averageRPE). \(adjustment)"
    }

    private var fallbackWorkoutRow: some View {
        HStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle")
                .foregroundStyle(AuroraTheme.gold)
            VStack(alignment: .leading, spacing: 4) {
                Text("Workout unavailable")
                    .font(.headline)
                    .foregroundStyle(AuroraTheme.primaryText)
                Text("Try a walk, push-ups, or mobility work today.")
                    .font(.subheadline)
                    .foregroundStyle(AuroraTheme.secondaryText)
            }
            Spacer()
        }
        .padding(12)
        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

private struct CompactMovementPreviewRow: View {
    let plannedExercise: PlannedExercise

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: symbolName)
                .font(.caption.weight(.black))
                .foregroundStyle(AuroraTheme.trainingAccent)
                .frame(width: 28, height: 28)
                .background(AuroraTheme.alabaster.opacity(0.08), in: Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(plannedExercise.exercise.name)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)

                Text(targetSummary)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AuroraTheme.secondaryText)
                    .lineLimit(1)
            }

            Spacer(minLength: 0)
        }
        .padding(10)
        .background(AuroraTheme.alabaster.opacity(0.065), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var targetSummary: String {
        if let targetDurationSeconds = plannedExercise.targetDurationSeconds {
            return "\(targetDurationSeconds / 60) min · RPE \(plannedExercise.targetRPE)"
        }
        return "\(plannedExercise.targetSets)x\(plannedExercise.targetReps) · RPE \(plannedExercise.targetRPE)"
    }

    private var symbolName: String {
        switch plannedExercise.exercise.category {
        case .cardio, .conditioning:
            return "waveform.path.ecg"
        case .mobility, .posture, .breathing, .recovery:
            return "figure.cooldown"
        case .strength, .skill:
            return "dumbbell.fill"
        }
    }
}

private struct WorkoutTimerPanel: View {
    @Binding var timer: WorkoutTimerState
    let workoutTitle: String?
    let onAopEvent: (AopOverlayEvent) -> Void

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(timer.phaseLabel)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AuroraTheme.secondaryText)
                Text(timer.clockText)
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundStyle(AuroraTheme.primaryText)
            }

            Spacer()

            Button {
                withAnimation(.snappy) {
                    switch timer.phase {
                    case .work, .rest:
                        timer.pause()
                    case .paused:
                        timer.resume()
                    case .idle, .complete:
                        timer.startWork(seconds: 180)
                        onAopEvent(.workoutStarted(title: workoutTitle))
                    }
                }
            } label: {
                Image(systemName: timer.phase == .work || timer.phase == .rest ? "pause.fill" : "play.fill")
                    .foregroundStyle(AuroraTheme.primaryText)
                    .frame(width: 34, height: 34)
            }
            .buttonStyle(.plain)
            .background(AuroraTheme.cyan.opacity(0.18), in: Circle())
            .accessibilityLabel("Start work timer")

            Button {
                withAnimation(.snappy) {
                    timer.reset()
                }
            } label: {
                Image(systemName: "arrow.counterclockwise")
                    .foregroundStyle(AuroraTheme.primaryText)
                    .frame(width: 34, height: 34)
            }
            .buttonStyle(.plain)
            .background(AuroraTheme.violet.opacity(0.22), in: Circle())
            .accessibilityLabel("Reset timer")
        }
        .padding(12)
        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(.white.opacity(0.10), lineWidth: 1)
        }
        .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { _ in
            timer.tick()
        }
    }
}

private extension WorkoutTimerState {
    var phaseLabel: String {
        switch phase {
        case .idle: "Timer ready"
        case .work: "Work interval"
        case .rest: "Rest interval"
        case .paused: "Paused"
        case .complete: "Interval complete"
        }
    }

    var clockText: String {
        let minutes = remainingSeconds / 60
        let seconds = remainingSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

#Preview {
    WorkoutCardView(workout: CoachService().buildTodayWorkout())
        .padding()
}
