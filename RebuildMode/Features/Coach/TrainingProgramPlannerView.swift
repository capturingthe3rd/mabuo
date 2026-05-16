import SwiftUI

private enum TrainingLaunchMode {
    case aiDesigned
    case personalWorkout
}

struct TrainingProgramPlannerView: View {
    enum PlannerSection: String, CaseIterable {
        case preTraining = "Pre-Training Input"
    }

    let summary: TrainingProgramSummary
    let workout: WorkoutSession
    let weekTiles: [TrainingDayTile]
    let reasoning: String
    let profile: RebuildProfile
    let coachService: CoachService
    @Binding var adjustmentNote: String
    var onApplyAdjustment: () -> Void
    var onSaveCustomWorkout: (String, [CustomWorkoutExerciseDraft]) -> Void
    var onStartWorkout: () -> Void
    var onAopEvent: (AopOverlayEvent) -> Void
    var onAopAnchorVisibilityChanged: (Bool) -> Void
    var onExpandedSectionChanged: (String?) -> Void = { _ in }

    @State private var isShowingTrainingModeSelector = false
    @State private var isShowingPreTrainingBubble = false
    @State private var isShowingCustomWorkoutBuilder = false
    @State private var selectedLaunchMode: TrainingLaunchMode?
    @State private var pendingCustomWorkoutTitle: String?
    @State private var pendingCustomWorkoutDrafts: [CustomWorkoutExerciseDraft] = []
    @State private var hasPreparedWorkout = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 12) {
                RebuildWeekMapView(
                    tiles: weekTiles,
                    presentationStyle: .embedded,
                    focusCue: focusCue,
                    focusStats: weekMapFocusStats,
                    phaseTitle: summary.weekText,
                    phaseSubtitle: "Progression target and guardrail",
                    phaseDetail: phaseDetail,
                    protocolTitle: summary.todayProtocol,
                    protocolSubtitle: "Today’s training logic",
                    protocolDetail: reasoning,
                    onExpandedChanged: { isExpanded in
                        onExpandedSectionChanged(isExpanded ? "week-map-calendar" : nil)
                    },
                    onDetailBubbleChanged: { bubbleID in
                        onExpandedSectionChanged(bubbleID.map { "week-map-\($0)" })
                    }
                )
                .id("week-map-calendar")

                plannerActionBar
                    .id("planner-action-bar")

                if hasPreparedWorkout {
                    WorkoutCardView(
                        workout: workout,
                        coachService: coachService,
                        profile: profile,
                        onAopEvent: onAopEvent,
                        onStartWorkout: onStartWorkout
                    )
                    .id(workout.id)
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .scale(scale: 0.985, anchor: .top)),
                        removal: .opacity
                    ))
                }
            }

            if isShowingTrainingModeSelector {
                TrainingModePopupBubble(
                    onSelectAIDesigned: selectAIDesignedWorkout,
                    onSelectPersonalWorkout: selectPersonalWorkout,
                    onClose: closeTrainingModeSelector
                )
                .zIndex(5)
            }

            if isShowingPreTrainingBubble {
                PreTrainingPopupBubble(
                    note: $adjustmentNote,
                    onSave: handlePreTrainingSave,
                    onClose: closePreTrainingBubble
                )
                .zIndex(6)
            }

            if isShowingCustomWorkoutBuilder {
                CustomWorkoutPopupBubble(
                    onSave: { title, drafts in
                        continueFromCustomWorkoutBuilder(title: title, drafts: drafts)
                    },
                    onClose: closeCustomWorkoutBuilder
                )
                .zIndex(7)
            }
        }
        .animation(reduceMotion ? nil : AuroraTheme.motionStandard, value: isShowingTrainingModeSelector)
        .animation(reduceMotion ? nil : AuroraTheme.motionStandard, value: isShowingPreTrainingBubble)
        .animation(reduceMotion ? nil : AuroraTheme.motionStandard, value: isShowingCustomWorkoutBuilder)
        .animation(reduceMotion ? nil : AuroraTheme.motionStandard, value: hasPreparedWorkout)
    }

    private var plannerActionBar: some View {
        plannerButton(
            title: "Start",
            value: "Session",
            symbolName: "sparkles",
            isActive: isShowingTrainingModeSelector || isShowingPreTrainingBubble || isShowingCustomWorkoutBuilder,
            accent: AuroraTheme.cyan
        ) {
            isShowingTrainingModeSelector = true
        }
    }

    private var focusCue: String {
        guard let firstExercise = workout.plannedExercises.first else {
            return "Keep the session simple: move clean, log honestly, and leave one rep in reserve."
        }
        return firstExercise.coachNote
    }

    private var weekMapFocusStats: [RebuildWeekMapFocusStat] {
        [
            RebuildWeekMapFocusStat(title: "RPE", value: "\(workout.plannedExercises.map(\.targetRPE).max() ?? 7)", accent: AuroraTheme.gold),
            RebuildWeekMapFocusStat(title: "Mode", value: summary.todayProtocol, accent: AuroraTheme.trainingAccent),
            RebuildWeekMapFocusStat(title: "Sets", value: "\(workout.targetSetTotal)", accent: AuroraTheme.mint)
        ]
    }

    private var phaseDetail: String {
        "Week \(summary.currentWeek) of \(summary.totalWeeks): keep the floor clean, progress only when reps stay controlled, and treat pain or form collapse as the stop signal."
    }

    private func plannerButton(
        title: String,
        value: String,
        symbolName: String,
        isActive: Bool,
        accent: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: symbolName)
                    .font(.subheadline.weight(.black))
                    .foregroundStyle(isActive ? AuroraTheme.onyx : accent)
                    .frame(width: 34, height: 34)
                    .background(isActive ? accent : accent.opacity(0.14), in: Circle())

                VStack(alignment: .leading, spacing: 3) {
                    Text("\(title) \(value)")
                        .font(.subheadline.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)

                    Text("Choose today’s build path")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AuroraTheme.secondaryText)
                        .lineLimit(1)
                }

                Spacer(minLength: 0)

                Text(isActive ? "Open" : "Start")
                    .font(.caption.weight(.black))
                    .foregroundStyle(isActive ? AuroraTheme.onyx : accent)
                    .padding(.horizontal, 12)
                    .frame(height: 30)
                    .background(isActive ? accent : accent.opacity(0.12), in: Capsule())
                    .overlay {
                        Capsule()
                            .stroke(accent.opacity(isActive ? 0.0 : 0.26), lineWidth: 1)
                    }
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)

                Image(systemName: "arrow.up.right")
                    .font(.caption.weight(.black))
                    .foregroundStyle(isActive ? accent : AuroraTheme.tertiaryText)
                    .frame(width: 26, height: 26)
                    .background(AuroraTheme.alabaster.opacity(0.07), in: Circle())
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(isActive ? accent.opacity(0.14) : AuroraTheme.alabaster.opacity(0.075), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(isActive ? accent.opacity(0.42) : AuroraTheme.alabaster.opacity(0.10), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
        .animation(AuroraTheme.motionQuick, value: isActive)
    }

    private func closePreTrainingBubble() {
        isShowingPreTrainingBubble = false
    }

    private func closeCustomWorkoutBuilder() {
        isShowingCustomWorkoutBuilder = false
    }

    private func closeTrainingModeSelector() {
        isShowingTrainingModeSelector = false
    }

    private func selectAIDesignedWorkout() {
        selectedLaunchMode = .aiDesigned
        hasPreparedWorkout = false
        pendingCustomWorkoutTitle = nil
        pendingCustomWorkoutDrafts = []
        isShowingTrainingModeSelector = false
        isShowingCustomWorkoutBuilder = false
        isShowingPreTrainingBubble = true
    }

    private func selectPersonalWorkout() {
        selectedLaunchMode = .personalWorkout
        hasPreparedWorkout = false
        isShowingTrainingModeSelector = false
        isShowingPreTrainingBubble = false
        isShowingCustomWorkoutBuilder = true
    }

    private func continueFromCustomWorkoutBuilder(title: String, drafts: [CustomWorkoutExerciseDraft]) {
        pendingCustomWorkoutTitle = title
        pendingCustomWorkoutDrafts = drafts
        isShowingCustomWorkoutBuilder = false
        isShowingPreTrainingBubble = true
    }

    private func handlePreTrainingSave() {
        if selectedLaunchMode == .personalWorkout,
           let pendingCustomWorkoutTitle,
           pendingCustomWorkoutDrafts.isEmpty == false {
            onSaveCustomWorkout(pendingCustomWorkoutTitle, pendingCustomWorkoutDrafts)
            self.pendingCustomWorkoutTitle = nil
            pendingCustomWorkoutDrafts = []
        } else {
            onApplyAdjustment()
        }
        selectedLaunchMode = nil
        isShowingPreTrainingBubble = false
        hasPreparedWorkout = true
    }
}

