import SwiftUI
import SwiftData

struct AvatarView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var profile: RebuildProfile?
    var onAopAnchorVisibilityChanged: (Bool) -> Void = { _ in }

    private var unlocks: [AvatarUnlock] {
        [
            AvatarUnlock(
                name: "Training Wraps",
                description: "Unlocked by showing up for strength work.",
                requiredStat: .strength,
                requiredXP: 200,
                isUnlocked: activeProfile.strengthXP >= 200
            ),
            AvatarUnlock(
                name: "Fuel Aura",
                description: "Unlocked by stacking better meal ranks.",
                requiredStat: .fuel,
                requiredXP: 180,
                isUnlocked: activeProfile.fuelXP >= 180
            ),
            AvatarUnlock(
                name: "Discipline Title",
                description: "Unlocked by building a real streak.",
                requiredStat: .discipline,
                requiredXP: 250,
                isUnlocked: activeProfile.disciplineXP >= 250
            )
        ]
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AuroraPageBackground()

                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        AuroraPageHeader(
                            eyebrow: "Avatar Core",
                            title: "Aop Progression",
                            subtitle: "Your work gets a visible body before the mirror catches up.",
                            symbolName: "person.crop.circle.badge.sparkles"
                        )
                        .padding(.top, 6)

                        AvatarHeroCard(
                            profile: activeProfile,
                            onAopAnchorVisibilityChanged: onAopAnchorVisibilityChanged
                        )

                        VStack(alignment: .leading, spacing: 10) {
                            Text("Next Unlocks")
                                .font(.headline.weight(.bold))
                                .foregroundStyle(AuroraTheme.primaryText)

                            ForEach(unlocks) { unlock in
                                AvatarUnlockRow(
                                    unlock: unlock,
                                    currentXP: activeProfile.xp(for: unlock.requiredStat)
                                )
                            }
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

private struct AvatarHeroCard: View {
    let profile: RebuildProfile
    let onAopAnchorVisibilityChanged: (Bool) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .center, spacing: 16) {
                AopSpritePod(
                    pose: .celebrate,
                    label: "Aop",
                    size: 96,
                    onVisibilityChanged: onAopAnchorVisibilityChanged
                )

                VStack(alignment: .leading, spacing: 8) {
                    Text("Rank \(profile.rank)")
                        .font(.caption.weight(.black))
                        .foregroundStyle(AuroraTheme.gold)
                    Text("\(profile.bodyRebuiltPercent)% rebuilt")
                        .font(.system(size: 34, weight: .black, design: .rounded))
                        .foregroundStyle(AuroraTheme.primaryText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    Text("Every useful action pushes this form forward.")
                        .font(.caption)
                        .foregroundStyle(AuroraTheme.secondaryText)
                }
            }

            SwiftUI.ProgressView(value: Double(profile.bodyRebuiltPercent), total: 100)
                .tint(AuroraTheme.violet)
        }
        .auroraGlassCard(cornerRadius: 28, opacity: 0.13)
        .background {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [AuroraTheme.violet.opacity(0.26), AuroraTheme.magenta.opacity(0.10), .clear],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
    }
}

#Preview {
    AvatarView()
}
