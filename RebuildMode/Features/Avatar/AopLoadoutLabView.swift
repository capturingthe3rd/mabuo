import SwiftUI
import SwiftData

struct AopLoadoutLabView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    let profile: RebuildProfile
    var onOpenCore: (() -> Void)?
    var onOpenVault: (() -> Void)?
    @State private var isShowingVault = false

    private var loadout: AopLoadoutSelection {
        AopProgressionCatalog.validLoadoutSelection(for: profile)
    }

    private var unlocks: [AvatarUnlock] {
        AopProgressionCatalog.unlocks(for: profile)
    }

    var body: some View {
        ZStack {
            AuroraPageBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    AopLabNavigationBar(
                        leadingTitle: "Aop Core",
                        leadingSystemImage: "chevron.left",
                        onLeading: openCore
                    ) {
                        Button(action: openVault) {
                            Label("Vault", systemImage: "shippingbox.and.arrow.backward.fill")
                        }
                        .buttonStyle(.plain)
                    }

                    MabuoVisualHeaderSurface(
                        eyebrow: "Loadout Lab",
                        title: "Aop Equipment Bay",
                        subtitle: "Unlocked upgrades equip here before the same Aop shows up across Mabuo.",
                        accent: AuroraTheme.cyan
                    ) {
                        Image(systemName: "slider.horizontal.3")
                            .font(.title2.weight(.black))
                            .foregroundStyle(AuroraTheme.cyan)
                            .frame(width: 48, height: 48)
                            .background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }

                    AopEquippedLoadoutCard(loadout: loadout)

                    AopLoadoutOptionSection(
                        title: "Gear / Accessories",
                        options: unlocks.filter { $0.type == .gear || $0.type == .accessory },
                        currentID: loadout.gear.id,
                        onSelect: equip
                    )

                    AopLoadoutOptionSection(
                        title: "Aura Effects",
                        options: unlocks.filter { $0.type == .aura },
                        currentID: loadout.aura.id,
                        onSelect: equip
                    )

                    AopLoadoutOptionSection(
                        title: "Titles",
                        options: unlocks.filter { $0.type == .title },
                        currentID: loadout.title.id,
                        onSelect: equip
                    )

                    AopLoadoutOptionSection(
                        title: "Chamber Style",
                        options: unlocks.filter { $0.type == .chamber },
                        currentID: loadout.chamber.id,
                        onSelect: equip
                    )

                    AopActiveSkillList(skills: loadout.operatorSkills)

                    Button(action: openVault) {
                        Label("Unlock Vault", systemImage: "shippingbox.and.arrow.backward.fill")
                            .font(.headline.weight(.black))
                            .foregroundStyle(AuroraTheme.primaryText)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(AuroraTheme.violet.opacity(0.24), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                            .overlay {
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .stroke(AuroraTheme.violet.opacity(0.36), lineWidth: 1)
                            }
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 34)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(isPresented: $isShowingVault) {
            AopUnlockVaultView(profile: profile)
        }
    }

    private func openCore() {
        if let onOpenCore {
            onOpenCore()
        } else {
            dismiss()
        }
    }

    private func openVault() {
        if let onOpenVault {
            onOpenVault()
        } else {
            isShowingVault = true
        }
    }

    private func equip(_ unlock: AvatarUnlock) {
        guard unlock.isUnlocked else { return }

        switch unlock.type {
        case .gear, .accessory:
            profile.selectedAccessoryID = unlock.id
        case .aura:
            profile.selectedAuraID = unlock.id
        case .title:
            profile.selectedTitleID = unlock.id
        case .chamber, .animation, .pose, .operatorSkill:
            break
        }

        try? modelContext.save()
    }
}

private struct AopEquippedLoadoutCard: View {
    let loadout: AopLoadoutSelection

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Equipped")
                .font(.headline.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)

            loadoutRow(title: "Gear", value: loadout.gear.name, symbol: "backpack.fill")
            loadoutRow(title: "Aura", value: loadout.aura.name, symbol: "sparkles")
            loadoutRow(title: "Title", value: loadout.title.name, symbol: "text.badge.star")
            loadoutRow(title: "Behavior", value: loadout.behaviorStyle, symbol: "point.3.connected.trianglepath.dotted")
            loadoutRow(title: "Animation", value: loadout.animationStyle, symbol: "figure.run")
            loadoutRow(title: "Chamber", value: loadout.chamber.name, symbol: "circle.hexagongrid.fill")
        }
        .auroraGlassCard(cornerRadius: 8, opacity: 0.11)
    }

    private func loadoutRow(title: String, value: String, symbol: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: symbol)
                .foregroundStyle(AuroraTheme.cyan)
                .frame(width: 24)
            Text(title)
                .font(.caption.weight(.black))
                .foregroundStyle(AuroraTheme.secondaryText)
            Spacer(minLength: 8)
            Text(value)
                .font(.caption.weight(.heavy))
                .foregroundStyle(AuroraTheme.primaryText)
                .multilineTextAlignment(.trailing)
        }
    }
}

private struct AopLoadoutOptionSection: View {
    let title: String
    let options: [AvatarUnlock]
    let currentID: String
    let onSelect: (AvatarUnlock) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.subheadline.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)

            ForEach(options) { option in
                Button {
                    onSelect(option)
                } label: {
                    AvatarUnlockRow(
                        unlock: option,
                        currentXP: option.isUnlocked ? option.requiredXP : 0,
                        isEquipped: option.id == currentID
                    )
                }
                .buttonStyle(.plain)
                .disabled(!option.isUnlocked || option.id == currentID || !isEquippable(option))
                .opacity(option.isUnlocked ? 1 : 0.58)
            }
        }
    }

    private func isEquippable(_ option: AvatarUnlock) -> Bool {
        switch option.type {
        case .gear, .accessory, .aura, .title:
            true
        case .chamber, .animation, .pose, .operatorSkill:
            false
        }
    }
}

private struct AopActiveSkillList: View {
    let skills: [AopOperatorSkill]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Current Operator Skills")
                .font(.subheadline.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)

            if skills.isEmpty {
                Text("Operator skills are visible in the Vault until Paolo unlocks the first functional behavior.")
                    .font(.caption)
                    .foregroundStyle(AuroraTheme.secondaryText)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            } else {
                ForEach(skills) { skill in
                    Label(skill.name, systemImage: "bolt.badge.checkmark.fill")
                        .font(.caption.weight(.black))
                        .foregroundStyle(AuroraTheme.mint)
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(.white.opacity(0.09), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
            }
        }
    }
}

struct AopLabNavigationBar<Trailing: View>: View {
    let leadingTitle: String
    let leadingSystemImage: String
    let onLeading: () -> Void
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        HStack {
            Button(action: onLeading) {
                Label(leadingTitle, systemImage: leadingSystemImage)
                    .font(.caption.weight(.black))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .padding(.horizontal, 12)
                    .frame(height: 38)
                    .background(.white.opacity(0.10), in: Capsule())
            }
            .buttonStyle(.plain)

            Spacer()

            trailing()
                .font(.caption.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)
                .padding(.horizontal, 12)
                .frame(height: 38)
                .background(AuroraTheme.violet.opacity(0.22), in: Capsule())
        }
    }
}

#Preview {
    NavigationStack {
        AopLoadoutLabView(profile: RebuildProfile(strengthXP: 240, fuelXP: 190, recoveryXP: 170, disciplineXP: 260))
    }
}
