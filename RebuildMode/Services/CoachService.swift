import Foundation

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
        let planned = [
            plannedExercise(named: "Back Squat", fallbackIndex: 0, sets: 3, reps: 5, weight: 135, restSeconds: 120, note: "Brace hard, then make every rep look the same."),
            plannedExercise(named: "Bench Press", fallbackIndex: 1, sets: 3, reps: 8, weight: 95, restSeconds: 90, note: "Own the pause and press without shoulder shrugging."),
            plannedExercise(named: "Incline Walk", fallbackIndex: 3, sets: 1, reps: 20, weight: nil, restSeconds: 30, durationSeconds: 1_200, note: "Zone 2 pace: nasal breathing when possible."),
            plannedExercise(named: "Couch Stretch Breathing", fallbackIndex: 8, sets: 1, reps: 5, weight: nil, restSeconds: 15, durationSeconds: 300, note: "Slow exhales while the hip opens.")
        ].compactMap { $0 }

        return WorkoutSession(title: "Today Rebuild", plannedExercises: planned)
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
        sets.append(LoggedSet(reps: reps, weight: weight, effort: effort, isComplete: true))
        loggedSets[plannedExercise.id] = sets
        workout.loggedSets = loggedSets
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
            restSeconds: restSeconds,
            targetDurationSeconds: durationSeconds,
            coachNote: note
        )
    }
}

private extension Array {
    subscript(safe index: Index) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
