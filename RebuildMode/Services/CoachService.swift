import Foundation

struct TrainingProgramSummary: Equatable {
    var title: String
    var phaseName: String
    var weekText: String
    var currentWeek: Int
    var totalWeeks: Int
    var todayProtocol: String
    var trainingType: String
    var purpose: String
    var estimatedDurationMinutes: Int
    var guardrail: String
    var adjustmentNote: String
}

enum TrainingDayTileState: String, CaseIterable, Codable {
    case completed
    case today
    case upcoming
    case recovery
    case missed
}

struct TrainingDayTile: Identifiable, Equatable {
    var id: String { dayKey }
    var date: Date
    var dayKey: String
    var label: String
    var title: String
    var focus: String
    var state: TrainingDayTileState
    var isToday: Bool
    var fuelSignal: String?
}

struct CustomWorkoutExerciseDraft: Identifiable, Equatable {
    let id: UUID
    var name: String
    var sets: Int
    var reps: Int
    var weight: Double?
    var targetRPE: Int
    var restSeconds: Int

    init(
        id: UUID = UUID(),
        name: String,
        sets: Int = 3,
        reps: Int = 8,
        weight: Double? = nil,
        targetRPE: Int = 7,
        restSeconds: Int = 90
    ) {
        self.id = id
        self.name = name
        self.sets = sets
        self.reps = reps
        self.weight = weight
        self.targetRPE = targetRPE
        self.restSeconds = restSeconds
    }
}

struct CoachService {
    private let exercises: [Exercise]
    private let coachAI: CoachAI

    init(exercises: [Exercise] = SampleData.exercises, coachAI: CoachAI = ClaudeCoachAI()) {
        self.exercises = exercises
        self.coachAI = coachAI
    }

    func generateTodayBrief(profile: RebuildProfile, recentContext: RecentContext = RecentContext()) async -> CoachBrief {
        await coachAI.generateBrief(profile: profile, recentContext: recentContext)
    }

    func generateTodayBrief(
        profile: RebuildProfile,
        quests: [DailyQuest],
        meals: [MealScan],
        workouts: [WorkoutSession],
        notes: [String] = []
    ) async -> CoachBrief {
        await generateTodayBrief(
            profile: profile,
            recentContext: buildRecentContext(quests: quests, meals: meals, workouts: workouts, notes: notes)
        )
    }

    func buildRecentContext(
        quests: [DailyQuest],
        meals: [MealScan],
        workouts: [WorkoutSession],
        notes: [String] = []
    ) -> RecentContext {
        let completedQuestTitles = quests
            .filter(\.isCompleted)
            .sorted { $0.createdAt > $1.createdAt }
            .map(\.title)
        let latestMealRank = meals
            .max { $0.createdAt < $1.createdAt }?
            .rank
        let latestWorkoutTitle = workouts
            .max { $0.startedAt < $1.startedAt }?
            .title

        return RecentContext(
            completedQuestTitles: completedQuestTitles,
            latestMealRank: latestMealRank,
            latestWorkoutTitle: latestWorkoutTitle,
            notes: notes
        )
    }

    func buildTodayWorkout() -> WorkoutSession {
        fallbackWorkout(title: "Today Rebuild")
    }

    func buildCustomWorkout(
        title: String,
        drafts: [CustomWorkoutExerciseDraft],
        date: Date = .now
    ) -> WorkoutSession {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let planned = drafts.compactMap { draft -> PlannedExercise? in
            let name = draft.name.trimmingCharacters(in: .whitespacesAndNewlines)
            guard name.isEmpty == false else { return nil }
            let exercise = exercises.first { $0.name.localizedCaseInsensitiveCompare(name) == .orderedSame }
                ?? customExercise(named: name)
            return PlannedExercise(
                exercise: exercise,
                targetSets: max(1, draft.sets),
                targetReps: max(1, draft.reps),
                suggestedWeight: draft.weight,
                targetRPE: min(10, max(1, draft.targetRPE)),
                restSeconds: max(0, draft.restSeconds),
                coachNote: "Custom workout. PAC will help you log actual reps, load, and RPE cleanly."
            )
        }

        return WorkoutSession(
            title: trimmedTitle.isEmpty ? "Custom Workout" : trimmedTitle,
            startedAt: date,
            scheduledFor: date,
            scheduledForDayKey: WorkoutSession.dayKey(for: date),
            sourceProgramID: nil,
            sourceProgramDayID: nil,
            adjustmentSummary: "Custom workout created for today.",
            plannedExercises: planned
        )
    }

