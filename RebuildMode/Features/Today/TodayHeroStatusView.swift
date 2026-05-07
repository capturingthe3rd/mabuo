import SwiftUI

struct TodayHeroStatusView: View {
    let profile: RebuildProfile
    let nextAction: String

    var body: some View {
        VStack(spacing: 18) {
            VStack(spacing: 8) {
                Text("Good morning, Paolo")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AuroraTheme.secondaryText)

                Text("Mabuo is\nonline.")
                    .font(.system(size: 36, weight: .medium, design: .rounded))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(AuroraTheme.primaryText)
                    .lineSpacing(2)
                    .minimumScaleFactor(0.86)
            }
            .frame(maxWidth: .infinity)

            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Rank \(profile.rank)")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(AuroraTheme.primaryText)
                    Text("\(profile.bodyRebuiltPercent)% rebuilt")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AuroraTheme.secondaryText)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text("Next useful move")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(AuroraTheme.tertiaryText)
                    Text(nextAction)
                        .font(.subheadline.weight(.bold))
                        .lineLimit(1)
                        .foregroundStyle(AuroraTheme.primaryText)
                }
            }
            .padding(14)
            .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(.white.opacity(0.12), lineWidth: 1)
            }

            ProgressView(value: Double(profile.bodyRebuiltPercent), total: 100)
                .tint(AuroraTheme.cyan)
        }
        .padding(.vertical, 12)
    }
}
