import Foundation
import SwiftData

struct PlannedExercise: Identifiable, Codable, Hashable {
    let id: UUID
    let exercise: Exercise
    var targetSets: Int
    var targetReps: Int
    var suggestedWeight: Double?
    var targetRPE: Int
    var restSeconds: Int
    var targetDurationSeconds: Int?
    var coachNote: String

    init(
        id: UUID = UUID(),
        exercise: Exercise,
        targetSets: Int,
        targetReps: Int,
        suggestedWeight: Double? = nil,
        targetRPE: Int = 7,
        restSeconds: Int = 60,
        targetDurationSeconds: Int? = nil,
        coachNote: String = "Move with clean reps and leave one rep in reserve."
    ) {
        self.id = id
        self.exercise = exercise
        self.targetSets = targetSets
        self.targetReps = targetReps
        self.suggestedWeight = suggestedWeight
        self.targetRPE = targetRPE
        self.restSeconds = restSeconds
        self.targetDurationSeconds = targetDurationSeconds
        self.coachNote = coachNote
    }

    enum CodingKeys: String, CodingKey {
        case id
        case exercise
        case targetSets
        case targetReps
        case suggestedWeight
        case targetRPE
        case restSeconds
        case targetDurationSeconds
        case coachNote
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        exercise = try container.decode(Exercise.self, forKey: .exercise)
        targetSets = try container.decode(Int.self, forKey: .targetSets)
        targetReps = try container.decode(Int.self, forKey: .targetReps)
        suggestedWeight = try container.decodeIfPresent(Double.self, forKey: .suggestedWeight)
        targetRPE = try container.decodeIfPresent(Int.self, forKey: .targetRPE) ?? 7
        restSeconds = try container.decodeIfPresent(Int.self, forKey: .restSeconds) ?? 60
        targetDurationSeconds = try container.decodeIfPresent(Int.self, forKey: .targetDurationSeconds)
        coachNote = try container.decodeIfPresent(String.self, forKey: .coachNote) ?? "Move with clean reps and leave one rep in reserve."
    }
}

struct LoggedSet: Identifiable, Codable, Hashable {
    enum Effort: String, Codable, CaseIterable {
        case easy = "Easy"
        case good = "Good"
        case hard = "Hard"
        case pain = "Pain"
    }

    let id: UUID
    var reps: Int
    var weight: Double?
    var suggestedReps: Int?
    var actualReps: Int?
    var suggestedWeight: Double?
    var actualWeight: Double?
    var targetRPE: Int?
    var actualRPE: Int?
    var effort: Effort
    var isComplete: Bool
    var completedAt: Date?
    var note: String

    init(
        id: UUID = UUID(),
        reps: Int,
        weight: Double? = nil,
        suggestedReps: Int? = nil,
        actualReps: Int? = nil,
        suggestedWeight: Double? = nil,
        actualWeight: Double? = nil,
        targetRPE: Int? = nil,
        actualRPE: Int? = nil,
        effort: Effort = .good,
        isComplete: Bool = false,
        completedAt: Date? = nil,
        note: String = ""
    ) {
        self.id = id
        self.reps = reps
        self.weight = weight
        self.suggestedReps = suggestedReps
        self.actualReps = actualReps
        self.suggestedWeight = suggestedWeight
        self.actualWeight = actualWeight
        self.targetRPE = targetRPE
        self.actualRPE = actualRPE
        self.effort = effort
        self.isComplete = isComplete
        self.completedAt = completedAt
        self.note = note
    }

    enum CodingKeys: String, CodingKey {
        case id
        case reps
        case weight
        case suggestedReps
        case actualReps
        case suggestedWeight
        case actualWeight
        case targetRPE
        case actualRPE
        case effort
        case isComplete
        case completedAt
        case note
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        reps = try container.decode(Int.self, forKey: .reps)
        weight = try container.decodeIfPresent(Double.self, forKey: .weight)
        suggestedReps = try container.decodeIfPresent(Int.self, forKey: .suggestedReps)
        actualReps = try container.decodeIfPresent(Int.self, forKey: .actualReps)
        suggestedWeight = try container.decodeIfPresent(Double.self, forKey: .suggestedWeight)
        actualWeight = try container.decodeIfPresent(Double.self, forKey: .actualWeight)
        targetRPE = try container.decodeIfPresent(Int.self, forKey: .targetRPE)
        actualRPE = try container.decodeIfPresent(Int.self, forKey: .actualRPE)
        effort = try container.decodeIfPresent(Effort.self, forKey: .effort) ?? .good
        isComplete = try container.decodeIfPresent(Bool.self, forKey: .isComplete) ?? false
        completedAt = try container.decodeIfPresent(Date.self, forKey: .completedAt)
        note = try container.decodeIfPresent(String.self, forKey: .note) ?? ""
    }
}

