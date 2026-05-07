import SwiftUI

struct AvatarSpriteView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let form: AvatarForm
    let rank: String
    let progress: Int
    var pose: AvatarPose = .idle

    private var avatarAsset: AvatarAsset {
        AvatarAsset(form: form, pose: pose)
    }

    var body: some View {
        VStack(spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("MABUO OPERATOR")
                        .font(.caption2.weight(.heavy))
                        .foregroundStyle(AuroraTheme.gold)
                    Text(AvatarAsset.companionName)
                        .font(.title2.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                    Text("\(form.rawValue) · Rank \(rank) · \(progress)% rebuilt")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AuroraTheme.secondaryText)
                }

                Spacer()

                Text(rank)
                    .font(.title3.weight(.black))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .frame(width: 42, height: 42)
                    .background(AuroraTheme.violet.opacity(0.24), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(.white.opacity(0.14), lineWidth: 1)
                    }
            }

            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(auraColor.opacity(0.20))
                    .frame(height: 248)
                    .blur(radius: 18)

                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                auraColor.opacity(0.22),
                                AuroraTheme.backgroundLift.opacity(0.56),
                                AuroraTheme.backgroundBase.opacity(0.40)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(height: 248)
                    .overlay {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .stroke(.white.opacity(0.12), lineWidth: 1)
                    }

                AnimatedAvatarFrame(
                    frameNames: avatarAsset.animationFrameNames,
                    frameDuration: avatarAsset.frameDuration,
                    isAnimationEnabled: !reduceMotion
                )
                .frame(maxHeight: 248)
                .frame(maxWidth: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay(alignment: .bottomLeading) {
                    Text(avatarAsset.label)
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 5)
                        .background(.black.opacity(0.55), in: Capsule())
                        .padding(10)
                }
            }

            SwiftUI.ProgressView(value: Double(progress), total: 100)
                .tint(auraColor)
        }
        .frame(maxWidth: .infinity)
        .auroraGlassCard(cornerRadius: 24, opacity: 0.11)
    }

    private var auraColor: Color {
        switch form {
        case .comeback: AuroraTheme.cyan
        case .training: AuroraTheme.mint
        case .lockedIn: AuroraTheme.violet
        case .proForm: AuroraTheme.gold
        }
    }
}

struct AopSpritePod: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let pose: AvatarPose
    var label: String? = nil
    var size: CGFloat = 74
    var onVisibilityChanged: ((Bool) -> Void)?

    var body: some View {
        ZStack(alignment: .bottom) {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            AuroraTheme.cyan.opacity(0.24),
                            AuroraTheme.violet.opacity(0.16),
                            .white.opacity(0.06)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(.white.opacity(0.14), lineWidth: 1)
                }

            AnimatedAvatarFrame(
                frameNames: pose.animationFrameNames,
                frameDuration: pose.frameDuration,
                isAnimationEnabled: !reduceMotion
            )
            .frame(width: size, height: size)
            .padding(.bottom, label == nil ? 8 : 24)
            .shadow(color: .black.opacity(0.28), radius: 10, y: 7)

            if let label {
                Text(label)
                    .font(.caption2.weight(.black))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(.black.opacity(0.58), in: Capsule())
                    .padding(.bottom, 8)
            }
        }
        .frame(width: max(size + 28, 86), height: max(size + (label == nil ? 22 : 46), 104))
        .background(visibilityReporter)
        .onPreferenceChange(AopSpritePodVisibilityKey.self) { isVisible in
            onVisibilityChanged?(isVisible)
        }
    }

    private var visibilityReporter: some View {
        GeometryReader { proxy in
            let frame = proxy.frame(in: .global)
            let viewport = UIScreen.main.bounds.insetBy(dx: 0, dy: 112)
            Color.clear.preference(
                key: AopSpritePodVisibilityKey.self,
                value: frame.intersects(viewport)
            )
        }
    }
}

private struct AopSpritePodVisibilityKey: PreferenceKey {
    static let defaultValue = false

    static func reduce(value: inout Bool, nextValue: () -> Bool) {
        value = value || nextValue()
    }
}

private struct AnimatedAvatarFrame: View {
    let frameNames: [String]
    let frameDuration: TimeInterval
    let isAnimationEnabled: Bool

    var body: some View {
        TimelineView(.animation) { context in
            Image(frameName(at: context.date))
                .resizable()
                .scaledToFit()
                .contentTransition(.opacity)
        }
    }

    private func frameName(at date: Date) -> String {
        guard isAnimationEnabled, frameNames.count > 1 else {
            return frameNames.first ?? "AopIdleFront"
        }

        let duration = max(frameDuration, 0.1)
        let frameIndex = Int(date.timeIntervalSinceReferenceDate / duration) % frameNames.count
        return frameNames[frameIndex]
    }
}

#Preview {
    AvatarSpriteView(form: .training, rank: "C", progress: 32)
        .padding()
}
