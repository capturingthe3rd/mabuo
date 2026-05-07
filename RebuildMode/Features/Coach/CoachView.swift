import SwiftUI

struct CoachView: View {
    @State private var profile = SampleData.makeProfile()
    @State private var brief: CoachBrief?
    var onAopEvent: (AopOverlayEvent) -> Void = { _ in }
    var onAopAnchorVisibilityChanged: (Bool) -> Void = { _ in }
    private let coachService = CoachService()

    var body: some View {
        NavigationStack {
            ZStack {
                AuroraPageBackground()

                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        AuroraPageHeader(
                            eyebrow: "Coach OS",
                            title: "Training Program",
                            subtitle: "Log the next clean set, run your timer, and let Aop turn the work into visible progress.",
                            symbolName: "figure.strengthtraining.traditional"
                        )
                        .padding(.top, 6)

                        CoachAopOperatorCard(
                            profile: profile,
                            brief: brief,
                            onAopAnchorVisibilityChanged: onAopAnchorVisibilityChanged
                        )

                        if let brief {
                            CoachBriefCard(brief: brief)
                        } else {
                            CoachBriefLoadingCard()
                        }

                        WorkoutCardView(
                            workout: coachService.buildTodayWorkout(),
                            coachService: coachService,
                            profile: profile,
                            onAopEvent: onAopEvent
                        )
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 34)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .task {
            let generatedBrief = await coachService.generateTodayBrief(profile: profile)
            brief = generatedBrief
            onAopEvent(.coachBriefReady)
        }
    }
}

private struct CoachAopOperatorCard: View {
    let profile: RebuildProfile
    let brief: CoachBrief?
    let onAopAnchorVisibilityChanged: (Bool) -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            AopSpritePod(
                pose: brief?.avatarPose ?? .strengthTraining,
                label: "Coach",
                size: 72,
                onVisibilityChanged: onAopAnchorVisibilityChanged
            )

            VStack(alignment: .leading, spacing: 8) {
                Text("Aop is tracking the floor")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(AuroraTheme.primaryText)
                Text("Keep him near the edge: timer, set logging, and guardrails stay within reach while you train.")
                    .font(.caption)
                    .foregroundStyle(AuroraTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .auroraGlassCard(cornerRadius: 24, opacity: 0.10)
    }
}

private struct CoachBriefCard: View {
    let brief: CoachBrief

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Coach brief", systemImage: "quote.bubble.fill")
                .font(.headline)
                .foregroundStyle(AuroraTheme.primaryText)

            VStack(alignment: .leading, spacing: 6) {
                Text(brief.headline)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(AuroraTheme.primaryText)
                Text(brief.message)
                    .font(.subheadline)
                    .foregroundStyle(AuroraTheme.secondaryText)
            }

            CoachBriefRow(title: "Training", text: brief.trainingFocus, symbolName: "figure.strengthtraining.traditional")
            CoachBriefRow(title: "Fuel", text: brief.nutritionFocus, symbolName: "fork.knife")
            CoachBriefRow(title: "Recovery", text: brief.recoveryFocus, symbolName: "lungs.fill")

            Text(brief.guardrail)
                .font(.caption.weight(.semibold))
                .foregroundStyle(AuroraTheme.gold)
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AuroraTheme.gold.opacity(0.10), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .auroraGlassCard(cornerRadius: 24, opacity: 0.12)
    }
}

private struct CoachBriefRow: View {
    let title: String
    let text: String
    let symbolName: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: symbolName)
                .frame(width: 22)
                .foregroundStyle(AuroraTheme.cyan)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AuroraTheme.primaryText)
                Text(text)
                    .font(.caption)
                    .foregroundStyle(AuroraTheme.secondaryText)
            }
        }
    }
}

private struct CoachBriefLoadingCard: View {
    var body: some View {
        HStack(spacing: 10) {
            ProgressView()
                .tint(AuroraTheme.cyan)
            Text("Building today's no-BS brief...")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AuroraTheme.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .auroraGlassCard(cornerRadius: 22, opacity: 0.12)
    }
}

#Preview {
    CoachView()
}
