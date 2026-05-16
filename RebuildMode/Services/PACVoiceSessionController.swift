import AVFoundation
import Foundation
import Speech

@MainActor
protocol PACSpeaking: AnyObject {
    func speak(_ text: String, completion: @escaping () -> Void)
    func stop()
}

@MainActor
protocol PACSpeechRecognizing: AnyObject {
    func startListening(onResult: @escaping (String) -> Void, onError: @escaping (String) -> Void)
    func stopListening()
}

enum PACWorkoutVoiceCommand: Equatable {
    case startRestTimer
    case logSet
    case setsLeft
    case endSession
    case whatsNext
    case adjustWorkout
    case feelingHeavy
    case painSignal
    case lowerLoad
    case keepWeight
    case unknown(String)

    var shouldAutoResolve: Bool {
        switch self {
        case .setsLeft, .whatsNext:
            return true
        case .startRestTimer, .logSet, .endSession, .adjustWorkout, .feelingHeavy, .painSignal, .lowerLoad, .keepWeight, .unknown:
            return false
        }
    }

    static func parse(_ transcript: String) -> PACWorkoutVoiceCommand {
        let normalized = transcript
            .lowercased()
            .replacingOccurrences(of: "'", with: "")
            .replacingOccurrences(of: "?", with: "")
            .replacingOccurrences(of: ".", with: "")

        if normalized.contains("rest") && (normalized.contains("start") || normalized.contains("timer")) {
            return .startRestTimer
        }
        if normalized.contains("log") && normalized.contains("set") {
            return .logSet
        }
        let asksAboutSetCount = normalized.contains("set") || normalized.contains("sets")
        let asksAboutRemaining = normalized.contains("left") || normalized.contains("remain")
        if (asksAboutSetCount && asksAboutRemaining)
            || normalized.contains("how many sets")
            || normalized.contains("how many set")
            || normalized.contains("how much sets") {
            return .setsLeft
        }
        if normalized.contains("end") && (normalized.contains("session") || normalized.contains("workout")) {
            return .endSession
        }
        if normalized.contains("whats next") || normalized.contains("what is next") || normalized == "next" {
            return .whatsNext
        }
        if normalized.contains("adjust") || normalized.contains("change workout") || normalized.contains("modify workout") {
            return .adjustWorkout
        }
        if normalized.contains("pain") || normalized.contains("hurt") || normalized.contains("hurts") || normalized.contains("sharp") {
            return .painSignal
        }
        if normalized.contains("heavy") || normalized.contains("harder than expected") || normalized.contains("too much") {
            return .feelingHeavy
        }
        if normalized.contains("lower") || normalized.contains("drop") || normalized.contains("decrease") {
            return .lowerLoad
        }
        if normalized.contains("keep") && (normalized.contains("weight") || normalized.contains("load")) {
            return .keepWeight
        }
        return .unknown(transcript)
    }
}

@MainActor
final class PACVoiceSessionController: ObservableObject {
    @Published private(set) var presenceState: PACPresenceState = .online
    @Published private(set) var statusText = "Ready"
    @Published private(set) var lastTranscript = ""

    private static let sharedSpeaker = AVPACSpeaker()

    private let speaker: any PACSpeaking
    private let speechRecognizer: any PACSpeechRecognizing
    private let routeService: any PACAudioRouting
    private var thinkingTask: Task<Void, Never>?

    init(
        speaker: (any PACSpeaking)? = nil,
        speechRecognizer: (any PACSpeechRecognizing)? = nil,
        routeService: (any PACAudioRouting)? = nil
    ) {
        self.speaker = speaker ?? Self.sharedSpeaker
        self.speechRecognizer = speechRecognizer ?? SystemPACSpeechRecognizer()
        self.routeService = routeService ?? PACAudioRouteService()
    }

    func startTapToTalk(policy: PACListeningPolicy) {
        thinkingTask?.cancel()
        guard policy != .muted else {
            mute()
            return
        }

        routeService.configureForPACListening()
        presenceState = .listening
        statusText = listeningStatusText
        lastTranscript = ""
        speechRecognizer.startListening { [weak self] transcript in
            guard let self else { return }
            self.lastTranscript = transcript
            self.statusText = transcript.isEmpty ? self.listeningStatusText : transcript
        } onError: { [weak self] message in
            self?.presenceState = .online
            self?.statusText = message
            self?.routeService.deactivatePACAudio()
        }
    }