    func trainingProgramSummary(
        program: TrainingProgram,
        date: Date,
        workouts: [WorkoutSession]
    ) -> TrainingProgramSummary {
        let calendar = Calendar.current
        let daysSinceStart = max(
            0,
            calendar.dateComponents(
                [.day],
                from: calendar.startOfDay(for: program.startedAt),
                to: calendar.startOfDay(for: date)
            ).day ?? 0
        )
        let totalWeeks = 4
        let currentWeek = min(totalWeeks, (daysSinceStart / 7) + 1)
        let day = program.day(for: date, calendar: calendar)
        let workout = workouts.first { $0.scheduledForDayKey == WorkoutSession.dayKey(for: date, calendar: calendar) }
        let protocolTitle = workout?.title ?? day?.title ?? "Mabuo Base"
        let movementCount = workout?.plannedExercises.count ?? day?.exerciseNames.count ?? 0
        let minutes = estimatedDurationMinutes(for: workout)

        return TrainingProgramSummary(
            title: program.title,
            phaseName: "Foundation Rebuild",
            weekText: "Week \(currentWeek) of \(totalWeeks)",
            currentWeek: currentWeek,
            totalWeeks: totalWeeks,
            todayProtocol: protocolTitle,
            trainingType: trainingType(for: day?.focus ?? protocolTitle),
            purpose: day?.focus ?? "Build consistency, clean reps, and recovery capacity.",
            estimatedDurationMinutes: minutes,
            guardrail: "Guardrail: keep intensity capped at RPE 7 and protect shoulder, elbow, hip, and sciatica signals.",
            adjustmentNote: workout?.adjustmentSummary ?? "\(movementCount) movements queued"
        )
    }

    func weekMap(
        program: TrainingProgram,
        date: Date,
        workouts: [WorkoutSession],
        meals: [MealScan]
    ) -> [TrainingDayTile] {
        let calendar = Calendar.current
        let startOfToday = calendar.startOfDay(for: date)
        let weekdayOffset = (calendar.component(.weekday, from: startOfToday) + 5) % 7
        let weekStart = calendar.date(byAdding: .day, value: -weekdayOffset, to: startOfToday) ?? startOfToday
        let completedKeys = Set(workouts.filter { $0.completedAt != nil }.map(\.scheduledForDayKey))
        let mealKeys = Set(meals.map { WorkoutSession.dayKey(for: $0.createdAt, calendar: calendar) })
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"

        return (0..<7).compactMap { offset in
            guard let tileDate = calendar.date(byAdding: .day, value: offset, to: weekStart) else {
                return nil
            }

            let day = program.day(for: tileDate, calendar: calendar)
            let key = WorkoutSession.dayKey(for: tileDate, calendar: calendar)
            let isToday = calendar.isDate(tileDate, inSameDayAs: date)
            let isPast = tileDate < startOfToday
            let isRecovery = day?.focus.localizedCaseInsensitiveContains("recovery") == true
            let state: TrainingDayTileState

            if completedKeys.contains(key) {
                state = .completed
            } else if isToday {
                state = .today
            } else if isRecovery {
                state = .recovery
            } else if isPast {
                state = .missed
            } else {
                state = .upcoming
            }

            return TrainingDayTile(
                date: tileDate,
                dayKey: key,
                label: formatter.string(from: tileDate),
                title: day?.title ?? "Recovery",
                focus: day?.focus ?? "Reset and walk",
                state: state,
                isToday: isToday,
                fuelSignal: mealKeys.contains(key) ? "Fuel logged" : nil
            )
        }
    }

    func coachReasoning(
        for workout: WorkoutSession,
        profile: RebuildProfile,
        adjustment: DailyTrainingAdjustment?
    ) -> String {
        let adjustmentText = adjustment?.note.trimmingCharacters(in: .whitespacesAndNewlines)
        let note = adjustmentText?.isEmpty == false ? " Adjustment noted: \(adjustmentText!)." : ""
        let completedSets = workout.loggedSets.values.flatMap { $0 }.filter(\.isComplete).count

        return "\(workout.title) stays in because your \(profile.rank)-rank rebuild needs repeatable strength, engine, and mobility proof. \(completedSets) completed sets are already in the history. Guardrail: cap work at RPE 7, keep overhead and hinge range controlled, and stop if shoulder, elbow, hip, or sciatica pain changes the rep. \(note)"
    }