extension TrainingProgramPlannerView.PlannerSection: Identifiable {
    var id: String { rawValue }

    var scrollID: String {
        "planner-\(rawValue)"
    }
}

struct PreTrainingInputCard: View {
    enum PresentationStyle {
        case card
        case embedded
    }

    struct Question {
        let title: String
        let prompt: String
        let options: [String]
        let accent: Color
    }

    @Binding var note: String
    let onSave: () -> Void
    var onFinished: () -> Void = {}
    var presentationStyle: PresentationStyle = .card
    @State private var currentStep = 0
    @State private var energy = "Steady"
    @State private var soreness = "Manageable"
    @State private var time = "45 min"
    @State private var equipment = "Full gym"
    @State private var guardrail = "No pain"
    @State private var intent = "Build"
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        content
            .applyPreTrainingInputPresentation(presentationStyle)
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "wand.and.stars")
                    .font(.caption.weight(.black))
                    .foregroundStyle(AuroraTheme.violet)
                    .frame(width: 30, height: 30)
                    .background(AuroraTheme.violet.opacity(0.14), in: Circle())

                VStack(alignment: .leading, spacing: 3) {
                    Text("Pre-training scan")
                        .font(.headline.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                    Text("One quick signal at a time. Tap through and Mabuo calibrates the day.")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AuroraTheme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            stepProgress

            PreTrainingStepBubble(
                question: questions[currentStep],
                selection: selectionBinding(for: currentStep),
                stepText: "\(currentStep + 1)/\(questions.count)",
                canGoBack: currentStep > 0,
                canGoNext: currentStep < questions.count - 1,
                onBack: previousStep,
                onOptionSelected: { _ in advanceAfterSelection() },
                onNext: nextStep
            )
            .id(currentStep)
            .transition(AnyTransition.asymmetric(
                insertion: AnyTransition.opacity.combined(with: .scale(scale: 0.985, anchor: .top)),
                removal: AnyTransition.opacity.combined(with: .scale(scale: 0.99, anchor: .top))
            ))

            Text(adjustmentSummary)
                .font(.caption.weight(.semibold))
                .foregroundStyle(AuroraTheme.secondaryText)
                .padding(11)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AuroraTheme.alabaster.opacity(0.07), in: RoundedRectangle(cornerRadius: 15, style: .continuous))

            Button {
                note = adjustmentSummary
                onSave()
                onFinished()
            } label: {
                Label("Calibrate today", systemImage: "sparkles")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background(AuroraTheme.violet.opacity(0.24), in: RoundedRectangle(cornerRadius: 15, style: .continuous))
            }
            .buttonStyle(.plain)
            .opacity(currentStep == questions.count - 1 ? 1 : 0.62)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .animation(reduceMotion ? nil : AuroraTheme.motionQuick, value: currentStep)
    }

    private var adjustmentSummary: String {
        "Pre-training input: energy \(energy.lowercased()), soreness \(soreness.lowercased()), time \(time), equipment \(equipment.lowercased()), guardrail \(guardrail.lowercased()), intent \(intent.lowercased())."
    }

    private var questions: [Question] {
        [
            Question(title: "Energy", prompt: "How much charge do you have right now?", options: ["Low", "Steady", "High"], accent: AuroraTheme.cyan),
            Question(title: "Soreness", prompt: "What does your body feel like before warmup?", options: ["Fresh", "Manageable", "Heavy"], accent: AuroraTheme.gold),
            Question(title: "Time", prompt: "How much real training time do you have?", options: ["25 min", "45 min", "60 min"], accent: AuroraTheme.mint),
            Question(title: "Equipment", prompt: "What setup are you training with today?", options: ["Home", "Full gym", "Limited"], accent: AuroraTheme.trainingAccent),
            Question(title: "Guardrail", prompt: "Any signal Mabuo should protect today?", options: ["No pain", "Tender", "Protect"], accent: AuroraTheme.magenta),
            Question(title: "Intent", prompt: "What should today’s workout optimize for?", options: ["Build", "Maintain", "Deload"], accent: AuroraTheme.violet)
        ]
    }

    private var stepProgress: some View {
        HStack(spacing: 5) {
            ForEach(questions.indices, id: \.self) { index in
                Capsule()
                    .fill(index <= currentStep ? questions[currentStep].accent : AuroraTheme.alabaster.opacity(0.12))
                    .frame(height: 5)
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private func selectionBinding(for step: Int) -> Binding<String> {
        switch step {
        case 0:
            return $energy
        case 1:
            return $soreness
        case 2:
            return $time
        case 3:
            return $equipment
        case 4:
            return $guardrail
        default:
            return $intent
        }
    }

    private func advanceAfterSelection() {
        guard currentStep < questions.count - 1 else { return }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(140))
            nextStep()
        }
    }

    private func nextStep() {
        currentStep = min(currentStep + 1, questions.count - 1)
    }

    private func previousStep() {
        currentStep = max(currentStep - 1, 0)
    }
}

