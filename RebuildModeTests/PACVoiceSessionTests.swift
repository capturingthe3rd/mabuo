import XCTest
@testable import RebuildMode

@MainActor
final class PACVoiceSessionTests: XCTestCase {
    func testTapToTalkStartsListeningWhenPolicyAllowsIt() {
        let speaker = SpyPACSpeaker()
        let controller = PACVoiceSessionController(speaker: speaker)

        controller.startTapToTalk(policy: .tapToTalk)

        XCTAssertEqual(controller.presenceState, .listening)
        XCTAssertEqual(controller.statusText, "Listening")
        XCTAssertTrue(speaker.spokenTexts.isEmpty)
    }

    func testTapToTalkStaysMutedWhenPolicyIsMuted() {
        let speaker = SpyPACSpeaker()
        let controller = PACVoiceSessionController(speaker: speaker)

        controller.startTapToTalk(policy: .muted)

        XCTAssertEqual(controller.presenceState, .muted)
        XCTAssertEqual(controller.statusText, "PAC is muted")
        XCTAssertTrue(speaker.spokenTexts.isEmpty)
    }

    func testResolvedCommandSpeaksConciseResponseAndReturnsOnline() async {
        let speaker = SpyPACSpeaker()
        let controller = PACVoiceSessionController(speaker: speaker)
        let baseCue = PACCommandCue.today(
            readinessScore: 82,
            nextWorkoutTitle: "Upper Mabuo",
            mealCount: 1,
            rank: "D"
        )

        controller.startTapToTalk(policy: .tapToTalk)
        controller.resolveTapToTalk(
            transcript: "what is next",
            baseCue: baseCue,
            voiceMode: .balanced,
            policy: .tapToTalk
        )

        XCTAssertEqual(controller.presenceState, .thinking)

        try? await Task.sleep(for: .milliseconds(160))

        XCTAssertEqual(controller.presenceState, .online)
        XCTAssertEqual(controller.statusText, "Ready")
        XCTAssertEqual(speaker.spokenTexts, ["Upper Mabuo is queued. Readiness is 82 percent."])
    }

    func testCoachModeAddsMoreGuidanceToSetRecordedCue() {
        let speaker = SpyPACSpeaker()
        let controller = PACVoiceSessionController(speaker: speaker)
        let cue = PACCommandCue.workout(
            completedSets: 4,
            targetSets: 12,
            timerPhase: "Rest",
            didJustLogSet: true
        )

        controller.speak(cue, voiceMode: .coach, policy: .tapToTalk)

        XCTAssertEqual(controller.presenceState, .online)
        XCTAssertEqual(
            speaker.spokenTexts,
            ["Set recorded. 4 of 12 sets banked. Breathe, reset, and keep the next rep clean."]
        )
    }

    func testMinimalModeSuppressesNonEssentialDailyCue() {
        let speaker = SpyPACSpeaker()
        let controller = PACVoiceSessionController(speaker: speaker)
        let cue = PACCommandCue.today(
            readinessScore: 72,
            nextWorkoutTitle: "Lower Mabuo",
            mealCount: 0,
            rank: "D"
        )

        controller.speak(cue, voiceMode: .minimal, policy: .tapToTalk)

        XCTAssertEqual(controller.presenceState, .online)
        XCTAssertTrue(speaker.spokenTexts.isEmpty)
    }
}

@MainActor
private final class SpyPACSpeaker: PACSpeaking {
    private(set) var spokenTexts: [String] = []

    func speak(_ text: String, completion: @escaping () -> Void) {
        spokenTexts.append(text)
        completion()
    }

    func stop() {}
}