    func buildWorkout(from program: TrainingProgram, date: Date, adjustment: DailyTrainingAdjustment?) -> WorkoutSession {
        guard let day = program.day(for: date) else {
            return fallbackWorkout(title: "Mabuo Base")
        }

        let planned = day.exerciseNames.enumerated().compactMap { index, name in
            plannedExercise(
                named: name,
                fallbackIndex: index,
                sets: defaultSets(for: name),
                reps: defaultReps(for: name),
                weight: defaultWeight(for: name),
                restSeconds: defaultRest(for: name),
                durationSeconds: defaultDuration(for: name),
                note: note(for: name, focus: day.focus, adjustment: adjustment?.note)
            )
        }

        return WorkoutSession(
            title: day.title,
            startedAt: date,
            scheduledFor: date,
            scheduledForDayKey: WorkoutSession.dayKey(for: date),
            sourceProgramID: program.id,
            sourceProgramDayID: day.id,
            adjustmentSummary: adjustment?.note ?? "",
            plannedExercises: planned
        )
    }

    private func fallbackWorkout(title: String) -> WorkoutSession {
        let planned = [
            plannedExercise(named: "Back Squat", fallbackIndex: 0, sets: 3, reps: 5, weight: 135, restSeconds: 120, note: "Brace hard, then make every rep look the same."),
            plannedExercise(named: "Bench Press", fallbackIndex: 1, sets: 3, reps: 8, weight: 95, restSeconds: 90, note: "Own the pause and press without shoulder shrugging."),
            plannedExercise(named: "Incline Walk", fallbackIndex: 3, sets: 1, reps: 20, weight: nil, restSeconds: 30, durationSeconds: 1_200, note: "Zone 2 pace: nasal breathing when possible."),
            plannedExercise(named: "Couch Stretch Breathing", fallbackIndex: 8, sets: 1, reps: 5, weight: nil, restSeconds: 15, durationSeconds: 300, note: "Slow exhales while the hip opens.")
        ].compactMap { $0 }

        return WorkoutSession(title: title, plannedExercises: planned)
    }

    func logSet(
        for plannedExercise: PlannedExercise,
        in workout: WorkoutSession,
        reps: Int,
        weight: Double?,
        effort: LoggedSet.Effort
    ) {
        let targetSets = max(0, plannedExercise.targetSets)
        guard workout.completedSetCount(for: plannedExercise) < targetSets else {
            return
        }

        var loggedSets = workout.loggedSets
        var sets = loggedSets[plannedExercise.id, default: []]
        sets.append(LoggedSet(reps: reps, weight: weight, effort: effort, isComplete: true, completedAt: .now))
        loggedSets[plannedExercise.id] = sets
        workout.loggedSets = loggedSets
    }

    func logActualSet(
        for plannedExercise: PlannedExercise,
        in workout: WorkoutSession,
        actualReps: Int,
        actualWeight: Double?,
        actualRPE: Int?,
        completedAt date: Date = .now
    ) {
        let targetSets = max(0, plannedExercise.targetSets)
        guard workout.completedSetCount(for: plannedExercise) < targetSets else {
            completeWorkoutIfNeeded(workout, at: date)
            return
        }

        let set = LoggedSet(
            reps: actualReps,
            weight: actualWeight,
            suggestedReps: plannedExercise.targetReps,
            actualReps: actualReps,
            suggestedWeight: plannedExercise.suggestedWeight,
            actualWeight: actualWeight,
            targetRPE: plannedExercise.targetRPE,
            actualRPE: actualRPE,
            effort: effort(for: actualRPE, targetRPE: plannedExercise.targetRPE),
            isComplete: true,
            completedAt: date
        )

        var loggedSets = workout.loggedSets
        var sets = loggedSets[plannedExercise.id, default: []]
        sets.append(set)
        loggedSets[plannedExercise.id] = sets
        workout.loggedSets = loggedSets
        completeWorkoutIfNeeded(workout, at: date)
    }

    func addExtraSet(for plannedExercise: PlannedExercise, in workout: WorkoutSession) {
        var plannedExercises = workout.plannedExercises
        guard let index = plannedExercises.firstIndex(where: { $0.id == plannedExercise.id }) else {
            return
        }

        plannedExercises[index].targetSets += 1
        workout.plannedExercises = plannedExercises
    }

    func movePlannedExercise(_ plannedExerciseID: UUID, to destinationIndex: Int, in workout: WorkoutSession) {
        var plannedExercises = workout.plannedExercises
        guard let sourceIndex = plannedExercises.firstIndex(where: { $0.id == plannedExerciseID }) else {
            return
        }

        let exercise = plannedExercises.remove(at: sourceIndex)
        let clampedDestination = min(max(0, destinationIndex), plannedExercises.count)
        plannedExercises.insert(exercise, at: clampedDestination)
        workout.plannedExercises = plannedExercises
    }

