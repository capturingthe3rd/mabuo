import XCTest
@testable import RebuildMode

final class CoachServiceTests: XCTestCase {
    private func makeExercise(name: String = "Push-Up") -> Exercise {
        Exercise(
            name: name,
            category: .strength,
            primaryMuscles: ["Chest"],
            equipment: ["Bodyweight"],
            difficulty: "Beginner",
            movementPattern: .push,
            cues: ["Brace"],
            substitutions: []
        )
    }

    func testBuildTodayWorkoutUsesAvailableExercises() {
        let service = CoachService(exercises: SampleData.exercises)

        let workout = service.buildTodayWorkout()

        XCTAssertEqual(workout.title, "Today Rebuild")
        XCTAssertGreaterThanOrEqual(workout.plannedExercises.count, 3)
        XCTAssertTrue(workout.plannedExercises.allSatisfy { $0.targetSets > 0 })
    }

    func testLogSetAppendsCompletedSetForExercise() throws {
        let service = CoachService(exercises: SampleData.exercises)
        let workout = service.buildTodayWorkout()
        let planned = try XCTUnwrap(workout.plannedExercises.first)

        service.logSet(for: planned, in: workout, reps: 8, weight: 135, effort: .good)

        let sets = workout.loggedSets[planned.id] ?? []
        XCTAssertEqual(sets.count, 1)
        XCTAssertEqual(sets.first?.reps, 8)
        XCTAssertEqual(sets.first?.weight, 135)
        XCTAssertTrue(sets.first?.isComplete == true)
    }

    func testExerciseSeedDataCoversTrainingRecoveryAndBreathingCategories() {
        let categories = Set(SampleData.exercises.map(\.category))
        let movementPatterns = Set(SampleData.exercises.map(\.movementPattern))

        XCTAssertTrue(categories.isSuperset(of: [.strength, .conditioning, .mobility, .posture, .breathing, .recovery]))
        XCTAssertTrue(movementPatterns.isSuperset(of: [.push, .pull, .squat, .hinge, .core, .conditioning, .mobility, .posture, .breathing]))
    }

    func testBuildTodayWorkoutIncludesHybridAndRecoveryMetadata() {
        let service = CoachService(exercises: SampleData.exercises)

        let workout = service.buildTodayWorkout()

        XCTAssertTrue(workout.plannedExercises.contains { $0.exercise.category == .conditioning })
        XCTAssertTrue(workout.plannedExercises.contains { $0.restSeconds > 0 })
        XCTAssertTrue(workout.plannedExercises.contains { $0.targetDurationSeconds != nil })
        XCTAssertTrue(workout.plannedExercises.allSatisfy { $0.coachNote.isEmpty == false })
    }

    func testLogNextSetUsesPlanDefaultsAndWorkoutCompletionHelpers() throws {
        let service = CoachService(exercises: SampleData.exercises)
        let exercise = makeExercise()
        let planned = PlannedExercise(
            exercise: exercise,
            targetSets: 2,
            targetReps: 10,
            suggestedWeight: nil,
            restSeconds: 45,
            coachNote: "Smooth reps"
        )
        let workout = WorkoutSession(title: "Fast Log", plannedExercises: [planned])

        service.logNextSet(for: planned, in: workout)

        XCTAssertEqual(workout.completedSetCount(for: planned), 1)
        XCTAssertFalse(workout.isComplete)
        XCTAssertNil(workout.completedAt)

        service.logNextSet(for: planned, in: workout, reps: 12, effort: .hard)
        let sets = try XCTUnwrap(workout.loggedSets[planned.id])

        XCTAssertEqual(sets.map(\.reps), [10, 12])
        XCTAssertEqual(sets.last?.effort, .hard)
        XCTAssertTrue(workout.isComplete)
        XCTAssertEqual(workout.completionRatio, 1)
        XCTAssertNotNil(workout.completedAt)
    }

    func testCompletedSetTotalsClampOverLoggedSetsToPlannedTarget() {
        let service = CoachService(exercises: SampleData.exercises)
        let exercise = makeExercise()
        let planned = PlannedExercise(
            exercise: exercise,
            targetSets: 2,
            targetReps: 10,
            coachNote: "Smooth reps"
        )
        let workout = WorkoutSession(title: "Overlogged", plannedExercises: [planned])

        service.logSet(for: planned, in: workout, reps: 10, weight: nil, effort: .good)
        service.logSet(for: planned, in: workout, reps: 10, weight: nil, effort: .good)
        service.logSet(for: planned, in: workout, reps: 10, weight: nil, effort: .good)

        XCTAssertEqual(workout.completedSetCount(for: planned), 2)
        XCTAssertEqual(workout.completedSetTotal, 2)
        XCTAssertEqual(workout.loggedSets[planned.id]?.count, 2)
        XCTAssertEqual(workout.completionRatio, 1)
        XCTAssertTrue(workout.isComplete)
    }

    func testZeroAndNegativeTargetWorkoutsIgnoreStrayCompletedLogsForProgress() {
        let exercise = makeExercise()
        let zeroTarget = PlannedExercise(exercise: exercise, targetSets: 0, targetReps: 10)
        let negativeTarget = PlannedExercise(exercise: exercise, targetSets: -1, targetReps: 10)
        let workout = WorkoutSession(
            title: "No Targets",
            plannedExercises: [zeroTarget, negativeTarget],
            loggedSets: [
                zeroTarget.id: [LoggedSet(reps: 10, isComplete: true)],
                negativeTarget.id: [LoggedSet(reps: 10, isComplete: true)]
            ]
        )

        XCTAssertEqual(workout.targetSetTotal, 0)
        XCTAssertEqual(workout.completedSetCount(for: zeroTarget), 0)
        XCTAssertEqual(workout.completedSetCount(for: negativeTarget), 0)
        XCTAssertEqual(workout.completedSetTotal, 0)
        XCTAssertEqual(workout.completionRatio, 0)
        XCTAssertFalse(workout.isComplete)
    }

    func testWorkoutTimerStateTransitionsThroughWorkRestPauseAndCompletion() {
        var timer = WorkoutTimerState(workSeconds: 3)

        timer.startWork()
        XCTAssertEqual(timer.phase, .work)
        XCTAssertEqual(timer.remainingSeconds, 3)

        timer.tick()
        XCTAssertEqual(timer.remainingSeconds, 2)

        timer.pause()
        timer.tick()
        XCTAssertEqual(timer.phase, .paused)
        XCTAssertEqual(timer.remainingSeconds, 2)

        timer.resume()
        timer.startRest(seconds: 2)
        timer.tick()
        timer.tick()

        XCTAssertEqual(timer.phase, .complete)
        XCTAssertEqual(timer.remainingSeconds, 0)
    }
}
