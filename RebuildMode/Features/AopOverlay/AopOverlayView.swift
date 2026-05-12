import SwiftUI

struct AopOverlayView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let state: AopOverlayState
    var edgeOverride: AopOverlayEdge?

    var body: some View {
        GeometryReader { proxy in
            let edge = edgeOverride ?? state.edge
            let position = position(for: edge, in: proxy.size)
            let animationDefinition = state.animation.map(AopOverlayAnimationDefinition.definition)

            ZStack(alignment: .topLeading) {
                if let bubble = state.bubble {
                    Text(bubble)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AuroraTheme.primaryText)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 9)
                        .background(.black.opacity(0.54), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(.white.opacity(0.16), lineWidth: 1)
                        }
                        .frame(width: 150, alignment: .trailing)
                        .position(x: bubbleX(for: edge, avatarX: position.x), y: max(58, position.y - 38))
                }

                AnimatedAopOverlayFrame(
                    animationDefinition: animationDefinition,
                    fallbackFrameNames: state.pose.animationFrameNames,
                    fallbackFrameDuration: state.pose.frameDuration,
                    isAnimationEnabled: !reduceMotion
                )
                .frame(width: 72, height: 72)
                .position(position)
            }
            .allowsHitTesting(false)
        }
        .accessibilityHidden(true)
    }

    private func position(for edge: AopOverlayEdge, in size: CGSize) -> CGPoint {
        let inset: CGFloat = 42

        switch edge {
        case .topLeading:
            return CGPoint(x: inset, y: 124)
        case .topTrailing:
            return CGPoint(x: size.width - inset, y: 124)
        case .midLeading:
            return CGPoint(x: inset, y: size.height * 0.56)
        case .midTrailing:
            return CGPoint(x: size.width - inset, y: size.height * 0.56)
        case .bottomLeading:
            return CGPoint(x: inset, y: max(100, size.height - 126))
        case .bottomCenter:
            return CGPoint(x: size.width / 2, y: max(100, size.height - 92))
        case .bottomTrailing:
            return CGPoint(x: size.width - inset, y: max(100, size.height - 126))
        }
    }

    private func bubbleX(for edge: AopOverlayEdge, avatarX: CGFloat) -> CGFloat {
        switch edge {
        case .topLeading, .midLeading, .bottomLeading:
            return avatarX + 86
        case .topTrailing, .midTrailing, .bottomTrailing:
            return avatarX - 86
        case .bottomCenter:
            return avatarX
        }
    }
}

private struct AnimatedAopOverlayFrame: View {
    let animationDefinition: AopOverlayAnimationDefinition?
    let fallbackFrameNames: [String]
    let fallbackFrameDuration: TimeInterval
    let isAnimationEnabled: Bool

    @State private var animationStartedAt = Date()

    var body: some View {
        TimelineView(.animation) { context in
            Image(frameName(at: context.date))
                .resizable()
                .scaledToFit()
                .shadow(color: .black.opacity(0.28), radius: 10, y: 7)
        }
        .onAppear {
            animationStartedAt = Date()
        }
        .onChange(of: animationDefinition?.animation) { _, _ in
            animationStartedAt = Date()
        }
    }

    private func frameName(at date: Date) -> String {
        if let animationDefinition {
            return animationDefinition.frameName(
                at: date,
                reduceMotion: !isAnimationEnabled,
                startedAt: animationStartedAt
            )
        }

        let frameNames = fallbackFrameNames
        guard isAnimationEnabled, frameNames.count > 1 else {
            return frameNames.first ?? "AopIdleFront"
        }

        let duration = max(fallbackFrameDuration, 0.1)
        let frameIndex = Int(date.timeIntervalSinceReferenceDate / duration) % frameNames.count
        return frameNames[frameIndex]
    }
}
