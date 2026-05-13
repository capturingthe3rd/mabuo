import SwiftUI

struct TodayHeroStatusView: View {
    let profile: RebuildProfile
    let nextProtocol: String
    let isBooting: Bool
    let onBootComplete: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            if isBooting {
                VStack(spacing: 14) {
                    Text("MABUO BOOT")
                        .font(.caption.weight(.black))
                        .tracking(1.4)
                        .foregroundStyle(AuroraTheme.tertiaryText)

                    SystemBootText(onComplete: onBootComplete)
                        .frame(minHeight: 64)

                    HStack(spacing: 8) {
                        statusChip("Readiness")
                        statusChip("Training")
                        statusChip("Fuel")
                        statusChip("Recovery")
                    }
                    .opacity(0.78)
                }
                .frame(maxWidth: .infinity)
                .transition(.opacity.combined(with: .scale(scale: 0.98)))
            } else {
                VStack(spacing: 10) {
                    Text("Today Command")
                        .font(.caption.weight(.black))
                        .tracking(1.4)
                        .foregroundStyle(AuroraTheme.cyan)

                    Text("Next protocol:\n\(nextProtocol)")
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(AuroraTheme.primaryText)
                        .lineSpacing(2)
                        .minimumScaleFactor(0.76)

                    Text("Recover, review, and keep the streak alive.")
                        .font(.subheadline.weight(.semibold))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(AuroraTheme.secondaryText)
                }
                .frame(maxWidth: .infinity)
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            }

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
                    Text(nextProtocol)
                        .font(.subheadline.weight(.bold))
                        .multilineTextAlignment(.trailing)
                        .lineLimit(2)
                        .minimumScaleFactor(0.82)
                        .foregroundStyle(AuroraTheme.primaryText)
                }
                .frame(maxWidth: 210, alignment: .trailing)
            }
            .padding(14)
            .background(AuroraTheme.alabaster.opacity(0.055), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(AuroraTheme.alabaster.opacity(0.10), lineWidth: 1)
            }

            ProgressView(value: Double(profile.bodyRebuiltPercent), total: 100)
                .tint(AuroraTheme.cyan)
        }
        .padding(.vertical, 12)
        .animation(.smooth(duration: 0.32), value: isBooting)
    }

    private func statusChip(_ title: String) -> some View {
        Text(title)
            .font(.caption2.weight(.black))
            .foregroundStyle(AuroraTheme.secondaryText)
            .padding(.horizontal, 8)
            .frame(height: 24)
            .background(AuroraTheme.alabaster.opacity(0.055), in: Capsule())
            .overlay {
                Capsule()
                    .stroke(AuroraTheme.alabaster.opacity(0.09), lineWidth: 1)
            }
    }
}
