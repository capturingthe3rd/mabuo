import SwiftUI

struct PerformanceReportCardView: View {
    let report: ComebackReportCardSummary
    var onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
            HStack(alignment: .top, spacing: 12) {
                AuroraIconBadge(
                    symbolName: report.stat?.symbolName ?? "chart.line.uptrend.xyaxis",
                    accent: report.stat.map { AuroraTheme.accent(for: $0) } ?? AuroraTheme.cyan
                )

                VStack(alignment: .leading, spacing: 5) {
                    Text(report.title)
                        .font(.subheadline.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                    Text(report.scoreText)
                        .font(.caption.monospacedDigit().weight(.bold))
                        .foregroundStyle(AuroraTheme.secondaryText)
                    Text(report.correction)
                        .font(.caption)
                        .foregroundStyle(AuroraTheme.tertiaryText)
                        .lineLimit(2)
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.up.right")
                    .font(.caption.weight(.black))
                    .foregroundStyle(AuroraTheme.secondaryText)
                    .frame(width: 28, height: 28)
                    .background(AuroraTheme.alabaster.opacity(0.055), in: Circle())
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .auroraGlassCard(cornerRadius: 8, opacity: 0.09)
        }
        .buttonStyle(.plain)
    }
}

struct PerformanceReportDetailSheet: View {
    let report: ComebackReportCardSummary
    var onClose: (() -> Void)?

    var body: some View {
        ZStack {
            AuroraPageBackground()
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(alignment: .top, spacing: 12) {
                        HStack(alignment: .top, spacing: 12) {
                            AuroraIconBadge(
                                symbolName: report.stat?.symbolName ?? "chart.line.uptrend.xyaxis",
                                accent: report.stat.map { AuroraTheme.accent(for: $0) } ?? AuroraTheme.cyan
                            )

                            VStack(alignment: .leading, spacing: 5) {
                                Text(report.title)
                                    .font(.title2.weight(.black))
                                    .foregroundStyle(AuroraTheme.primaryText)
                                Text(report.scoreText)
                                    .font(.subheadline.monospacedDigit().weight(.bold))
                                    .foregroundStyle(AuroraTheme.secondaryText)
                            }
                        }

                        Spacer(minLength: 0)

                        Button {
                            onClose?()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.caption.weight(.black))
                                .foregroundStyle(AuroraTheme.primaryText)
                                .frame(width: 34, height: 34)
                                .background(.white.opacity(0.10), in: Circle())
                                .overlay {
                                    Circle()
                                        .stroke(.white.opacity(0.12), lineWidth: 1)
                                }
                        }
                        .buttonStyle(.plain)
                    }

                    detailBlock(title: "What Improved", text: report.whatImproved)
                    detailBlock(title: "What Was Inconsistent", text: report.whatWasInconsistent)
                    detailBlock(title: "Why Mabuo Chose It", text: report.signalReason)
                    detailBlock(title: "Next Correction", text: report.correction)
                    detailBlock(title: "Do Today", text: report.todayAction)
                }
                .padding(16)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .background(StatsScrollBounceDisabler())
        }
    }

    private func detailBlock(title: String, text: String) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(title)
                .font(.caption.weight(.black))
                .textCase(.uppercase)
                .foregroundStyle(AuroraTheme.tertiaryText)
            Text(text)
                .font(.body.weight(.semibold))
                .foregroundStyle(AuroraTheme.primaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .auroraGlassCard(cornerRadius: 8, opacity: 0.09)
    }
}

#Preview {
    PerformanceReportCardView(
        report: MabuoV2DashboardService().comebackSignal(
            profile: SampleData.makeProfile(),
            quests: [],
            meals: [],
            workouts: []
        ).reportCards[0],
        onOpen: {}
    )
    .padding()
    .background(AuroraPageBackground())
}