    func stopTapToTalk() {
        thinkingTask?.cancel()
        speechRecognizer.stopListening()
        routeService.deactivatePACAudio()
        if presenceState == .listening {
            presenceState = .online
            statusText = "Ready"
        }
    }

    func handleAudioRouteChanged(_ status: PACAudioRouteStatus) {
        if presenceState == .listening {
            if status.isBluetoothAudio {
                statusText = status.isLikelyAirPods ? "Listening through AirPods" : "Listening through Bluetooth"
                return
            }

            speechRecognizer.stopListening()
            routeService.deactivatePACAudio()
            presenceState = .online
            statusText = status.headline
        }
    }

    func resolveTapToTalk(
        transcript: String,
        baseCue: PACCommandCue,
        voiceMode: PACVoiceMode,
        policy: PACListeningPolicy
    ) {
        guard policy != .muted else {
            mute()
            return
        }

        speechRecognizer.stopListening()
        routeService.deactivatePACAudio()
        presenceState = .thinking
        statusText = "Thinking"
        let resolvedTranscript = transcript.isEmpty ? lastTranscript : transcript
        let response = PACVoiceCueRenderer.commandResponse(
            for: resolvedTranscript,
            baseCue: baseCue,
            voiceMode: voiceMode
        )
        thinkingTask?.cancel()
        thinkingTask = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(120))
            guard Task.isCancelled == false else { return }
            speakText(response)
            thinkingTask = nil
        }
    }

    func speak(_ cue: PACCommandCue, voiceMode: PACVoiceMode, policy: PACListeningPolicy) {
        thinkingTask?.cancel()
        guard policy != .muted else {
            mute()
            return
        }
        guard let text = PACVoiceCueRenderer.speechText(for: cue, voiceMode: voiceMode) else {
            speechRecognizer.stopListening()
            routeService.deactivatePACAudio()
            presenceState = .online
            statusText = "Ready"
            return
        }

        speakText(text)
    }

    func speakResponse(_ text: String, policy: PACListeningPolicy) {
        thinkingTask?.cancel()
        guard policy != .muted else {
            mute()
            return
        }
        speakText(text)
    }

    private func mute() {
        thinkingTask?.cancel()
        speechRecognizer.stopListening()
        speaker.stop()
        routeService.deactivatePACAudio()
        presenceState = .muted
        statusText = "PAC is muted"
    }

    private func speakText(_ text: String) {
        speechRecognizer.stopListening()
        routeService.deactivatePACAudio()
        guard text.isEmpty == false else {
            presenceState = .online
            statusText = "Ready"
            return
        }

        presenceState = .speaking
        statusText = "Speaking"
        speaker.speak(text) { [weak self] in
            self?.presenceState = .online
            self?.statusText = "Ready"
        }
    }

    private var listeningStatusText: String {
        routeService.status.isLikelyAirPods ? "Listening through AirPods" : "Listening"
    }
}

enum PACVoiceCueRenderer {
    static func commandResponse(
        for transcript: String,
        baseCue: PACCommandCue,
        voiceMode: PACVoiceMode
    ) -> String {
        let normalizedTranscript = normalize(transcript)

        if let response = contextualResponse(
            for: normalizedTranscript,
            baseCue: baseCue,
            voiceMode: voiceMode
        ) {
            return response
        }

        if normalizedTranscript.contains("next") {
            return speechText(for: baseCue, voiceMode: voiceMode) ?? baseCue.headline
        }
        return "I heard you. This version can answer what's next, readiness, rank, fuel logs, rest timers, set logging, and sets left."
    }

    static func speechText(for cue: PACCommandCue, voiceMode: PACVoiceMode) -> String? {
        switch cue.context {
        case .today:
            guard voiceMode != .minimal else { return nil }
            return dailyCueText(for: cue)
        case .workout:
            return workoutCueText(for: cue, voiceMode: voiceMode)
        default:
            guard voiceMode != .minimal else { return nil }
            return cue.headline
        }
    }

