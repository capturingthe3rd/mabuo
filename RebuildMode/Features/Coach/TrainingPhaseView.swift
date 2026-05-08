import SwiftUI

struct TrainingPhaseView: View {
    enum PresentationStyle {
        case card
        case embedded
    }

    let currentWeek: Int
    let totalWeeks: Int
    var presentationStyle: PresentationStyle = .card

    private let weeks = [
        ("Week 1", "Baseline and movement quality"),
        ("Week 2", "Consistency and controlled loading"),
        ("Week 3", "Strength and engine build"),
        ("Week 4", "Deload, assessment, and next setup")
    ]

    var body: some View {
        content
            .applyTrainingPhasePresentation(presentationStyle)
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Foundation Rebuild", systemImage: "point.3.connected.trianglepath.dotted")
                .font(.headline)
                .foregroundStyle(AuroraTheme.primaryText)

            Text("Four weeks to restore rhythm, load tolerance, engine work, and recovery discipline.")
                .font(.subheadline)
                .foregroundStyle(AuroraTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)

            VStack(spacing: 10) {
                ForEach(Array(weeks.enumerated()), id: \.offset) { index, week in
                    let number = index + 1
                    HStack(spacing: 12) {
                        Text("\(number)")
                            .font(.caption.weight(.black))
                            .foregroundStyle(AuroraTheme.primaryText)
                            .frame(width: 30, height: 30)
                            .background(statusColor(for: number).opacity(0.28), in: Circle())

                        VStack(alignment: .leading, spacing: 3) {
                            Text(week.0)
                                .font(.caption.weight(.bold))
                                .foregroundStyle(AuroraTheme.primaryText)
                            Text(week.1)
                                .font(.caption)
                                .foregroundStyle(AuroraTheme.secondaryText)
                        }

                        Spacer(minLength: 0)

                        if number == currentWeek {
                            Text("Now")
                                .font(.caption2.weight(.black))
                                .foregroundStyle(AuroraTheme.cyan)
                                .padding(.horizontal, 8)
                                .frame(height: 24)
                                .background(AuroraTheme.cyan.opacity(0.14), in: Capsule())
                        }
                    }
                    .padding(10)
                    .background(.white.opacity(number == currentWeek ? 0.10 : 0.05), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func statusColor(for week: Int) -> Color {
        if week < currentWeek {
            return AuroraTheme.mint
        }
        if week == currentWeek {
            return AuroraTheme.cyan
        }
        return AuroraTheme.violet
    }
}

private extension View {
    @ViewBuilder
    func applyTrainingPhasePresentation(_ style: TrainingPhaseView.PresentationStyle) -> some View {
        switch style {
        case .card:
            self.auroraGlassCard(cornerRadius: 24, opacity: 0.11)
        case .embedded:
            self
        }
    }
}

#Preview {
    TrainingPhaseView(currentWeek: 2, totalWeeks: 4)
        .padding()
        .background(AuroraPageBackground())
}
