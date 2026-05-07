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
