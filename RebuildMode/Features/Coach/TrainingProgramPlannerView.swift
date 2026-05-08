import SwiftUI

struct TrainingProgramPlannerView: View {
    enum PlannerSection: String, CaseIterable {
        case phase = "Phase"
        case protocolPanel = "Protocol"
        case daily = "Daily"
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

    @State private var selectedSection: PlannerSection = .phase

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            MabuoVisualHeaderSurface(
                eyebrow: "Training Program",
                title: summary.phaseName,
                subtitle: "\(summary.weekText) · \(summary.guardrail)",
                accent: AuroraTheme.trainingAccent
            ) {
                Image(systemName: "figure.strengthtraining.traditional")
                    .font(.title2.weight(.black))
                    .foregroundStyle(AuroraTheme.trainingAccent)
                    .frame(width: 52, height: 52)
                    .background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            }

            plannerModule

            WorkoutCardView(
                workout: workout,
                coachService: coachService,
                profile: profile,
                onAopEvent: onAopEvent,
                onStartWorkout: onStartWorkout
            )
        }
    }

    private var plannerModule: some View {
        VStack(alignment: .leading, spacing: 16) {
            RebuildWeekMapView(tiles: weekTiles, presentationStyle: .embedded)

            plannerActionBar

            activePlannerPanel
                .id(selectedSection)
                .transition(.opacity.combined(with: .move(edge: .top)))
        }
        .auroraGlassCard(cornerRadius: 24, opacity: 0.11)
    }

    private var plannerActionBar: some View {
        HStack(spacing: 8) {
            plannerButton(
                title: "Phase",
                value: summary.weekText,
                symbolName: "map",
                isActive: selectedSection == .phase,
                accent: AuroraTheme.cyan
            ) {
                withAnimation(.smooth(duration: 0.24, extraBounce: 0)) {
                    selectedSection = .phase
                }
            }

            plannerButton(
                title: "Protocol",
                value: summary.todayProtocol,
                symbolName: "bolt.heart",
                isActive: selectedSection == .protocolPanel,
                accent: AuroraTheme.gold
            ) {
                withAnimation(.smooth(duration: 0.24, extraBounce: 0)) {
                    selectedSection = .protocolPanel
                }
            }

            plannerButton(
                title: "Daily",
                value: "Adjust",
                symbolName: "slider.horizontal.3",
                isActive: selectedSection == .daily,
                accent: AuroraTheme.violet
            ) {
                withAnimation(.smooth(duration: 0.24, extraBounce: 0)) {
                    selectedSection = .daily
                }
            }
        }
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
            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 5) {
                    Image(systemName: symbolName)
                    Text(title)
                }
                .font(.caption2.weight(.black))
                .foregroundStyle(isActive ? AuroraTheme.primaryText : AuroraTheme.secondaryText)

                Text(value)
                    .font(.caption.weight(.black))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
            }
            .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
            .padding(.horizontal, 10)
            .background(isActive ? accent.opacity(0.22) : Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(isActive ? accent.opacity(0.42) : Color.white.opacity(0.11), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var activePlannerPanel: some View {
        switch selectedSection {
        case .phase:
            TrainingPhaseView(
                currentWeek: summary.currentWeek,
                totalWeeks: summary.totalWeeks,
                presentationStyle: .embedded
            )
        case .protocolPanel:
            CoachReasoningCard(reasoning: reasoning, presentationStyle: .embedded)
        case .daily:
            DailyAdjustmentCard(
                note: $adjustmentNote,
                onSave: onApplyAdjustment,
                presentationStyle: .embedded
            )
        }
    }
}

struct DailyAdjustmentCard: View {
    enum PresentationStyle {
        case card
        case embedded
    }

    @Binding var note: String
    let onSave: () -> Void
    var presentationStyle: PresentationStyle = .card

    var body: some View {
        content
            .applyDailyAdjustmentPresentation(presentationStyle)
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Daily adjustment", systemImage: "slider.horizontal.3")
                .font(.headline)
                .foregroundStyle(AuroraTheme.primaryText)

            TextField("Sore shoulder, 45 minutes, low sleep...", text: $note, axis: .vertical)
                .font(.subheadline)
                .foregroundStyle(AuroraTheme.primaryText)
                .lineLimit(2...4)
                .padding(12)
                .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 16, style: .continuous))

            Button(action: onSave) {
                Label("Apply to today's plan", systemImage: "wand.and.stars")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .frame(maxWidth: .infinity)
                    .frame(height: 40)
                    .background(AuroraTheme.violet.opacity(0.24), in: RoundedRectangle(cornerRadius: 15, style: .continuous))
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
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
    func applyDailyAdjustmentPresentation(_ style: DailyAdjustmentCard.PresentationStyle) -> some View {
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
