import XCTest
@testable import RebuildMode

final class MabuoV2DashboardServiceTests: XCTestCase {
    private let calendar = Calendar(identifier: .gregorian)

    func testActivityDockDefaultsToHealthWhenRecoveryGuardrailIsActive() {
        let service = MabuoV2DashboardService(calendar: calendar)

        let summary = service.chooseTodayDockMode(
            unfinishedQuestCount: 4,
            recoveryGuardrailActive: true,
            recoveryReadinessScore: 38
        )

        XCTAssertEqual(summary.mode, .health)
        XCTAssertTrue(summary.reason.localizedCaseInsensitiveContains("recovery"))
    }

    func testActivityDockDefaultsToHealthWhenOnlyUnfinishedProofExists() {
        let service = MabuoV2DashboardService(calendar: calendar)

        let summary = service.chooseTodayDockMode(
            unfinishedQuestCount: 2,
            recoveryGuardrailActive: false,
            recoveryReadinessScore: 76
        )

        XCTAssertEqual(summary.mode, .health)
        XCTAssertTrue(summary.reason.localizedCaseInsensitiveContains("health"))
    }

    func testActivityDockDefaultsToActivityAfterRewardEvent() {
        let service = MabuoV2DashboardService(calendar: calendar)

        let summary = service.chooseTodayDockMode(
            unfinishedQuestCount: 0,
            recoveryGuardrailActive: false,
            latestRewardText: "+35 Strength XP",
            completedWorkoutCount: 1,
            xpGainedToday: 35
        )

        XCTAssertEqual(summary.mode, .activity)
        XCTAssertTrue(summary.activitySignal.localizedCaseInsensitiveContains("35"))
    }

    func testComebackSignalChoosesBestSignalAndNextCorrection() {
        let service = MabuoV2DashboardService(calendar: calendar)
        let day = calendar.date(from: DateComponents(year: 2026, month: 5, day: 8))!
        let profile = RebuildProfile(bodyRebuiltPercent: 18, currentStreak: 4)
        let workouts = [
            makeWorkout(title: "Strength A", daysBefore: 0, from: day),
            makeWorkout(title: "Strength B", daysBefore: 2, from: day)
        ]

        let signal = service.comebackSignal(
            profile: profile,
            quests: [],
            meals: [],
            workouts: workouts,
            calendar: calendar,
            now: day
        )

        XCTAssertTrue(signal.bestSignal.localizedCaseInsensitiveContains("strength"))
        XCTAssertTrue(signal.nextCorrection.localizedCaseInsensitiveContains("fuel"))
        XCTAssertEqual(signal.proofDays.count, 7)
    }

    func testComebackSignalBuildsSevenDayProofGrid() {
        let service = MabuoV2DashboardService(calendar: calendar)
        let day = calendar.date(from: DateComponents(year: 2026, month: 5, day: 8))!
        let profile = RebuildProfile(bodyRebuiltPercent: 18)
        let quests = [
            makeQuest(stat: .recovery, daysBefore: 0, from: day),
            makeQuest(stat: .discipline, daysBefore: 0, from: day),
            makeQuest(stat: .engine, daysBefore: 1, from: day)
        ]
        let meals = [makeMeal(slot: .lunch, protein: 32, date: day)]
        let workouts = [makeWorkout(title: "Strength", daysBefore: 0, from: day)]

        let signal = service.comebackSignal(
            profile: profile,
            quests: quests,
            meals: meals,
            workouts: workouts,
            calendar: calendar,
            now: day
        )

        XCTAssertEqual(signal.proofDays.count, 7)
        XCTAssertEqual(signal.proofDays.last?.completedLanes, [.strength, .fuel, .recovery, .discipline])
        XCTAssertTrue(signal.proofDays.contains { $0.completedLanes == [.engine] })
    }

    func testBestSignalChoosesStrongestCompletedLane() {
        let service = MabuoV2DashboardService(calendar: calendar)
        let day = calendar.date(from: DateComponents(year: 2026, month: 5, day: 8))!
        let profile = RebuildProfile(bodyRebuiltPercent: 18)
        let meals = (0..<5).map { offset in
            makeMeal(
                slot: MealSlot.allCases[offset % MealSlot.allCases.count],
                protein: 30,
                date: calendar.date(byAdding: .day, value: -offset, to: day)!
            )
        }
        let workouts = [
            makeWorkout(title: "Strength A", daysBefore: 0, from: day),
            makeWorkout(title: "Strength B", daysBefore: 3, from: day)
        ]

        let signal = service.comebackSignal(
            profile: profile,
            quests: [],
            meals: meals,
            workouts: workouts,
            calendar: calendar,
            now: day
        )

        XCTAssertEqual(signal.strongestLane, .fuel)
        XCTAssertTrue(signal.bestSignal.localizedCaseInsensitiveContains("fuel"))
    }

