import SwiftUI

struct ComebackSignalHeroView: View {
    let summary: ComebackSignalSummary

    private let lanes: [AthleteStat] = [.strength, .fuel, .recovery, .discipline, .engine]

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top, spacing: 14) {
                VStack(alignment: .leading, spacing: 7) {
                    Text("Comeback Signal")
                        .font(.caption.weight(.black))
                        .textCase(.uppercase)
                        .foregroundStyle(AuroraTheme.tertiaryText)

                    Text(summary.headline)
                        .font(.title2.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(summary.rebuildScore)%")
                        .font(.title3.monospacedDigit().weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                    Text("rebuilt")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(AuroraTheme.secondaryText)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }

            proofGrid

            VStack(spacing: 10) {
                signalCallout(
                    title: "Best Signal",
                    text: summary.bestSignal,
                    symbolName: "arrow.up.forward.circle.fill",
                    accent: AuroraTheme.mint
                )
                signalCallout(
                    title: "Next Correction",
                    text: summary.nextCorrection,
                    symbolName: "target",
                    accent: AuroraTheme.gold
                )
            }

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                supportPill(title: "Rank", value: summary.rank)
                supportPill(title: "Streak", value: "\(summary.currentStreak) days")
                supportPill(title: "Form", value: summary.formLabel)
                supportPill(title: "Score", value: "\(summary.rebuildScore)% rebuilt")
            }
        }
        .auroraGlassCard(cornerRadius: 28, opacity: 0.13)
    }

    private var proofGrid: some View {
        HStack(alignment: .bottom, spacing: 8) {
            ForEach(summary.proofDays) { day in
                VStack(spacing: 6) {
                    ZStack(alignment: .bottom) {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(.white.opacity(0.07))
                            .frame(height: 86)

                        VStack(spacing: 3) {
                            ForEach(lanes.filter { day.completedLanes.contains($0) }.reversed()) { lane in
                                RoundedRectangle(cornerRadius: 4, style: .continuous)
                                    .fill(AuroraTheme.accent(for: lane))
                                    .frame(height: 11)
                            }
                        }
                        .padding(.horizontal, 5)
                        .padding(.bottom, 6)
                    }

                    Text(dayLabel(for: day.date))
                        .font(.caption2.weight(.black))
                        .foregroundStyle(AuroraTheme.tertiaryText)
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func signalCallout(title: String, text: String, symbolName: String, accent: Color) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: symbolName)
                .font(.headline.weight(.bold))
                .foregroundStyle(accent)
                .frame(width: 28, height: 28)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.caption.weight(.black))
                    .foregroundStyle(AuroraTheme.tertiaryText)
                Text(text)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
        }
        .padding(12)
        .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func supportPill(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.caption2.weight(.black))
                .foregroundStyle(AuroraTheme.tertiaryText)
            Text(value)
                .font(.caption.weight(.bold))
                .foregroundStyle(AuroraTheme.primaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.72)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 10)
        .padding(.vertical, 9)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func dayLabel(for date: Date) -> String {
        date.formatted(.dateTime.weekday(.abbreviated))
    }
}

#Preview {
    ComebackSignalHeroView(
        summary: MabuoV2DashboardService().comebackSignal(
            profile: SampleData.makeProfile(),
            quests: [],
            meals: [],
            workouts: []
        )
    )
    .padding()
    .background(AuroraPageBackground())
}