    private static func dailyCueText(for cue: PACCommandCue) -> String {
        let workout = cue.headline
            .replacingOccurrences(of: "PAC online. ", with: "")
            .replacingOccurrences(of: " is queued.", with: "")
        let readiness = cue.detail.components(separatedBy: "% readiness").first?
            .components(separatedBy: " ")
            .last ?? "readiness"
        return "\(workout) is queued. Readiness is \(readiness) percent."
    }

    private static func contextualResponse(
        for normalizedTranscript: String,
        baseCue: PACCommandCue,
        voiceMode: PACVoiceMode
    ) -> String? {
        switch baseCue.context {
        case .today:
            return todayQuestionResponse(for: normalizedTranscript, cue: baseCue)
        case .workout:
            return workoutQuestionResponse(for: normalizedTranscript, cue: baseCue, voiceMode: voiceMode)
        default:
            return nil
        }
    }

    private static func todayQuestionResponse(for normalizedTranscript: String, cue: PACCommandCue) -> String? {
        if containsAny(normalizedTranscript, ["readiness", "ready", "recovery"]) {
            return "Readiness is \(readinessText(from: cue))."
        }

        if containsAny(normalizedTranscript, ["rank", "level"]) {
            return "You are \(rankText(from: cue))."
        }

        if containsAny(normalizedTranscript, ["meal", "meals", "food", "fuel", "ate", "logged"]) {
            let fuelLogs = fuelLogCount(from: cue)
            let logWord = fuelLogs == 1 ? "fuel log" : "fuel logs"
            return "You have \(fuelLogs) \(logWord) today."
        }

        if containsAny(normalizedTranscript, ["workout", "train", "training"]) {
            return dailyCueText(for: cue)
        }

        return nil
    }

    private static func workoutQuestionResponse(
        for normalizedTranscript: String,
        cue: PACCommandCue,
        voiceMode: PACVoiceMode
    ) -> String? {
        if containsAny(normalizedTranscript, ["sets left", "sets remain", "many sets"]) {
            let totals = workoutSetTotals(from: cue)
            let remainingSets = max(0, totals.target - totals.completed)
            let setWord = remainingSets == 1 ? "set" : "sets"
            return "\(remainingSets) \(setWord) left."
        }

        if containsAny(normalizedTranscript, ["phase", "timer", "rest", "work"]) {
            return "Current phase: \(workoutPhase(from: cue))."
        }

        return workoutCueText(for: cue, voiceMode: voiceMode)
    }

    private static func normalize(_ text: String) -> String {
        text
            .lowercased()
            .replacingOccurrences(of: "'", with: "")
            .replacingOccurrences(of: "?", with: "")
            .replacingOccurrences(of: ".", with: "")
    }

    private static func containsAny(_ text: String, _ needles: [String]) -> Bool {
        needles.contains { text.contains($0) }
    }

    private static func readinessText(from cue: PACCommandCue) -> String {
        cue.detail.components(separatedBy: ".").first { $0.contains("readiness") }?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "% readiness", with: " percent") ?? "pending"
    }

    private static func rankText(from cue: PACCommandCue) -> String {
        cue.detail.components(separatedBy: ".").first { $0.contains("Rank") }?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? "Rank pending"
    }

    private static func fuelLogCount(from cue: PACCommandCue) -> Int {
        guard let fuelPart = cue.detail.components(separatedBy: ".").first(where: { $0.contains("fuel logs") }) else {
            return 0
        }
        return Int(fuelPart.components(separatedBy: " ").first { Int($0) != nil } ?? "") ?? 0
    }

    private static func workoutSetTotals(from cue: PACCommandCue) -> (completed: Int, target: Int) {
        guard let setPart = cue.detail.components(separatedBy: " sets banked").first else {
            return (0, 0)
        }
        let counts = setPart
            .components(separatedBy: "/")
            .compactMap { Int($0.trimmingCharacters(in: .whitespacesAndNewlines)) }
        guard counts.count == 2 else { return (0, 0) }
        return (counts[0], counts[1])
    }

    private static func workoutPhase(from cue: PACCommandCue) -> String {
        cue.detail.components(separatedBy: "Current phase:").last?
            .replacingOccurrences(of: ".", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? "idle"
    }

    private static func workoutCueText(for cue: PACCommandCue, voiceMode: PACVoiceMode) -> String? {
        if cue.state == .logging {
            let setCount = cue.detail.components(separatedBy: " sets banked").first?
                .replacingOccurrences(of: "/", with: " of ") ?? "Set"
            let coachSuffix = voiceMode == .coach ? " Breathe, reset, and keep the next rep clean." : ""
            return "Set recorded. \(setCount) sets banked.\(coachSuffix)"
        }

        if cue.headline.localizedCaseInsensitiveContains("rest") {
            return "Rest complete. Next set is ready."
        }

        if cue.headline.localizedCaseInsensitiveContains("session complete") {
            return "Session complete. Work is banked."
        }

        if cue.headline.localizedCaseInsensitiveContains("session started") {
            return "Session is live. First clean set when ready."
        }

        guard voiceMode == .coach else { return nil }
        return "Session is live. Keep the next effort clean."
    }
}

