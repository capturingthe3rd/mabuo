import SwiftUI
import SwiftData

struct ProgressDashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var profile: RebuildProfile?

    var body: some View {
        NavigationStack {
            ZStack {
                AuroraPageBackground()

                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        AuroraPageHeader(
                            eyebrow: "Progress Grid",
                            title: "Mabuo Score",
                            subtitle: "The compounding board: strength, engine, fuel, recovery, discipline, and craft.",
                            symbolName: "chart.line.uptrend.xyaxis"
                        )

                        ProgressHeroCard(profile: activeProfile)

                        ForEach(AthleteStat.allCases) { stat in
                            StatProgressRow(stat: stat, xp: activeProfile.xp(for: stat))
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 34)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .onAppear {
                profile = PersistenceController.fetchOrCreateProfile(in: modelContext)
            }
        }
    }

    private var activeProfile: RebuildProfile {
        profile ?? SampleData.makeProfile()
    }
}

private struct ProgressHeroCard: View {
    let profile: RebuildProfile

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("\(profile.bodyRebuiltPercent)")
                        .font(.system(size: 56, weight: .black, design: .rounded))
                        .foregroundStyle(AuroraTheme.primaryText)
                    Text("body rebuilt score")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(AuroraTheme.secondaryText)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 6) {
                    Text("Rank \(profile.rank)")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(AuroraTheme.gold)
                    Text("\(profile.currentStreak)-day streak")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AuroraTheme.secondaryText)
                }
            }

            SwiftUI.ProgressView(value: Double(profile.bodyRebuiltPercent), total: 100)
                .tint(AuroraTheme.cyan)
        }
        .auroraGlassCard(cornerRadius: 28, opacity: 0.13)
    }
}

#Preview {
    ProgressDashboardView()
}
