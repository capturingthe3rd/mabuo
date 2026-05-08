import SwiftUI

    struct ExerciseSetRow: View {
    let plannedExercise: PlannedExercise
    let completedSets: Int
    var showsLogButton: Bool = true
    let onLogSet: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(plannedExercise.exercise.name)
                    .font(.headline)
                    .foregroundStyle(AuroraTheme.primaryText)
                Text(targetText)
                    .font(.subheadline)
                    .foregroundStyle(AuroraTheme.secondaryText)
                Text(plannedExercise.coachNote)
                    .font(.caption)
                    .foregroundStyle(AuroraTheme.tertiaryText)
                    .lineLimit(2)
            }

            Spacer(minLength: 8)

            VStack(alignment: .trailing, spacing: 8) {
                Text("\(completedSets)/\(plannedExercise.targetSets)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(completedSets >= plannedExercise.targetSets ? AuroraTheme.mint : AuroraTheme.secondaryText)

                if showsLogButton {
                    Button(action: onLogSet) {
                        Label("Set", systemImage: "plus.circle.fill")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(AuroraTheme.primaryText)
                    }
                    .buttonStyle(.plain)
                    .controlSize(.small)
                    .disabled(completedSets >= plannedExercise.targetSets)
                    .padding(.horizontal, 10)
                    .frame(height: 30)
                    .background(AuroraTheme.violet.opacity(0.34), in: Capsule())
                    .overlay {
                        Capsule()
                            .stroke(.white.opacity(0.12), lineWidth: 1)
                    }
                }
            }
        }
        .padding(12)
        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(.white.opacity(0.10), lineWidth: 1)
        }
    }

    private var targetText: String {
        var parts = ["\(plannedExercise.targetSets) sets", "\(plannedExercise.targetReps) reps"]
        if let weight = plannedExercise.suggestedWeight {
            parts.append("\(Int(weight)) lb")
        }
        if let targetDurationSeconds = plannedExercise.targetDurationSeconds {
            parts.append("\(targetDurationSeconds / 60) min")
        }
        parts.append("RPE \(plannedExercise.targetRPE)")
        parts.append("\(plannedExercise.restSeconds)s rest")
        return parts.joined(separator: " · ")
    }
}

#Preview {
    ExerciseSetRow(
        plannedExercise: PlannedExercise(exercise: SampleData.exercises[0], targetSets: 3, targetReps: 5, suggestedWeight: 135),
        completedSets: 1,
        onLogSet: {}
    )
    .padding()
}
