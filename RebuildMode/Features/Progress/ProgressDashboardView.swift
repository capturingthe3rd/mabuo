import SwiftUI
import SwiftData

struct ProgressDashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \DailyQuest.createdAt) private var quests: [DailyQuest]
    @Query(sort: \MealScan.createdAt) private var meals: [MealScan]
    @Query(sort: \WorkoutSession.startedAt) private var workouts: [WorkoutSession]
    @State private var profile: RebuildProfile?
    @State private var selectedReport: ComebackReportCardSummary?
    @State private var expandedDetail: StatsInlineDetail?

    private let dashboardService = MabuoV2DashboardService()

    var body: some View {
        NavigationStack {
            ZStack {
                AuroraPageBackground()

                GeometryReader { proxy in
                    let density = StatsAdaptiveDensity(
                        height: proxy.size.height,
                        dynamicTypeSize: dynamicTypeSize
                    )

                    ZStack {
                        ScrollView {
                            VStack(alignment: .leading, spacing: density.sectionSpacing) {
                                StatsRebuildCoreView(
                                    summary: signalSummary,
                                    density: density,
                                    onSelectDetail: toggle
                                )
                            }
                            .frame(minHeight: max(0, proxy.size.height - 24), alignment: .top)
                            .padding(.horizontal, density.horizontalPadding)
                            .padding(.top, density.topPadding)
                            .padding(.bottom, 24)
                        }
                        .background(StatsScrollBounceDisabler())

                        if let expandedDetail {
                            statsDetailBubble(expandedDetail, density: density)
                                .padding(.horizontal, density.horizontalPadding)
                                .zIndex(5)
                        }
                    }
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .fullScreenCover(item: $selectedReport) { report in
                PerformanceReportDetailSheet(report: report) {
                    selectedReport = nil
                }
                .interactiveDismissDisabled()
            }
            .onAppear {
                profile = PersistenceController.fetchOrCreateProfile(in: modelContext)
            }
            .animation(reduceMotion ? nil : AuroraTheme.motionStandard, value: expandedDetail)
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

    private func detailActions(density: StatsAdaptiveDensity) -> some View {
        VStack(spacing: density.detailSpacing) {
            HStack(spacing: 8) {
                StatsDetailPill(
                    title: "Reports",
                    value: "\(signalSummary.reportCards.count)",
                    symbolName: "doc.text.magnifyingglass",
                    accent: AuroraTheme.cyan,
                    isActive: expandedDetail == .reports
                ) {
                    toggle(.reports)
                }

                StatsDetailPill(
                    title: "Lanes",
                    value: "\(signalSummary.laneSummaries.count)",
                    symbolName: "chart.bar.xaxis",
                    accent: AuroraTheme.mint,
                    isActive: expandedDetail == .lanes
                ) {
                    toggle(.lanes)
                }
            }
        }
    }

    @ViewBuilder
    private func statsDetailBubble(_ detail: StatsInlineDetail, density: StatsAdaptiveDensity) -> some View {
        switch detail {
        case .reports:
            PerformanceReportsInlinePanel(
                reports: signalSummary.reportCards,
                density: density,
                onOpenReport: { report in
                    selectedReport = report
                },
                onClose: {
                    withAnimation(AuroraTheme.motionQuick) {
                        expandedDetail = nil
                    }
                }
            )
        case .lanes:
            LaneProgressInlinePanel(
                summary: signalSummary,
                profile: activeProfile,
                density: density,
                onClose: {
                    withAnimation(AuroraTheme.motionQuick) {
                        expandedDetail = nil
                    }
                }
            )
        }
    }

    private func toggle(_ detail: StatsInlineDetail) {
        expandedDetail = expandedDetail == detail ? nil : detail
    }
}

private struct StatsRebuildCoreView: View {
    let summary: ComebackSignalSummary
    let density: StatsAdaptiveDensity
    let onSelectDetail: (StatsInlineDetail) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: density.coreSpacing) {
            coreHeader
            PACStatusRow(
                cue: .progress(
                    rank: summary.rank,
                    rebuildScore: summary.rebuildScore,
                    nextCorrection: summary.nextCorrection
                ),
                compact: true
            )
            auraCore
            missionRow
            proofPulse
            StatsSignalDock(summary: summary, density: density, onSelectDetail: onSelectDetail)
        }
        .padding(density.corePadding)
        .background {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            AuroraTheme.alabaster.opacity(0.10),
                            AuroraTheme.blueSlate.opacity(0.09),
                            AuroraTheme.alabaster.opacity(0.04)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
        .overlay {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(AuroraTheme.alabaster.opacity(0.13), lineWidth: 1)
        }
    }

    private var coreHeader: some View {
        HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                Text("Rebuild Core")
                    .font(.caption.weight(.black))
                    .textCase(.uppercase)
                    .foregroundStyle(AuroraTheme.cyan)
                Text("Your body's live comeback signal.")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AuroraTheme.secondaryText)
                    .lineLimit(1)
            }

            Spacer(minLength: 0)

            Text(summary.rank)
                .font(.caption.weight(.black))
                .foregroundStyle(AuroraTheme.obsidian)
                .padding(.horizontal, 10)
                .frame(height: 26)
                .background(AuroraTheme.cyan, in: Capsule())
        }
    }

    private var auraCore: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(.black.opacity(0.24))
                .overlay {
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .stroke(AuroraTheme.alabaster.opacity(0.10), lineWidth: 1)
                }

            GeometryReader { proxy in
                let size = min(proxy.size.width, proxy.size.height)
                let originX = (proxy.size.width - size) / 2
                ZStack {
                    Circle()
                        .stroke(AuroraTheme.alabaster.opacity(0.08), lineWidth: density.auraTrackWidth)
                        .frame(width: size * 0.72, height: size * 0.72)

                    Circle()
                        .trim(from: 0, to: max(0.04, CGFloat(summary.rebuildScore) / 100))
                        .stroke(
                            AngularGradient(
                                colors: [
                                    AuroraTheme.cyan,
                                    AuroraTheme.electricBlue,
                                    AuroraTheme.gold,
                                    AuroraTheme.magenta,
                                    AuroraTheme.cyan
                                ],
                                center: .center
                            ),
                            style: StrokeStyle(lineWidth: density.auraTrackWidth, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                        .frame(width: size * 0.72, height: size * 0.72)
                        .shadow(color: AuroraTheme.cyan.opacity(0.26), radius: 20, y: 8)

                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    AuroraTheme.cyan.opacity(0.18),
                                    AuroraTheme.obsidian.opacity(0.96)
                                ],
                                center: .center,
                                startRadius: 2,
                                endRadius: size * 0.34
                            )
                        )
                        .frame(width: size * 0.49, height: size * 0.49)

                    VStack(spacing: 3) {
                        Text("\(summary.rebuildScore)")
                            .font(.system(size: density.coreScoreSize, weight: .black, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(AuroraTheme.primaryText)
                            .minimumScaleFactor(0.76)
                        Text(summary.formLabel)
                            .font(.caption2.weight(.black))
                            .textCase(.uppercase)
                            .foregroundStyle(AuroraTheme.tertiaryText)
                            .lineLimit(1)
                            .minimumScaleFactor(0.70)
                    }

                    orbitPill(title: "Best", value: summary.strongestLane.rawValue, accent: AuroraTheme.accent(for: summary.strongestLane))
                        .position(x: originX + size * 0.21, y: size * 0.22)
                    orbitPill(title: "Fix", value: summary.weakestLane.rawValue, accent: AuroraTheme.accent(for: summary.weakestLane))
                        .position(x: originX + size * 0.79, y: size * 0.22)
                    orbitPill(title: "Next", value: summary.nextMilestoneText, accent: AuroraTheme.gold)
                        .position(x: originX + size * 0.50, y: size * 0.83)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .padding(.vertical, density.auraVerticalPadding)
        }
        .frame(height: density.auraHeight)
    }

    private var missionRow: some View {
        HStack(spacing: 8) {
            StatsMissionCard(
                title: summary.todayCorrectionTitle,
                value: summary.nextCorrection,
                symbolName: summary.weakestLane.symbolName,
                accent: AuroraTheme.accent(for: summary.weakestLane),
                isPrimary: true,
                density: density
            )

            VStack(spacing: 8) {
                StatsMissionCard(
                    title: "Momentum",
                    value: summary.momentumLabel,
                    symbolName: "waveform.path.ecg",
                    accent: AuroraTheme.cyan,
                    isPrimary: false,
                    density: density
                )
                StatsMissionCard(
                    title: "Best Proof",
                    value: summary.bestProofText,
                    symbolName: "checkmark.seal.fill",
                    accent: AuroraTheme.mint,
                    isPrimary: false,
                    density: density
                )
            }
            .frame(maxWidth: .infinity)
        }
    }

    private var proofPulse: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("Proof Pulse", systemImage: "waveform.path.ecg")
                    .font(.caption.weight(.black))
                    .foregroundStyle(AuroraTheme.primaryText)
                Spacer(minLength: 0)
                Text(summary.proofRippleText)
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(AuroraTheme.tertiaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.68)
            }

            HStack(alignment: .bottom, spacing: 7) {
                ForEach(summary.proofDays) { day in
                    ProofPulseColumn(day: day, density: density)
                }
            }
            .frame(height: density.pulseHeight)
        }
        .padding(density.innerPadding)
        .background(.black.opacity(0.18), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func orbitPill(title: String, value: String, accent: Color) -> some View {
        VStack(spacing: 1) {
            Text(title)
                .font(.system(size: 8, weight: .black))
                .foregroundStyle(AuroraTheme.tertiaryText)
            Text(value)
                .font(.system(size: 10, weight: .black))
                .foregroundStyle(accent)
                .lineLimit(1)
                .minimumScaleFactor(0.58)
        }
        .padding(.horizontal, 8)
        .frame(width: density == .compact ? 72 : 84, height: density == .compact ? 36 : 40)
        .background(.black.opacity(0.58), in: Capsule())
        .overlay {
            Capsule()
                .stroke(accent.opacity(0.24), lineWidth: 1)
        }
    }
}

