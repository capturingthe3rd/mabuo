import SwiftUI

struct AopUnlockVaultView: View {
    @Environment(\.dismiss) private var dismiss
    let profile: RebuildProfile
    var onOpenCore: (() -> Void)?
    var onOpenLoadout: (() -> Void)?
    @State private var isShowingCore = false
    @State private var selectedCategory: AopVaultCategory = .operatorSkills

    private var unlocks: [AvatarUnlock] {
        AopProgressionCatalog.unlocks(for: profile)
    }

    var body: some View {
        ZStack {
            AuroraPageBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    AopLabNavigationBar(
                        leadingTitle: "Loadout Lab",
                        leadingSystemImage: "chevron.left",
                        onLeading: openLoadout
                    ) {
                        Button(action: openCore) {
                            Label("Aop Core", systemImage: "person.crop.square.filled.and.at.rectangle")
                        }
                        .buttonStyle(.plain)
                    }

                    MabuoVisualHeaderSurface(
                        eyebrow: "Unlock Vault",
                        title: "Hidden Lab Vault",
                        subtitle: "No currency. Aop upgrades unlock from workouts, meals, recovery check-ins, streaks, quests, ranks, and comeback milestones.",
                        accent: AuroraTheme.gold
                    ) {
                        Image(systemName: "lock.open.trianglebadge.exclamationmark")
                            .font(.title2.weight(.black))
                            .foregroundStyle(AuroraTheme.gold)
                            .frame(width: 48, height: 48)
                            .background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }

                    Text("Sprite anchor: \(AopProgressionCatalog.spriteProductionAnchorPath)")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(AuroraTheme.tertiaryText)
                        .fixedSize(horizontal: false, vertical: true)

                    MabuoGlassSegmentedControl(
                        options: AopVaultCategory.allCases,
                        selection: $selectedCategory,
                        title: \.rawValue
                    )

                    vaultContent
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 34)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(isPresented: $isShowingCore) {
            AopCoreChamberView(profile: profile)
        }
    }

    private func openCore() {
        if let onOpenCore {
            onOpenCore()
        } else {
            isShowingCore = true
        }
    }

    private func openLoadout() {
        if let onOpenLoadout {
            onOpenLoadout()
        } else {
            dismiss()
        }
    }

    @ViewBuilder
    private var vaultContent: some View {
        if selectedCategory == .animations {
            AopAnimationLibraryGrid(animations: AopProgressionCatalog.animations(for: profile))
        } else if selectedCategory == .operatorSkills {
            AopOperatorVaultGrid(skills: AopProgressionCatalog.operatorSkills(for: profile))
        } else {
            AopVaultUnlockGrid(unlocks: unlocks.filter { selectedCategory.includes($0.type) }, profile: profile)
        }
    }
}

enum AopVaultCategory: String, CaseIterable, Identifiable {
    case gear = "Gear"
    case accessories = "Accessories"
    case animations = "Animations"
    case operatorSkills = "Operator"
    case titles = "Titles"
    case aura = "Aura"
    case chambers = "Chambers"

    var id: String { rawValue }

    func includes(_ type: AvatarUnlock.UnlockType) -> Bool {
        switch self {
        case .gear:
            return type == .gear
        case .accessories:
            return type == .accessory
        case .animations:
            return type == .animation || type == .pose
        case .operatorSkills:
            return type == .operatorSkill
        case .titles:
            return type == .title
        case .aura:
            return type == .aura
        case .chambers:
            return type == .chamber
        }
    }
}

private struct AopVaultUnlockGrid: View {
    let unlocks: [AvatarUnlock]
    let profile: RebuildProfile

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 152), spacing: 10)], spacing: 10) {
            ForEach(unlocks) { unlock in
                AopVaultCard(
                    title: unlock.name,
                    subtitle: unlock.description,
                    footer: "\(min(profile.xp(for: unlock.requiredStat), unlock.requiredXP))/\(unlock.requiredXP) \(unlock.requiredStat.rawValue) XP",
                    isUnlocked: unlock.isUnlocked
                )
            }
        }
    }
}

private struct AopOperatorVaultGrid: View {
    let skills: [AopOperatorSkill]

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 152), spacing: 10)], spacing: 10) {
            ForEach(skills) { skill in
                AopVaultCard(
                    title: skill.name,
                    subtitle: skill.behavior,
                    footer: skill.isUnlocked ? "Functional skill online" : "Locked functional behavior",
                    isUnlocked: skill.isUnlocked
                )
            }
        }
    }
}

private struct AopAnimationLibraryGrid: View {
    let animations: [AopAnimationDefinition]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Animation Library")
                .font(.headline.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 152), spacing: 10)], spacing: 10) {
                ForEach(animations) { animation in
                    AopVaultCard(
                        title: animation.name,
                        subtitle: animation.appPlacement,
                        footer: animation.category.rawValue,
                        isUnlocked: animation.isUnlocked
                    )
                }
            }
        }
    }
}

private struct AopVaultCard: View {
    let title: String
    let subtitle: String
    let footer: String
    let isUnlocked: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: isUnlocked ? "checkmark.seal.fill" : "lock.fill")
                .font(.headline.weight(.bold))
                .foregroundStyle(isUnlocked ? AuroraTheme.mint : AuroraTheme.tertiaryText)

            Text(title)
                .font(.subheadline.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)
                .lineLimit(2)
                .minimumScaleFactor(0.78)

            Text(subtitle)
                .font(.caption2)
                .foregroundStyle(AuroraTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 0)

            Text(footer)
                .font(.caption2.weight(.black))
                .foregroundStyle(isUnlocked ? AuroraTheme.mint : AuroraTheme.tertiaryText)
        }
        .frame(maxWidth: .infinity, minHeight: 154, alignment: .topLeading)
        .padding(12)
        .background(.white.opacity(isUnlocked ? 0.11 : 0.06), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke((isUnlocked ? AuroraTheme.mint : Color.white).opacity(0.14), lineWidth: 1)
        }
    }
}

#Preview {
    NavigationStack {
        AopUnlockVaultView(profile: RebuildProfile(strengthXP: 240, engineXP: 150, fuelXP: 190, recoveryXP: 170, disciplineXP: 260))
    }
}
