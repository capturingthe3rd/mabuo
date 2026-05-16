import SwiftUI
import SwiftData

struct TrainingCockpitView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase

    let workout: WorkoutSession
    let coachService: CoachService
    let profile: RebuildProfile
    var onAopEvent: (AopOverlayEvent) -> Void
    var onAopAnchorVisibilityChanged: (Bool) -> Void
    var onExit: () -> Void = {}
    var onWorkoutChanged: () -> Void
    var sessionElapsedSecondsProvider: (() -> Int?)? = nil
    var timerNotificationScheduler: any WorkoutTimerNotificationScheduling = NoopWorkoutTimerNotificationScheduler()

    @State private var selectedExerciseSheet: SelectedCockpitExercise?
    @State private var timer = WorkoutTimerState(phase: .idle, remainingSeconds: 0, workSeconds: 180)
    @State private var isPaused = false
    @State private var showsEndSessionConfirmation = false
    @State private var localSessionElapsedSeconds = 0
    @State private var didJustLogSet = false
    @State private var didSpeakSessionStart = false
    @State private var isShowingPACConversation = false
    @State private var pacConversationDraft = ""
    @State private var pacConversationMessages: [PACWorkoutConversationMessage] = [
        .pac("I'm with you. Ask me what's next, how many sets are left, or tell me how the set felt.")
    ]
    @State private var logCueResetTask: Task<Void, Never>?
    @State private var pacAutoResolveTask: Task<Void, Never>?
    @StateObject private var pacVoice = PACVoiceSessionController()
    @StateObject private var pacAudioRoute = PACAudioRouteService()
    @StateObject private var appleMusic = AppleMusicPlaybackService()
    @AppStorage("mabuo.workoutWeightUnit") private var workoutWeightUnitRaw = WorkoutWeightUnit.pounds.rawValue
    @AppStorage("mabuo.pacVoiceMode") private var pacVoiceModeRaw = PACVoiceMode.defaultMode.rawValue
    @AppStorage("mabuo.pacListeningPolicy") private var pacListeningPolicyRaw = PACListeningPolicy.defaultPolicy.rawValue
    private let rewardEngine = RewardEngine()

    var body: some View {
        ZStack {
            AuroraPageBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    cockpitHeader
                    if pacListeningPolicy != .muted {
                        PACAudioStatusPill(status: pacAudioRoute.status)
                            .padding(.horizontal, 2)
                    }
                    timerPanel
                    AppleMusicWorkoutControlRow(service: appleMusic)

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

                        ForEach(Array(workout.plannedExercises.enumerated()), id: \.element.id) { index, plannedExercise in
                            CockpitExerciseRow(
                                plannedExercise: plannedExercise,
                                loggedSets: workout.loggedSets[plannedExercise.id, default: []],
                                isSelected: selectedExerciseSheet?.id == plannedExercise.id,
                                onOpen: {
                                    withAnimation(.snappy(duration: 0.22)) {
                                        selectedExerciseSheet = SelectedCockpitExercise(id: plannedExercise.id)
                                    }
                                },
                                weightUnit: weightUnit,
                            )
                        }
                    }
                    .auroraGlassCard(cornerRadius: 24, opacity: 0.16)

                    cockpitControls
                }
                .padding(.horizontal, 16)
                .padding(.top, 18)
                .padding(.bottom, 32)
            }

            exerciseControlBubbleOverlay
            pacConversationOverlay
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            refreshSessionElapsedSeconds()
        }
        .onDisappear {
            pacVoice.stopTapToTalk()
            logCueResetTask?.cancel()
            pacAutoResolveTask?.cancel()
            persistChange()
        }
        .onChange(of: scenePhase) { _, phase in
            switch phase {
            case .active:
                refreshSessionElapsedSeconds()
            case .background:
                persistChange()
            case .inactive:
                break
            @unknown default:
                break
            }
        }
        .onChange(of: pacAudioRoute.status) { _, status in
            pacVoice.handleAudioRouteChanged(status)
        }
        .onChange(of: pacVoice.lastTranscript) { _, transcript in
            schedulePACAutoResolve(for: transcript)
        }
        .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { _ in
            let shouldSpeakRestComplete = timer.phase == .rest && timer.remainingSeconds == 1
            timer.tick()
            refreshSessionElapsedSeconds()
            if shouldSpeakRestComplete && timer.phase == .complete {
                speakRestComplete()
            }
        }
    }

    private var cockpitHeader: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top, spacing: 14) {
                Button {
                    withAnimation(AuroraTheme.motionQuick) {
                        isShowingPACConversation = true
                    }
                } label: {
                    PACOrbView(state: displayedWorkoutPACCommandCue.state, size: 42)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Open PAC training chat")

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

                    Text(displayedWorkoutPACCommandCue.detail)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AuroraTheme.secondaryText)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 0)

                VStack(alignment: .trailing, spacing: 4) {
                    Button {
                        toggleSessionTimer()
                    } label: {
                        VStack(alignment: .trailing, spacing: 4) {
                            Text(sessionClockText)
                                .font(.system(size: 30, weight: .black, design: .rounded))
                                .monospacedDigit()
                                .foregroundStyle(AuroraTheme.primaryText)
                            Label(
                                workout.sessionTimerIsRunning ? "Pause Session" : "Start Session",
                                systemImage: workout.sessionTimerIsRunning ? "pause.fill" : "play.fill"
                            )
                            .font(.caption2.weight(.black))
                            .foregroundStyle(AuroraTheme.tertiaryText)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(workout.sessionTimerIsRunning ? "Pause total session timer" : "Start total session timer")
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

    @ViewBuilder
    private var exerciseControlBubbleOverlay: some View {
        if let selectedExerciseSheet {
            GeometryReader { proxy in
                let bubbleWidth = max(300, min(proxy.size.width - 40, 500))
                ZStack(alignment: .bottom) {
                    Color.black.opacity(0.72)
                        .ignoresSafeArea()
                        .transition(.opacity)
                        .onTapGesture {
                            dismissExerciseControlBubble()
                        }

                    selectedExerciseSheetView(for: selectedExerciseSheet)
                        .frame(width: bubbleWidth)
                        .frame(maxHeight: min(proxy.size.height * 0.64, 560))
                        .padding(.bottom, max(proxy.safeAreaInsets.bottom + 18, 30))
                        .transition(
                            .scale(scale: 0.92, anchor: .bottom)
                                .combined(with: .opacity)
                                .combined(with: .move(edge: .bottom))
                        )
                }
            }
            .zIndex(20)
        }
    }

    @ViewBuilder
    private var pacConversationOverlay: some View {
        if isShowingPACConversation {
            GeometryReader { proxy in
                ZStack(alignment: .bottom) {
                    Color.black.opacity(0.52)
                        .ignoresSafeArea()
                        .transition(.opacity)
                        .onTapGesture {
                            withAnimation(AuroraTheme.motionQuick) {
                                isShowingPACConversation = false
                            }
                        }

                    PACWorkoutConversationBubble(
                        messages: pacConversationMessages,
                        presenceState: pacVoice.presenceState,
                        draftText: $pacConversationDraft,
                        onSend: handlePACConversationText,
                        onAction: handlePACActionChip,
                        onClose: {
                            withAnimation(AuroraTheme.motionQuick) {
                                isShowingPACConversation = false
                            }
                        }
                    )
                    .frame(maxWidth: min(proxy.size.width - 28, 520))
                    .padding(.horizontal, 14)
                    .padding(.bottom, max(proxy.safeAreaInsets.bottom + 16, 26))
                    .transition(
                        .scale(scale: 0.94, anchor: .bottom)
                            .combined(with: .opacity)
                            .combined(with: .move(edge: .bottom))
                    )
                }
            }
            .zIndex(30)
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

            timerButton(systemName: timer.isRunning ? "pause.fill" : "play.fill", label: timer.isRunning ? "Pause timer" : "Start timer") {
                if timer.isRunning {
                    timer.pause()
                    timerNotificationScheduler.cancelTimerNotifications()
                    workout.stopSessionTimer()
                    isPaused = true
                    persistChange()
                } else if timer.phase == .paused {
                    startSessionIfNeeded()
                    timer.resume()
                    isPaused = false
                    scheduleTimerFinishedNotification(seconds: timer.remainingSeconds, phase: timer.phaseLabel)
                } else {
                    startSessionIfNeeded()
                    timer.startWork(seconds: 180)
                    isPaused = false
                    scheduleTimerFinishedNotification(seconds: 180, phase: "Work")
                }
            }

            timerButton(systemName: "timer", label: "Start rest") {
                startSessionIfNeeded()
                timer.startRest(seconds: suggestedRestSeconds)
                isPaused = false
                scheduleTimerFinishedNotification(seconds: suggestedRestSeconds, phase: "Rest")
            }

            timerButton(systemName: pacVoice.presenceState == .listening ? "arrow.up.circle.fill" : "mic.fill", label: "Talk to PAC") {
                handlePACTalk()
            }

            timerButton(systemName: "arrow.counterclockwise", label: "Reset timer") {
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
                workout.stopSessionTimer()
                isPaused = true
                persistChange()
            } label: {
                Label("Pause", systemImage: "pause.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(CockpitControlButtonStyle(accent: AuroraTheme.cyan.opacity(0.24)))

            Button {
                showsEndSessionConfirmation = true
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
        .confirmationDialog(
            "End this workout?",
            isPresented: $showsEndSessionConfirmation,
            titleVisibility: .visible
        ) {
            Button("End and bank session") {
                endSession()
            }
            Button("Keep training", role: .cancel) {}
        } message: {
            Text("Log anything still in your hands first. Mabuo will bank the work exactly as it stands.")
        }
    }

    private var suggestedRestSeconds: Int {
        guard let selectedExerciseID = selectedExerciseSheet?.id,
              let exercise = workout.plannedExercises.first(where: { $0.id == selectedExerciseID }) else {
            return 90
        }
        return exercise.restSeconds
    }

    @ViewBuilder
    private func selectedExerciseSheetView(for selection: SelectedCockpitExercise) -> some View {
        if let index = workout.plannedExercises.firstIndex(where: { $0.id == selection.id }) {
            let plannedExercise = workout.plannedExercises[index]
            CockpitExerciseDetailSheet(
                plannedExercise: plannedExercise,
                loggedSets: workout.loggedSets[plannedExercise.id, default: []],
                canMoveUp: index > 0,
                canMoveDown: index < workout.plannedExercises.count - 1,
                onQuickLog: {
                    coachService.logActualSet(
                        for: plannedExercise,
                        in: workout,
                        actualReps: plannedExercise.targetReps,
                        actualWeight: plannedExercise.suggestedWeight,
                        actualRPE: plannedExercise.targetRPE
                    )
                    persistLoggedSet()
                },
                onLogActualSet: { reps, weight, rpe in
                    coachService.logActualSet(
                        for: plannedExercise,
                        in: workout,
                        actualReps: reps,
                        actualWeight: weight,
                        actualRPE: rpe
                    )
                    persistLoggedSet()
                },
                onAddSet: {
                    coachService.addExtraSet(for: plannedExercise, in: workout)
                    persistLoggedSet()
                },
                onUndoLastSet: {
                    if coachService.removeLatestLoggedSet(for: plannedExercise, in: workout) {
                        persistChange()
                    }
                },
                onApplyEdit: { sets, reps, weight, rpe, rest, note in
                    coachService.editPlannedExercise(
                        plannedExercise.id,
                        in: workout,
                        targetSets: sets,
                        targetReps: reps,
                        suggestedWeight: weight,
                        targetRPE: rpe,
                        restSeconds: rest,
                        coachNote: note
                    )
                    persistChange()
                },
                onReplaceWithSubstitution: {
                    let replacement = plannedExercise.replacementExercise()
                    coachService.replacePlannedExercise(
                        plannedExercise.id,
                        with: replacement,
                        in: workout,
                        coachNote: "Replaced on the floor. Keep the same intent and log actuals cleanly."
                    )
                    persistChange()
                },
                onMoveUp: {
                    coachService.movePlannedExercise(plannedExercise.id, to: index - 1, in: workout)
                    persistChange()
                },
                onMoveDown: {
                    coachService.movePlannedExercise(plannedExercise.id, to: index + 1, in: workout)
                    persistChange()
                },
                weightUnit: weightUnit,
                onWeightUnitChanged: { newUnit in
                    workoutWeightUnitRaw = newUnit.rawValue
                },
                onClose: {
                    dismissExerciseControlBubble()
                }
            )
        } else {
            Text("Exercise no longer available")
                .font(.headline.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)
                .padding(24)
        }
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

    private var nextAvailableExercise: PlannedExercise? {
        workout.plannedExercises.first(where: { workout.completedSetCount(for: $0) < $0.targetSets })
    }

    private var nextUpcomingExerciseAfterCurrent: PlannedExercise? {
        guard let current = nextAvailableExercise,
              let index = workout.plannedExercises.firstIndex(where: { $0.id == current.id }) else {
            return nil
        }
        return workout.plannedExercises.dropFirst(index + 1).first(where: { workout.completedSetCount(for: $0) < $0.targetSets })
    }

    private var workoutPACCommandCue: PACCommandCue {
        PACCommandCue.workout(
            completedSets: workout.completedSetTotal,
            targetSets: workout.targetSetTotal,
            timerPhase: timer.phaseLabel,
            didJustLogSet: didJustLogSet
        )
    }

    private var displayedWorkoutPACCommandCue: PACCommandCue {
        guard pacVoice.presenceState != .online else { return workoutPACCommandCue }
        return PACCommandCue(
            context: .workout,
            state: pacVoice.presenceState,
            headline: workoutPACCommandCue.headline,
            detail: pacVoice.statusText
        )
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

    private var weightUnit: WorkoutWeightUnit {
        WorkoutWeightUnit(rawValue: workoutWeightUnitRaw) ?? .pounds
    }

    private var pacVoiceMode: PACVoiceMode {
        PACVoiceMode(rawValue: pacVoiceModeRaw) ?? PACVoiceMode.defaultMode
    }

    private var pacListeningPolicy: PACListeningPolicy {
        PACListeningPolicy(rawValue: pacListeningPolicyRaw) ?? PACListeningPolicy.defaultPolicy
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

    private func refreshSessionElapsedSeconds() {
        localSessionElapsedSeconds = workout.elapsedSessionSeconds()
    }

    private func persistLoggedSet() {
        persistChange()
        didJustLogSet = true
        pacVoice.speak(
            PACCommandCue.workout(
                completedSets: workout.completedSetTotal,
                targetSets: workout.targetSetTotal,
                timerPhase: timer.phaseLabel,
                didJustLogSet: true
            ),
            voiceMode: pacVoiceMode,
            policy: pacListeningPolicy
        )
        logCueResetTask?.cancel()
        logCueResetTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(2))
            guard Task.isCancelled == false else { return }
            didJustLogSet = false
            logCueResetTask = nil
        }
    }

    private func scheduleTimerFinishedNotification(seconds: Int, phase: String) {
        guard seconds > 0 else { return }
        timerNotificationScheduler.scheduleTimerFinishedNotification(
            title: "\(phase) timer complete",
            body: "PAC is ready for your next move.",
            secondsFromNow: seconds
        )
    }

    private func startSessionIfNeeded() {
        guard workout.completedAt == nil else { return }
        let shouldSpeakSessionStart = workout.sessionTimerIsRunning == false
            && workout.sessionStartedAt == nil
            && workout.accumulatedSessionSeconds == 0
        workout.startSessionTimer()
        localSessionElapsedSeconds = workout.elapsedSessionSeconds()
        if shouldSpeakSessionStart {
            speakSessionStartIfNeeded()
        }
        persistChange()
    }

    private func toggleSessionTimer() {
        guard workout.completedAt == nil else { return }
        let shouldSpeakSessionStart = workout.sessionTimerIsRunning == false
            && workout.sessionStartedAt == nil
            && workout.accumulatedSessionSeconds == 0
        workout.toggleSessionTimer()
        localSessionElapsedSeconds = workout.elapsedSessionSeconds()
        if shouldSpeakSessionStart {
            speakSessionStartIfNeeded()
        }
        persistChange()
    }

    private func dismissExerciseControlBubble() {
        withAnimation(.snappy(duration: 0.22)) {
            selectedExerciseSheet = nil
        }
    }

    private func speakSessionStartIfNeeded() {
        guard didSpeakSessionStart == false else { return }
        didSpeakSessionStart = true
        pacVoice.speak(
            PACCommandCue(
                context: .workout,
                state: .speaking,
                headline: "Session started.",
                detail: "First clean set when ready."
            ),
            voiceMode: pacVoiceMode,
            policy: pacListeningPolicy
        )
    }

    private func speakRestComplete() {
        pacVoice.speak(
            PACCommandCue(
                context: .workout,
                state: .speaking,
                headline: "Rest timer complete.",
                detail: "Next set is ready."
            ),
            voiceMode: pacVoiceMode,
            policy: pacListeningPolicy
        )
    }

    private func speakSessionComplete() {
        pacVoice.speak(
            PACCommandCue(
                context: .workout,
                state: .speaking,
                headline: "Session complete.",
                detail: "Actual set history is banked."
            ),
            voiceMode: pacVoiceMode,
            policy: pacListeningPolicy
        )
    }

    private func handlePACTalk() {
        pacAutoResolveTask?.cancel()
        withAnimation(AuroraTheme.motionQuick) {
            isShowingPACConversation = true
        }
        if pacVoice.presenceState == .listening {
            let transcript = pacVoice.lastTranscript
            appendUserMessageIfNeeded(transcript)
            executeWorkoutVoiceCommand(PACWorkoutVoiceCommand.parse(transcript))
        } else {
            pacVoice.startTapToTalk(policy: pacListeningPolicy)
        }
    }

    private func schedulePACAutoResolve(for transcript: String) {
        pacAutoResolveTask?.cancel()
        let command = PACWorkoutVoiceCommand.parse(transcript)
        guard pacVoice.presenceState == .listening, command.shouldAutoResolve else { return }

        pacAutoResolveTask = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(650))
            guard Task.isCancelled == false else { return }
            guard pacVoice.presenceState == .listening else { return }
            guard pacVoice.lastTranscript == transcript else { return }
            executeWorkoutVoiceCommand(command)
            pacAutoResolveTask = nil
        }
    }

    private func executeWorkoutVoiceCommand(_ command: PACWorkoutVoiceCommand) {
        let response = PACWorkoutCommandRouter.response(
            for: command,
            context: PACWorkoutCommandRouter.Context(
                completedSets: workout.completedSetTotal,
                targetSets: workout.targetSetTotal,
                suggestedRestSeconds: suggestedRestSeconds,
                currentExerciseName: nextAvailableExercise?.exercise.name ?? "the current move",
                nextExerciseName: nextUpcomingExerciseAfterCurrent?.exercise.name
            )
        )
        executeWorkoutRouterResponse(response)
    }

    private func handlePACConversationText(_ text: String) {
        pacConversationMessages.append(.user(text))
        executeWorkoutVoiceCommand(PACWorkoutVoiceCommand.parse(text))
    }

    private func appendUserMessageIfNeeded(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.isEmpty == false else { return }
        guard pacConversationMessages.last?.text != trimmed else { return }
        pacConversationMessages.append(.user(trimmed))
    }

    private func appendPACMessage(_ text: String, actions: [PACWorkoutCommandRouter.Action] = []) {
        pacConversationMessages.append(
            .pac(text, actions: actions.map(PACWorkoutActionChip.init(action:)))
        )
    }

    private func handlePACActionChip(_ chip: PACWorkoutActionChip) {
        switch chip.action {
        case .logSet:
            quickLogNextAvailableSetFromPAC()
        case let .logRPE(rpe):
            quickLogNextAvailableSetFromPAC(actualRPE: rpe)
        case .dropLoad:
            lowerNextAvailableExerciseLoadFromPAC()
        case .keepWeight:
            appendPACMessage("Keeping the next set at the planned load.")
            pacVoice.speakResponse("Keeping the next set at the planned load.", policy: pacListeningPolicy)
        case .startRest:
            executeWorkoutRouterResponse(.startRest(seconds: suggestedRestSeconds, spokenText: "Rest timer started for \(suggestedRestSeconds) seconds."))
        case .openCurrentExercise:
            expandNextEditableExerciseFromPAC()
        case .skipExercise:
            skipNextAvailableExerciseFromPAC()
        case .addNote:
            appendPACMessage("Note captured for review: watch this movement and prioritize clean reps.")
            pacVoice.speakResponse("Note captured for review.", policy: pacListeningPolicy)
        }
    }

    private func executeWorkoutRouterResponse(_ response: PACWorkoutCommandRouter.Response) {
        switch response {
        case let .startRest(seconds, spokenText):
            startSessionIfNeeded()
            timer.startRest(seconds: seconds)
            isPaused = false
            scheduleTimerFinishedNotification(seconds: seconds, phase: "Rest")
            pacVoice.speakResponse(spokenText, policy: pacListeningPolicy)
        case .logSet:
            quickLogNextAvailableSetFromPAC()
        case let .speak(text):
            appendPACMessage(text)
            pacVoice.speakResponse(text, policy: pacListeningPolicy)
        case let .speakWithActions(text, actions):
            appendPACMessage(text, actions: actions)
            pacVoice.speakResponse(text, policy: pacListeningPolicy)
        case .openAdjustment:
            expandNextEditableExerciseFromPAC()
        case let .requestEndSessionConfirmation(text):
            showsEndSessionConfirmation = true
            appendPACMessage(text)
            pacVoice.speakResponse(text, policy: pacListeningPolicy)
        case let .unknown(transcript):
            let text = transcript.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                ? "I heard you, but I do not have that workout command yet."
                : "I heard \"\(transcript)\", but I do not have that workout command yet."
            appendPACMessage(text)
            pacVoice.speakResponse(text, policy: pacListeningPolicy)
        }
    }

    private func quickLogNextAvailableSetFromPAC(actualRPE: Int? = nil) {
        guard let plannedExercise = nextAvailableExercise else {
            appendPACMessage("All planned sets are already banked.")
            pacVoice.speakResponse("All planned sets are already banked.", policy: pacListeningPolicy)
            return
        }

        coachService.logActualSet(
            for: plannedExercise,
            in: workout,
            actualReps: plannedExercise.targetReps,
            actualWeight: plannedExercise.suggestedWeight,
            actualRPE: actualRPE ?? plannedExercise.targetRPE
        )
        selectedExerciseSheet = SelectedCockpitExercise(id: plannedExercise.id)
        appendPACMessage("Banked \(plannedExercise.exercise.name). \(remainingSetTotal) sets left.")
        persistLoggedSet()
    }

    private func lowerNextAvailableExerciseLoadFromPAC() {
        guard let plannedExercise = nextAvailableExercise else {
            appendPACMessage("No remaining planned load to adjust.")
            return
        }
        guard let currentWeight = plannedExercise.suggestedWeight else {
            appendPACMessage("\(plannedExercise.exercise.name) has no planned load to lower.")
            return
        }
        let adjustedWeight = max(0, currentWeight * 0.95)
        coachService.editPlannedExercise(
            plannedExercise.id,
            in: workout,
            targetSets: plannedExercise.targetSets,
            targetReps: plannedExercise.targetReps,
            suggestedWeight: adjustedWeight,
            targetRPE: plannedExercise.targetRPE,
            restSeconds: plannedExercise.restSeconds,
            coachNote: "PAC lowered the next attempt after a heavy set."
        )
        appendPACMessage("Lowered the next \(plannedExercise.exercise.name) attempt by 5%.")
        persistChange()
    }

    private func skipNextAvailableExerciseFromPAC() {
        guard let plannedExercise = nextAvailableExercise else {
            appendPACMessage("There is no remaining movement to skip.")
            return
        }
        coachService.editPlannedExercise(
            plannedExercise.id,
            in: workout,
            targetSets: 0,
            targetReps: plannedExercise.targetReps,
            suggestedWeight: plannedExercise.suggestedWeight,
            targetRPE: plannedExercise.targetRPE,
            restSeconds: plannedExercise.restSeconds,
            coachNote: "PAC skipped this movement after an in-session safety signal."
        )
        appendPACMessage("Skipped \(plannedExercise.exercise.name). Choose the next movement when ready.")
        persistChange()
    }

    private func expandNextEditableExerciseFromPAC() {
        guard let plannedExercise = workout.plannedExercises.first(where: { workout.completedSetCount(for: $0) < $0.targetSets }) else {
            pacVoice.speakResponse("Workout adjustments are clear. All planned sets are already banked.", policy: pacListeningPolicy)
            return
        }

        withAnimation(.snappy(duration: 0.22)) {
            selectedExerciseSheet = SelectedCockpitExercise(id: plannedExercise.id)
        }
        pacVoice.speakResponse("\(plannedExercise.exercise.name) is open. Adjust sets, reps, load, rest, or substitution from here.", policy: pacListeningPolicy)
    }

    private func closeCockpit() {
        workout.stopSessionTimer()
        timerNotificationScheduler.cancelTimerNotifications()
        persistChange()
        onExit()
        dismiss()
    }

    private func endSession() {
        if workout.completedAt == nil {
            workout.markComplete()
        }
        timerNotificationScheduler.cancelTimerNotifications()
        let delta = rewardEngine.awardWorkout(workout, to: profile)
        speakSessionComplete()
        persistChange()
        onAopEvent(.workoutCompleted(title: workout.title, xp: delta.awardedXP))
        closeCockpit()
    }
}

private struct SelectedCockpitExercise: Identifiable {
    let id: UUID
}

private struct CockpitExerciseRow: View {
    let plannedExercise: PlannedExercise
    let loggedSets: [LoggedSet]
    let isSelected: Bool
    let onOpen: () -> Void
    let weightUnit: WorkoutWeightUnit

    var body: some View {
        Button(action: onOpen) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(plannedExercise.exercise.name)
                        .font(.headline)
                        .foregroundStyle(AuroraTheme.primaryText)
                    Text(prescriptionText)
                        .font(.caption)
                        .foregroundStyle(AuroraTheme.secondaryText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)
                    if let latestActualText {
                        Text(latestActualText)
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(AuroraTheme.mint)
                            .lineLimit(1)
                            .minimumScaleFactor(0.78)
                    }
                }

                Spacer(minLength: 0)

                VStack(alignment: .trailing, spacing: 6) {
                    Text("\(completedCount)/\(plannedExercise.targetSets)")
                        .font(.caption.weight(.black))
                        .foregroundStyle(completedCount >= plannedExercise.targetSets ? AuroraTheme.mint : AuroraTheme.cyan)

                    Image(systemName: "chevron.up.forward")
                        .font(.caption.weight(.black))
                        .foregroundStyle(AuroraTheme.tertiaryText)
                }
            }
            .padding(14)
            .background(AuroraTheme.graphite.opacity(0.72), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(isSelected ? AuroraTheme.cyan.opacity(0.62) : .white.opacity(0.16), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Open \(plannedExercise.exercise.name) workout controls")
    }

    private var completedCount: Int {
        min(plannedExercise.targetSets, loggedSets.filter(\.isComplete).count)
    }

    private var latestActualText: String? {
        guard let latestSet = loggedSets.last else { return nil }
        var parts = ["Last \(latestSet.actualReps ?? latestSet.reps) reps"]
        if let weight = latestSet.actualWeight ?? latestSet.weight {
            parts.append(weightUnit.format(pounds: weight))
        }
        if let actualRPE = latestSet.actualRPE {
            parts.append("RPE \(actualRPE)")
        }
        return parts.joined(separator: " · ")
    }

    private var prescriptionText: String {
        var parts = ["Suggested \(plannedExercise.targetSets)x\(plannedExercise.targetReps)"]
        if let weight = plannedExercise.suggestedWeight {
            parts.append(weightUnit.format(pounds: weight))
        }
        parts.append("RPE \(plannedExercise.targetRPE)")
        parts.append("\(plannedExercise.restSeconds)s rest")
        return parts.joined(separator: " · ")
    }
}

private struct CockpitExerciseDetailSheet: View {
    let plannedExercise: PlannedExercise
    let loggedSets: [LoggedSet]
    let canMoveUp: Bool
    let canMoveDown: Bool
    let onQuickLog: () -> Void
    let onLogActualSet: (Int, Double?, Int?) -> Void
    let onAddSet: () -> Void
    let onUndoLastSet: () -> Void
    let onApplyEdit: (Int, Int, Double?, Int, Int, String) -> Void
    let onReplaceWithSubstitution: () -> Void
    let onMoveUp: () -> Void
    let onMoveDown: () -> Void
    let weightUnit: WorkoutWeightUnit
    let onWeightUnitChanged: (WorkoutWeightUnit) -> Void
    let onClose: () -> Void

    @State private var actualReps: Int
    @State private var actualWeight: Double?
    @State private var actualRPE: Int
    @State private var editSets: Int
    @State private var editReps: Int
    @State private var editWeight: Double?
    @State private var editRPE: Int
    @State private var editRestSeconds: Int
    @State private var editNote: String
    @State private var showsEditPanel = false
    @State private var showsNotes = false

    init(
        plannedExercise: PlannedExercise,
        loggedSets: [LoggedSet],
        canMoveUp: Bool,
        canMoveDown: Bool,
        onQuickLog: @escaping () -> Void,
        onLogActualSet: @escaping (Int, Double?, Int?) -> Void,
        onAddSet: @escaping () -> Void,
        onUndoLastSet: @escaping () -> Void,
        onApplyEdit: @escaping (Int, Int, Double?, Int, Int, String) -> Void,
        onReplaceWithSubstitution: @escaping () -> Void,
        onMoveUp: @escaping () -> Void,
        onMoveDown: @escaping () -> Void,
        weightUnit: WorkoutWeightUnit,
        onWeightUnitChanged: @escaping (WorkoutWeightUnit) -> Void,
        onClose: @escaping () -> Void
    ) {
        self.plannedExercise = plannedExercise
        self.loggedSets = loggedSets
        self.canMoveUp = canMoveUp
        self.canMoveDown = canMoveDown
        self.onQuickLog = onQuickLog
        self.onLogActualSet = onLogActualSet
        self.onAddSet = onAddSet
        self.onUndoLastSet = onUndoLastSet
        self.onApplyEdit = onApplyEdit
        self.onReplaceWithSubstitution = onReplaceWithSubstitution
        self.onMoveUp = onMoveUp
        self.onMoveDown = onMoveDown
        self.weightUnit = weightUnit
        self.onWeightUnitChanged = onWeightUnitChanged
        self.onClose = onClose
        _actualReps = State(initialValue: plannedExercise.targetReps)
        _actualWeight = State(initialValue: plannedExercise.suggestedWeight)
        _actualRPE = State(initialValue: plannedExercise.targetRPE)
        _editSets = State(initialValue: plannedExercise.targetSets)
        _editReps = State(initialValue: plannedExercise.targetReps)
        _editWeight = State(initialValue: plannedExercise.suggestedWeight)
        _editRPE = State(initialValue: plannedExercise.targetRPE)
        _editRestSeconds = State(initialValue: plannedExercise.restSeconds)
        _editNote = State(initialValue: plannedExercise.coachNote)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top, spacing: 10) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(plannedExercise.exercise.name)
                            .font(.title3.weight(.black))
                            .foregroundStyle(AuroraTheme.primaryText)
                            .lineLimit(2)
                            .minimumScaleFactor(0.78)
                        Text(prescriptionText)
                            .font(.caption)
                            .foregroundStyle(AuroraTheme.secondaryText)
                            .lineLimit(2)
                            .minimumScaleFactor(0.78)
                        if let latestActualText {
                            Text(latestActualText)
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(AuroraTheme.mint)
                                .lineLimit(1)
                                .minimumScaleFactor(0.78)
                        }
                        if let executionGhostText {
                            Text(executionGhostText)
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(AuroraTheme.gold.opacity(0.9))
                                .lineLimit(1)
                                .minimumScaleFactor(0.78)
                        }
                    }

                    Spacer()

                    HStack(alignment: .top, spacing: 10) {
                        VStack(alignment: .trailing, spacing: 4) {
                            Text("\(completedCount)/\(plannedExercise.targetSets)")
                                .font(.headline.weight(.black))
                                .foregroundStyle(completedCount >= plannedExercise.targetSets ? AuroraTheme.mint : AuroraTheme.cyan)
                            Text("sets")
                                .font(.caption2.weight(.black))
                                .foregroundStyle(AuroraTheme.tertiaryText)
                        }

                        Button(action: onClose) {
                            Image(systemName: "xmark")
                                .font(.caption.weight(.black))
                                .foregroundStyle(AuroraTheme.primaryText)
                                .frame(width: 34, height: 34)
                                .background(AuroraTheme.alabaster.opacity(0.11), in: Circle())
                                .overlay {
                                    Circle()
                                        .stroke(AuroraTheme.alabaster.opacity(0.16), lineWidth: 1)
                                }
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Close exercise controls")
                    }
                }

                LazyVGrid(columns: compactActionColumns, spacing: 7) {
                    splitActionButton(title: "Log", systemName: "checkmark.circle.fill", accent: AuroraTheme.mint) {
                        if completedCount >= plannedExercise.targetSets {
                            onAddSet()
                        } else {
                            onQuickLog()
                        }
                    }

                    splitActionButton(title: "Edit", systemName: "slider.horizontal.3", accent: AuroraTheme.gold) {
                        withAnimation(.snappy(duration: 0.22)) {
                            showsEditPanel.toggle()
                            if showsEditPanel { showsNotes = false }
                        }
                    }

                    Menu {
                        Button("Move earlier", systemImage: "arrow.up") {
                            onMoveUp()
                        }
                        .disabled(!canMoveUp)

                        Button("Move later", systemImage: "arrow.down") {
                            onMoveDown()
                        }
                        .disabled(!canMoveDown)
                    } label: {
                        Label("Move", systemImage: "arrow.up.arrow.down")
                            .font(.caption2.weight(.black))
                            .foregroundStyle(AuroraTheme.primaryText)
                            .lineLimit(1)
                            .minimumScaleFactor(0.68)
                            .frame(maxWidth: .infinity)
                            .frame(height: 32)
                            .background(AuroraTheme.violet.opacity(0.18), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }

                    splitActionButton(title: "Notes", systemName: "text.bubble.fill", accent: AuroraTheme.cyan) {
                        withAnimation(.snappy(duration: 0.22)) {
                            showsNotes.toggle()
                            if showsNotes { showsEditPanel = false }
                        }
                    }
                }

                if showsNotes {
                    Text(plannedExercise.coachNote)
                        .font(.caption)
                        .foregroundStyle(AuroraTheme.tertiaryText)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .transition(.move(edge: .top).combined(with: .opacity))
                }

                if showsEditPanel {
                    editPanel
                        .transition(.move(edge: .top).combined(with: .opacity))
                }

                VStack(alignment: .leading, spacing: 10) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 8) {
                            CompactStepperControl(title: "Reps", value: $actualReps, range: 0...50)
                                .frame(minWidth: 72)
                            WeightField(
                                weightInPounds: $actualWeight,
                                unit: weightUnit,
                                onUnitChanged: onWeightUnitChanged
                            )
                            .frame(minWidth: 126)
                            .layoutPriority(1)
                            CompactStepperControl(title: "RPE", value: $actualRPE, range: 1...10)
                                .frame(minWidth: 72)
                        }
                        .onChange(of: loggedSets.count) { _, _ in
                            resetActualInputs()
                        }

                        if loggedSets.isEmpty == false {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("Actual history")
                                        .font(.caption2.weight(.black))
                                        .foregroundStyle(AuroraTheme.tertiaryText)

                                    Spacer()

                                    Button {
                                        onUndoLastSet()
                                    } label: {
                                        Label("Undo last", systemImage: "arrow.uturn.backward")
                                            .font(.caption2.weight(.black))
                                            .foregroundStyle(AuroraTheme.gold)
                                            .padding(.horizontal, 9)
                                            .frame(height: 24)
                                            .background(AuroraTheme.gold.opacity(0.13), in: Capsule())
                                    }
                                    .buttonStyle(.plain)
                                }

                                ForEach(loggedSets.indices, id: \.self) { index in
                                    LoggedActualSetRow(index: index + 1, loggedSet: loggedSets[index], weightUnit: weightUnit)
                                }
                            }
                        } else {
                            Label("No actual sets logged yet", systemImage: "clock.badge")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(AuroraTheme.tertiaryText)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.vertical, 4)
                        }
                    }
                    .padding(12)
                    .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 16, style: .continuous))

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
                            .frame(height: 38)
                            .background(AuroraTheme.mint.opacity(0.25), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(14)
        }
        .scrollIndicators(.hidden)
        .background {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            AuroraTheme.obsidian.opacity(0.995),
                            AuroraTheme.backgroundLift.opacity(0.99),
                            AuroraTheme.graphite.opacity(0.96)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
        .overlay {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [
                            AuroraTheme.cyan.opacity(0.62),
                            AuroraTheme.alabaster.opacity(0.16),
                            AuroraTheme.mint.opacity(0.24)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.4
                )
        }
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .shadow(color: AuroraTheme.cyan.opacity(0.18), radius: 28, x: 0, y: 16)
        .shadow(color: .black.opacity(0.48), radius: 30, x: 0, y: 22)
    }

    private var editPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            LazyVGrid(columns: compactInputColumns, spacing: 10) {
                CompactStepperControl(title: "Sets", value: $editSets, range: 0...12)
                CompactStepperControl(title: "Reps", value: $editReps, range: 0...50)
                CompactStepperControl(title: "RPE", value: $editRPE, range: 1...10)
                CompactStepperControl(title: "Rest", value: $editRestSeconds, range: 0...300, step: 15, suffix: "s")
                WeightField(weightInPounds: $editWeight, unit: weightUnit, onUnitChanged: onWeightUnitChanged)
                    .gridCellColumns(2)
            }

            TextField("Notes", text: $editNote, axis: .vertical)
                .font(.caption.weight(.semibold))
                .foregroundStyle(AuroraTheme.primaryText)
                .lineLimit(2...3)
                .padding(10)
                .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 12, style: .continuous))

            HStack(spacing: 8) {
                Button {
                    onApplyEdit(editSets, editReps, editWeight, editRPE, editRestSeconds, editNote)
                    withAnimation(.snappy(duration: 0.22)) {
                        showsEditPanel = false
                    }
                } label: {
                    Label("Save", systemImage: "checkmark")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(CockpitMiniButtonStyle(accent: AuroraTheme.mint.opacity(0.22)))

                Button {
                    onReplaceWithSubstitution()
                    withAnimation(.snappy(duration: 0.22)) {
                        showsEditPanel = false
                    }
                } label: {
                    Label("Replace", systemImage: "arrow.triangle.2.circlepath")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(CockpitMiniButtonStyle(accent: AuroraTheme.gold.opacity(0.20)))
            }
            .font(.caption.weight(.black))
        }
        .padding(12)
        .background(.white.opacity(0.065), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var compactActionColumns: [GridItem] {
        [
            GridItem(.flexible(minimum: 0), spacing: 7),
            GridItem(.flexible(minimum: 0), spacing: 7),
            GridItem(.flexible(minimum: 0), spacing: 7),
            GridItem(.flexible(minimum: 0), spacing: 7)
        ]
    }

    private var compactInputColumns: [GridItem] {
        [
            GridItem(.flexible(), spacing: 10),
            GridItem(.flexible(), spacing: 10)
        ]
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
            parts.append(weightUnit.format(pounds: weight))
        }
        if let actualRPE = latestSet.actualRPE {
            parts.append("RPE \(actualRPE)")
        }
        return parts.joined(separator: " · ")
    }

    private var executionGhostText: String? {
        guard let latestSet = loggedSets.last else { return nil }
        let plannedReps = latestSet.suggestedReps ?? plannedExercise.targetReps
        let actualReps = latestSet.actualReps ?? latestSet.reps
        let plannedWeight = latestSet.suggestedWeight ?? plannedExercise.suggestedWeight
        let actualWeight = latestSet.actualWeight ?? latestSet.weight
        let repsChanged = plannedReps != actualReps
        let weightChanged = abs((plannedWeight ?? 0) - (actualWeight ?? 0)) >= 0.5
        guard repsChanged || weightChanged else { return nil }

        var planned = "\(plannedReps) reps"
        var actual = "\(actualReps) reps"
        if let plannedWeight {
            planned += " @ \(weightUnit.format(pounds: plannedWeight))"
        }
        if let actualWeight {
            actual += " @ \(weightUnit.format(pounds: actualWeight))"
        }
        return "Planned \(planned) -> Actual \(actual)"
    }

    private var prescriptionText: String {
        var parts = ["Suggested \(plannedExercise.targetSets)x\(plannedExercise.targetReps)"]
        if let weight = plannedExercise.suggestedWeight {
            parts.append(weightUnit.format(pounds: weight))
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

    private func splitActionButton(title: String, systemName: String, accent: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: systemName)
                .font(.caption2.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.68)
                .frame(maxWidth: .infinity)
                .frame(height: 32)
                .background(accent.opacity(0.17), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

private struct LoggedActualSetRow: View {
    let index: Int
    let loggedSet: LoggedSet
    let weightUnit: WorkoutWeightUnit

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
            parts.append(weightUnit.format(pounds: weight))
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

enum WorkoutWeightUnit: String, CaseIterable, Identifiable {
    case pounds = "lb"
    case kilograms = "kg"

    var id: String { rawValue }
    var title: String { rawValue }

    func displayValue(fromPounds pounds: Double?) -> Double? {
        guard let pounds else { return nil }
        switch self {
        case .pounds:
            return pounds
        case .kilograms:
            return pounds / 2.2046226218
        }
    }

    func pounds(fromDisplayValue value: Double?) -> Double? {
        guard let value else { return nil }
        switch self {
        case .pounds:
            return value
        case .kilograms:
            return value * 2.2046226218
        }
    }

    func format(pounds: Double) -> String {
        switch self {
        case .pounds:
            return "\(Int(pounds.rounded())) lb"
        case .kilograms:
            let kilograms = displayValue(fromPounds: pounds) ?? 0
            return "\(kilograms.formatted(.number.precision(.fractionLength(0...1)))) kg"
        }
    }
}

private struct CompactStepperControl: View {
    let title: String
    @Binding var value: Int
    let range: ClosedRange<Int>
    var step: Int = 1
    var suffix: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.caption2.weight(.bold))
                .foregroundStyle(AuroraTheme.tertiaryText)

            HStack(spacing: 4) {
                Button {
                    value = max(range.lowerBound, value - step)
                } label: {
                    Image(systemName: "minus")
                        .frame(width: 20, height: 22)
                }
                .buttonStyle(.plain)

                Text("\(value)\(suffix)")
                    .font(.caption.weight(.black))
                    .monospacedDigit()
                    .foregroundStyle(AuroraTheme.primaryText)
                    .frame(minWidth: 22)

                Button {
                    value = min(range.upperBound, value + step)
                } label: {
                    Image(systemName: "plus")
                        .frame(width: 20, height: 22)
                }
                .buttonStyle(.plain)
            }
            .foregroundStyle(AuroraTheme.primaryText)
        }
        .padding(7)
        .frame(maxWidth: .infinity)
        .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

private struct WeightField: View {
    @Binding var weightInPounds: Double?
    let unit: WorkoutWeightUnit
    let onUnitChanged: (WorkoutWeightUnit) -> Void
    @State private var displayWeight: Double?

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text("Load")
                .font(.caption2.weight(.bold))
                .foregroundStyle(AuroraTheme.tertiaryText)

            HStack(spacing: 4) {
                Button {
                    adjustDisplayWeight(by: -increment)
                } label: {
                    Image(systemName: "minus")
                        .frame(width: 20, height: 22)
                }
                .buttonStyle(.plain)

                TextField("0", value: $displayWeight, format: .number.precision(.fractionLength(0...1)))
                    .keyboardType(.decimalPad)
                    .font(.caption.weight(.black))
                    .monospacedDigit()
                    .multilineTextAlignment(.center)
                    .foregroundStyle(AuroraTheme.primaryText)
                    .frame(minWidth: 34, maxWidth: 48)
                    .onChange(of: displayWeight) { _, newValue in
                        weightInPounds = unit.pounds(fromDisplayValue: newValue)
                    }

                Button {
                    toggleUnit()
                } label: {
                    Text(unit.title)
                        .font(.caption2.weight(.black))
                        .foregroundStyle(AuroraTheme.obsidian)
                        .frame(width: 26, height: 22)
                        .background(AuroraTheme.primaryText, in: Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Switch weight unit")

                Button {
                    adjustDisplayWeight(by: increment)
                } label: {
                    Image(systemName: "plus")
                        .frame(width: 20, height: 22)
                }
                .buttonStyle(.plain)
            }
            .foregroundStyle(AuroraTheme.primaryText)
        }
        .padding(7)
        .frame(maxWidth: .infinity)
        .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .onAppear {
            displayWeight = unit.displayValue(fromPounds: weightInPounds)
        }
        .onChange(of: unit) { oldUnit, newUnit in
            let pounds = oldUnit.pounds(fromDisplayValue: displayWeight)
            weightInPounds = pounds
            displayWeight = newUnit.displayValue(fromPounds: pounds)
        }
        .onChange(of: weightInPounds) { _, newValue in
            displayWeight = unit.displayValue(fromPounds: newValue)
        }
    }

    private var increment: Double {
        unit == .pounds ? 5 : 2.5
    }

    private func adjustDisplayWeight(by delta: Double) {
        let current = displayWeight ?? 0
        displayWeight = max(0, current + delta)
        weightInPounds = unit.pounds(fromDisplayValue: displayWeight)
    }

    private func toggleUnit() {
        let newUnit: WorkoutWeightUnit = unit == .pounds ? .kilograms : .pounds
        onUnitChanged(newUnit)
    }
}

private struct CockpitMiniButtonStyle: ButtonStyle {
    let accent: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(AuroraTheme.primaryText)
            .frame(height: 36)
            .background(accent, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .opacity(configuration.isPressed ? 0.76 : 1)
    }
}

private extension PlannedExercise {
    func replacementExercise() -> Exercise {
        let replacementName = exercise.substitutions.first ?? "\(exercise.name) Variant"
        return Exercise(
            name: replacementName,
            category: exercise.category,
            primaryMuscles: exercise.primaryMuscles,
            equipment: exercise.equipment,
            difficulty: exercise.difficulty,
            movementPattern: exercise.movementPattern,
            cues: exercise.cues,
            substitutions: exercise.substitutions
        )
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

private struct AppleMusicWorkoutControlRow: View {
    @ObservedObject var service: AppleMusicPlaybackService

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "music.note")
                .font(.headline.weight(.black))
                .foregroundStyle(AuroraTheme.magenta)
                .frame(width: 42, height: 42)
                .background(AuroraTheme.magenta.opacity(0.16), in: Circle())

            VStack(alignment: .leading, spacing: 3) {
                Text(service.isAuthorized ? service.snapshot.title : "Apple Music")
                    .font(.subheadline.weight(.black))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)

                Text(service.isAuthorized ? service.snapshot.artist : "Connect playback controls")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AuroraTheme.secondaryText)
                    .lineLimit(1)
            }

            Spacer(minLength: 0)

            if service.isAuthorized {
                appleMusicButton(systemName: "backward.fill", label: "Previous") {
                    service.previousTrack()
                }

                appleMusicButton(
                    systemName: service.snapshot.isPlaying ? "pause.fill" : "play.fill",
                    label: service.snapshot.isPlaying ? "Pause" : "Play"
                ) {
                    service.togglePlayback()
                }
                .background(AuroraTheme.alabaster.opacity(0.10), in: Circle())

                appleMusicButton(systemName: "forward.fill", label: "Next") {
                    service.nextTrack()
                }
            } else {
                Button {
                    service.requestAccess()
                } label: {
                    Text("Connect")
                        .font(.caption.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                        .padding(.horizontal, 14)
                        .frame(height: 38)
                        .background(AuroraTheme.violet.opacity(0.22), in: Capsule())
                        .overlay {
                            Capsule()
                                .stroke(AuroraTheme.violet.opacity(0.34), lineWidth: 1)
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(12)
        .background(AuroraTheme.alabaster.opacity(0.08), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(AuroraTheme.alabaster.opacity(0.10), lineWidth: 1)
        }
        .onAppear {
            service.refresh()
        }
    }

    private func appleMusicButton(systemName: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.caption.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)
                .frame(width: 34, height: 34)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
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