private struct PreTrainingPopupBubble: View {
    @Binding var note: String
    let onSave: () -> Void
    let onClose: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Pre-Training Input")
                    .font(.caption.weight(.black))
                    .textCase(.uppercase)
                    .foregroundStyle(AuroraTheme.tertiaryText)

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
            .padding(.horizontal, 14)
            .padding(.top, 14)

            PreTrainingInputCard(
                note: $note,
                onSave: onSave,
                onFinished: onClose,
                presentationStyle: .embedded
            )
            .padding(14)
        }
        .background(AuroraTheme.obsidian.opacity(0.96), in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(AuroraTheme.violet.opacity(0.34), lineWidth: 1)
        }
        .shadow(color: AuroraTheme.violet.opacity(0.18), radius: 18, y: 10)
        .padding(.horizontal, 4)
        .padding(.top, 74)
        .transition(.asymmetric(
            insertion: .opacity.combined(with: .scale(scale: 0.975, anchor: .top)),
            removal: .opacity.combined(with: .scale(scale: 0.985, anchor: .top))
        ))
    }
}

private struct TrainingModePopupBubble: View {
    let onSelectAIDesigned: () -> Void
    let onSelectPersonalWorkout: () -> Void
    let onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                PACOrbView(state: .online, size: 38)

                VStack(alignment: .leading, spacing: 3) {
                    Text("Choose Today’s Session")
                        .font(.headline.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                    Text("PAC will calibrate the session after you choose the path.")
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

            VStack(spacing: 10) {
                trainingModeButton(
                    title: "AI Designed Workout",
                    detail: "Use Mabuo’s planned session for today.",
                    symbolName: "sparkles",
                    accent: AuroraTheme.violet,
                    action: onSelectAIDesigned
                )

                trainingModeButton(
                    title: "Design Personal Workout",
                    detail: "Build your own session, then PAC runs it.",
                    symbolName: "square.and.pencil",
                    accent: AuroraTheme.cyan,
                    action: onSelectPersonalWorkout
                )
            }
        }
        .padding(16)
        .background(AuroraTheme.obsidian.opacity(0.97), in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(AuroraTheme.cyan.opacity(0.34), lineWidth: 1)
        }
        .shadow(color: AuroraTheme.cyan.opacity(0.18), radius: 20, y: 12)
        .padding(.horizontal, 4)
        .padding(.top, 74)
        .transition(.asymmetric(
            insertion: .opacity.combined(with: .scale(scale: 0.975, anchor: .top)),
            removal: .opacity.combined(with: .scale(scale: 0.985, anchor: .top))
        ))
    }