    func testNextCorrectionChoosesLowestCoreLane() {
        let service = MabuoV2DashboardService(calendar: calendar)
        let day = calendar.date(from: DateComponents(year: 2026, month: 5, day: 8))!
        let profile = RebuildProfile(bodyRebuiltPercent: 18)
        let quests = [
            makeQuest(stat: .discipline, daysBefore: 0, from: day),
            makeQuest(stat: .engine, daysBefore: 1, from: day)
        ]
        let meals = [makeMeal(slot: .breakfast, protein: 35, date: day)]
        let workouts = [makeWorkout(title: "Strength", daysBefore: 0, from: day)]

        let signal = service.comebackSignal(
            profile: profile,
            quests: quests,
            meals: meals,
            workouts: workouts,
            calendar: calendar,
            now: day
        )

        XCTAssertEqual(signal.weakestLane, .recovery)
        XCTAssertTrue(signal.nextCorrection.localizedCaseInsensitiveContains("recovery"))
    }

    func testRebuildScoreClampsProfilePercent() {
        let service = MabuoV2DashboardService(calendar: calendar)
        let day = calendar.date(from: DateComponents(year: 2026, month: 5, day: 8))!
        let profile = RebuildProfile(bodyRebuiltPercent: 250)

        let signal = service.comebackSignal(
            profile: profile,
            quests: [],
            meals: [],
            workouts: [],
            calendar: calendar,
            now: day
        )

        XCTAssertEqual(signal.rebuildScore, 100)
    }

    func testReportCardsExistForCoreLanes() {
        let service = MabuoV2DashboardService(calendar: calendar)
        let day = calendar.date(from: DateComponents(year: 2026, month: 5, day: 8))!
        let profile = RebuildProfile(bodyRebuiltPercent: 18)

        let signal = service.comebackSignal(
            profile: profile,
            quests: [],
            meals: [],
            workouts: [],
            calendar: calendar,
            now: day
        )

        XCTAssertEqual(signal.reportCards.map(\.title), [
            "Training Report",
            "Fuel Report",
            "Recovery Report",
            "Discipline Report",
            "Overall Comeback Report"
        ])
        XCTAssertTrue(signal.reportCards.allSatisfy { $0.todayAction.isEmpty == false })
    }

    func testPerformanceBoardMetricExplanationsStayDataForward() {
        XCTAssertTrue(PerformanceBoardMetric.score.explanation.localizedCaseInsensitiveContains("body rebuilt"))
        XCTAssertTrue(PerformanceBoardMetric.bestSignal.explanation.localizedCaseInsensitiveContains("highest"))
        XCTAssertTrue(PerformanceBoardMetric.correction.explanation.localizedCaseInsensitiveContains("lowest"))
        XCTAssertTrue(PerformanceBoardMetric.streak.explanation.localizedCaseInsensitiveContains("daily proof"))
    }

    func testComebackSignalExposesProofRippleForStatsBoard() {
        let service = MabuoV2DashboardService(calendar: calendar)
        let day = calendar.date(from: DateComponents(year: 2026, month: 5, day: 8))!
        let profile = RebuildProfile(bodyRebuiltPercent: 24, currentStreak: 3)
        let quests = [
            makeQuest(stat: .discipline, daysBefore: 0, from: day),
            makeQuest(stat: .recovery, daysBefore: 1, from: day)
        ]
        let meals = [makeMeal(slot: .lunch, protein: 32, date: day)]
        let workouts = [makeWorkout(title: "Strength", daysBefore: 0, from: day)]

        let signal = service.comebackSignal(
            profile: profile,
            quests: quests,
            meals: meals,
            workouts: workouts,
            calendar: calendar,
            now: day
        )

        XCTAssertEqual(signal.proofRippleCount, 4)
        XCTAssertTrue(signal.proofRippleText.localizedCaseInsensitiveContains("4 proof ripples"))
    }

