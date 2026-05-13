import SwiftUI

struct ComebackSignalHeroView: View {
    let summary: ComebackSignalSummary
    var density: StatsAdaptiveDensity = .comfortable

    private let lanes: [AthleteStat] = [.strength, .fuel, .recovery, .discipline, .engine]

    var body: some View {
        VStack(alignment: .leading, spacing: density.heroSpacing) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Comeback Signal")
                        .font(.caption.weight(.black))
                        .textCase(.uppercase)
                        .foregroundStyle(AuroraTheme.tertiaryText)

                    Text(summary.formLabel)
                        .font(.title3.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(summary.rebuildScore)%")
                        .font(.title2.monospacedDigit().weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                    Text(summary.rank)
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(AuroraTheme.secondaryText)
                }
                .padding(.horizontal, 11)
                .padding(.vertical, 9)
                .background(AuroraTheme.alabaster.opacity(0.065), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            }

            HStack(spacing: 8) {
                signalTile(title: "Score", value: "\(summary.rebuildScore)%", caption: "rebuilt", accent: AuroraTheme.cyan)
                signalTile(title: "Streak", value: "\(summary.currentStreak)d", caption: "daily proof", accent: AuroraTheme.mint)
                signalTile(title: "Ripple", value: "\(summary.proofRippleCount)", caption: "proofs", accent: AuroraTheme.gold)
            }

            HStack(alignment: .top, spacing: 8) {
                signalCallout(
                    title: "Strong",
                    text: summary.bestSignal,
                    symbolName: "arrow.up.forward.circle.fill",
                    accent: AuroraTheme.accent(for: summary.strongestLane)
                )
                signalCallout(
                    title: "Correct",
                    text: summary.nextCorrection,
                    symbolName: "target",
                    accent: AuroraTheme.accent(for: summary.weakestLane)
                )
            }

            VStack(alignment: .leading, spacing: 8) {
                proofHeader
                proofGrid
            }
            .padding(density.innerPadding)
            .background(AuroraTheme.alabaster.opacity(0.06), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .padding(density.outerPadding)
        .background(AuroraTheme.alabaster.opacity(0.10), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(AuroraTheme.alabaster.opacity(0.12), lineWidth: 1)
        }
    }

    private var proofHeader: some View {
        HStack(spacing: 8) {
            Label("Proof Ripple", systemImage: "waveform.path.ecg")
                .font(.caption.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)

            Spacer(minLength: 0)

            Text(summary.proofRippleText)
                .font(.caption2.weight(.bold))
                .foregroundStyle(AuroraTheme.secondaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.78)
        }
    }

    private var proofGrid: some View {
        HStack(alignment: .bottom, spacing: 6) {
            ForEach(summary.proofDays) { day in
                VStack(spacing: 6) {
                    ZStack(alignment: .bottom) {
                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .fill(AuroraTheme.alabaster.opacity(0.055))
                            .frame(height: density.proofColumnHeight)

                        VStack(spacing: 3) {
                            ForEach(lanes.filter { day.completedLanes.contains($0) }.reversed()) { lane in
                                RoundedRectangle(cornerRadius: 3, style: .continuous)
                                    .fill(AuroraTheme.accent(for: lane))
                                    .frame(height: density.proofSegmentHeight)
                            }
                        }
                        .padding(.horizontal, 4)
                        .padding(.bottom, 5)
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

    private func signalTile(title: String, value: String, caption: String, accent: Color) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.caption2.weight(.black))
                .textCase(.uppercase)
                .foregroundStyle(AuroraTheme.tertiaryText)
            Text(value)
                .font(.headline.monospacedDigit().weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)
            Text(caption)
                .font(.caption2.weight(.bold))
                .foregroundStyle(AuroraTheme.secondaryText)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 10)
        .padding(.vertical, 9)
        .background(accent.opacity(0.10), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(alignment: .topLeading) {
            Rectangle()
                .fill(accent)
                .frame(width: 28, height: 2)
                .padding(.leading, 10)
        }
    }

    private func signalCallout(title: String, text: String, symbolName: String, accent: Color) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: symbolName)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(accent)
                .frame(width: 22, height: 22)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.caption.weight(.black))
                    .foregroundStyle(AuroraTheme.tertiaryText)
                Text(text)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .lineLimit(density.calloutLineLimit)
                    .minimumScaleFactor(0.86)
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .padding(10)
        .background(AuroraTheme.alabaster.opacity(0.055), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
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