private struct StatsSignalDock: View {
    let summary: ComebackSignalSummary
    let density: StatsAdaptiveDensity
    let onSelectDetail: (StatsInlineDetail) -> Void

    var body: some View {
        HStack(spacing: 8) {
            Button {
                onSelectDetail(.reports)
            } label: {
                reportsPanel
            }
            .buttonStyle(.plain)

            Button {
                onSelectDetail(.lanes)
            } label: {
                lanesPanel
            }
            .buttonStyle(.plain)
        }
        .frame(height: density.signalDockHeight)
    }

    private var reportsPanel: some View {
        VStack(alignment: .leading, spacing: 7) {
            dockHeader(title: "Reports", tag: "Top 3", symbolName: "doc.text.magnifyingglass", accent: AuroraTheme.cyan)

            VStack(spacing: 6) {
                ForEach(summary.reportCards.prefix(3)) { report in
                    SignalReportRow(report: report)
                }
            }

            Spacer(minLength: 0)
        }
        .padding(10)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(.black.opacity(0.20), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(AuroraTheme.alabaster.opacity(0.12), lineWidth: 1)
        }
    }

    private var lanesPanel: some View {
        VStack(alignment: .leading, spacing: 7) {
            dockHeader(title: "Lanes", tag: "Live", symbolName: "chart.bar.xaxis", accent: AuroraTheme.mint)

            HStack(alignment: .bottom, spacing: 6) {
                ForEach(summary.laneSummaries) { lane in
                    SignalLaneColumn(lane: lane)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        }
        .padding(10)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(.black.opacity(0.20), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(AuroraTheme.alabaster.opacity(0.12), lineWidth: 1)
        }
    }

    private func dockHeader(title: String, tag: String, symbolName: String, accent: Color) -> some View {
        HStack(spacing: 7) {
            Image(systemName: symbolName)
                .font(.caption2.weight(.black))
                .foregroundStyle(accent)
                .frame(width: 18, height: 18)
                .background(accent.opacity(0.12), in: Circle())

            Text(title)
                .font(.caption.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)
                .lineLimit(1)

            Spacer(minLength: 0)

            Text(tag)
                .font(.system(size: 8, weight: .black))
                .textCase(.uppercase)
                .foregroundStyle(accent)
                .lineLimit(1)
        }
    }
}

private struct SignalReportRow: View {
    let report: ComebackReportCardSummary

    var body: some View {
        HStack(spacing: 7) {
            Circle()
                .fill(accent)
                .frame(width: 8, height: 8)
                .shadow(color: accent.opacity(0.30), radius: 8)

            Text(rowTitle)
                .font(.system(size: 10, weight: .black))
                .foregroundStyle(AuroraTheme.primaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.68)

            Spacer(minLength: 0)

            Text(grade)
                .font(.system(size: 9, weight: .black, design: .rounded))
                .foregroundStyle(AuroraTheme.obsidian)
                .frame(width: 19, height: 19)
                .background(accent, in: Circle())
        }
        .frame(height: 20)
    }

    private var rowTitle: String {
        if let stat = report.stat {
            if report.title.contains("Training") { return "\(stat.rawValue) leading" }
            if report.title.contains("Fuel") { return "\(stat.rawValue) needs anchor" }
            if report.title.contains("Recovery") { return "\(stat.rawValue) stable" }
            return report.title.replacingOccurrences(of: " Report", with: "")
        }
        return "Overall signal"
    }

    private var accent: Color {
        report.stat.map { AuroraTheme.accent(for: $0) } ?? AuroraTheme.cyan
    }

    private var grade: String {
        let completed = Int(report.scoreText.prefix { $0.isNumber }) ?? 0
        switch completed {
        case 6...: return "A"
        case 4...: return "B"
        case 2...: return "C"
        default: return "D"
        }
    }
}

private struct SignalLaneColumn: View {
    let lane: PerformanceLaneSummary

    var body: some View {
        VStack(spacing: 5) {
            ZStack(alignment: .bottom) {
                Capsule(style: .continuous)
                    .fill(AuroraTheme.alabaster.opacity(0.07))

                Capsule(style: .continuous)
                    .fill(AuroraTheme.accent(for: lane.stat))
                    .frame(height: max(9, 64 * lane.progress))
                    .shadow(color: AuroraTheme.accent(for: lane.stat).opacity(0.22), radius: 8, y: 4)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            Text(lane.stat.rawValue.prefix(1))
                .font(.system(size: 8, weight: .black))
                .foregroundStyle(AuroraTheme.tertiaryText)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct StatsMissionCard: View {
    let title: String
    let value: String
    let symbolName: String
    let accent: Color
    let isPrimary: Bool
    let density: StatsAdaptiveDensity

    var body: some View {
        HStack(alignment: .top, spacing: 9) {
            Image(systemName: symbolName)
                .font(.caption.weight(.black))
                .foregroundStyle(accent)
                .frame(width: 26, height: 26)
                .background(accent.opacity(0.13), in: Circle())

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.caption2.weight(.black))
                    .textCase(.uppercase)
                    .foregroundStyle(AuroraTheme.tertiaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)

                Text(value)
                    .font((isPrimary ? Font.caption : Font.caption2).weight(.black))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .lineLimit(isPrimary ? density.calloutLineLimit : 2)
                    .minimumScaleFactor(0.76)
            }

            Spacer(minLength: 0)
        }
        .padding(density.innerPadding)
        .frame(maxWidth: .infinity, minHeight: isPrimary ? density.primaryMissionHeight : density.secondaryMissionHeight, alignment: .topLeading)
        .background(
            LinearGradient(
                colors: [accent.opacity(isPrimary ? 0.16 : 0.10), AuroraTheme.alabaster.opacity(0.045)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 10, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(accent.opacity(isPrimary ? 0.20 : 0.12), lineWidth: 1)
        }
    }
}

private struct ProofPulseColumn: View {
    let day: ProofDaySummary
    let density: StatsAdaptiveDensity
    private let lanes: [AthleteStat] = [.strength, .fuel, .recovery, .discipline]

    var body: some View {
        VStack(spacing: 5) {
            ZStack(alignment: .bottom) {
                Capsule(style: .continuous)
                    .fill(AuroraTheme.alabaster.opacity(0.08))

                Capsule(style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: pulseColors,
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(height: max(10, density.pulseHeight * pulseProgress))
                    .shadow(color: AuroraTheme.cyan.opacity(0.20), radius: 10, y: 4)
            }
            .frame(maxWidth: .infinity)

            Text(day.date.formatted(.dateTime.weekday(.narrow)))
                .font(.caption2.weight(.black))
                .foregroundStyle(AuroraTheme.tertiaryText)
        }
        .frame(maxWidth: .infinity)
    }

    private var pulseProgress: CGFloat {
        CGFloat(day.completedLanes.filter { lanes.contains($0) }.count) / CGFloat(lanes.count)
    }

    private var pulseColors: [Color] {
        let completed = day.completedLanes.filter { lanes.contains($0) }
        if completed.isEmpty {
            return [AuroraTheme.alabaster.opacity(0.14), AuroraTheme.alabaster.opacity(0.08)]
        }
        return completed.map { AuroraTheme.accent(for: $0) }
    }
}

private enum StatsInlineDetail {
    case reports
    case lanes
}

enum StatsAdaptiveDensity: Equatable {
    case compact
    case comfortable

    init(height: CGFloat, dynamicTypeSize: DynamicTypeSize) {
        if height < 780 || dynamicTypeSize.isAccessibilitySize {
            self = .compact
        } else {
            self = .comfortable
        }
    }

    var horizontalPadding: CGFloat { self == .compact ? 12 : 16 }
    var topPadding: CGFloat { self == .compact ? 8 : 12 }
    var sectionSpacing: CGFloat { self == .compact ? 9 : 12 }
    var heroSpacing: CGFloat { self == .compact ? 10 : 12 }
    var detailSpacing: CGFloat { self == .compact ? 8 : 10 }
    var panelSpacing: CGFloat { self == .compact ? 8 : 10 }
    var outerPadding: CGFloat { self == .compact ? 11 : 13 }
    var innerPadding: CGFloat { self == .compact ? 9 : 11 }
    var corePadding: CGFloat { self == .compact ? 10 : 12 }
    var coreSpacing: CGFloat { self == .compact ? 8 : 10 }
    var auraHeight: CGFloat { self == .compact ? 236 : 268 }
    var auraTrackWidth: CGFloat { self == .compact ? 14 : 16 }
    var auraVerticalPadding: CGFloat { self == .compact ? 10 : 12 }
    var coreScoreSize: CGFloat { self == .compact ? 62 : 76 }
    var primaryMissionHeight: CGFloat { self == .compact ? 94 : 104 }
    var secondaryMissionHeight: CGFloat { self == .compact ? 43 : 48 }
    var pulseHeight: CGFloat { self == .compact ? 104 : 122 }
    var signalDockHeight: CGFloat { self == .compact ? 118 : 132 }
    var proofColumnHeight: CGFloat { self == .compact ? 42 : 50 }
    var proofSegmentHeight: CGFloat { self == .compact ? 6 : 7 }
    var metricMinimumWidth: CGFloat { self == .compact ? 76 : 92 }
    var correctionLineLimit: Int { self == .compact ? 1 : 2 }
    var calloutLineLimit: Int { self == .compact ? 2 : 3 }
    var reportLimit: Int { self == .compact ? 2 : 3 }
}

private struct StatsDetailPill: View {
    let title: String
    let value: String
    let symbolName: String
    let accent: Color
    let isActive: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 9) {
                Image(systemName: symbolName)
                    .font(.caption.weight(.black))
                    .foregroundStyle(accent)
                    .frame(width: 24, height: 24)
                    .background(accent.opacity(0.10), in: Circle())

                VStack(alignment: .leading, spacing: 1) {
                    Text(title)
                        .font(.caption.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                    Text(value)
                        .font(.caption2.monospacedDigit().weight(.bold))
                        .foregroundStyle(AuroraTheme.secondaryText)
                }

                Spacer(minLength: 0)

                Image(systemName: isActive ? "chevron.up" : "chevron.down")
                    .font(.caption2.weight(.black))
                    .foregroundStyle(AuroraTheme.tertiaryText)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 9)
            .background(AuroraTheme.alabaster.opacity(isActive ? 0.095 : 0.055), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(isActive ? accent.opacity(0.34) : AuroraTheme.alabaster.opacity(0.09), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
    }
}

private struct PerformanceReportsInlinePanel: View {
    let reports: [ComebackReportCardSummary]
    let density: StatsAdaptiveDensity
    let onOpenReport: (ComebackReportCardSummary) -> Void
    let onClose: () -> Void

    var body: some View {
        StatsDetailBubbleChrome(
            title: "Report Cards",
            subtitle: "Open a card only when you want the full signal and correction.",
            symbolName: "doc.text.magnifyingglass",
            accent: AuroraTheme.cyan,
            onClose: onClose
        ) {
            VStack(spacing: 10) {
                ForEach(reports.prefix(density.reportLimit)) { report in
                    PerformanceReportCardView(report: report) {
                        onOpenReport(report)
                    }
                }
            }
        }
    }
}

private struct LaneProgressInlinePanel: View {
    let summary: ComebackSignalSummary
    let profile: RebuildProfile
    let density: StatsAdaptiveDensity
    let onClose: () -> Void

    var body: some View {
        StatsDetailBubbleChrome(
            title: "Lane Progress",
            subtitle: "Proof balance first, lifetime XP second.",
            symbolName: "chart.bar.xaxis",
            accent: AuroraTheme.mint,
            onClose: onClose
        ) {
            VStack(alignment: .leading, spacing: density.detailSpacing) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Seven-Day Balance")
                        .font(.subheadline.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)

                    ForEach(summary.laneSummaries) { lane in
                        PerformanceBalanceBar(lane: lane)
                    }
                }
                .padding(12)
                .background(AuroraTheme.alabaster.opacity(0.08), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(AuroraTheme.alabaster.opacity(0.10), lineWidth: 1)
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("Lifetime XP")
                        .font(.subheadline.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)

                    ForEach(AthleteStat.allCases) { stat in
                        StatProgressRow(stat: stat, xp: profile.xp(for: stat))
                    }
                }
            }
        }
    }
}

private struct StatsDetailBubbleChrome<Content: View>: View {
    let title: String
    let subtitle: String
    let symbolName: String
    let accent: Color
    let onClose: () -> Void
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: symbolName)
                    .font(.caption.weight(.black))
                    .foregroundStyle(accent)
                    .frame(width: 30, height: 30)
                    .background(accent.opacity(0.14), in: Circle())

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.headline.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                    Text(subtitle)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AuroraTheme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 0)

                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.caption.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                        .frame(width: 32, height: 32)
                        .background(AuroraTheme.alabaster.opacity(0.10), in: Circle())
                }
                .buttonStyle(.plain)
            }

            content
        }
        .padding(14)
        .background(AuroraTheme.obsidian.opacity(0.97), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(accent.opacity(0.28), lineWidth: 1)
        }
        .shadow(color: Color.black.opacity(0.24), radius: 18, y: 10)
        .transition(.asymmetric(
            insertion: .opacity.combined(with: .scale(scale: 0.975, anchor: .center)),
            removal: .opacity.combined(with: .scale(scale: 0.985, anchor: .center))
        ))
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