    private func trainingModeButton(
        title: String,
        detail: String,
        symbolName: String,
        accent: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: symbolName)
                    .font(.subheadline.weight(.black))
                    .foregroundStyle(accent)
                    .frame(width: 36, height: 36)
                    .background(accent.opacity(0.14), in: Circle())

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.subheadline.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                    Text(detail)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AuroraTheme.secondaryText)
                        .lineLimit(2)
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.black))
                    .foregroundStyle(accent)
            }
            .padding(12)
            .background(accent.opacity(0.10), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(accent.opacity(0.25), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
    }
}

private struct PreTrainingStepBubble: View {
    let question: PreTrainingInputCard.Question
    @Binding var selection: String
    let stepText: String
    let canGoBack: Bool
    let canGoNext: Bool
    let onBack: () -> Void
    let onOptionSelected: (String) -> Void
    let onNext: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 10) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(question.title)
                        .font(.caption.weight(.black))
                        .foregroundStyle(question.accent)
                        .textCase(.uppercase)

                    Text(question.prompt)
                        .font(.subheadline.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 0)

                Text(stepText)
                    .font(.caption.weight(.black))
                    .foregroundStyle(AuroraTheme.onyx)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(question.accent, in: Capsule())
            }

            VStack(spacing: 8) {
                ForEach(question.options, id: \.self) { option in
                    Button {
                        selection = option
                        onOptionSelected(option)
                    } label: {
                        HStack {
                            Text(option)
                                .font(.subheadline.weight(.black))

                            Spacer(minLength: 0)

                            if selection == option {
                                Image(systemName: "checkmark")
                                    .font(.caption.weight(.black))
                            }
                        }
                        .foregroundStyle(selection == option ? AuroraTheme.onyx : AuroraTheme.primaryText)
                        .padding(.horizontal, 12)
                        .frame(height: 42)
                        .background(selection == option ? question.accent : AuroraTheme.alabaster.opacity(0.075), in: RoundedRectangle(cornerRadius: 15, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 15, style: .continuous)
                                .stroke(selection == option ? question.accent.opacity(0.42) : AuroraTheme.alabaster.opacity(0.10), lineWidth: 1)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }

            HStack(spacing: 8) {
                Button(action: onBack) {
                    Label("Back", systemImage: "chevron.left")
                        .font(.caption.weight(.black))
                        .frame(maxWidth: .infinity)
                        .frame(height: 36)
                }
                .buttonStyle(.plain)
                .foregroundStyle(AuroraTheme.secondaryText)
                .background(AuroraTheme.alabaster.opacity(0.07), in: Capsule())
                .opacity(canGoBack ? 1 : 0.34)
                .disabled(!canGoBack)

                Button(action: onNext) {
                    Label(canGoNext ? "Next" : "Ready", systemImage: canGoNext ? "chevron.right" : "checkmark")
                        .font(.caption.weight(.black))
                        .frame(maxWidth: .infinity)
                        .frame(height: 36)
                }
                .buttonStyle(.plain)
                .foregroundStyle(AuroraTheme.onyx)
                .background(question.accent, in: Capsule())
                .opacity(canGoNext ? 1 : 0.72)
                .disabled(!canGoNext)
            }
        }
        .padding(13)
        .background(question.accent.opacity(0.10), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(question.accent.opacity(0.24), lineWidth: 1)
        }
    }
}

