import SwiftUI
import SwiftData

struct ProgressDashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \DailyQuest.createdAt) private var quests: [DailyQuest]
    @Query(sort: \MealScan.createdAt) private var meals: [MealScan]
    @Query(sort: \WorkoutSession.startedAt) private var workouts: [WorkoutSession]
    @State private var profile: RebuildProfile?
    @State private var selectedReport: ComebackReportCardSummary?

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
                .opacity(selectedReport == nil ? 1 : 0)
                .allowsHitTesting(selectedReport == nil)

                if let selectedReport {
                    PerformanceReportDetailSheet(report: selectedReport) {
                        withAnimation(.smooth(duration: 0.28, extraBounce: 0)) {
                            self.selectedReport = nil
                        }
                    }
                    .transition(.opacity.combined(with: .scale(scale: 0.985)))
                    .zIndex(10)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .onAppear {
                StatsScrollBounceController.setBounceEnabled(false)
                profile = PersistenceController.fetchOrCreateProfile(in: modelContext)
            }
            .onDisappear {
                StatsScrollBounceController.setBounceEnabled(true)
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

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                boardTile(title: "Rebuild Score", value: "\(signalSummary.rebuildScore)%", detail: "Rank \(signalSummary.rank)")
                boardTile(title: "Momentum", value: "\(signalSummary.currentStreak) days", detail: "Current streak")
                boardTile(title: "Strongest Lane", value: signalSummary.strongestLane.rawValue, detail: "Best signal")
                boardTile(title: "Weakest Lane", value: signalSummary.weakestLane.rawValue, detail: "Next correction")
            }

            VStack(spacing: 10) {
                ForEach(signalSummary.laneSummaries) { lane in
                    PerformanceBalanceBar(lane: lane)
                }
            }
        }
        .auroraGlassCard(cornerRadius: 24, opacity: 0.10)
    }

    private func boardTile(title: String, value: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.caption.weight(.black))
                .foregroundStyle(AuroraTheme.tertiaryText)
            Text(value)
                .font(.headline.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.76)
            Text(detail)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(AuroraTheme.secondaryText)
        }
        .frame(maxWidth: .infinity, minHeight: 76, alignment: .leading)
        .padding(12)
        .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(.white.opacity(0.10), lineWidth: 1)
        }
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

enum StatsScrollBounceController {
    static func setBounceEnabled(_ isEnabled: Bool) {
        UIScrollView.appearance().bounces = isEnabled
        UIScrollView.appearance().alwaysBounceVertical = isEnabled
        UIScrollView.appearance().alwaysBounceHorizontal = isEnabled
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

#Preview {
    ProgressDashboardView()
}
