import XCTest
@testable import RebuildMode

final class RewardEngineTests: XCTestCase {
    func testCompletingFuelQuestAddsFuelXPAndBodyProgress() {
        let profile = RebuildProfile()
        let quest = DailyQuest(title: "Scan Two Meals", detail: "AI nutrition check", stat: .fuel, xpReward: 30)
        let engine = RewardEngine()

        engine.completeQuest(quest, for: profile)

        XCTAssertTrue(quest.isCompleted)
        XCTAssertEqual(profile.fuelXP, 30)
        XCTAssertEqual(profile.bodyRebuiltPercent, 1)
    }

    func testRankAdvancesAtTotalXPThresholds() {
        let profile = RebuildProfile()
        let engine = RewardEngine()

        profile.strengthXP = 120
        profile.engineXP = 110
        profile.fuelXP = 90
        profile.recoveryXP = 80
        profile.disciplineXP = 100

        engine.recalculateRank(for: profile)

        XCTAssertEqual(profile.rank, "C")
    }

    func testRankThresholdBoundariesAreStable() {
        let engine = RewardEngine()

        XCTAssertEqual(rank(forTotalXP: 0, engine: engine), "D")
        XCTAssertEqual(rank(forTotalXP: 499, engine: engine), "D")
        XCTAssertEqual(rank(forTotalXP: 500, engine: engine), "C")
        XCTAssertEqual(rank(forTotalXP: 1199, engine: engine), "C")
        XCTAssertEqual(rank(forTotalXP: 1200, engine: engine), "B")
        XCTAssertEqual(rank(forTotalXP: 2499, engine: engine), "B")
        XCTAssertEqual(rank(forTotalXP: 2500, engine: engine), "A")
        XCTAssertEqual(rank(forTotalXP: 4999, engine: engine), "A")
        XCTAssertEqual(rank(forTotalXP: 5000, engine: engine), "S")
    }

    func testBodyProgressClampsBetweenZeroAndOneHundred() {
        let profile = RebuildProfile(bodyRebuiltPercent: 99)
        let meal = MealScan(
            title: "Post Workout",
            calories: 720,
            protein: 45,
            carbs: 82,
            fat: 20,
            rank: "A",
            upgradeSuggestion: "Keep it steady.",
            proteinEstimate: "45g",
            macroEstimate: "Balanced",
            bodyRecompositionGuidance: "Good rebuild fuel.",
            nextBestMealSuggestion: "Hydrate.",
            fuelXP: 80
        )
        let engine = RewardEngine()

        engine.awardMeal(meal, to: profile)

        XCTAssertEqual(profile.bodyRebuiltPercent, 100)
    }

    func testAvatarFormProgressesAtTotalXPThresholds() {
        let engine = RewardEngine()

        XCTAssertEqual(avatarForm(forTotalXP: 0, engine: engine), .comeback)
        XCTAssertEqual(avatarForm(forTotalXP: 599, engine: engine), .comeback)
        XCTAssertEqual(avatarForm(forTotalXP: 600, engine: engine), .training)
        XCTAssertEqual(avatarForm(forTotalXP: 1599, engine: engine), .training)
        XCTAssertEqual(avatarForm(forTotalXP: 1600, engine: engine), .lockedIn)
        XCTAssertEqual(avatarForm(forTotalXP: 3599, engine: engine), .lockedIn)
        XCTAssertEqual(avatarForm(forTotalXP: 3600, engine: engine), .proForm)
    }

    func testCompletingQuestTwiceDoesNotAwardAgain() {
        let profile = RebuildProfile()
        let quest = DailyQuest(title: "Sleep Check", detail: "Recovery", stat: .recovery, xpReward: 40)
        let engine = RewardEngine()

        engine.completeQuest(quest, for: profile)
        engine.completeQuest(quest, for: profile)

        XCTAssertEqual(profile.recoveryXP, 40)
        XCTAssertEqual(profile.bodyRebuiltPercent, 1)
    }

    func testUndoQuestRemovesCompletionXPAndBodyProgress() {
        let profile = RebuildProfile()
        let quest = DailyQuest(title: "Move 8,000 Steps", detail: "Engine rebuild", stat: .engine, xpReward: 25)
        let engine = RewardEngine()

        engine.completeQuest(quest, for: profile)
        engine.undoQuest(quest, for: profile)

        XCTAssertFalse(quest.isCompleted)
        XCTAssertEqual(profile.engineXP, 0)
        XCTAssertEqual(profile.bodyRebuiltPercent, 0)
    }

