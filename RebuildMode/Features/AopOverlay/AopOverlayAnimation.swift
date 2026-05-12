import CoreGraphics
import Foundation

enum AopOverlayAnimation: String, CaseIterable, Codable, Equatable, Identifiable {
    case peekInspect
    case pointDirect
    case edgeWalk
    case idleEdge
    case arrive
    case exit
    case jumpDrop
    case climb
    case teleportPhase
    case screenTraverse
    case thinking
    case alert
    case celebrateAssist
    case guideUser
    case scanUI

    var id: String { rawValue }
}

enum AopOverlayPlaybackMode: String, Codable, Equatable {
    case loop
    case oneShot
    case pingPong
    case holdLast
}

struct AopOverlayAnchor: Codable, Equatable {
    let x: CGFloat
    let y: CGFloat
    let meaning: String
}

struct AopOverlayAnimationDefinition: Codable, Equatable {
    let animation: AopOverlayAnimation
    let label: String
    let frameNames: [String]
    let defaultFrameDuration: TimeInterval
    let playbackMode: AopOverlayPlaybackMode
    let anchor: AopOverlayAnchor
    let fallbackPose: AvatarPose

    static func definition(for animation: AopOverlayAnimation) -> AopOverlayAnimationDefinition {
        switch animation {
        case .idleEdge:
            return .init(
                animation: animation,
                label: "Idle Edge",
                frameNames: promotedFrames(prefix: "AopOverlayIdleEdge", count: 3),
                defaultFrameDuration: 0.8,
                playbackMode: .pingPong,
                anchor: .bottomCenter,
                fallbackPose: .idle
            )
        case .edgeWalk:
            return .init(
                animation: animation,
                label: "Edge Walk",
                frameNames: promotedFrames(prefix: "AopOverlayEdgeWalk", count: 6),
                defaultFrameDuration: 0.14,
                playbackMode: .loop,
                anchor: .footContact,
                fallbackPose: .run
            )
        case .peekInspect:
            return fallback(animation, label: "Peek Inspect", fallbackPose: .coach)
        case .pointDirect:
            return fallback(animation, label: "Point Direct", fallbackPose: .coach)
        case .arrive:
            return fallback(animation, label: "Arrive", fallbackPose: .idle)
        case .exit:
            return fallback(animation, label: "Exit", fallbackPose: .idle)
        case .jumpDrop:
            return fallback(animation, label: "Jump Drop", fallbackPose: .run)
        case .climb:
            return fallback(animation, label: "Climb", fallbackPose: .run)
        case .teleportPhase:
            return fallback(animation, label: "Teleport Phase", fallbackPose: .powerUp)
        case .screenTraverse:
            return fallback(animation, label: "Screen Traverse", fallbackPose: .run)
        case .thinking:
            return fallback(animation, label: "Thinking", fallbackPose: .coach)
        case .alert:
            return fallback(animation, label: "Alert", fallbackPose: .coach)
        case .celebrateAssist:
            return fallback(animation, label: "Celebrate Assist", fallbackPose: .celebrate)
        case .guideUser:
            return fallback(animation, label: "Guide User", fallbackPose: .coach)
        case .scanUI:
            return fallback(animation, label: "Scan UI", fallbackPose: .mealCheckin)
        }
    }

    func frameName(at date: Date, reduceMotion: Bool, startedAt: Date? = nil) -> String {
        guard reduceMotion == false, frameNames.count > 1 else {
            return frameNames.first ?? fallbackPose.assetName
        }

        let duration = max(defaultFrameDuration, 0.1)
        let elapsedTime = max(0, date.timeIntervalSince(startedAt ?? Date(timeIntervalSinceReferenceDate: 0)))
        let rawIndex = Int(elapsedTime / duration)

        switch playbackMode {
        case .loop:
            return frameNames[rawIndex % frameNames.count]
        case .pingPong:
            let cycle = max(1, (frameNames.count * 2) - 2)
            let cycleIndex = rawIndex % cycle
            let index = cycleIndex < frameNames.count ? cycleIndex : cycle - cycleIndex
            return frameNames[index]
        case .oneShot, .holdLast:
            return frameNames[min(rawIndex, frameNames.count - 1)]
        }
    }

    private static func promotedFrames(prefix: String, count: Int) -> [String] {
        (1...count).map { "\(prefix)\(String(format: "%02d", $0))" }
    }

    private static func fallback(
        _ animation: AopOverlayAnimation,
        label: String,
        fallbackPose: AvatarPose
    ) -> AopOverlayAnimationDefinition {
        .init(
            animation: animation,
            label: label,
            frameNames: fallbackPose.animationFrameNames,
            defaultFrameDuration: fallbackPose.frameDuration,
            playbackMode: .loop,
            anchor: .bottomCenter,
            fallbackPose: fallbackPose
        )
    }
}

private extension AopOverlayAnchor {
    static let bottomCenter = AopOverlayAnchor(x: 0.5, y: 0.92, meaning: "bottom-center contact point")
    static let footContact = AopOverlayAnchor(x: 0.5, y: 0.94, meaning: "foot contact point")
}