    func testComebackSignalBuildsCorrectionMomentumAndMilestoneCopy() {
        let service = MabuoV2DashboardService(calendar: calendar)
        let day = calendar.date(from: DateComponents(year: 2026, month: 5, day: 8))!
        let profile = RebuildProfile(bodyRebuiltPercent: 38, currentStreak: 2)
        let meals = [makeMeal(slot: .breakfast, protein: 35, date: day)]
        let workouts = [makeWorkout(title: "Strength", daysBefore: 0, from: day)]

        let signal = service.comebackSignal(
            profile: profile,
            quests: [],
            meals: meals,
            workouts: workouts,
            calendar: calendar,
            now: day
        )

        XCTAssertTrue(signal.todayCorrectionTitle.localizedCaseInsensitiveContains(signal.weakestLane.rawValue))
        XCTAssertFalse(signal.momentumLabel.isEmpty)
        XCTAssertTrue(signal.bestProofText.localizedCaseInsensitiveContains(signal.strongestLane.rawValue))
        XCTAssertTrue(signal.nextMilestoneText.localizedCaseInsensitiveContains("2%"))
    }

    func testRecompReadinessPrioritizesProteinAndMealCompletion() {
        let service = MabuoV2DashboardService(calendar: calendar)
        let day = calendar.date(from: DateComponents(year: 2026, month: 5, day: 8, hour: 12))!
        let meals = [
            makeMeal(slot: .breakfast, protein: 24, date: day),
            makeMeal(slot: .lunch, protein: 28, date: day)
        ]

        let summary = service.fuelSummary(
            for: meals,
            target: NutritionTarget(calories: 2_300, protein: 170, carbs: 230, fat: 70),
            date: day
        )

        XCTAssertEqual(summary.loggedMealCount, 2)
        XCTAssertEqual(summary.remainingProtein, 118)
        XCTAssertTrue(summary.readiness.nextMove.localizedCaseInsensitiveContains("protein"))
        XCTAssertTrue(summary.readiness.score < 70)
    }

    func testAopGrowthSnapshotIncludesEvolutionPathAndOperatorSkills() {
        let service = MabuoV2DashboardService(calendar: calendar)
        let profile = RebuildProfile(strengthXP: 220, fuelXP: 190, recoveryXP: 180, disciplineXP: 260, bodyRebuiltPercent: 22)

        let snapshot = service.aopGrowthSnapshot(profile: profile, recentRewards: ["Fuel Scout unlocked"])

        XCTAssertEqual(snapshot.currentForm, .comeback)
        XCTAssertEqual(snapshot.evolutionPath.map(\.form), AvatarForm.allCases)
        XCTAssertTrue(snapshot.operatorSkills.contains { $0.name == "Fuel Scout" && $0.isUnlocked })
        XCTAssertTrue(snapshot.operatorSkills.contains { $0.name == "Training Spotter" && $0.isUnlocked })
        XCTAssertTrue(snapshot.recentRewards.contains("Fuel Scout unlocked"))
    }

    private func makeMeal(slot: MealSlot, protein: Int, date: Date) -> MealScan {
        MealScan(
            createdAt: date,
            title: slot.rawValue,
            calories: 500,
            protein: protein,
            carbs: 45,
            fat: 18,
            rank: "B",
            upgradeSuggestion: "Add a protein anchor.",
            proteinEstimate: "\(protein)g protein",
            macroEstimate: "500 cal",
            bodyRecompositionGuidance: "Useful fuel.",
            nextBestMealSuggestion: "Keep stacking protein.",
            fuelXP: 25,
            mealSlot: slot,
            confidenceLabel: "photo-backed"
        )
    }

    private func makeWorkout(title: String, daysBefore: Int, from date: Date) -> WorkoutSession {
        let workoutDate = calendar.date(byAdding: .day, value: -daysBefore, to: date)!
        let workout = WorkoutSession(title: title, startedAt: workoutDate, plannedExercises: [])
        workout.markComplete(at: workoutDate)
        return workout
    }

    private func makeQuest(stat: AthleteStat, daysBefore: Int, from date: Date) -> DailyQuest {
        let questDate = calendar.date(byAdding: .day, value: -daysBefore, to: date)!
        return DailyQuest(
            title: "\(stat.rawValue) proof",
            detail: "Complete one proof.",
            stat: stat,
            xpReward: 10,
            isCompleted: true,
            createdAt: questDate
        )
    }
}