    func editPlannedExercise(
        _ plannedExerciseID: UUID,
        in workout: WorkoutSession,
        targetSets: Int? = nil,
        targetReps: Int? = nil,
        suggestedWeight: Double? = nil,
        targetRPE: Int? = nil,
        restSeconds: Int? = nil,
        coachNote: String? = nil
    ) {
        var plannedExercises = workout.plannedExercises
        guard let index = plannedExercises.firstIndex(where: { $0.id == plannedExerciseID }) else {
            return
        }

        if let targetSets {
            plannedExercises[index].targetSets = max(0, targetSets)
        }
        if let targetReps {
            plannedExercises[index].targetReps = max(0, targetReps)
        }
        plannedExercises[index].suggestedWeight = suggestedWeight
        if let targetRPE {
            plannedExercises[index].targetRPE = min(10, max(1, targetRPE))
        }
        if let restSeconds {
            plannedExercises[index].restSeconds = max(0, restSeconds)
        }
        if let coachNote {
            plannedExercises[index].coachNote = coachNote
        }
        workout.plannedExercises = plannedExercises
        completeWorkoutIfNeeded(workout)
    }

    func replacePlannedExercise(
        _ plannedExerciseID: UUID,
        with exercise: Exercise,
        in workout: WorkoutSession,
        coachNote: String? = nil
    ) {
        var plannedExercises = workout.plannedExercises
        guard let index = plannedExercises.firstIndex(where: { $0.id == plannedExerciseID }) else {
            return
        }

        plannedExercises[index] = PlannedExercise(
            id: plannedExercises[index].id,
            exercise: exercise,
            targetSets: plannedExercises[index].targetSets,
            targetReps: plannedExercises[index].targetReps,
            suggestedWeight: plannedExercises[index].suggestedWeight,
            targetRPE: plannedExercises[index].targetRPE,
            restSeconds: plannedExercises[index].restSeconds,
            targetDurationSeconds: plannedExercises[index].targetDurationSeconds,
            coachNote: coachNote ?? plannedExercises[index].coachNote
        )
        workout.plannedExercises = plannedExercises
    }

    @discardableResult
    func removeLatestLoggedSet(for plannedExercise: PlannedExercise, in workout: WorkoutSession) -> Bool {
        var loggedSets = workout.loggedSets
        var sets = loggedSets[plannedExercise.id, default: []]
        guard sets.isEmpty == false else { return false }

        sets.removeLast()
        loggedSets[plannedExercise.id] = sets
        workout.loggedSets = loggedSets

        if workout.completedAt != nil, workout.completedSetTotal < workout.targetSetTotal {
            workout.completedAt = nil
            workout.hasAwardedWorkoutXP = false
        }

        return true
    }

    func logNextSet(
        for plannedExercise: PlannedExercise,
        in workout: WorkoutSession,
        reps: Int? = nil,
        weight: Double? = nil,
        effort: LoggedSet.Effort = .good,
        completedAt date: Date = .now
    ) {
        let targetSets = max(0, plannedExercise.targetSets)
        guard completedSetCount(for: plannedExercise, in: workout) < targetSets else {
            completeWorkoutIfNeeded(workout, at: date)
            return
        }

        logSet(
            for: plannedExercise,
            in: workout,
            reps: reps ?? plannedExercise.targetReps,
            weight: weight ?? plannedExercise.suggestedWeight,
            effort: effort
        )
        completeWorkoutIfNeeded(workout, at: date)
    }

    func completedSetCount(for plannedExercise: PlannedExercise, in workout: WorkoutSession) -> Int {
        workout.completedSetCount(for: plannedExercise)
    }

    func completeWorkoutIfNeeded(_ workout: WorkoutSession, at date: Date = .now) {
        guard workout.completedAt == nil, workout.targetSetTotal > 0, workout.completedSetTotal >= workout.targetSetTotal else {
            return
        }

        workout.markComplete(at: date)
    }

    private func plannedExercise(
        named name: String,
        fallbackIndex: Int,
        sets: Int,
        reps: Int,
        weight: Double?,
        restSeconds: Int,
        durationSeconds: Int? = nil,
        note: String
    ) -> PlannedExercise? {
        guard let exercise = exercises.first(where: { $0.name == name }) ?? exercises[safe: fallbackIndex] else {
            return nil
        }

        return PlannedExercise(
            exercise: exercise,
            targetSets: sets,
            targetReps: reps,
            suggestedWeight: weight,
            targetRPE: 7,
            restSeconds: restSeconds,
            targetDurationSeconds: durationSeconds,
            coachNote: note
        )
    }

