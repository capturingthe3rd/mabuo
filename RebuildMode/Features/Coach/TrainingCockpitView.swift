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
    var sessionElapsedSecondsProvider: (() -> Int?)? = nil
    var timerNotificationScheduler: any WorkoutTimerNotificationScheduling = NoopWorkoutTimerNotificationScheduler()

    @State private var expandedExerciseID: UUID?
    @State private var timer = WorkoutTimerState(phase: .idle, remainingSeconds: 0, workSeconds: 180)
    @State private var isPaused = false
    @State private var localSessionElapsedSeconds = 0
    private let rewardEngine = RewardEngine()

    var body: some View {
        ZStack {
            AuroraPageBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    cockpitHeader
                    aopOperatorDock
                    timerPanel

                    VStack(alignment: .leading, spacing: 10) {
                        HStack(alignment: .firstTextBaseline) {
                            Label("Workout Sheet", systemImage: "list.bullet.clipboard")
                                .font(.headline)
                                .foregroundStyle(AuroraTheme.primaryText)

                            Spacer()

                            Text("\(remainingSetTotal) sets left")
                                .font(.caption.weight(.black))
                                .foregroundStyle(remainingSetTotal == 0 ? AuroraTheme.mint : AuroraTheme.cyan)
                        }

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
                                    scheduleTimerFinishedNotification(seconds: plannedExercise.restSeconds, phase: "Rest")
                                    persistChange()
                                },
                                onAddSet: {
                                    coachService.addExtraSet(for: plannedExercise, in: workout)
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
            if workout.completedAt == nil {
                workout.startSessionTimer()
                persistChange()
            }
            localSessionElapsedSeconds = workout.elapsedSessionSeconds()
            onAopAnchorVisibilityChanged(true)
            onAopEvent(.workoutStarted(title: workout.title))
        }
        .onDisappear {
            persistChange()
            onAopAnchorVisibilityChanged(false)
        }
        .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { _ in
            timer.tick()
            localSessionElapsedSeconds = workout.elapsedSessionSeconds()
        }
    }

    private var cockpitHeader: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top, spacing: 14) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Training Lock-In")
                        .font(.caption.weight(.black))
                        .textCase(.uppercase)
                        .foregroundStyle(AuroraTheme.cyan)

                    Text(workout.title)
                        .font(.title2.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                        .lineLimit(2)

                    Text(lockInStatusText)
                        .font(.subheadline)
                        .foregroundStyle(AuroraTheme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 0)

                VStack(alignment: .trailing, spacing: 4) {
                    Text(sessionClockText)
                        .font(.system(size: 30, weight: .black, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(AuroraTheme.primaryText)
                    Text("Total Session")
                        .font(.caption2.weight(.black))
                        .foregroundStyle(AuroraTheme.tertiaryText)
                }
            }

            ProgressView(value: workout.completionRatio)
                .tint(AuroraTheme.mint)

            HStack(spacing: 8) {
                lockInMetric(title: "Sets", value: "\(workout.completedSetTotal)/\(workout.targetSetTotal)", accent: AuroraTheme.mint)
                lockInMetric(title: "Next Rest", value: "\(suggestedRestSeconds)s", accent: AuroraTheme.cyan)
                lockInMetric(title: "Tempo", value: timer.phaseLabel, accent: AuroraTheme.gold)
            }
        }
        .auroraGlassCard(cornerRadius: 24, opacity: 0.13)
    }

    private var aopOperatorDock: some View {
        HStack(spacing: 12) {
            AopSpritePod(
                pose: isPaused ? .coach : .strengthTraining,
                label: "Aop",
                size: 58,
                onVisibilityChanged: onAopAnchorVisibilityChanged
            )

            VStack(alignment: .leading, spacing: 4) {
                Text("Edge Operator")
                    .font(.caption.weight(.black))
                    .textCase(.uppercase)
                    .foregroundStyle(AuroraTheme.tertiaryText)

                Text(operatorSignalText)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)

            Image(systemName: "scope")
                .font(.title3.weight(.bold))
                .foregroundStyle(AuroraTheme.cyan)
                .frame(width: 40, height: 40)
                .background(AuroraTheme.cyan.opacity(0.16), in: Circle())
        }
        .padding(12)
        .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(alignment: .trailing) {
            Capsule()
                .fill(AuroraTheme.mint.opacity(0.72))
                .frame(width: 4)
                .padding(.vertical, 14)
        }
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
                    timerNotificationScheduler.cancelTimerNotifications()
                    isPaused = true
                } else if timer.phase == .paused {
                    timer.resume()
                    isPaused = false
                    scheduleTimerFinishedNotification(seconds: timer.remainingSeconds, phase: timer.phaseLabel)
                } else {
                    timer.startWork(seconds: 180)
                    isPaused = false
                    scheduleTimerFinishedNotification(seconds: 180, phase: "Work")
                }
            }

            timerButton(systemName: "timer", label: "Rest") {
                timer.startRest(seconds: suggestedRestSeconds)
                isPaused = false
                scheduleTimerFinishedNotification(seconds: suggestedRestSeconds, phase: "Rest")
            }

            timerButton(systemName: "arrow.counterclockwise", label: "Reset") {
                timer.reset()
                timerNotificationScheduler.cancelTimerNotifications()
                isPaused = false
            }
        }
        .auroraGlassCard(cornerRadius: 22, opacity: 0.11)
    }

    private var cockpitControls: some View {
        HStack(spacing: 10) {
            Button {
                timer.pause()
                timerNotificationScheduler.cancelTimerNotifications()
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
                timerNotificationScheduler.cancelTimerNotifications()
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

    private var displayedSessionElapsedSeconds: Int {
        sessionElapsedSecondsProvider?() ?? localSessionElapsedSeconds
    }

    private var sessionClockText: String {
        clockText(for: displayedSessionElapsedSeconds)
    }

    private var remainingSetTotal: Int {
        max(0, workout.targetSetTotal - workout.completedSetTotal)
    }

    private var lockInStatusText: String {
        if workout.isComplete {
            return "Session complete. Actual set history is banked and ready for review."
        }
        if workout.completedSetTotal == 0 {
            return "Plan is live. Add the first actual set when the work is done."
        }
        return "\(remainingSetTotal) sets remain. Suggested work stays visible while actual performance drives the log."
    }

    private var operatorSignalText: String {
        if isPaused {
            return "Aop is holding the edge while the session is paused."
        }
        if timer.phase == .rest {
            return "Rest clock active. Next set stays queued."
        }
        return "Watching suggested versus actual sets from the cockpit edge."
    }

    private func lockInMetric(title: String, value: String, accent: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption2.weight(.black))
                .foregroundStyle(AuroraTheme.tertiaryText)
            Text(value)
                .font(.caption.weight(.black))
                .lineLimit(1)
                .minimumScaleFactor(0.68)
                .foregroundStyle(AuroraTheme.primaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(accent.opacity(0.13), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func clockText(for seconds: Int) -> String {
        let safeSeconds = max(0, seconds)
        let hours = safeSeconds / 3600
        let minutes = (safeSeconds % 3600) / 60
        let seconds = safeSeconds % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%02d:%02d", minutes, seconds)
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

    private func scheduleTimerFinishedNotification(seconds: Int, phase: String) {
        guard seconds > 0 else { return }
        timerNotificationScheduler.scheduleTimerFinishedNotification(
            title: "\(phase) timer complete",
            body: "Mabuo is ready for your next move.",
            secondsFromNow: seconds
        )
    }

    private func closeCockpit() {
        workout.stopSessionTimer()
        timerNotificationScheduler.cancelTimerNotifications()
        persistChange()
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
    let onAddSet: () -> Void

    @State private var actualReps: Int
    @State private var actualWeight: Double?
    @State private var actualRPE: Int

    init(
        plannedExercise: PlannedExercise,
        loggedSets: [LoggedSet],
        isExpanded: Bool,
        onToggle: @escaping () -> Void,
        onLogActualSet: @escaping (Int, Double?, Int?) -> Void,
        onAddSet: @escaping () -> Void
    ) {
        self.plannedExercise = plannedExercise
        self.loggedSets = loggedSets
        self.isExpanded = isExpanded
        self.onToggle = onToggle
        self.onLogActualSet = onLogActualSet
        self.onAddSet = onAddSet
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
                        if let latestActualText {
                            Text(latestActualText)
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(AuroraTheme.mint)
                                .lineLimit(1)
                                .minimumScaleFactor(0.78)
                        }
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

            if isExpanded == false {
                Button(action: onToggle) {
                    Label(nextSetButtonTitle, systemImage: "plus.circle.fill")
                        .font(.caption.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                        .frame(maxWidth: .infinity)
                        .frame(height: 38)
                        .background(AuroraTheme.cyan.opacity(0.18), in: RoundedRectangle(cornerRadius: 13, style: .continuous))
                }
                .buttonStyle(.plain)
            }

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
                            Text("Actual history")
                                .font(.caption2.weight(.black))
                                .foregroundStyle(AuroraTheme.tertiaryText)

                            ForEach(loggedSets.indices, id: \.self) { index in
                                LoggedActualSetRow(index: index + 1, loggedSet: loggedSets[index])
                            }
                        }
                    } else {
                        Label("No actual sets logged yet", systemImage: "clock.badge")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(AuroraTheme.tertiaryText)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.vertical, 4)
                    }

                    Button {
                        if completedCount >= plannedExercise.targetSets {
                            onAddSet()
                        } else {
                            onLogActualSet(actualReps, actualWeight, actualRPE)
                        }
                    } label: {
                        Label(nextSetButtonTitle, systemImage: "plus.circle.fill")
                            .font(.caption.weight(.black))
                            .foregroundStyle(AuroraTheme.primaryText)
                            .frame(maxWidth: .infinity)
                            .frame(height: 42)
                            .background(AuroraTheme.mint.opacity(0.25), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(.plain)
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

    private var nextSetButtonTitle: String {
        if completedCount >= plannedExercise.targetSets {
            return "Add Extra Set"
        }
        return "Add Set \(completedCount + 1)"
    }

    private var latestActualText: String? {
        guard let latestSet = loggedSets.last else { return nil }
        var parts = ["Last \(latestSet.actualReps ?? latestSet.reps) reps"]
        if let weight = latestSet.actualWeight ?? latestSet.weight {
            parts.append("\(Int(weight)) lb")
        }
        if let actualRPE = latestSet.actualRPE {
            parts.append("RPE \(actualRPE)")
        }
        return parts.joined(separator: " · ")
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
