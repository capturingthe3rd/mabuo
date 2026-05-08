import SwiftUI
import SwiftData

struct ProgressDashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \DailyQuest.createdAt) private var quests: [DailyQuest]
    @Query(sort: \MealScan.createdAt) private var meals: [MealScan]
    @Query(sort: \WorkoutSession.startedAt) private var workouts: [WorkoutSession]
    @State private var profile: RebuildProfile?
    @State private var selectedReport: ComebackReportCardSummary?
    @State private var selectedMetric: PerformanceBoardMetric?

    private let dashboardService = MabuoV2DashboardService()

    var body: some View {
        NavigationStack {
            ZStack {
                AuroraPageBackground()

                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        AuroraPageHeader(
                            eyebrow: "Comeback Signal",
                            title: "Performance Board",
                            subtitle: "Seven days of proof: training, fuel, recovery, discipline, and engine.",
                            symbolName: "waveform.path.ecg"
                        )

                        ComebackSignalHeroView(summary: signalSummary)

                        performanceBoard

                        VStack(alignment: .leading, spacing: 10) {
                            Text("Report Cards")
                                .font(.headline.weight(.black))
                                .foregroundStyle(AuroraTheme.primaryText)

                            ForEach(signalSummary.reportCards) { report in
                                PerformanceReportCardView(report: report) {
                                    selectedReport = report
                                }
                            }
                        }

                        VStack(alignment: .leading, spacing: 10) {
                            Text("Lane Progress")
                                .font(.headline.weight(.black))
                                .foregroundStyle(AuroraTheme.primaryText)

                            ForEach(AthleteStat.allCases) { stat in
                                StatProgressRow(stat: stat, xp: activeProfile.xp(for: stat))
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 34)
                }
                .background(StatsScrollBounceDisabler())
            }
            .toolbar(.hidden, for: .navigationBar)
            .fullScreenCover(item: $selectedReport) { report in
                PerformanceReportDetailSheet(report: report) {
                    selectedReport = nil
                }
                .interactiveDismissDisabled()
            }
            .alert(item: $selectedMetric) { metric in
                Alert(
                    title: Text(metric.title),
                    message: Text(metric.explanation),
                    dismissButton: .default(Text("Got it"))
                )
            }
            .onAppear {
                profile = PersistenceController.fetchOrCreateProfile(in: modelContext)
            }
        }
    }

    private var signalSummary: ComebackSignalSummary {
        dashboardService.comebackSignal(
            profile: activeProfile,
            quests: quests,
            meals: meals,
            workouts: workouts
        )
    }

    private var activeProfile: RebuildProfile {
        profile ?? SampleData.makeProfile()
    }

    private var performanceBoard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Performance Board")
                    .font(.headline.weight(.black))
                    .foregroundStyle(AuroraTheme.primaryText)

                Spacer()

                Label(signalSummary.formLabel, systemImage: "bolt.badge.checkmark.fill")
                    .font(.caption.weight(.black))
                    .foregroundStyle(AuroraTheme.mint)
            }

            VStack(spacing: 10) {
                HStack(spacing: 10) {
                    boardTile(metric: .score, value: "\(signalSummary.rebuildScore)%", detail: "Rank \(signalSummary.rank)")
                    boardTile(metric: .streak, value: "\(signalSummary.currentStreak) days", detail: "Current streak")
                }

                HStack(spacing: 10) {
                    boardTile(metric: .bestSignal, value: signalSummary.strongestLane.rawValue, detail: "Best signal")
                    boardTile(metric: .correction, value: signalSummary.weakestLane.rawValue, detail: "Next correction")
                }
            }
            .transaction { transaction in
                transaction.animation = nil
            }

            VStack(spacing: 10) {
                ForEach(signalSummary.laneSummaries) { lane in
                    PerformanceBalanceBar(lane: lane)
                }
            }
        }
        .auroraGlassCard(cornerRadius: 24, opacity: 0.10)
    }

    private func boardTile(metric: PerformanceBoardMetric, value: String, detail: String) -> some View {
        Button {
            selectedMetric = metric
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Text(metric.title)
                        .font(.caption.weight(.black))
                        .foregroundStyle(AuroraTheme.tertiaryText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.76)

                    Spacer(minLength: 0)

                    Image(systemName: "info.circle")
                        .font(.caption2.weight(.black))
                        .foregroundStyle(AuroraTheme.secondaryText)
                }

                Text(value)
                    .font(.headline.weight(.black))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.70)

                Text(detail)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(AuroraTheme.secondaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
            }
            .frame(maxWidth: .infinity, minHeight: 78, alignment: .leading)
            .padding(12)
            .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(.white.opacity(0.10), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityHint(metric.explanation)
    }
}

struct StatsScrollBounceDisabler: UIViewRepresentable {
    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: .zero)
        view.isUserInteractionEnabled = false
        DispatchQueue.main.async {
            disableBounce(from: view)
        }
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        DispatchQueue.main.async {
            disableBounce(from: uiView)
        }
    }

    private func disableBounce(from view: UIView) {
        var current = view.superview
        while let candidate = current {
            if let scrollView = candidate as? UIScrollView {
                scrollView.bounces = false
                scrollView.alwaysBounceVertical = false
                scrollView.alwaysBounceHorizontal = false
                return
            }
            current = candidate.superview
        }
    }
}

private struct PerformanceBalanceBar: View {
    let lane: PerformanceLaneSummary

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack {
                Label(lane.stat.rawValue, systemImage: lane.stat.symbolName)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AuroraTheme.primaryText)
                Spacer()
                Text("\(lane.completedDays)/\(lane.targetDays)")
                    .font(.caption.monospacedDigit().weight(.bold))
                    .foregroundStyle(AuroraTheme.secondaryText)
            }

            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(.white.opacity(0.08))
                    Capsule()
                        .fill(AuroraTheme.accent(for: lane.stat))
                        .frame(width: proxy.size.width * lane.progress)
                }
            }
            .frame(height: 8)
        }
    }
}

enum PerformanceBoardMetric: String, Identifiable {
    case score
    case streak
    case bestSignal
    case correction

    var id: String { rawValue }

    var title: String {
        switch self {
        case .score: return "Rebuild Score"
        case .streak: return "Momentum"
        case .bestSignal: return "Strongest Lane"
        case .correction: return "Weakest Lane"
        }
    }

    var explanation: String {
        switch self {
        case .score:
            return "Rebuild Score mirrors the current body rebuilt percent, clamped from 0 to 100, with rank shown beside it."
        case .streak:
            return "Momentum is the active streak from your profile. It represents consecutive daily proof, not one-off intensity."
        case .bestSignal:
            return "Strongest Lane is the highest completed lane in the seven-day proof grid."
        case .correction:
            return "Weakest Lane is the lowest priority lane Mabuo wants corrected first, with fuel prioritized when no meal is logged today."
        }
    }
}

#Preview {
    ProgressDashboardView()
}
