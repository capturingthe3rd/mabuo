import Foundation

enum AopOverlayEdge: String, CaseIterable, Codable, Equatable {
    case topLeading
    case topTrailing
    case midLeading
    case midTrailing
    case bottomLeading
    case bottomCenter
    case bottomTrailing
}

enum AopOverlayPage: String, Codable, Equatable {
    case today
    case meals
    case workouts
    case coach
    case progress
    case avatar
}

enum AopOverlayEventPriority: Int, Codable, Comparable {
    case quiet = 0
    case low = 10
    case normal = 20
    case high = 30
    case celebration = 40

    static func < (lhs: AopOverlayEventPriority, rhs: AopOverlayEventPriority) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

enum AopOverlayEvent: Equatable {
    case idle
    case pageChanged(AopOverlayPage)
    case questCompleted(stat: AthleteStat, xp: Int)
    case mealReminder
    case mealPhotoSelected
    case mealPhotoAnalyzing
    case mealAwarded(xp: Int, rank: String?)
    case recoveryWarning
    case recoveryQueued
    case habitQueued
    case nextWorkout
    case workoutStarted(title: String?)
    case workoutCompleted(title: String?, xp: Int)
    case streakChanged(days: Int)
    case coachBriefReady
    case coachCommandOpened
    case unlockEarned(name: String)
    case formAdvanced(form: AvatarForm)
}

struct AopOverlayState: Equatable {
    static let defaultEventTTL: TimeInterval = 4

    var pose: AvatarPose = .idle
    var animation: AopOverlayAnimation?
    var edge: AopOverlayEdge = .topTrailing
    var bubble: String?
    var blocksPrimaryControls = false
    var priority: AopOverlayEventPriority = .quiet
    var expiresAt: Date?
    var lastEvent: AopOverlayEvent = .idle
    var isAnchoredPresenceVisible = false

    var isVisuallyActive: Bool {
        animation != nil || bubble != nil || priority >= .normal
    }

    mutating func setAnchoredPresenceVisible(_ isVisible: Bool) {
        isAnchoredPresenceVisible = isVisible
        if isVisible {
            clearToQuietIdle()
            isAnchoredPresenceVisible = true
        }
    }

    mutating func react(to event: AopOverlayEvent) {
        react(to: event, now: .now)
    }

    mutating func react(to event: AopOverlayEvent, now: Date) {
        if shouldIgnore(event, now: now) {
            return
        }

        switch event {
        case .idle:
            clearToQuietIdle()
            return
        case let .pageChanged(page):
            apply(
                event: event,
                pose: pose(for: page),
                animation: animation(for: event),
                edge: edge(for: page),
                bubble: bubble(for: page),
                priority: .low,
                duration: animation(for: event) == nil ? Self.defaultEventTTL : nil,
                now: now
            )
        case let .questCompleted(stat, xp):
            apply(
                event: event,
                pose: .powerUp,
                edge: .bottomTrailing,
                bubble: "+\(xp) \(stat.rawValue) XP. Stack it.",
                priority: .celebration,
                now: now
            )
        case .mealReminder:
            apply(
                event: event,
                pose: .mealCheckin,
                edge: .topTrailing,
                bubble: "Photo first. I’ll help clean it up.",
                priority: .normal,
                now: now
            )
        case .mealPhotoSelected:
            apply(
                event: event,
                pose: .mealCheckin,
                edge: .midTrailing,
                bubble: "Got the plate. Let's read it clean.",
                priority: .normal,
                now: now
            )
        case .mealPhotoAnalyzing:
            apply(
                event: event,
                pose: .coach,
                edge: .midTrailing,
                bubble: "Analyzing fuel, protein, and easy upgrades.",
                priority: .high,
                now: now
            )
        case let .mealAwarded(xp, rank):
            let rankText = rank.map { "\($0) plate logged." } ?? "Meal logged."
            apply(
                event: event,
                pose: .powerUp,
                edge: .bottomTrailing,
                bubble: "+\(xp) Fuel XP. \(rankText)",
                priority: .celebration,
                now: now
            )
        case .recoveryWarning:
            apply(
                event: event,
                pose: .recoveryTired,
                edge: .midLeading,
                bubble: "Move clean today. No ego reps.",
                priority: .normal,
                now: now
            )
        case .recoveryQueued:
            apply(
                event: event,
                pose: .recoveryTired,
                edge: .midLeading,
                bubble: "Recovery queued. Keep it gentle.",
                priority: .low,
                now: now
            )
        case .habitQueued:
            apply(
                event: event,
                pose: .powerUp,
                edge: .bottomTrailing,
                bubble: "Habit queued. One small proof.",
                priority: .normal,
                now: now
            )
        case .nextWorkout:
            apply(
                event: event,
                pose: .strengthTraining,
                edge: .topTrailing,
                bubble: "Start with the next clean set.",
                priority: .normal,
                now: now
            )
        case let .workoutStarted(title):
            let workoutTitle = title ?? "Workout"
            apply(
                event: event,
                pose: .strengthTraining,
                animation: animation(for: event),
                edge: .topTrailing,
                bubble: "\(workoutTitle) started. Clean reps first.",
                priority: .high,
                now: now
            )
        case let .workoutCompleted(title, xp):
            let subject = title.map { "\($0) complete" } ?? "Workout complete"
            apply(
                event: event,
                pose: .celebrate,
                edge: .bottomTrailing,
                bubble: "\(subject). +\(xp) Strength XP.",
                priority: .celebration,
                now: now
            )
        case let .streakChanged(days):
            apply(
                event: event,
                pose: .celebrate,
                edge: .bottomTrailing,
                bubble: "\(days)-day streak. Keep the chain alive.",
                priority: .celebration,
                now: now
            )
        case .coachBriefReady:
            apply(
                event: event,
                pose: .coach,
                edge: .bottomTrailing,
                bubble: nil,
                priority: .normal,
                now: now
            )
        case .coachCommandOpened:
            apply(
                event: event,
                pose: .coach,
                edge: .bottomTrailing,
                bubble: "AI Aop open. Pick the next move.",
                priority: .normal,
                now: now
            )
        case let .unlockEarned(name):
            apply(
                event: event,
                pose: .celebrate,
                edge: .bottomTrailing,
                bubble: "\(name) unlocked. Aop upgraded.",
                priority: .celebration,
                now: now
            )
        case let .formAdvanced(form):
            apply(
                event: event,
                pose: .powerUp,
                edge: .bottomTrailing,
                bubble: "\(form.rawValue) online. The work is showing.",
                priority: .celebration,
                now: now
            )
        }
    }

