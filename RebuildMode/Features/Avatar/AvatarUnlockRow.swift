import SwiftUI

struct AvatarUnlockRow: View {
    let unlock: AvatarUnlock
    let currentXP: Int

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: unlock.isUnlocked ? "lock.open.fill" : "lock.fill")
                .font(.title3)
                .foregroundStyle(unlock.isUnlocked ? AuroraTheme.mint : AuroraTheme.tertiaryText)
                .frame(width: 34, height: 34)
                .background(.white.opacity(0.08), in: Circle())

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(unlock.name)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AuroraTheme.primaryText)
                    Spacer()
                    Text("\(min(currentXP, unlock.requiredXP))/\(unlock.requiredXP)")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AuroraTheme.secondaryText)
                }

                Text(unlock.description)
                    .font(.caption)
                    .foregroundStyle(AuroraTheme.secondaryText)

                SwiftUI.ProgressView(
                    value: Double(min(currentXP, unlock.requiredXP)),
                    total: Double(unlock.requiredXP)
                )
                .tint(unlock.isUnlocked ? AuroraTheme.mint : AuroraTheme.cyan)
            }
        }
        .padding(12)
        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(.white.opacity(0.10), lineWidth: 1)
        }
    }
}

#Preview {
    AvatarUnlockRow(
        unlock: AvatarUnlock(
            name: "Training Wraps",
            description: "Unlocked by showing up for strength work.",
            requiredStat: .strength,
            requiredXP: 200
        ),
        currentXP: 120
    )
    .padding()
}
