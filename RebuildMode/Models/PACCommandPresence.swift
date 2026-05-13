import Foundation

enum PACVoiceMode: String, CaseIterable, Codable, Identifiable {
    case minimal
    case balanced
    case coach

    static let defaultMode: PACVoiceMode = .balanced

    var id: String { rawValue }

    var title: String {
        switch self {
        case .minimal: "Minimal"
        case .balanced: "Balanced"
        case .coach: "Coach Mode"
        }
    }

    var detail: String {
        switch self {
        case .minimal:
            "Essential cues only: starts, timers, transitions, and summaries."
        case .balanced:
            "Quiet Jarvis-style guidance. PAC speaks when it matters."
        case .coach:
            "More active coaching with extra prompts, reminders, and encouragement."
        }
    }
}

enum PACListeningPolicy: String, CaseIterable, Codable, Identifiable {
    case muted
    case tapToTalk
    case sessionListening

    static let defaultPolicy: PACListeningPolicy = .tapToTalk

    var id: String { rawValue }

    var title: String {
        switch self {
        case .muted: "Muted"
        case .tapToTalk: "Tap to Talk"
        case .sessionListening: "Session Listening"
        }
    }

    var detail: String {
        switch self {
        case .muted:
            "PAC stays visual and text-only until you turn voice back on."
        case .tapToTalk:
            "You stay in control. PAC listens only after an explicit tap."
        case .sessionListening:
            "Future voice-native mode for workouts after privacy and battery checks."
        }
    }
}

enum PACPresenceContext: String, CaseIterable, Codable, Identifiable {
    case today
    case onboarding
    case workout
    case fuel
    case progress
    case recovery
    case settings

    var id: String { rawValue }
}

enum PACPresenceState: String, CaseIterable, Codable, Identifiable {
    case online
    case listening
    case thinking
    case speaking
    case timing
    case logging
    case reviewing
    case muted

    var id: String { rawValue }

    var title: String {
        switch self {
        case .online: "Online"
        case .listening: "Listening"
        case .thinking: "Thinking"
        case .speaking: "Speaking"
        case .timing: "Timing"
        case .logging: "Logging"
        case .reviewing: "Reviewing"
        case .muted: "Quiet"
        }
    }

    var symbolName: String {
        switch self {
        case .online: "sparkles"
        case .listening: "waveform"
        case .thinking: "brain.head.profile"
        case .speaking: "quote.bubble.fill"
        case .timing: "timer"
        case .logging: "checkmark.seal.fill"
        case .reviewing: "chart.line.uptrend.xyaxis"
        case .muted: "speaker.slash.fill"
        }
    }
}

struct PACCommandCue: Equatable {
    var context: PACPresenceContext
    var state: PACPresenceState
    var headline: String
    var detail: String

    static func today(
        readinessScore: Int?,
        nextWorkoutTitle: String?,
        mealCount: Int,
        rank: String
    ) -> PACCommandCue {
        let readinessText = readinessScore.map { "\($0)% readiness" } ?? "readiness pending"
        let workoutText = nextWorkoutTitle ?? "today's command"
        return PACCommandCue(
            context: .today,
            state: .online,
            headline: "PAC online. \(workoutText) is queued.",
            detail: "Rank \(rank). \(readinessText). \(mealCount) fuel logs today."
        )
    }

    static func workout(
        completedSets: Int,
        targetSets: Int,
        timerPhase: String,
        didJustLogSet: Bool
    ) -> PACCommandCue {
        PACCommandCue(
            context: .workout,
            state: didJustLogSet ? .logging : .timing,
            headline: didJustLogSet ? "Set recorded." : "Session timing active.",
            detail: "\(completedSets)/\(targetSets) sets banked. Current phase: \(timerPhase)."
        )
    }

    static func fuel(nextMove: String, proteinRemaining: Int) -> PACCommandCue {
        PACCommandCue(
            context: .fuel,
            state: .reviewing,
            headline: "PAC fuel review ready.",
            detail: "\(nextMove) \(proteinRemaining)g protein remains."
        )
    }

    static func progress(rank: String, rebuildScore: Int, nextCorrection: String) -> PACCommandCue {
        PACCommandCue(
            context: .progress,
            state: .reviewing,
            headline: "Rank \(rank). Rebuild signal \(rebuildScore)%.",
            detail: nextCorrection
        )
    }
}
