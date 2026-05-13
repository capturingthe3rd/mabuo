import XCTest
@testable import RebuildMode

final class PACCommandPresenceTests: XCTestCase {
    func testBalancedVoiceModeIsDefaultJarvisStyle() {
        XCTAssertEqual(PACVoiceMode.defaultMode, .balanced)
        XCTAssertEqual(PACVoiceMode.balanced.title, "Balanced")
        XCTAssertTrue(PACVoiceMode.balanced.detail.localizedCaseInsensitiveContains("quiet"))
    }

    func testListeningPolicyDefaultsToTapToTalk() {
        XCTAssertEqual(PACListeningPolicy.defaultPolicy, .tapToTalk)
        XCTAssertTrue(PACListeningPolicy.tapToTalk.detail.localizedCaseInsensitiveContains("control"))
    }

    func testPresenceStateLabelsMatchOrbStates() {
        XCTAssertEqual(PACPresenceState.online.title, "Online")
        XCTAssertEqual(PACPresenceState.listening.symbolName, "waveform")
        XCTAssertEqual(PACPresenceState.timing.title, "Timing")
        XCTAssertEqual(PACPresenceState.muted.title, "Quiet")
    }

    func testContextCueUsesTrainingDataWhenWorkoutIsQueued() {
        let cue = PACCommandCue.today(
            readinessScore: 78,
            nextWorkoutTitle: "Upper Rebuild",
            mealCount: 2,
            rank: "D"
        )

        XCTAssertEqual(cue.state, .online)
        XCTAssertEqual(cue.context, .today)
        XCTAssertTrue(cue.headline.localizedCaseInsensitiveContains("Upper"))
        XCTAssertTrue(cue.detail.localizedCaseInsensitiveContains("78"))
    }

    func testWorkoutCueSwitchesToLoggingWhenSetIsRecorded() {
        let cue = PACCommandCue.workout(
            completedSets: 3,
            targetSets: 12,
            timerPhase: "Rest",
            didJustLogSet: true
        )

        XCTAssertEqual(cue.state, .logging)
        XCTAssertTrue(cue.headline.localizedCaseInsensitiveContains("recorded"))
        XCTAssertTrue(cue.detail.localizedCaseInsensitiveContains("3/12"))
    }
}
