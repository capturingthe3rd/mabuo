import AVFoundation
import Foundation

@MainActor
protocol PACSpeaking: AnyObject {
    func speak(_ text: String, completion: @escaping () -> Void)
    func stop()
}

@MainActor
final class PACVoiceSessionController: ObservableObject {
    @Published private(set) var presenceState: PACPresenceState = .online
    @Published private(set) var statusText = "Ready"

    private static let sharedSpeaker = AVPACSpeaker()

    private let speaker: any PACSpeaking
    private var thinkingTask: Task<Void, Never>?

    init(speaker: (any PACSpeaking)? = nil) {
        self.speaker = speaker ?? Self.sharedSpeaker
    }

    func startTapToTalk(policy: PACListeningPolicy) {
        thinkingTask?.cancel()
        guard policy != .muted else {
            mute()
            return
        }

        presenceState = .listening
        statusText = "Listening"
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

        presenceState = .thinking
        statusText = "Thinking"
        let response = PACVoiceCueRenderer.commandResponse(
            for: transcript,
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
            presenceState = .online
            statusText = "Ready"
            return
        }

        speakText(text)
    }

    private func mute() {
        thinkingTask?.cancel()
        speaker.stop()
        presenceState = .muted
        statusText = "PAC is muted"
    }

    private func speakText(_ text: String) {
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
}

enum PACVoiceCueRenderer {
    static func commandResponse(
        for transcript: String,
        baseCue: PACCommandCue,
        voiceMode: PACVoiceMode
    ) -> String {
        if transcript.localizedCaseInsensitiveContains("next") {
            return speechText(for: baseCue, voiceMode: voiceMode) ?? baseCue.headline
        }
        return speechText(for: baseCue, voiceMode: voiceMode) ?? "PAC is ready."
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