    func testMealAwardIsIdempotentPerMealScan() {
        let profile = RebuildProfile()
        let meal = MealAnalysisService().analyzeMeal(imageData: Data([1]))
        let engine = RewardEngine()

        let first = engine.awardMeal(meal, to: profile)
        let second = engine.awardMeal(meal, to: profile)

        XCTAssertEqual(profile.fuelXP, meal.fuelXP)
        XCTAssertTrue(meal.hasAwardedFuelXP)
        XCTAssertEqual(first.awardedXP, meal.fuelXP)
        XCTAssertEqual(second.awardedXP, 0)
    }

    func testWorkoutAwardIsIdempotentAndMarksWorkoutAwarded() {
        let profile = RebuildProfile()
        let exercise = Exercise(
            name: "Push-Up",
            category: .strength,
            primaryMuscles: ["Chest"],
            equipment: ["Bodyweight"],
            difficulty: "Beginner",
            movementPattern: .push,
            cues: ["Brace"],
            substitutions: []
        )
        let planned = PlannedExercise(exercise: exercise, targetSets: 2, targetReps: 10)
        let workout = WorkoutSession(
            title: "Training Proof",
            completedAt: .now,
            plannedExercises: [planned],
            loggedSets: [
                planned.id: [
                    LoggedSet(reps: 10, isComplete: true),
                    LoggedSet(reps: 10, isComplete: true)
                ]
            ]
        )
        let engine = RewardEngine()

        let first = engine.awardWorkout(workout, to: profile)
        let second = engine.awardWorkout(workout, to: profile)

        XCTAssertTrue(workout.hasAwardedWorkoutXP)
        XCTAssertEqual(first.awardedXP, 41)
        XCTAssertEqual(second.awardedXP, 0)
        XCTAssertEqual(profile.strengthXP, 26)
        XCTAssertEqual(profile.disciplineXP, 15)
    }

    func testRewardDeltaReportsNewUnlocksOnlyOnce() {
        let profile = RebuildProfile()
        profile.strengthXP = 190
        let quest = DailyQuest(title: "Strength Push", detail: "Ten more", stat: .strength, xpReward: 15)
        let engine = RewardEngine()

        let delta = engine.completeQuest(quest, for: profile)
        let duplicate = engine.completeQuest(quest, for: profile)

        XCTAssertTrue(delta.newUnlockIDs.contains("wraps"))
        XCTAssertTrue(duplicate.newUnlockIDs.isEmpty)
    }

    func testAopProgressionCatalogDerivesUnlockedCustomization() {
        let profile = RebuildProfile(strengthXP: 220, fuelXP: 40, disciplineXP: 260)

        let unlocks = AopProgressionCatalog.unlocks(for: profile)

        XCTAssertTrue(unlocks.first(where: { $0.id == "wraps" })?.isUnlocked == true)
        XCTAssertTrue(unlocks.first(where: { $0.id == "fuel-aura" })?.isUnlocked == false)
        XCTAssertTrue(unlocks.first(where: { $0.id == "discipline-title" })?.isUnlocked == true)
        XCTAssertEqual(AopProgressionCatalog.validEquippedTitle(for: profile), "Comeback Operator")
    }

    func testAopProgressionCatalogIncludesV2OperatorSkillsAndCategories() {
        let profile = RebuildProfile(strengthXP: 220, fuelXP: 190, recoveryXP: 180, disciplineXP: 260)

        let unlocks = AopProgressionCatalog.unlocks(for: profile)
        let skillNames = Set(AopProgressionCatalog.operatorSkills(for: profile).map(\.name))
        let unlockTypes = Set(unlocks.map(\.type))

        XCTAssertTrue(skillNames.isSuperset(of: ["Fuel Scout", "Training Spotter", "Recovery Guard", "Streak Keeper"]))
        XCTAssertTrue(unlockTypes.isSuperset(of: [.operatorSkill, .animation, .gear, .chamber]))
    }

    func testAopEvolutionPathIsComebackTrainingLockedInPro() {
        let profile = RebuildProfile(avatarForm: .training, strengthXP: 700)
        let snapshot = MabuoV2DashboardService().aopGrowthSnapshot(profile: profile, recentRewards: [])

        XCTAssertEqual(snapshot.evolutionPath.map(\.form), [.comeback, .training, .lockedIn, .proForm])
        XCTAssertEqual(snapshot.evolutionPath.first(where: \.isCurrent)?.form, .training)
        XCTAssertTrue(snapshot.evolutionPath.first { $0.form == .comeback }?.isUnlocked == true)
        XCTAssertTrue(snapshot.evolutionPath.first { $0.form == .lockedIn }?.isUnlocked == false)
    }

