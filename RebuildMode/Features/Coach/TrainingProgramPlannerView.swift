import SwiftUI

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
    var onStartWorkout: () -> Void
    var onAopEvent: (AopOverlayEvent) -> Void
    var onAopAnchorVisibilityChanged: (Bool) -> Void
    var onExpandedSectionChanged: (String?) -> Void = { _ in }

    @State private var isShowingPreTrainingBubble = false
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

                WorkoutCardView(
                    workout: workout,
                    coachService: coachService,
                    profile: profile,
                    onAopEvent: onAopEvent,
                    onStartWorkout: onStartWorkout
                )
            }

            if isShowingPreTrainingBubble {
                PreTrainingPopupBubble(
                    note: $adjustmentNote,
                    onSave: onApplyAdjustment,
                    onClose: closePreTrainingBubble
                )
                .zIndex(5)
            }
        }
        .animation(reduceMotion ? nil : AuroraTheme.motionStandard, value: isShowingPreTrainingBubble)
    }

    private var plannerActionBar: some View {
        HStack(spacing: 8) {
            plannerButton(
                title: "Pre-Training",
                value: "Input",
                symbolName: "wand.and.stars",
                isActive: isShowingPreTrainingBubble,
                accent: AuroraTheme.violet
            ) {
                isShowingPreTrainingBubble = true
            }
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

                    Text("Quick quiz before training")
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
        onStartWorkout: {},
        onAopEvent: { _ in },
        onAopAnchorVisibilityChanged: { _ in }
    )
    .padding()
    .background(AuroraPageBackground())
}
