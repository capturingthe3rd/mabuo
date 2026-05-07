import SwiftUI

struct WorkoutCardView: View {
    @State private var workout: WorkoutSession
    @State private var rewardMessage: String?
    @State private var timer = WorkoutTimerState(phase: .idle, remainingSeconds: 0, workSeconds: 180)
    private let coachService: CoachService
    private let rewardEngine = RewardEngine()
    private let profile: RebuildProfile?
    private let onAopEvent: (AopOverlayEvent) -> Void

    init(
        workout: WorkoutSession,
        coachService: CoachService = CoachService(),
        profile: RebuildProfile? = nil,
        onAopEvent: @escaping (AopOverlayEvent) -> Void = { _ in }
    ) {
        _workout = State(initialValue: workout)
        self.coachService = coachService
        self.profile = profile
        self.onAopEvent = onAopEvent
    }

    var body: some View {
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
                ForEach(workout.plannedExercises) { plannedExercise in
                    ExerciseSetRow(
                        plannedExercise: plannedExercise,
                        completedSets: coachService.completedSetCount(for: plannedExercise, in: workout)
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
                    }
                }
            }

            WorkoutTimerPanel(timer: $timer, workoutTitle: workout.title.replacingOccurrences(of: "Rebuild", with: "Mabuo"), onAopEvent: onAopEvent)

            Button {
                withAnimation(.snappy) {
                    workout.markComplete()
                    if let profile {
                        rewardEngine.awardWorkout(workout, to: profile)
                    }
                    let strengthXP = 20 + workout.loggedSets.values.flatMap { $0 }.filter(\.isComplete).count * 3
                    rewardMessage = "+Strength XP · Discipline combo moved"
                    onAopEvent(.workoutCompleted(title: workout.title.replacingOccurrences(of: "Rebuild", with: "Mabuo"), xp: strengthXP))
                }
            } label: {
                Label(isComplete ? "Workout Logged" : "Finish Workout", systemImage: "flag.checkered")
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
            .disabled(isComplete)
            .opacity(isComplete ? 0.58 : 1)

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
                    timer.startWork(seconds: 180)
                    onAopEvent(.workoutStarted(title: workoutTitle))
                }
            } label: {
                Image(systemName: "play.fill")
                    .foregroundStyle(AuroraTheme.primaryText)
                    .frame(width: 34, height: 34)
            }
            .buttonStyle(.plain)
            .background(AuroraTheme.cyan.opacity(0.18), in: Circle())
            .accessibilityLabel("Start work timer")

            Button {
                withAnimation(.snappy) {
                    timer.startRest(seconds: 90)
                }
            } label: {
                Image(systemName: "timer")
                    .foregroundStyle(AuroraTheme.primaryText)
                    .frame(width: 34, height: 34)
            }
            .buttonStyle(.plain)
            .background(AuroraTheme.violet.opacity(0.22), in: Circle())
            .accessibilityLabel("Start rest timer")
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