    func testOperatorSkillsAppearAsFunctionalUnlocks() {
        let profile = RebuildProfile(strengthXP: 220, fuelXP: 180, recoveryXP: 170, disciplineXP: 260)

        let skills = AopProgressionCatalog.operatorSkills(for: profile)

        XCTAssertEqual(skills.map(\.name), [
            "Fuel Scout",
            "Training Spotter",
            "Recovery Guard",
            "Streak Keeper",
            "Coach Bubble",
            "Screen Walker",
            "Teleport",
            "Reminder Sense"
        ])
        XCTAssertTrue(skills.filter(\.isUnlocked).map(\.behavior).allSatisfy { $0.isEmpty == false })
    }

    func testAopGrowthSnapshotIncludesNextUnlock() {
        let profile = RebuildProfile(strengthXP: 120, fuelXP: 80, recoveryXP: 60, disciplineXP: 90)

        let snapshot = MabuoV2DashboardService().aopGrowthSnapshot(profile: profile, recentRewards: ["Quest XP"])

        XCTAssertEqual(snapshot.nextUnlock?.name, "Screen Walk")
        XCTAssertEqual(snapshot.recentRewards, ["Quest XP"])
        XCTAssertTrue(snapshot.operatorSkills.contains { $0.name == "Fuel Scout" })
    }

    func testLoadoutSelectionsUseUnlockedItemsOnly() {
        let profile = RebuildProfile(
            strengthXP: 40,
            fuelXP: 40,
            disciplineXP: 40,
            selectedAuraID: "fuel-aura",
            selectedTitleID: "discipline-title",
            selectedAccessoryID: "operator-kit"
        )

        let loadout = AopProgressionCatalog.validLoadoutSelection(for: profile)

        XCTAssertEqual(loadout.aura.id, "base-aura")
        XCTAssertEqual(loadout.title.id, "comeback-operator")
        XCTAssertEqual(loadout.gear.id, "base-kit")
        XCTAssertTrue(loadout.operatorSkills.isEmpty)
    }

    func testLoadoutSelectionAcceptsUnlockedAccessoryAsGearSlot() {
        let profile = RebuildProfile(strengthXP: 220, selectedAccessoryID: "wraps")

        let loadout = AopProgressionCatalog.validLoadoutSelection(for: profile)

        XCTAssertEqual(loadout.gear.id, "wraps")
    }

    func testComebackSignalFindsStrongestAndLowestStats() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let day = calendar.date(from: DateComponents(year: 2026, month: 5, day: 8))!
        let profile = RebuildProfile(bodyRebuiltPercent: 30)
        let workout = WorkoutSession(
            title: "Upper Strength",
            startedAt: day,
            completedAt: day,
            scheduledFor: day,
            plannedExercises: []
        )
        let meal = MealScan(
            createdAt: day,
            title: "Breakfast",
            calories: 420,
            protein: 32,
            carbs: 42,
            fat: 12,
            rank: "B",
            upgradeSuggestion: "Add a lean protein.",
            proteinEstimate: "32g",
            macroEstimate: "Balanced",
            bodyRecompositionGuidance: "Useful rebuild fuel.",
            nextBestMealSuggestion: "Protein-forward lunch.",
            fuelXP: 20,
            mealSlot: .breakfast
        )

        let signal = MabuoV2DashboardService(calendar: calendar).comebackSignal(
            profile: profile,
            quests: [],
            meals: [meal],
            workouts: [workout],
            calendar: calendar,
            now: day
        )

        XCTAssertEqual(signal.strongestLane, .strength)
        XCTAssertEqual(signal.weakestLane, .recovery)
        XCTAssertEqual(signal.proofDays.count, 7)
        XCTAssertTrue(signal.headline.contains("proof days"))
        XCTAssertTrue(signal.reportCards.contains { $0.title == "Overall Comeback Report" })
    }

    private func rank(forTotalXP totalXP: Int, engine: RewardEngine) -> String {
        let profile = profile(withTotalXP: totalXP)
        engine.recalculateRank(for: profile)
        return profile.rank
    }

    private func avatarForm(forTotalXP totalXP: Int, engine: RewardEngine) -> AvatarForm {
        let profile = profile(withTotalXP: totalXP)
        engine.recalculateAvatarForm(for: profile)
        return profile.avatarForm
    }

    private func profile(withTotalXP totalXP: Int) -> RebuildProfile {
        let profile = RebuildProfile()
        profile.strengthXP = totalXP
        return profile
    }
}
