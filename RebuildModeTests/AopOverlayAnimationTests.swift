import XCTest
@testable import RebuildMode

final class AopOverlayAnimationTests: XCTestCase {
    func testPromotedAnimationsUseCleanOverlayFrames() {
        let idle = AopOverlayAnimationDefinition.definition(for: .idleEdge)
        let walk = AopOverlayAnimationDefinition.definition(for: .edgeWalk)

        XCTAssertEqual(idle.frameNames, [
            "AopOverlayIdleEdge01",
            "AopOverlayIdleEdge02",
            "AopOverlayIdleEdge03"
        ])
        XCTAssertEqual(walk.frameNames, [
            "AopOverlayEdgeWalk01",
            "AopOverlayEdgeWalk02",
            "AopOverlayEdgeWalk03",
            "AopOverlayEdgeWalk04",
            "AopOverlayEdgeWalk05",
            "AopOverlayEdgeWalk06"
        ])
    }

    func testHeldBackAnimationsUseExistingFallbackPoseFrames() {
        let heldBackAnimations: [AopOverlayAnimation] = [
            .peekInspect,
            .pointDirect,
            .arrive,
            .exit
        ]

        for animation in heldBackAnimations {
            let definition = AopOverlayAnimationDefinition.definition(for: animation)

            XCTAssertEqual(definition.frameNames, definition.fallbackPose.animationFrameNames)
            XCTAssertFalse(definition.frameNames.isEmpty)
        }
    }

    func testReducedMotionUsesFirstFrame() {
        let definition = AopOverlayAnimationDefinition.definition(for: .edgeWalk)

        XCTAssertEqual(
            definition.frameName(at: Date(timeIntervalSinceReferenceDate: 20), reduceMotion: true),
            "AopOverlayEdgeWalk01"
        )
    }

    func testPingPongPlaybackMovesForwardThenBackward() {
        let definition = AopOverlayAnimationDefinition.definition(for: .idleEdge)

        let frames = (0...4).map {
            definition.frameName(
                at: Date(timeIntervalSinceReferenceDate: TimeInterval($0) * definition.defaultFrameDuration),
                reduceMotion: false
            )
        }

        XCTAssertEqual(frames, [
            "AopOverlayIdleEdge01",
            "AopOverlayIdleEdge02",
            "AopOverlayIdleEdge03",
            "AopOverlayIdleEdge02",
            "AopOverlayIdleEdge01"
        ])
    }

    func testOneShotPlaybackUsesAnimationStartTime() {
        let definition = AopOverlayAnimationDefinition(
            animation: .arrive,
            label: "Arrive",
            frameNames: ["Arrive01", "Arrive02", "Arrive03"],
            defaultFrameDuration: 0.2,
            playbackMode: .oneShot,
            anchor: AopOverlayAnchor(x: 0.5, y: 0.9, meaning: "test anchor"),
            fallbackPose: .idle
        )
        let startedAt = Date(timeIntervalSinceReferenceDate: 100)

        XCTAssertEqual(
            definition.frameName(at: startedAt.addingTimeInterval(0.1), reduceMotion: false, startedAt: startedAt),
            "Arrive01"
        )
        XCTAssertEqual(
            definition.frameName(at: startedAt.addingTimeInterval(0.4), reduceMotion: false, startedAt: startedAt),
            "Arrive03"
        )
    }
}
