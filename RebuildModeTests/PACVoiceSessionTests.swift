import AVFoundation
import XCTest
@testable import RebuildMode

@MainActor
final class PACVoiceSessionTests: XCTestCase {
    func testTapToTalkStartsListeningWhenPolicyAllowsIt() {
        let speaker = SpyPACSpeaker()
        let controller = PACVoiceSessionController(speaker: speaker, speechRecognizer: SpyPACSpeechRecognizer(transcript: ""))

        controller.startTapToTalk(policy: .tapToTalk)

        XCTAssertEqual(controller.presenceState, .listening)
        XCTAssertEqual(controller.statusText, "Listening")
        XCTAssertTrue(speaker.spokenTexts.isEmpty)
    }

    func testTapToTalkStaysMutedWhenPolicyIsMuted() {
        let speaker = SpyPACSpeaker()
        let controller = PACVoiceSessionController(speaker: speaker, speechRecognizer: SpyPACSpeechRecognizer(transcript: ""))

        controller.startTapToTalk(policy: .muted)

        XCTAssertEqual(controller.presenceState, .muted)
        XCTAssertEqual(controller.statusText, "PAC is muted")
        XCTAssertTrue(speaker.spokenTexts.isEmpty)
    }

    func testResolvedCommandSpeaksConciseResponseAndReturnsOnline() async {
        let speaker = SpyPACSpeaker()
        let controller = PACVoiceSessionController(speaker: speaker, speechRecognizer: SpyPACSpeechRecognizer(transcript: "what is next"))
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

    func testCommandResponseAnswersReadinessQuestionFromTodayCue() {
        let cue = PACCommandCue.today(
            readinessScore: 82,
            nextWorkoutTitle: "Upper Mabuo",
            mealCount: 1,
            rank: "D"
        )

        let response = PACVoiceCueRenderer.commandResponse(
            for: "what is my readiness",
            baseCue: cue,
            voiceMode: .balanced
        )

        XCTAssertEqual(response, "Readiness is 82 percent.")
    }

    func testCommandResponseAnswersRankQuestionFromTodayCue() {
        let cue = PACCommandCue.today(
            readinessScore: 82,
            nextWorkoutTitle: "Upper Mabuo",
            mealCount: 1,
            rank: "D"
        )

        let response = PACVoiceCueRenderer.commandResponse(
            for: "what rank am I",
            baseCue: cue,
            voiceMode: .balanced
        )

        XCTAssertEqual(response, "You are Rank D.")
    }

    func testCommandResponseAnswersFuelLogQuestionFromTodayCue() {
        let cue = PACCommandCue.today(
            readinessScore: 82,
            nextWorkoutTitle: "Upper Mabuo",
            mealCount: 1,
            rank: "D"
        )

        let response = PACVoiceCueRenderer.commandResponse(
            for: "how many meals have I logged",
            baseCue: cue,
            voiceMode: .balanced
        )

        XCTAssertEqual(response, "You have 1 fuel log today.")
    }

    func testCommandResponseGivesUsefulFallbackForUnknownQuestion() {
        let cue = PACCommandCue.today(
            readinessScore: 82,
            nextWorkoutTitle: "Upper Mabuo",
            mealCount: 1,
            rank: "D"
        )

        let response = PACVoiceCueRenderer.commandResponse(
            for: "what should I eat after legs",
            baseCue: cue,
            voiceMode: .balanced
        )

        XCTAssertEqual(response, "I heard you. This version can answer what's next, readiness, rank, fuel logs, rest timers, set logging, and sets left.")
    }

    func testCoachModeAddsMoreGuidanceToSetRecordedCue() {
        let speaker = SpyPACSpeaker()
        let controller = PACVoiceSessionController(speaker: speaker, speechRecognizer: SpyPACSpeechRecognizer(transcript: ""))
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
        let controller = PACVoiceSessionController(speaker: speaker, speechRecognizer: SpyPACSpeechRecognizer(transcript: ""))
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

    func testMinimalModeStopsRecognitionWhenSuppressingCueWhileListening() {
        let speaker = SpyPACSpeaker()
        let recognizer = SpyPACSpeechRecognizer(transcript: "")
        let controller = PACVoiceSessionController(speaker: speaker, speechRecognizer: recognizer)
        let cue = PACCommandCue.today(
            readinessScore: 72,
            nextWorkoutTitle: "Lower Mabuo",
            mealCount: 0,
            rank: "D"
        )

        controller.startTapToTalk(policy: .tapToTalk)
        controller.speak(cue, voiceMode: .minimal, policy: .tapToTalk)

        XCTAssertTrue(recognizer.didStopListening)
        XCTAssertEqual(controller.presenceState, .online)
        XCTAssertTrue(speaker.spokenTexts.isEmpty)
    }

    func testEmptySpeechResponseStopsRecognitionWhileListening() {
        let speaker = SpyPACSpeaker()
        let recognizer = SpyPACSpeechRecognizer(transcript: "")
        let controller = PACVoiceSessionController(speaker: speaker, speechRecognizer: recognizer)

        controller.startTapToTalk(policy: .tapToTalk)
        controller.speakResponse("", policy: .tapToTalk)

        XCTAssertTrue(recognizer.didStopListening)
        XCTAssertEqual(controller.presenceState, .online)
        XCTAssertTrue(speaker.spokenTexts.isEmpty)
    }

    func testWorkoutVoiceCommandParsesCoreHandsFreeCommands() {
        XCTAssertEqual(PACWorkoutVoiceCommand.parse("start rest timer"), .startRestTimer)
        XCTAssertEqual(PACWorkoutVoiceCommand.parse("log this set"), .logSet)
        XCTAssertEqual(PACWorkoutVoiceCommand.parse("how many sets left"), .setsLeft)
        XCTAssertEqual(PACWorkoutVoiceCommand.parse("how many set left"), .setsLeft)
        XCTAssertEqual(PACWorkoutVoiceCommand.parse("how much sets left"), .setsLeft)
        XCTAssertEqual(PACWorkoutVoiceCommand.parse("sets are left"), .setsLeft)
        XCTAssertEqual(PACWorkoutVoiceCommand.parse("end session"), .endSession)
        XCTAssertEqual(PACWorkoutVoiceCommand.parse("what's next"), .whatsNext)
        XCTAssertEqual(PACWorkoutVoiceCommand.parse("adjust today's workout"), .adjustWorkout)
        XCTAssertEqual(PACWorkoutVoiceCommand.parse("that felt heavy"), .feelingHeavy)
        XCTAssertEqual(PACWorkoutVoiceCommand.parse("this is too heavy"), .feelingHeavy)
        XCTAssertEqual(PACWorkoutVoiceCommand.parse("my knee hurts"), .painSignal)
        XCTAssertEqual(PACWorkoutVoiceCommand.parse("sharp pain in my shoulder"), .painSignal)
        XCTAssertEqual(PACWorkoutVoiceCommand.parse("lower the next set"), .lowerLoad)
        XCTAssertEqual(PACWorkoutVoiceCommand.parse("keep the same weight"), .keepWeight)
        XCTAssertEqual(PACWorkoutVoiceCommand.parse("how many reps"), .unknown("how many reps"))
    }

    func testWorkoutVoiceCommandAutoResolvesSafeQuestionCommands() {
        XCTAssertTrue(PACWorkoutVoiceCommand.setsLeft.shouldAutoResolve)
        XCTAssertTrue(PACWorkoutVoiceCommand.whatsNext.shouldAutoResolve)
        XCTAssertFalse(PACWorkoutVoiceCommand.logSet.shouldAutoResolve)
        XCTAssertFalse(PACWorkoutVoiceCommand.startRestTimer.shouldAutoResolve)
        XCTAssertFalse(PACWorkoutVoiceCommand.endSession.shouldAutoResolve)
        XCTAssertFalse(PACWorkoutVoiceCommand.feelingHeavy.shouldAutoResolve)
        XCTAssertFalse(PACWorkoutVoiceCommand.painSignal.shouldAutoResolve)
        XCTAssertFalse(PACWorkoutVoiceCommand.lowerLoad.shouldAutoResolve)
        XCTAssertFalse(PACWorkoutVoiceCommand.keepWeight.shouldAutoResolve)
        XCTAssertFalse(PACWorkoutVoiceCommand.unknown("how many reps").shouldAutoResolve)
    }

    func testTapToTalkStoresRecognizedTranscriptBeforeResolving() async {
        let speaker = SpyPACSpeaker()
        let recognizer = SpyPACSpeechRecognizer(transcript: "how many sets left")
        let controller = PACVoiceSessionController(speaker: speaker, speechRecognizer: recognizer)

        controller.startTapToTalk(policy: .tapToTalk)

        try? await Task.sleep(for: .milliseconds(20))

        XCTAssertEqual(controller.presenceState, .listening)
        XCTAssertEqual(controller.lastTranscript, "how many sets left")
        XCTAssertEqual(controller.statusText, "how many sets left")
    }

    func testStopTapToTalkStopsRecognizerAndReturnsOnline() {
        let speaker = SpyPACSpeaker()
        let recognizer = SpyPACSpeechRecognizer(transcript: "")
        let controller = PACVoiceSessionController(speaker: speaker, speechRecognizer: recognizer)

        controller.startTapToTalk(policy: .tapToTalk)
        controller.stopTapToTalk()

        XCTAssertTrue(recognizer.didStopListening)
        XCTAssertEqual(controller.presenceState, .online)
        XCTAssertEqual(controller.statusText, "Ready")
    }

    func testTapToTalkUsesRouteStatusInListeningCopy() {
        let speaker = SpyPACSpeaker()
        let recognizer = SpyPACSpeechRecognizer(transcript: "")
        let routeService = PACAudioRouteServiceStub(
            status: PACAudioRouteStatus(snapshot: PACAudioRouteSnapshot(
                inputPortType: .bluetoothHFP,
                inputName: "Paolo's AirPods Pro",
                outputPortType: .bluetoothA2DP,
                outputName: "Paolo's AirPods Pro"
            ))
        )
        let controller = PACVoiceSessionController(
            speaker: speaker,
            speechRecognizer: recognizer,
            routeService: routeService
        )

        controller.startTapToTalk(policy: .tapToTalk)

        XCTAssertEqual(controller.statusText, "Listening through AirPods")
        XCTAssertTrue(routeService.didConfigureForListening)
    }

    func testRouteLossStopsListeningAndReturnsOnline() {
        let speaker = SpyPACSpeaker()
        let recognizer = SpyPACSpeechRecognizer(transcript: "")
        let routeService = PACAudioRouteServiceStub(status: PACAudioRouteStatus(snapshot: .phone))
        let controller = PACVoiceSessionController(
            speaker: speaker,
            speechRecognizer: recognizer,
            routeService: routeService
        )

        controller.startTapToTalk(policy: .tapToTalk)
        controller.handleAudioRouteChanged(PACAudioRouteStatus(snapshot: .phone))

        XCTAssertTrue(recognizer.didStopListening)
        XCTAssertEqual(controller.presenceState, .online)
        XCTAssertEqual(controller.statusText, "Phone audio active")
    }

    func testAirPodsRouteUpdateKeepsTapToTalkListening() {
        let speaker = SpyPACSpeaker()
        let recognizer = SpyPACSpeechRecognizer(transcript: "")
        let routeService = PACAudioRouteServiceStub(status: PACAudioRouteStatus(snapshot: .phone))
        let controller = PACVoiceSessionController(
            speaker: speaker,
            speechRecognizer: recognizer,
            routeService: routeService
        )
        let airPodsStatus = PACAudioRouteStatus(snapshot: PACAudioRouteSnapshot(
            inputPortType: .bluetoothHFP,
            inputName: "Paolo's AirPods Pro",
            outputPortType: .bluetoothA2DP,
            outputName: "Paolo's AirPods Pro"
        ))

        controller.startTapToTalk(policy: .tapToTalk)
        controller.handleAudioRouteChanged(airPodsStatus)

        XCTAssertFalse(recognizer.didStopListening)
        XCTAssertEqual(controller.presenceState, .listening)
        XCTAssertEqual(controller.statusText, "Listening through AirPods")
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

@MainActor
private final class SpyPACSpeechRecognizer: PACSpeechRecognizing {
    let transcript: String
    private(set) var didStartListening = false
    private(set) var didStopListening = false

    init(transcript: String) {
        self.transcript = transcript
    }

    func startListening(onResult: @escaping (String) -> Void, onError: @escaping (String) -> Void) {
        didStartListening = true
        onResult(transcript)
    }

    func stopListening() {
        didStopListening = true
    }
}

@MainActor
private final class PACAudioRouteServiceStub: PACAudioRouting {
    var status: PACAudioRouteStatus
    private(set) var didConfigureForListening = false
    private(set) var didDeactivate = false

    init(status: PACAudioRouteStatus) {
        self.status = status
    }

    func configureForPACListening() {
        didConfigureForListening = true
    }

    func deactivatePACAudio() {
        didDeactivate = true
    }
}
