import XCTest
import SwiftData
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

    func testSeededTrainingProgramBuildsEditableComebackWorkout() {
        let program = SampleData.makeTrainingProgram()
        let service = CoachService(exercises: SampleData.exercises)

        let workout = service.buildWorkout(
            from: program,
            date: Date(timeIntervalSinceReferenceDate: 0),
            adjustment: DailyTrainingAdjustment(note: "Left shoulder tight, only 45 minutes")
        )

        XCTAssertEqual(program.title, "Mabuo Comeback Athlete Base")
        XCTAssertTrue(program.isActive)
        XCTAssertEqual(workout.sourceProgramID, program.id)
        XCTAssertEqual(workout.title, "Mabuo Base Day 1")
        XCTAssertTrue(workout.adjustmentSummary.localizedCaseInsensitiveContains("left shoulder"))
        XCTAssertTrue(workout.plannedExercises.allSatisfy { $0.coachNote.localizedCaseInsensitiveContains("adjustment") })
    }

    func testTrainingProgramSummaryShowsFoundationRebuildWeekTwoOfFour() {
        let service = CoachService(exercises: SampleData.exercises)
        let program = SampleData.makeTrainingProgram(startedAt: Date(timeIntervalSinceReferenceDate: 0))
        let date = Calendar(identifier: .gregorian).date(
            byAdding: .day,
            value: 8,
            to: Date(timeIntervalSinceReferenceDate: 0)
        )!

        let summary = service.trainingProgramSummary(program: program, date: date, workouts: [])

        XCTAssertEqual(summary.phaseName, "Foundation Rebuild")
        XCTAssertEqual(summary.weekText, "Week 2 of 4")
        XCTAssertEqual(summary.currentWeek, 2)
        XCTAssertEqual(summary.totalWeeks, 4)
        XCTAssertFalse(summary.todayProtocol.isEmpty)
        XCTAssertTrue(summary.guardrail.localizedCaseInsensitiveContains("RPE 7"))
    }

    func testWeekMapMarksTodayCompletedUpcomingAndRecoveryDays() throws {
        let service = CoachService(exercises: SampleData.exercises)
        let calendar = Calendar(identifier: .gregorian)
        let startDate = Date(timeIntervalSinceReferenceDate: 0)
        let today = calendar.date(byAdding: .day, value: 1, to: startDate)!
        let program = SampleData.makeTrainingProgram(startedAt: startDate)
        let completedDate = calendar.date(byAdding: .day, value: -1, to: today)!
        let completedWorkout = WorkoutSession(
            title: "Logged",
            completedAt: completedDate,
            scheduledFor: completedDate,
            scheduledForDayKey: WorkoutSession.dayKey(for: completedDate, calendar: calendar),
            plannedExercises: [PlannedExercise(exercise: makeExercise(), targetSets: 1, targetReps: 8)]
        )

        let tiles = service.weekMap(program: program, date: today, workouts: [completedWorkout], meals: [])

        XCTAssertEqual(tiles.count, 7)
        XCTAssertTrue(tiles.contains { $0.state == .completed })
        XCTAssertTrue(tiles.contains { $0.isToday && $0.state == .today })
        XCTAssertTrue(tiles.contains { $0.state == .upcoming })
        XCTAssertTrue(tiles.contains { $0.state == .recovery })
    }

    func testCoachReasoningIncludesAdjustmentAndGuardrail() {
        let service = CoachService(exercises: SampleData.exercises)
        let workout = service.buildTodayWorkout()
        let profile = SampleData.makeProfile()
        let adjustment = DailyTrainingAdjustment(note: "Left shoulder tight and sleep was thin")

        let reasoning = service.coachReasoning(for: workout, profile: profile, adjustment: adjustment)

        XCTAssertTrue(reasoning.localizedCaseInsensitiveContains("left shoulder"))
        XCTAssertTrue(reasoning.localizedCaseInsensitiveContains("RPE 7"))
        XCTAssertTrue(reasoning.localizedCaseInsensitiveContains("guardrail"))
        XCTAssertTrue(reasoning.localizedCaseInsensitiveContains(workout.title))
    }

    @MainActor
    func testFetchOrCreateTodayWorkoutIsIdempotentForCalendarDay() throws {
        let container = try ModelContainer(
            for: RebuildProfile.self,
            DailyQuest.self,
            WorkoutSession.self,
            MealScan.self,
            TrainingProgram.self,
            DailyTrainingAdjustment.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        let context = container.mainContext
        let date = Date(timeIntervalSinceReferenceDate: 10_000)

        let first = PersistenceController.fetchOrCreateTodayWorkout(in: context, date: date)
        let second = PersistenceController.fetchOrCreateTodayWorkout(in: context, date: date)

        XCTAssertEqual(first.id, second.id)
        XCTAssertEqual(first.scheduledForDayKey, second.scheduledForDayKey)
        XCTAssertEqual(first.title, "Mabuo Base Day 1")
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

    func testActualSetLogPreservesSuggestedAndActualValues() throws {
        let service = CoachService(exercises: SampleData.exercises)
        let planned = PlannedExercise(
            exercise: makeExercise(),
            targetSets: 1,
            targetReps: 8,
            suggestedWeight: 95,
            targetRPE: 7,
            coachNote: "Controlled press"
        )
        let workout = WorkoutSession(title: "Actual Log", plannedExercises: [planned])
        let completedAt = Date(timeIntervalSinceReferenceDate: 42)

        service.logActualSet(
            for: planned,
            in: workout,
            actualReps: 10,
            actualWeight: 100,
            actualRPE: 8,
            completedAt: completedAt
        )

        let set = try XCTUnwrap(workout.loggedSets[planned.id]?.first)
        XCTAssertEqual(set.suggestedReps, 8)
        XCTAssertEqual(set.actualReps, 10)
        XCTAssertEqual(set.reps, 10)
        XCTAssertEqual(set.suggestedWeight, 95)
        XCTAssertEqual(set.actualWeight, 100)
        XCTAssertEqual(set.weight, 100)
        XCTAssertEqual(set.targetRPE, 7)
        XCTAssertEqual(set.actualRPE, 8)
        XCTAssertEqual(set.completedAt, completedAt)
    }

    func testCompletingWorkoutKeepsActualVsSuggestedHistory() throws {
        let service = CoachService(exercises: SampleData.exercises)
        let planned = PlannedExercise(
            exercise: makeExercise(),
            targetSets: 1,
            targetReps: 6,
            suggestedWeight: 75,
            targetRPE: 7
        )
        let workout = WorkoutSession(title: "History", plannedExercises: [planned])
        let completedAt = Date(timeIntervalSinceReferenceDate: 512)

        service.logActualSet(
            for: planned,
            in: workout,
            actualReps: 7,
            actualWeight: 80,
            actualRPE: 8,
            completedAt: completedAt
        )

        XCTAssertEqual(workout.completedAt, completedAt)
        let history = try XCTUnwrap(workout.loggedSets[planned.id]?.first)
        XCTAssertEqual(history.suggestedReps, 6)
        XCTAssertEqual(history.actualReps, 7)
        XCTAssertEqual(history.suggestedWeight, 75)
        XCTAssertEqual(history.actualWeight, 80)
        XCTAssertEqual(history.targetRPE, 7)
        XCTAssertEqual(history.actualRPE, 8)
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

    func testWorkoutTimerResetClearsPausedState() {
        var timer = WorkoutTimerState(workSeconds: 4)

        timer.startWork()
        timer.pause()
        timer.reset()
        timer.resume()

        XCTAssertEqual(timer.phase, .idle)
        XCTAssertEqual(timer.remainingSeconds, 0)
    }

    func testWorkoutSessionTimerCalculatesElapsedTimeAfterBackgroundResume() {
        let workout = WorkoutSession(title: "Timed Session", plannedExercises: [])
        let start = Date(timeIntervalSince1970: 100)

        workout.startSessionTimer(at: start)

        XCTAssertEqual(workout.elapsedSessionSeconds(at: Date(timeIntervalSince1970: 220)), 120)

        workout.stopSessionTimer(at: Date(timeIntervalSince1970: 250))

        XCTAssertEqual(workout.elapsedSessionSeconds(at: Date(timeIntervalSince1970: 500)), 150)

        workout.startSessionTimer(at: Date(timeIntervalSince1970: 600))

        XCTAssertEqual(workout.elapsedSessionSeconds(at: Date(timeIntervalSince1970: 660)), 210)
    }

    func testWorkoutSessionTimerTogglesRunningAndPaused() {
        let workout = WorkoutSession(title: "Tap Timer", plannedExercises: [])

        workout.toggleSessionTimer(at: Date(timeIntervalSince1970: 100))

        XCTAssertTrue(workout.sessionTimerIsRunning)
        XCTAssertEqual(workout.elapsedSessionSeconds(at: Date(timeIntervalSince1970: 140)), 40)

        workout.toggleSessionTimer(at: Date(timeIntervalSince1970: 160))

        XCTAssertFalse(workout.sessionTimerIsRunning)
        XCTAssertEqual(workout.elapsedSessionSeconds(at: Date(timeIntervalSince1970: 300)), 60)
    }

    func testAddingExtraSetExpandsTargetWithoutAwardingWorkoutEarly() {
        let service = CoachService(exercises: SampleData.exercises)
        let planned = PlannedExercise(
            exercise: makeExercise(),
            targetSets: 1,
            targetReps: 8
        )
        let workout = WorkoutSession(title: "Extra Set", plannedExercises: [planned])

        service.addExtraSet(for: planned, in: workout)
        service.logActualSet(for: planned, in: workout, actualReps: 8, actualWeight: 100, actualRPE: 7)

        XCTAssertEqual(workout.targetSetTotal, 2)
        XCTAssertEqual(workout.completedSetTotal, 1)
        XCTAssertFalse(workout.isComplete)
    }

    func testMovePlannedExerciseReordersWorkoutWithoutDroppingLoggedSets() throws {
        let service = CoachService(exercises: SampleData.exercises)
        let first = PlannedExercise(exercise: makeExercise(name: "Squat"), targetSets: 1, targetReps: 5)
        let second = PlannedExercise(exercise: makeExercise(name: "Bench"), targetSets: 1, targetReps: 8)
        let third = PlannedExercise(exercise: makeExercise(name: "Walk"), targetSets: 1, targetReps: 20)
        let workout = WorkoutSession(title: "Reorder", plannedExercises: [first, second, third])

        service.logActualSet(for: second, in: workout, actualReps: 8, actualWeight: 95, actualRPE: 7)
        service.movePlannedExercise(second.id, to: 0, in: workout)

        XCTAssertEqual(workout.plannedExercises.map(\.id), [second.id, first.id, third.id])
        XCTAssertEqual(workout.loggedSets[second.id]?.count, 1)
    }

    func testEditPlannedExerciseUpdatesPrescriptionButKeepsIdentityAndHistory() throws {
        let service = CoachService(exercises: SampleData.exercises)
        let planned = PlannedExercise(exercise: makeExercise(), targetSets: 2, targetReps: 8, suggestedWeight: 95)
        let workout = WorkoutSession(title: "Edit", plannedExercises: [planned])

        service.logActualSet(for: planned, in: workout, actualReps: 8, actualWeight: 95, actualRPE: 7)
        service.editPlannedExercise(
            planned.id,
            in: workout,
            targetSets: 3,
            targetReps: 10,
            suggestedWeight: 105,
            targetRPE: 8,
            restSeconds: 75,
            coachNote: "Adjusted on the floor."
        )

        let edited = try XCTUnwrap(workout.plannedExercises.first)
        XCTAssertEqual(edited.id, planned.id)
        XCTAssertEqual(edited.targetSets, 3)
        XCTAssertEqual(edited.targetReps, 10)
        XCTAssertEqual(edited.suggestedWeight, 105)
        XCTAssertEqual(edited.targetRPE, 8)
        XCTAssertEqual(edited.restSeconds, 75)
        XCTAssertEqual(edited.coachNote, "Adjusted on the floor.")
        XCTAssertEqual(workout.loggedSets[planned.id]?.count, 1)
    }

    func testReplacePlannedExercisePreservesRowIdentityForExistingActualHistory() throws {
        let service = CoachService(exercises: SampleData.exercises)
        let planned = PlannedExercise(exercise: makeExercise(name: "Bench"), targetSets: 2, targetReps: 8, suggestedWeight: 95)
        let replacement = makeExercise(name: "DB Press")
        let workout = WorkoutSession(title: "Replace", plannedExercises: [planned])

        service.logActualSet(for: planned, in: workout, actualReps: 9, actualWeight: 95, actualRPE: 8)
        service.replacePlannedExercise(planned.id, with: replacement, in: workout, coachNote: "Swap kept shoulder calm.")

        let updated = try XCTUnwrap(workout.plannedExercises.first)
        XCTAssertEqual(updated.id, planned.id)
        XCTAssertEqual(updated.exercise.name, "DB Press")
        XCTAssertEqual(updated.targetSets, planned.targetSets)
        XCTAssertEqual(updated.targetReps, planned.targetReps)
        XCTAssertEqual(updated.suggestedWeight, planned.suggestedWeight)
        XCTAssertEqual(updated.coachNote, "Swap kept shoulder calm.")
        XCTAssertEqual(workout.loggedSets[planned.id]?.first?.actualReps, 9)
    }

    func testRemoveLatestLoggedSetLetsWorkoutReturnToInProgress() throws {
        let service = CoachService(exercises: SampleData.exercises)
        let planned = PlannedExercise(exercise: makeExercise(name: "Bench"), targetSets: 1, targetReps: 8, suggestedWeight: 95)
        let workout = WorkoutSession(title: "Undo Set", plannedExercises: [planned])

        service.logActualSet(for: planned, in: workout, actualReps: 8, actualWeight: 95, actualRPE: 7)
        XCTAssertTrue(workout.isComplete)
        XCTAssertNotNil(workout.completedAt)

        let removed = service.removeLatestLoggedSet(for: planned, in: workout)

        XCTAssertTrue(removed)
        XCTAssertEqual(workout.loggedSets[planned.id], [])
        XCTAssertFalse(workout.isComplete)
        XCTAssertNil(workout.completedAt)
        XCTAssertEqual(workout.completionRatio, 0)
    }

    func testWorkoutWeightUnitConvertsKilogramsAndPounds() {
        XCTAssertEqual(WorkoutWeightUnit.kilograms.displayValue(fromPounds: 220.46226218)!, 100, accuracy: 0.0001)
        XCTAssertEqual(WorkoutWeightUnit.kilograms.pounds(fromDisplayValue: 100)!, 220.46226218, accuracy: 0.0001)
        XCTAssertEqual(WorkoutWeightUnit.pounds.displayValue(fromPounds: 135), 135)
        XCTAssertEqual(WorkoutWeightUnit.pounds.pounds(fromDisplayValue: 135), 135)
    }

    func testWorkoutPreviewStateDoesNotStartSessionTimer() {
        let workout = WorkoutSession(title: "Preview", plannedExercises: [])

        workout.recordPreviewOpened()

        XCTAssertFalse(workout.sessionTimerIsRunning)
        XCTAssertNil(workout.sessionStartedAt)
        XCTAssertEqual(workout.elapsedSessionSeconds(), 0)
    }
}