@Model
final class WorkoutSession {
    var id: UUID
    var title: String
    var startedAt: Date
    var completedAt: Date?
    var scheduledFor: Date
    var scheduledForDayKey: String
    var sourceProgramID: UUID?
    var sourceProgramDayID: UUID?
    var adjustmentSummary: String
    var plannedData: Data
    var loggedSetData: Data
    var hasAwardedWorkoutXP: Bool
    var sessionStartedAt: Date?
    var accumulatedSessionSeconds: Int
    var sessionTimerIsRunning: Bool

    init(
        id: UUID = UUID(),
        title: String,
        startedAt: Date = .now,
        completedAt: Date? = nil,
        scheduledFor: Date = .now,
        scheduledForDayKey: String = WorkoutSession.dayKey(for: .now),
        sourceProgramID: UUID? = nil,
        sourceProgramDayID: UUID? = nil,
        adjustmentSummary: String = "",
        plannedExercises: [PlannedExercise],
        loggedSets: [UUID: [LoggedSet]] = [:],
        hasAwardedWorkoutXP: Bool = false,
        sessionStartedAt: Date? = nil,
        accumulatedSessionSeconds: Int = 0,
        sessionTimerIsRunning: Bool = false
    ) {
        self.id = id
        self.title = title
        self.startedAt = startedAt
        self.completedAt = completedAt
        self.scheduledFor = scheduledFor
        self.scheduledForDayKey = scheduledForDayKey
        self.sourceProgramID = sourceProgramID
        self.sourceProgramDayID = sourceProgramDayID
        self.adjustmentSummary = adjustmentSummary
        self.plannedData = (try? JSONEncoder().encode(plannedExercises)) ?? Data()
        self.loggedSetData = (try? JSONEncoder().encode(loggedSets)) ?? Data()
        self.hasAwardedWorkoutXP = hasAwardedWorkoutXP
        self.sessionStartedAt = sessionStartedAt
        self.accumulatedSessionSeconds = max(0, accumulatedSessionSeconds)
        self.sessionTimerIsRunning = sessionTimerIsRunning
    }

    var plannedExercises: [PlannedExercise] {
        get { (try? JSONDecoder().decode([PlannedExercise].self, from: plannedData)) ?? [] }
        set { plannedData = (try? JSONEncoder().encode(newValue)) ?? Data() }
    }

    var loggedSets: [UUID: [LoggedSet]] {
        get { (try? JSONDecoder().decode([UUID: [LoggedSet]].self, from: loggedSetData)) ?? [:] }
        set { loggedSetData = (try? JSONEncoder().encode(newValue)) ?? Data() }
    }

    var completedSetTotal: Int {
        plannedExercises.reduce(0) { total, plannedExercise in
            total + completedSetCount(for: plannedExercise)
        }
    }

    var targetSetTotal: Int {
        plannedExercises.reduce(0) { $0 + max(0, $1.targetSets) }
    }

    var completionRatio: Double {
        guard targetSetTotal > 0 else { return completedAt == nil ? 0 : 1 }
        return min(1, Double(completedSetTotal) / Double(targetSetTotal))
    }

    var isComplete: Bool {
        completedAt != nil || (targetSetTotal > 0 && completedSetTotal >= targetSetTotal)
    }

    func completedSetCount(for plannedExercise: PlannedExercise) -> Int {
        min(plannedSetTarget(for: plannedExercise), loggedSets[plannedExercise.id, default: []].filter(\.isComplete).count)
    }

    func markComplete(at date: Date = .now) {
        stopSessionTimer(at: date)
        completedAt = date
    }

    func startSessionTimer(at date: Date = .now) {
        guard sessionTimerIsRunning == false else { return }
        sessionStartedAt = date
        sessionTimerIsRunning = true
    }

    func stopSessionTimer(at date: Date = .now) {
        accumulatedSessionSeconds = elapsedSessionSeconds(at: date)
        sessionStartedAt = nil
        sessionTimerIsRunning = false
    }

    func toggleSessionTimer(at date: Date = .now) {
        if sessionTimerIsRunning {
            stopSessionTimer(at: date)
        } else {
            startSessionTimer(at: date)
        }
    }

    func resetSessionTimer() {
        sessionStartedAt = nil
        accumulatedSessionSeconds = 0
        sessionTimerIsRunning = false
    }

    func recordPreviewOpened() {
        // Previewing details is deliberately inert: only the cockpit play/rest controls start time.
    }

