import SwiftUI

struct TrainingProgramPlannerView: View {
    enum PlannerSection: String, CaseIterable {
        case weekMap = "This Week"
        case phase = "4-Week Phase"
        case reasoning = "Reasoning"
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
                AopSpritePod(
                    pose: .strengthTraining,
                    label: "Coach",
                    size: 64,
                    onVisibilityChanged: onAopAnchorVisibilityChanged
                )
            }

            HStack(spacing: 10) {
                MabuoMetricPill(label: "Phase", value: summary.weekText, symbolName: "map", accent: AuroraTheme.cyan)
                MabuoMetricPill(label: "Protocol", value: summary.trainingType, symbolName: "bolt.heart", accent: AuroraTheme.gold)
            }

            RebuildWeekMapView(tiles: weekTiles)

            DailyAdjustmentCard(note: $adjustmentNote, onSave: onApplyAdjustment)

            WorkoutCardView(
                workout: workout,
                coachService: coachService,
                profile: profile,
                onAopEvent: onAopEvent,
                onStartWorkout: onStartWorkout
            )

            MabuoGlassSegmentedControl(
                options: [.phase, .reasoning],
                selection: $selectedSection,
                title: \.rawValue
            )

            selectedContextSection
        }
    }

    @ViewBuilder
    private var selectedContextSection: some View {
        switch selectedSection {
        case .weekMap:
            RebuildWeekMapView(tiles: weekTiles)
        case .phase:
            TrainingPhaseView(currentWeek: summary.currentWeek, totalWeeks: summary.totalWeeks)
        case .reasoning:
            CoachReasoningCard(reasoning: reasoning)
        }
    }
}

struct DailyAdjustmentCard: View {
    @Binding var note: String
    let onSave: () -> Void

    var body: some View {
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
        .auroraGlassCard(cornerRadius: 24, opacity: 0.11)
    }
}

private struct CoachReasoningCard: View {
    let reasoning: String

    var body: some View {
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
        .auroraGlassCard(cornerRadius: 24, opacity: 0.11)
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
