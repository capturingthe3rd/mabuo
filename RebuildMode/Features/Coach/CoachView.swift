import SwiftUI
import SwiftData

struct CoachView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var profile: RebuildProfile?
    @State private var brief: CoachBrief?
    @State private var workout: WorkoutSession?
    @State private var program: TrainingProgram?
    @State private var adjustment: DailyTrainingAdjustment?
    @State private var adjustmentNote = ""
    @State private var isShowingCockpit = false
    var onAopEvent: (AopOverlayEvent) -> Void = { _ in }
    var onAopAnchorVisibilityChanged: (Bool) -> Void = { _ in }
    var onFocusedModeChanged: (Bool) -> Void = { _ in }
    private let coachService = CoachService()

    var body: some View {
        NavigationStack {
            ZStack {
                AuroraPageBackground()

                ScrollViewReader { scrollProxy in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 18) {
                            if let program, let workout {
                                TrainingProgramPlannerView(
                                    summary: coachService.trainingProgramSummary(program: program, date: .now, workouts: [workout]),
                                    workout: workout,
                                    weekTiles: coachService.weekMap(program: program, date: .now, workouts: [workout], meals: []),
                                    reasoning: coachService.coachReasoning(for: workout, profile: activeProfile, adjustment: adjustment),
                                    profile: activeProfile,
                                    coachService: coachService,
                                    adjustmentNote: $adjustmentNote,
                                    onApplyAdjustment: saveAdjustment,
                                    onSaveCustomWorkout: saveCustomWorkout,
                                    onStartWorkout: {
                                        withAnimation(coachModeAnimation) {
                                            isShowingCockpit = true
                                        }
                                    },
                                    onAopEvent: onAopEvent,
                                    onAopAnchorVisibilityChanged: onAopAnchorVisibilityChanged,
                                    onExpandedSectionChanged: { scrollID in
                                        guard let scrollID else { return }
                                        Task { @MainActor in
                                            try? await Task.sleep(for: .milliseconds(120))
                                            withAnimation(.smooth(duration: 0.36, extraBounce: 0.02)) {
                                                scrollProxy.scrollTo(scrollID, anchor: .top)
                                            }
                                        }
                                    }
                                )
                            } else {
                                CoachBriefLoadingCard()
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 8)
                        .padding(.bottom, 34)
                    }
                    .opacity(isShowingCockpit ? 0 : 1)
                    .allowsHitTesting(!isShowingCockpit)
                }

                if isShowingCockpit, let workout {
                    TrainingCockpitView(
                        workout: workout,
                        coachService: coachService,
                        profile: activeProfile,
                        onAopEvent: onAopEvent,
                        onAopAnchorVisibilityChanged: onAopAnchorVisibilityChanged,
                        onExit: {
                            withAnimation(coachModeAnimation) {
                                isShowingCockpit = false
                            }
                        }
                    ) {
                        try? modelContext.save()
                    }
                    .transition(.opacity)
                    .zIndex(10)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .onChange(of: isShowingCockpit) { _, isPresented in
            onFocusedModeChanged(isPresented)
        }
        .onAppear {
            profile = PersistenceController.fetchOrCreateProfile(in: modelContext)
            program = PersistenceController.fetchOrCreateActiveTrainingProgram(in: modelContext)
            adjustment = PersistenceController.fetchOrCreateTodayAdjustment(in: modelContext)
            adjustmentNote = adjustment?.note ?? ""
            workout = PersistenceController.fetchOrCreateTodayWorkout(in: modelContext)
        }
        .task(id: adjustmentNote) {
            let generatedBrief = await coachService.generateTodayBrief(
                profile: activeProfile,
                recentContext: RecentContext(notes: [adjustmentNote].filter { !$0.isEmpty })
            )
            brief = generatedBrief
            onAopEvent(.coachBriefReady)
        }
    }

    private var activeProfile: RebuildProfile {
        profile ?? SampleData.makeProfile()
    }

    private var coachModeAnimation: Animation {
        .smooth(duration: 0.34, extraBounce: 0)
    }

    private func saveAdjustment() {
        let currentAdjustment = adjustment ?? PersistenceController.fetchOrCreateTodayAdjustment(in: modelContext)
        currentAdjustment.note = adjustmentNote
        currentAdjustment.updatedAt = .now
        adjustment = currentAdjustment

        let activeProgram = program ?? PersistenceController.fetchOrCreateActiveTrainingProgram(in: modelContext)
        program = activeProgram
        let adjustedWorkout = coachService.buildWorkout(
            from: activeProgram,
            date: .now,
            adjustment: adjustmentNote.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : currentAdjustment
        )
        workout?.plannedExercises = adjustedWorkout.plannedExercises
        workout?.adjustmentSummary = adjustedWorkout.adjustmentSummary
        try? modelContext.save()
        onAopEvent(.coachCommandOpened)
    }

    private func saveCustomWorkout(title: String, drafts: [CustomWorkoutExerciseDraft]) {
        let customWorkout = coachService.buildCustomWorkout(title: title, drafts: drafts)
        let activeWorkout = workout ?? PersistenceController.fetchOrCreateTodayWorkout(in: modelContext)
        activeWorkout.title = customWorkout.title
        activeWorkout.startedAt = .now
        activeWorkout.completedAt = nil
        activeWorkout.scheduledFor = .now
        activeWorkout.scheduledForDayKey = WorkoutSession.dayKey(for: .now)
        activeWorkout.sourceProgramID = nil
        activeWorkout.sourceProgramDayID = nil
        activeWorkout.adjustmentSummary = customWorkout.adjustmentSummary
        activeWorkout.plannedExercises = customWorkout.plannedExercises
        activeWorkout.loggedSets = [:]
        activeWorkout.hasAwardedWorkoutXP = false
        activeWorkout.resetSessionTimer()
        workout = activeWorkout
        try? modelContext.save()
        onAopEvent(.coachCommandOpened)
        withAnimation(coachModeAnimation) {
            isShowingCockpit = true
        }
    }
}

struct CoachAopOperatorCard: View {
    let profile: RebuildProfile
    let brief: CoachBrief?
    let onAopAnchorVisibilityChanged: (Bool) -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            PACOrbView(state: .online, size: 58)

            VStack(alignment: .leading, spacing: 8) {
                Text("PAC is quietly present")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(AuroraTheme.primaryText)
                Text("Session cues stay close: timing, set logging, and guardrails remain within reach while you train.")
                    .font(.caption)
                    .foregroundStyle(AuroraTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .auroraGlassCard(cornerRadius: 24, opacity: 0.10)
        .onAppear {
            onAopAnchorVisibilityChanged(true)
        }
        .onDisappear {
            onAopAnchorVisibilityChanged(false)
        }
    }
}

private struct CoachBriefCard: View {
    let brief: CoachBrief

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Coach brief", systemImage: "quote.bubble.fill")
                .font(.headline)
                .foregroundStyle(AuroraTheme.primaryText)

            VStack(alignment: .leading, spacing: 6) {
                Text(brief.headline)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(AuroraTheme.primaryText)
                Text(brief.message)
                    .font(.subheadline)
                    .foregroundStyle(AuroraTheme.secondaryText)
            }

            CoachBriefRow(title: "Training", text: brief.trainingFocus, symbolName: "figure.strengthtraining.traditional")
            CoachBriefRow(title: "Fuel", text: brief.nutritionFocus, symbolName: "fork.knife")
            CoachBriefRow(title: "Recovery", text: brief.recoveryFocus, symbolName: "lungs.fill")

            Text(brief.guardrail)
                .font(.caption.weight(.semibold))
                .foregroundStyle(AuroraTheme.gold)
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AuroraTheme.gold.opacity(0.10), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .auroraGlassCard(cornerRadius: 24, opacity: 0.12)
    }
}

private struct CoachBriefRow: View {
    let title: String
    let text: String
    let symbolName: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: symbolName)
                .frame(width: 22)
                .foregroundStyle(AuroraTheme.cyan)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AuroraTheme.primaryText)
                Text(text)
                    .font(.caption)
                    .foregroundStyle(AuroraTheme.secondaryText)
            }
        }
    }
}

private struct CoachBriefLoadingCard: View {
    var body: some View {
        HStack(spacing: 10) {
            ProgressView()
                .tint(AuroraTheme.cyan)
            Text("Building today's no-BS brief...")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AuroraTheme.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .auroraGlassCard(cornerRadius: 22, opacity: 0.12)
    }
}

#Preview {
    CoachView()
}