    mutating func tick(now: Date) {
        guard let expiresAt, now >= expiresAt else {
            return
        }

        clearToQuietIdle()
    }

    private func shouldIgnore(_ event: AopOverlayEvent, now: Date) -> Bool {
        if isAnchoredPresenceVisible {
            return true
        }

        guard event != .idle, let expiresAt, now < expiresAt else {
            return false
        }

        return event.priority < priority
    }

    private mutating func apply(
        event: AopOverlayEvent,
        pose: AvatarPose,
        animation: AopOverlayAnimation? = nil,
        edge: AopOverlayEdge,
        bubble: String?,
        priority: AopOverlayEventPriority,
        duration: TimeInterval? = Self.defaultEventTTL,
        now: Date
    ) {
        self.pose = pose
        self.animation = animation
        self.edge = edge
        self.bubble = bubble
        self.priority = priority
        self.expiresAt = duration.map { now.addingTimeInterval($0) }
        self.lastEvent = event
        blocksPrimaryControls = false
    }

    private mutating func clearToQuietIdle() {
        pose = .idle
        animation = nil
        edge = .topTrailing
        bubble = nil
        priority = .quiet
        expiresAt = nil
        lastEvent = .idle
        blocksPrimaryControls = false
    }

    private func pose(for page: AopOverlayPage) -> AvatarPose {
        switch page {
        case .today:
            return .idle
        case .meals:
            return .mealCheckin
        case .workouts:
            return .strengthTraining
        case .coach:
            return .coach
        case .progress, .avatar:
            return .powerUp
        }
    }

    private func edge(for page: AopOverlayPage) -> AopOverlayEdge {
        switch page {
        case .today:
            return .topTrailing
        case .workouts, .coach:
            return .topTrailing
        case .meals, .progress, .avatar:
            return .bottomTrailing
        }
    }

    private func bubble(for page: AopOverlayPage) -> String? {
        switch page {
        case .today, .meals, .workouts, .coach, .progress, .avatar:
            return nil
        }
    }

    private func animation(for event: AopOverlayEvent) -> AopOverlayAnimation? {
        switch event {
        case .pageChanged:
            return .idleEdge
        case .workoutStarted:
            return .edgeWalk
        case .idle,
            .questCompleted,
            .mealReminder,
            .mealPhotoSelected,
            .mealPhotoAnalyzing,
            .mealAwarded,
            .recoveryWarning,
            .recoveryQueued,
            .habitQueued,
            .nextWorkout,
            .workoutCompleted,
            .streakChanged,
            .coachBriefReady,
            .coachCommandOpened,
            .unlockEarned,
            .formAdvanced:
            return nil
        }
    }
}

private extension AopOverlayEvent {
    var priority: AopOverlayEventPriority {
        switch self {
        case .idle:
            return .quiet
        case .pageChanged, .recoveryQueued:
            return .low
        case .mealReminder, .mealPhotoSelected, .recoveryWarning, .habitQueued, .nextWorkout, .coachBriefReady, .coachCommandOpened:
            return .normal
        case .mealPhotoAnalyzing, .workoutStarted:
            return .high
        case .questCompleted, .mealAwarded, .workoutCompleted, .streakChanged, .unlockEarned, .formAdvanced:
            return .celebration
        }
    }
}
