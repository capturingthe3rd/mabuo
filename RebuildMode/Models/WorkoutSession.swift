import Foundation
import SwiftData

struct PlannedExercise: Identifiable, Codable, Hashable {
    let id: UUID
    let exercise: Exercise
    var targetSets: Int
    var targetReps: Int
    var suggestedWeight: Double?
    var restSeconds: Int
    var targetDurationSeconds: Int?
    var coachNote: String

    init(
        id: UUID = UUID(),
        exercise: Exercise,
        targetSets: Int,
        targetReps: Int,
        suggestedWeight: Double? = nil,
        restSeconds: Int = 60,
        targetDurationSeconds: Int? = nil,
        coachNote: String = "Move with clean reps and leave one rep in reserve."
    ) {
        self.id = id
        self.exercise = exercise
        self.targetSets = targetSets
        self.targetReps = targetReps
        self.suggestedWeight = suggestedWeight
        self.restSeconds = restSeconds
        self.targetDurationSeconds = targetDurationSeconds
        self.coachNote = coachNote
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
    var effort: Effort
    var isComplete: Bool

    init(id: UUID = UUID(), reps: Int, weight: Double? = nil, effort: Effort = .good, isComplete: Bool = false) {
        self.id = id
        self.reps = reps
        self.weight = weight
        self.effort = effort
        self.isComplete = isComplete
    }
}

@Model
final class WorkoutSession {
    var id: UUID
    var title: String
    var startedAt: Date
    var completedAt: Date?
    var plannedData: Data
    var loggedSetData: Data

    init(
        id: UUID = UUID(),
        title: String,
        startedAt: Date = .now,
        completedAt: Date? = nil,
        plannedExercises: [PlannedExercise],
        loggedSets: [UUID: [LoggedSet]] = [:]
    ) {
        self.id = id
        self.title = title
        self.startedAt = startedAt
        self.completedAt = completedAt
        self.plannedData = (try? JSONEncoder().encode(plannedExercises)) ?? Data()
        self.loggedSetData = (try? JSONEncoder().encode(loggedSets)) ?? Data()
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
        completedAt = date
    }

    private func plannedSetTarget(for plannedExercise: PlannedExercise) -> Int {
        max(0, plannedExercise.targetSets)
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