    func elapsedSessionSeconds(at date: Date = .now) -> Int {
        guard sessionTimerIsRunning, let sessionStartedAt else {
            return max(0, accumulatedSessionSeconds)
        }

        return max(0, accumulatedSessionSeconds + Int(date.timeIntervalSince(sessionStartedAt)))
    }

    private func plannedSetTarget(for plannedExercise: PlannedExercise) -> Int {
        max(0, plannedExercise.targetSets)
    }

    static func dayKey(for date: Date, calendar: Calendar = .current) -> String {
        let components = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", components.year ?? 0, components.month ?? 0, components.day ?? 0)
    }
}

struct ProgramDay: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var dayIndex: Int
    var focus: String
    var exerciseNames: [String]

    init(id: UUID = UUID(), title: String, dayIndex: Int, focus: String, exerciseNames: [String]) {
        self.id = id
        self.title = title
        self.dayIndex = dayIndex
        self.focus = focus
        self.exerciseNames = exerciseNames
    }
}

@Model
final class TrainingProgram {
    var id: UUID
    var title: String
    var isActive: Bool
    var startedAt: Date
    var programDaysData: Data

    init(id: UUID = UUID(), title: String, isActive: Bool = true, startedAt: Date = .now, programDays: [ProgramDay]) {
        self.id = id
        self.title = title
        self.isActive = isActive
        self.startedAt = startedAt
        self.programDaysData = (try? JSONEncoder().encode(programDays)) ?? Data()
    }

    var programDays: [ProgramDay] {
        get { (try? JSONDecoder().decode([ProgramDay].self, from: programDaysData)) ?? [] }
        set { programDaysData = (try? JSONEncoder().encode(newValue)) ?? Data() }
    }

    func day(for date: Date, calendar: Calendar = .current) -> ProgramDay? {
        let daysSinceStart = calendar.dateComponents([.day], from: calendar.startOfDay(for: startedAt), to: calendar.startOfDay(for: date)).day ?? 0
        let days = programDays.sorted { $0.dayIndex < $1.dayIndex }
        guard !days.isEmpty else { return nil }
        return days[abs(daysSinceStart) % days.count]
    }
}

@Model
final class DailyTrainingAdjustment {
    var id: UUID
    var date: Date
    var dayKey: String
    var note: String
    var createdAt: Date
    var updatedAt: Date

    init(id: UUID = UUID(), date: Date = .now, note: String) {
        self.id = id
        self.date = date
        self.dayKey = WorkoutSession.dayKey(for: date)
        self.note = note
        self.createdAt = .now
        self.updatedAt = .now
    }
}

struct WorkoutTimerState: Codable, Equatable {
    enum Phase: String, Codable {
        case idle
        case work
        case rest
        case paused
        case complete
    }

    var phase: Phase
    var remainingSeconds: Int
    var workSeconds: Int

    private var phaseBeforePause: Phase?

    init(phase: Phase = .idle, remainingSeconds: Int = 0, workSeconds: Int = 0) {
        self.phase = phase
        self.remainingSeconds = max(0, remainingSeconds)
        self.workSeconds = max(0, workSeconds)
    }

    mutating func startWork(seconds: Int? = nil) {
        if let seconds {
            workSeconds = max(0, seconds)
        }
        remainingSeconds = workSeconds
        phaseBeforePause = nil
        phase = remainingSeconds == 0 ? .complete : .work
    }

    mutating func startRest(seconds: Int) {
        remainingSeconds = max(0, seconds)
        phaseBeforePause = nil
        phase = remainingSeconds == 0 ? .complete : .rest
    }

    mutating func tick() {
        guard phase == .work || phase == .rest else { return }
        remainingSeconds = max(0, remainingSeconds - 1)
        if remainingSeconds == 0 {
            phase = .complete
        }
    }

    mutating func pause() {
        guard phase == .work || phase == .rest else { return }
        phaseBeforePause = phase
        phase = .paused
    }

    mutating func resume() {
        guard phase == .paused else { return }
        phase = phaseBeforePause ?? .idle
        phaseBeforePause = nil
    }

    mutating func reset() {
        phase = .idle
        remainingSeconds = 0
        phaseBeforePause = nil
    }
}

protocol WorkoutTimerNotificationScheduling {
    func scheduleTimerFinishedNotification(title: String, body: String, secondsFromNow: Int)
    func cancelTimerNotifications()
}

struct NoopWorkoutTimerNotificationScheduler: WorkoutTimerNotificationScheduling {
    func scheduleTimerFinishedNotification(title: String, body: String, secondsFromNow: Int) {}
    func cancelTimerNotifications() {}
}
