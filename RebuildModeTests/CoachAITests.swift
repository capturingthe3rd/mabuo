import XCTest
@testable import RebuildMode

final class CoachAITests: XCTestCase {
    func testPromptBuilderIncludesLockedPersonalizationContext() {
        let prompt = CoachPromptBuilder().systemPrompt()

        XCTAssertTrue(prompt.contains("Mabuo"))
        XCTAssertTrue(prompt.contains("prime is ahead, not behind"))
        XCTAssertTrue(prompt.contains("168-175 lb at 9-10% body fat"))
        XCTAssertTrue(prompt.contains("December 31, 2026"))
        XCTAssertTrue(prompt.contains("anterior pelvic tilt"))
        XCTAssertTrue(prompt.contains("sciatica"))
        XCTAssertTrue(prompt.contains("right elbow"))
    }

    func testPromptBuilderIncludesDailyMabuoContextAndSafetyGuardrails() {
        let profile = RebuildProfile(
            rank: "C",
            avatarForm: .comeback,
            strengthXP: 220,
            engineXP: 160,
            fuelXP: 140,
            recoveryXP: 90,
            disciplineXP: 180,
            craftXP: 210,
            bodyRebuiltPercent: 24,
            currentStreak: 5
        )
        let context = RecentContext(
            completedQuestTitles: ["Scan Two Meals", "30 min on Rebuild Mode"],
            latestMealRank: "A-",
            latestWorkoutTitle: "Today Rebuild",
            notes: ["Left shoulder tight after pressing", "Easy Zone 2 felt good"]
        )

        let prompt = CoachPromptBuilder().dailyContextPrompt(profile: profile, recentContext: context)

        XCTAssertTrue(prompt.contains("Mabuo"))
        XCTAssertTrue(prompt.contains("Rank C"))
        XCTAssertTrue(prompt.contains("24%"))
        XCTAssertTrue(prompt.contains("5-day streak"))
        XCTAssertTrue(prompt.contains("Scan Two Meals"))
        XCTAssertTrue(prompt.contains("A-"))
        XCTAssertTrue(prompt.contains("Today Rebuild"))
        XCTAssertTrue(prompt.localizedCaseInsensitiveContains("left shoulder"))
        XCTAssertTrue(prompt.localizedCaseInsensitiveContains("do not push through nerve symptoms"))
    }

    func testClaudeCoachAISkeletonReturnsStructuredBrief() async {
        let coachAI = ClaudeCoachAI()

        let brief = await coachAI.generateBrief(
            profile: SampleData.makeProfile(),
            recentContext: RecentContext(completedQuestTitles: ["30 min on Rebuild Mode"])
        )

        XCTAssertFalse(brief.headline.isEmpty)
        XCTAssertFalse(brief.trainingFocus.isEmpty)
        XCTAssertFalse(brief.nutritionFocus.isEmpty)
        XCTAssertFalse(brief.recoveryFocus.isEmpty)
        XCTAssertFalse(brief.guardrail.isEmpty)
        XCTAssertEqual(brief.avatarPose, .coach)
    }

    func testClaudeCoachAIUsesRecentMealWorkoutAndMabuoNaming() async {
        let coachAI = ClaudeCoachAI()

        let brief = await coachAI.generateBrief(
            profile: SampleData.makeProfile(),
            recentContext: RecentContext(
                completedQuestTitles: ["Scan Two Meals"],
                latestMealRank: "C",
                latestWorkoutTitle: "Today Rebuild",
                notes: ["Right leg nerve flare after overextension"]
            )
        )

        XCTAssertTrue(brief.message.contains("Mabuo"))
        XCTAssertTrue(brief.trainingFocus.contains("Today Rebuild"))
        XCTAssertTrue(brief.nutritionFocus.contains("C"))
        XCTAssertTrue(brief.guardrail.localizedCaseInsensitiveContains("nerve symptoms"))
    }

    func testCoachServiceBuildsRecentContextFromExistingModels() {
        let service = CoachService()
        let quests = [
            DailyQuest(title: "Scan Two Meals", detail: "Fuel check", stat: .fuel, xpReward: 30, isCompleted: true),
            DailyQuest(title: "Sleep Check", detail: "Recovery", stat: .recovery, xpReward: 20, isCompleted: false)
        ]
        let templateMeal = MealAnalysisService().analyzeMeal(imageData: nil)
        templateMeal.createdAt = Date(timeIntervalSinceReferenceDate: 10)
        let photoMeal = MealAnalysisService().analyzeMeal(imageData: Data([1, 2, 3]))
        photoMeal.createdAt = Date(timeIntervalSinceReferenceDate: 20)
        let meals = [templateMeal, photoMeal]
        let workout = WorkoutSession(title: "Today Rebuild", plannedExercises: [])
        let adjustment = DailyTrainingAdjustment(note: "Only 45 minutes and left shoulder tight")

        let context = service.buildRecentContext(
            quests: quests,
            meals: meals,
            workouts: [workout],
            notes: [adjustment.note]
        )

        XCTAssertEqual(context.completedQuestTitles, ["Scan Two Meals"])
        XCTAssertEqual(context.latestMealRank, "A")
        XCTAssertEqual(context.latestWorkoutTitle, "Today Rebuild")
        XCTAssertEqual(context.notes, ["Only 45 minutes and left shoulder tight"])
    }
}