@MainActor
private final class AVPACSpeaker: NSObject, PACSpeaking, AVSpeechSynthesizerDelegate {
    private let synthesizer = AVSpeechSynthesizer()
    private var completion: (() -> Void)?
    private weak var activeUtterance: AVSpeechUtterance?

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    func speak(_ text: String, completion: @escaping () -> Void) {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        self.completion = completion

        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = 0.48
        utterance.pitchMultiplier = 0.98
        activeUtterance = utterance
        synthesizer.speak(utterance)
    }

    func stop() {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        activeUtterance = nil
        finish()
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in
            finish(ifCurrent: utterance)
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in
            finish(ifCurrent: utterance)
        }
    }

    private func finish(ifCurrent utterance: AVSpeechUtterance) {
        guard activeUtterance === utterance else { return }
        activeUtterance = nil
        finish()
    }

    private func finish() {
        let completion = completion
        self.completion = nil
        completion?()
    }
}

@MainActor
private final class SystemPACSpeechRecognizer: PACSpeechRecognizing {
    private let audioEngine = AVAudioEngine()
    private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private var listenGeneration = 0

    func startListening(onResult: @escaping (String) -> Void, onError: @escaping (String) -> Void) {
        stopListening()
        listenGeneration += 1
        let generation = listenGeneration

        SFSpeechRecognizer.requestAuthorization { [weak self] status in
            Task { @MainActor in
                guard let self, self.listenGeneration == generation else { return }
                guard status == .authorized else {
                    onError("Speech permission needed")
                    return
                }
                self.startAuthorizedListening(generation: generation, onResult: onResult, onError: onError)
            }
        }
    }

    func stopListening() {
        listenGeneration += 1
        if audioEngine.isRunning {
            audioEngine.stop()
            audioEngine.inputNode.removeTap(onBus: 0)
        }
        recognitionRequest?.endAudio()
        recognitionRequest = nil
        recognitionTask?.cancel()
        recognitionTask = nil
    }

    private func startAuthorizedListening(generation: Int, onResult: @escaping (String) -> Void, onError: @escaping (String) -> Void) {
        guard listenGeneration == generation else { return }
        guard let recognizer, recognizer.isAvailable else {
            onError("Speech is unavailable")
            return
        }

        if audioEngine.isRunning {
            audioEngine.stop()
            audioEngine.inputNode.removeTap(onBus: 0)
        }
        recognitionRequest?.endAudio()
        recognitionRequest = nil
        recognitionTask?.cancel()
        recognitionTask = nil

        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        recognitionRequest = request

        let inputNode = audioEngine.inputNode
        let format = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
            request.append(buffer)
        }

        audioEngine.prepare()
        do {
            try audioEngine.start()
        } catch {
            onError("Microphone unavailable")
            stopListening()
            return
        }

        recognitionTask = recognizer.recognitionTask(with: request) { [weak self] result, error in
            Task { @MainActor in
                guard let self, self.listenGeneration == generation else { return }
                if let result {
                    onResult(result.bestTranscription.formattedString)
                } else if error != nil {
                    onError("Could not hear that")
                    self.stopListening()
                }
            }
        }
    }
}