    private func customExercise(named name: String) -> Exercise {
        Exercise(
            name: name,
            category: inferredCategory(for: name),
            primaryMuscles: [],
            equipment: [],
            difficulty: "Custom",
            movementPattern: inferredMovementPattern(for: name),
            cues: ["Move clean", "Log actuals honestly"],
            substitutions: []
        )
    }

    private func effort(for actualRPE: Int?, targetRPE: Int) -> LoggedSet.Effort {
        guard let actualRPE else { return .good }
        if actualRPE <= max(1, targetRPE - 2) { return .easy }
        if actualRPE <= targetRPE { return .good }
        if actualRPE <= 9 { return .hard }
        return .pain
    }

    private func defaultSets(for name: String) -> Int {
        if name.localizedCaseInsensitiveContains("walk") { return 1 }
        if name.localizedCaseInsensitiveContains("stretch") || name.localizedCaseInsensitiveContains("breathing") { return 1 }
        return 3
    }

    private func defaultReps(for name: String) -> Int {
        if name.localizedCaseInsensitiveContains("walk") { return 20 }
        if name.localizedCaseInsensitiveContains("stretch") || name.localizedCaseInsensitiveContains("breathing") { return 5 }
        if name.localizedCaseInsensitiveContains("squat") { return 5 }
        return 8
    }

    private func defaultWeight(for name: String) -> Double? {
        switch name {
        case "Back Squat": return 135
        case "Bench Press": return 95
        case "Romanian Deadlift": return 115
        default: return nil
        }
    }

    private func defaultRest(for name: String) -> Int {
        if name.localizedCaseInsensitiveContains("walk") { return 30 }
        if name.localizedCaseInsensitiveContains("stretch") || name.localizedCaseInsensitiveContains("breathing") { return 15 }
        return 90
    }

    private func defaultDuration(for name: String) -> Int? {
        if name.localizedCaseInsensitiveContains("walk") { return 1_200 }
        if name.localizedCaseInsensitiveContains("stretch") || name.localizedCaseInsensitiveContains("breathing") { return 300 }
        return nil
    }

    private func inferredCategory(for name: String) -> Exercise.Category {
        if name.localizedCaseInsensitiveContains("walk") || name.localizedCaseInsensitiveContains("run") || name.localizedCaseInsensitiveContains("bike") {
            return .cardio
        }
        if name.localizedCaseInsensitiveContains("stretch") || name.localizedCaseInsensitiveContains("mobility") {
            return .mobility
        }
        return .strength
    }

    private func inferredMovementPattern(for name: String) -> Exercise.MovementPattern {
        if name.localizedCaseInsensitiveContains("squat") || name.localizedCaseInsensitiveContains("lunge") { return .squat }
        if name.localizedCaseInsensitiveContains("deadlift") || name.localizedCaseInsensitiveContains("hinge") { return .hinge }
        if name.localizedCaseInsensitiveContains("press") || name.localizedCaseInsensitiveContains("push") { return .push }
        if name.localizedCaseInsensitiveContains("row") || name.localizedCaseInsensitiveContains("pull") { return .pull }
        if name.localizedCaseInsensitiveContains("carry") { return .carry }
        if name.localizedCaseInsensitiveContains("walk") || name.localizedCaseInsensitiveContains("run") { return .conditioning }
        if name.localizedCaseInsensitiveContains("stretch") { return .mobility }
        return .core
    }

    private func note(for name: String, focus: String, adjustment: String?) -> String {
        let base = "\(focus). \(name): move clean and leave one rep in reserve."
        guard let adjustment, adjustment.isEmpty == false else { return base }
        return "\(base) Today's adjustment: \(adjustment)."
    }

    private func trainingType(for focus: String) -> String {
        if focus.localizedCaseInsensitiveContains("zone") {
            return "Strength + Zone 2"
        }
        if focus.localizedCaseInsensitiveContains("recovery") || focus.localizedCaseInsensitiveContains("mobility") {
            return "Recovery + Mobility"
        }
        return "Strength Base"
    }

    private func estimatedDurationMinutes(for workout: WorkoutSession?) -> Int {
        guard let workout else { return 48 }
        let setMinutes = workout.plannedExercises.reduce(0) { total, exercise in
            total + max(1, exercise.targetSets * 3) + ((exercise.targetDurationSeconds ?? 0) / 60)
        }
        return max(30, min(65, setMinutes + 10))
    }
}

private extension Array {
    subscript(safe index: Index) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
