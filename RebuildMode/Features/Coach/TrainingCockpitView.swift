import SwiftUI
import SwiftData

struct TrainingCockpitView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let workout: WorkoutSession
    let coachService: CoachService
    let profile: RebuildProfile
    var onAopEvent: (AopOverlayEvent) -> Void
    var onAopAnchorVisibilityChanged: (Bool) -> Void
    var onExit: () -> Void = {}
    var onWorkoutChanged: () -> Void

    @State private var expandedExerciseID: UUID?
    @State private var timer = WorkoutTimerState(phase: .idle, remainingSeconds: 0, workSeconds: 180)
    @State private var isPaused = false
    private let rewardEngine = RewardEngine()

    var body: some View {
        ZStack {
            AuroraPageBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    cockpitHeader
                    timerPanel

                    VStack(alignment: .leading, spacing: 10) {
                        Label("Workout Sheet", systemImage: "list.bullet.clipboard")
                            .font(.headline)
                            .foregroundStyle(AuroraTheme.primaryText)

                        ForEach(workout.plannedExercises) { plannedExercise in
                            CockpitExerciseRow(
                                plannedExercise: plannedExercise,
                                loggedSets: workout.loggedSets[plannedExercise.id, default: []],
                                isExpanded: expandedExerciseID == plannedExercise.id,
                                onToggle: {
                                    withAnimation(.snappy(duration: 0.22)) {
                                        expandedExerciseID = expandedExerciseID == plannedExercise.id ? nil : plannedExercise.id
                                    }
                                },
                                onLogActualSet: { reps, weight, rpe in
                                    coachService.logActualSet(
                                        for: plannedExercise,
                                        in: workout,
                                        actualReps: reps,
                                        actualWeight: weight,
                                        actualRPE: rpe
                                    )
                                    timer.startRest(seconds: plannedExercise.restSeconds)
                                    persistChange()
                                }
                            )
                        }
                    }
                    .auroraGlassCard(cornerRadius: 24, opacity: 0.11)

                    cockpitControls
                }
                .padding(.horizontal, 16)
                .padding(.top, 18)
                .padding(.bottom, 32)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            onAopAnchorVisibilityChanged(true)
            onAopEvent(.workoutStarted(title: workout.title))
        }
        .onDisappear {
            onAopAnchorVisibilityChanged(false)
        }
        .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { _ in
            timer.tick()
        }
    }

    private var cockpitHeader: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 7) {
                Text("Locked-In Athlete Mode")
                    .font(.caption.weight(.black))
                    .textCase(.uppercase)
                    .foregroundStyle(AuroraTheme.cyan)

                Text(workout.title)
                    .font(.title2.weight(.black))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .lineLimit(2)

                Text("\(workout.completedSetTotal)/\(workout.targetSetTotal) sets · suggested plan stays visible while actual work is logged")
                    .font(.subheadline)
                    .foregroundStyle(AuroraTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)

            AopSpritePod(
                pose: isPaused ? .coach : .strengthTraining,
                label: "Aop",
                size: 62,
                onVisibilityChanged: onAopAnchorVisibilityChanged
            )
        }
        .auroraGlassCard(cornerRadius: 24, opacity: 0.12)
    }

    private var timerPanel: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(timer.phaseLabel)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AuroraTheme.secondaryText)
                Text(timer.clockText)
                    .font(.system(size: 32, weight: .black, design: .rounded))
                    .foregroundStyle(AuroraTheme.primaryText)
            }

            Spacer()

            timerButton(systemName: timer.isRunning ? "pause.fill" : "play.fill", label: "Pause") {
                if timer.isRunning {
                    timer.pause()
                    isPaused = true
                } else if timer.phase == .paused {
                    timer.resume()
                    isPaused = false
                } else {
                    timer.startWork(seconds: 180)
                    isPaused = false
                }
            }

            timerButton(systemName: "timer", label: "Rest") {
                timer.startRest(seconds: suggestedRestSeconds)
                isPaused = false
            }

            timerButton(systemName: "arrow.counterclockwise", label: "Reset") {
                timer.reset()
                isPaused = false
            }
        }
        .auroraGlassCard(cornerRadius: 22, opacity: 0.11)
    }

    private var cockpitControls: some View {
        HStack(spacing: 10) {
            Button {
                timer.pause()
                isPaused = true
            } label: {
                Label("Pause", systemImage: "pause.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(CockpitControlButtonStyle(accent: AuroraTheme.cyan.opacity(0.24)))

            Button {
                if workout.completedAt == nil {
                    workout.markComplete()
                }
                let delta = rewardEngine.awardWorkout(workout, to: profile)
                persistChange()
                onAopEvent(.workoutCompleted(title: workout.title, xp: delta.awardedXP))
                closeCockpit()
            } label: {
                Label(workout.hasAwardedWorkoutXP ? "Session Banked" : "End Session", systemImage: "flag.checkered")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(CockpitControlButtonStyle(accent: AuroraTheme.mint.opacity(0.26)))
            .disabled(workout.hasAwardedWorkoutXP)
            .opacity(workout.hasAwardedWorkoutXP ? 0.58 : 1)

            Button {
                closeCockpit()
            } label: {
                Label("Exit Workout", systemImage: "xmark")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(CockpitControlButtonStyle(accent: AuroraTheme.magenta.opacity(0.20)))
        }
        .font(.caption.weight(.bold))
    }

    private var suggestedRestSeconds: Int {
        guard let expandedExerciseID,
              let exercise = workout.plannedExercises.first(where: { $0.id == expandedExerciseID }) else {
            return 90
        }
        return exercise.restSeconds
    }

    private func timerButton(systemName: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .foregroundStyle(AuroraTheme.primaryText)
                .frame(width: 38, height: 38)
        }
        .buttonStyle(.plain)
        .background(AuroraTheme.violet.opacity(0.22), in: Circle())
        .accessibilityLabel(label)
    }

    private func persistChange() {
        try? modelContext.save()
        onWorkoutChanged()
    }

    private func closeCockpit() {
        onExit()
        dismiss()
    }
}

private struct CockpitExerciseRow: View {
    let plannedExercise: PlannedExercise
    let loggedSets: [LoggedSet]
    let isExpanded: Bool
    let onToggle: () -> Void
    let onLogActualSet: (Int, Double?, Int?) -> Void

    @State private var actualReps: Int
    @State private var actualWeight: Double?
    @State private var actualRPE: Int

    init(
        plannedExercise: PlannedExercise,
        loggedSets: [LoggedSet],
        isExpanded: Bool,
        onToggle: @escaping () -> Void,
        onLogActualSet: @escaping (Int, Double?, Int?) -> Void
    ) {
        self.plannedExercise = plannedExercise
        self.loggedSets = loggedSets
        self.isExpanded = isExpanded
        self.onToggle = onToggle
        self.onLogActualSet = onLogActualSet
        _actualReps = State(initialValue: plannedExercise.targetReps)
        _actualWeight = State(initialValue: plannedExercise.suggestedWeight)
        _actualRPE = State(initialValue: plannedExercise.targetRPE)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button(action: onToggle) {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(plannedExercise.exercise.name)
                            .font(.headline)
                            .foregroundStyle(AuroraTheme.primaryText)
                        Text(prescriptionText)
                            .font(.caption)
                            .foregroundStyle(AuroraTheme.secondaryText)
                    }

                    Spacer()

                    Text("\(completedCount)/\(plannedExercise.targetSets)")
                        .font(.caption.weight(.black))
                        .foregroundStyle(completedCount >= plannedExercise.targetSets ? AuroraTheme.mint : AuroraTheme.cyan)

                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(AuroraTheme.tertiaryText)
                }
            }
            .buttonStyle(.plain)

            if isExpanded {
                VStack(alignment: .leading, spacing: 12) {
                    Text(plannedExercise.coachNote)
                        .font(.caption)
                        .foregroundStyle(AuroraTheme.tertiaryText)
                        .fixedSize(horizontal: false, vertical: true)

                    HStack(spacing: 10) {
                        StepperField(title: "Actual Reps", value: $actualReps, range: 0...50)
                        WeightField(weight: $actualWeight)
                        StepperField(title: "Actual RPE", value: $actualRPE, range: 1...10)
                    }
                    .onChange(of: loggedSets.count) { _, _ in
                        resetActualInputs()
                    }

                    if loggedSets.isEmpty == false {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Logged actuals")
                                .font(.caption2.weight(.black))
                                .foregroundStyle(AuroraTheme.tertiaryText)

                            ForEach(loggedSets.indices, id: \.self) { index in
                                LoggedActualSetRow(index: index + 1, loggedSet: loggedSets[index])
                            }
                        }
                    }

                    Button {
                        onLogActualSet(actualReps, actualWeight, actualRPE)
                    } label: {
                        Label("Log Actual Set", systemImage: "checkmark.circle.fill")
                            .font(.caption.weight(.black))
                            .foregroundStyle(AuroraTheme.primaryText)
                            .frame(maxWidth: .infinity)
                            .frame(height: 42)
                            .background(AuroraTheme.mint.opacity(0.25), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .disabled(completedCount >= plannedExercise.targetSets)
                    .opacity(completedCount >= plannedExercise.targetSets ? 0.5 : 1)
                }
                .padding(12)
                .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .padding(12)
        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(isExpanded ? AuroraTheme.cyan.opacity(0.35) : .white.opacity(0.10), lineWidth: 1)
        }
    }

    private var completedCount: Int {
        min(plannedExercise.targetSets, loggedSets.filter(\.isComplete).count)
    }

    private var prescriptionText: String {
        var parts = ["Suggested \(plannedExercise.targetSets)x\(plannedExercise.targetReps)"]
        if let weight = plannedExercise.suggestedWeight {
            parts.append("\(Int(weight)) lb")
        }
        parts.append("RPE \(plannedExercise.targetRPE)")
        parts.append("\(plannedExercise.restSeconds)s rest")
        return parts.joined(separator: " · ")
    }

    private func resetActualInputs() {
        actualReps = plannedExercise.targetReps
        actualWeight = plannedExercise.suggestedWeight
        actualRPE = plannedExercise.targetRPE
    }
}

private struct LoggedActualSetRow: View {
    let index: Int
    let loggedSet: LoggedSet

    var body: some View {
        HStack(spacing: 8) {
            Text("Set \(index)")
                .font(.caption.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)
                .frame(width: 48, alignment: .leading)

            Text(actualText)
                .font(.caption)
                .foregroundStyle(AuroraTheme.secondaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.78)

            Spacer(minLength: 0)

            Text(loggedSet.effort.rawValue)
                .font(.caption2.weight(.black))
                .foregroundStyle(effortColor)
                .padding(.horizontal, 7)
                .frame(height: 22)
                .background(effortColor.opacity(0.14), in: Capsule())
        }
        .padding(.horizontal, 10)
        .frame(height: 34)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var actualText: String {
        var parts = ["\(loggedSet.actualReps ?? loggedSet.reps) reps"]
        if let weight = loggedSet.actualWeight ?? loggedSet.weight {
            parts.append("\(Int(weight)) lb")
        }
        if let actualRPE = loggedSet.actualRPE {
            parts.append("RPE \(actualRPE)")
        }
        return parts.joined(separator: " · ")
    }

    private var effortColor: Color {
        switch loggedSet.effort {
        case .easy:
            AuroraTheme.cyan
        case .good:
            AuroraTheme.mint
        case .hard:
            AuroraTheme.gold
        case .pain:
            AuroraTheme.magenta
        }
    }
}

private struct StepperField: View {
    let title: String
    @Binding var value: Int
    let range: ClosedRange<Int>

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.caption2.weight(.bold))
                .foregroundStyle(AuroraTheme.tertiaryText)
            Stepper(value: $value, in: range) {
                Text("\(value)")
                    .font(.caption.weight(.black))
                    .foregroundStyle(AuroraTheme.primaryText)
            }
        }
        .padding(9)
        .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

private struct WeightField: View {
    @Binding var weight: Double?

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text("Actual Weight")
                .font(.caption2.weight(.bold))
                .foregroundStyle(AuroraTheme.tertiaryText)
            TextField("0", value: $weight, format: .number)
                .keyboardType(.decimalPad)
                .font(.caption.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)
                .frame(height: 28)
        }
        .padding(9)
        .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

private struct CockpitControlButtonStyle: ButtonStyle {
    let accent: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(AuroraTheme.primaryText)
            .frame(height: 44)
            .background(accent, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .opacity(configuration.isPressed ? 0.76 : 1)
    }
}

private extension WorkoutTimerState {
    var isRunning: Bool {
        phase == .work || phase == .rest
    }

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
    TrainingCockpitView(
        workout: CoachService().buildTodayWorkout(),
        coachService: CoachService(),
        profile: SampleData.makeProfile(),
        onAopEvent: { _ in },
        onAopAnchorVisibilityChanged: { _ in },
        onWorkoutChanged: {}
    )
}