private struct CoachReasoningCard: View {
    enum PresentationStyle {
        case card
        case embedded
    }

    let reasoning: String
    var presentationStyle: PresentationStyle = .card

    var body: some View {
        content
            .applyCoachReasoningPresentation(presentationStyle)
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Coach Reasoning", systemImage: "brain.head.profile")
                .font(.headline)
                .foregroundStyle(AuroraTheme.primaryText)

            Text(reasoning)
                .font(.subheadline)
                .foregroundStyle(AuroraTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct CustomWorkoutPopupBubble: View {
    let onSave: (String, [CustomWorkoutExerciseDraft]) -> Void
    let onClose: () -> Void

    @State private var title = "Custom Workout"
    @State private var drafts: [CustomWorkoutExerciseDraft] = [
        CustomWorkoutExerciseDraft(name: "Back Squat", sets: 3, reps: 5, weight: 135, targetRPE: 7, restSeconds: 120),
        CustomWorkoutExerciseDraft(name: "Bench Press", sets: 3, reps: 8, weight: 95, targetRPE: 7, restSeconds: 90),
        CustomWorkoutExerciseDraft(name: "Incline Walk", sets: 1, reps: 20, weight: nil, targetRPE: 6, restSeconds: 30)
    ]

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "square.and.pencil")
                    .font(.caption.weight(.black))
                    .foregroundStyle(AuroraTheme.cyan)
                    .frame(width: 32, height: 32)
                    .background(AuroraTheme.cyan.opacity(0.14), in: Circle())

                VStack(alignment: .leading, spacing: 3) {
                    Text("Custom Workout")
                        .font(.headline.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                    Text("Build today’s session, then PAC runs it like any other workout.")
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
            .padding(.horizontal, 14)
            .padding(.top, 14)

            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    TextField("Workout name", text: $title)
                        .font(.headline.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                        .padding(12)
                        .background(AuroraTheme.alabaster.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                    VStack(spacing: 10) {
                        ForEach($drafts) { $draft in
                            CustomWorkoutExerciseDraftRow(
                                draft: $draft,
                                canRemove: drafts.count > 1,
                                onRemove: {
                                    removeDraft(draft.id)
                                }
                            )
                        }
                    }

                    HStack(spacing: 10) {
                        Button {
                            addDraft()
                        } label: {
                            Label("Add Move", systemImage: "plus.circle.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(CustomWorkoutActionButtonStyle(accent: AuroraTheme.cyan.opacity(0.18)))

                        Button {
                            onSave(title, validDrafts)
                        } label: {
                            Label("Start", systemImage: "play.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(CustomWorkoutActionButtonStyle(accent: AuroraTheme.mint.opacity(0.24)))
                        .disabled(validDrafts.isEmpty)
                        .opacity(validDrafts.isEmpty ? 0.55 : 1)
                    }
                    .font(.caption.weight(.black))
                }
                .padding(14)
            }
            .frame(maxHeight: 560)
            .scrollIndicators(.hidden)
        }
        .background(AuroraTheme.obsidian.opacity(0.97), in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(AuroraTheme.cyan.opacity(0.36), lineWidth: 1)
        }
        .shadow(color: AuroraTheme.cyan.opacity(0.18), radius: 20, y: 12)
        .padding(.horizontal, 4)
        .padding(.top, 74)
        .transition(.asymmetric(
            insertion: .opacity.combined(with: .scale(scale: 0.975, anchor: .top)),
            removal: .opacity.combined(with: .scale(scale: 0.985, anchor: .top))
        ))
    }

    private var validDrafts: [CustomWorkoutExerciseDraft] {
        drafts.filter { $0.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false }
    }

    private func addDraft() {
        drafts.append(CustomWorkoutExerciseDraft(name: "New Movement"))
    }

    private func removeDraft(_ id: UUID) {
        guard drafts.count > 1 else { return }
        drafts.removeAll { $0.id == id }
    }
}

private struct CustomWorkoutExerciseDraftRow: View {
    @Binding var draft: CustomWorkoutExerciseDraft
    let canRemove: Bool
    let onRemove: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                TextField("Movement", text: $draft.name)
                    .font(.subheadline.weight(.black))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .lineLimit(1)

                if canRemove {
                    Button(action: onRemove) {
                        Image(systemName: "minus.circle.fill")
                            .font(.subheadline.weight(.black))
                            .foregroundStyle(AuroraTheme.magenta.opacity(0.85))
                            .frame(width: 28, height: 28)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Remove movement")
                }
            }

            LazyVGrid(columns: columns, spacing: 8) {
                draftStepper(title: "Sets", value: $draft.sets, range: 1...12)
                draftStepper(title: "Reps", value: $draft.reps, range: 1...50)
                draftStepper(title: "RPE", value: $draft.targetRPE, range: 1...10)
                draftStepper(title: "Rest", value: $draft.restSeconds, range: 0...300, step: 15, suffix: "s")

                HStack(spacing: 8) {
                    Text("Load")
                        .font(.caption2.weight(.black))
                        .foregroundStyle(AuroraTheme.tertiaryText)
                    TextField("Optional", value: $draft.weight, format: .number.precision(.fractionLength(0...1)))
                        .keyboardType(.decimalPad)
                        .font(.caption.weight(.black))
                        .monospacedDigit()
                        .multilineTextAlignment(.trailing)
                        .foregroundStyle(AuroraTheme.primaryText)
                }
                .padding(9)
                .background(AuroraTheme.alabaster.opacity(0.07), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .gridCellColumns(2)
            }
        }
        .padding(12)
        .background(AuroraTheme.graphite.opacity(0.46), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(AuroraTheme.alabaster.opacity(0.12), lineWidth: 1)
        }
    }

    private var columns: [GridItem] {
        [
            GridItem(.flexible(), spacing: 8),
            GridItem(.flexible(), spacing: 8)
        ]
    }

    private func draftStepper(
        title: String,
        value: Binding<Int>,
        range: ClosedRange<Int>,
        step: Int = 1,
        suffix: String = ""
    ) -> some View {
        HStack(spacing: 7) {
            Text(title)
                .font(.caption2.weight(.black))
                .foregroundStyle(AuroraTheme.tertiaryText)

            Spacer(minLength: 0)

            Button {
                value.wrappedValue = max(range.lowerBound, value.wrappedValue - step)
            } label: {
                Image(systemName: "minus")
                    .frame(width: 18, height: 20)
            }
            .buttonStyle(.plain)

            Text("\(value.wrappedValue)\(suffix)")
                .font(.caption.weight(.black))
                .monospacedDigit()
                .foregroundStyle(AuroraTheme.primaryText)
                .frame(minWidth: 24)

            Button {
                value.wrappedValue = min(range.upperBound, value.wrappedValue + step)
            } label: {
                Image(systemName: "plus")
                    .frame(width: 18, height: 20)
            }
            .buttonStyle(.plain)
        }
        .foregroundStyle(AuroraTheme.primaryText)
        .padding(9)
        .background(AuroraTheme.alabaster.opacity(0.07), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

private struct CustomWorkoutActionButtonStyle: ButtonStyle {
    let accent: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(AuroraTheme.primaryText)
            .frame(height: 42)
            .background(accent, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .opacity(configuration.isPressed ? 0.76 : 1)
    }
}

private extension View {
    @ViewBuilder
    func applyPreTrainingInputPresentation(_ style: PreTrainingInputCard.PresentationStyle) -> some View {
        switch style {
        case .card:
            self.auroraGlassCard(cornerRadius: 24, opacity: 0.11)
        case .embedded:
            self
        }
    }

    @ViewBuilder
    func applyCoachReasoningPresentation(_ style: CoachReasoningCard.PresentationStyle) -> some View {
        switch style {
        case .card:
            self.auroraGlassCard(cornerRadius: 24, opacity: 0.11)
        case .embedded:
            self
        }
    }
}

#Preview {
    let program = SampleData.makeTrainingProgram()
    let workout = CoachService().buildWorkout(from: program, date: .now, adjustment: nil)
    let summary = CoachService().trainingProgramSummary(program: program, date: .now, workouts: [workout])

    TrainingProgramPlannerView(
        summary: summary,
        workout: workout,
        weekTiles: CoachService().weekMap(program: program, date: .now, workouts: [workout], meals: []),
        reasoning: CoachService().coachReasoning(for: workout, profile: SampleData.makeProfile(), adjustment: nil),
        profile: SampleData.makeProfile(),
        coachService: CoachService(),
        adjustmentNote: .constant(""),
        onApplyAdjustment: {},
        onSaveCustomWorkout: { _, _ in },
        onStartWorkout: {},
        onAopEvent: { _ in },
        onAopAnchorVisibilityChanged: { _ in }
    )
    .padding()
    .background(AuroraPageBackground())
}
