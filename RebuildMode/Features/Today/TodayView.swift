import SwiftUI
import SwiftData

struct TodayView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @Query(sort: \DailyQuest.createdAt) private var quests: [DailyQuest]
    @Query(sort: \MealScan.createdAt, order: .reverse) private var meals: [MealScan]
    @Query(sort: \WorkoutSession.startedAt, order: .reverse) private var workouts: [WorkoutSession]
    @SceneStorage("mabuo.today.hasBootedThisSession") private var hasBootedTodaySession = false
    @State private var profile: RebuildProfile?
    @State private var coachBrief: CoachBrief?
    @State private var nextWorkout: WorkoutSession?
    @State private var nutritionSummary: DailyNutritionSummary?
    @State private var healthSnapshot: HealthDailySnapshot?
    @State private var latestReward: String?
    @State private var bootCoordinator = TodayBootCoordinator()
    @State private var isHeroBooting = false
    var onAopEvent: (AopOverlayEvent) -> Void = { _ in }
    var onRoute: (AppRootRoute) -> Void = { _ in }
    private let rewardEngine = RewardEngine()
    private let coachService = CoachService()
    private let nutritionService = NutritionSummaryService()
    private let dashboardService = MabuoV2DashboardService()
    private let healthProvider = SystemHealthSnapshotProvider()

    var body: some View {
        NavigationStack {
            TodayCommandDashboardView(
                profile: profile,
                quests: quests,
                coachBrief: coachBrief,
                nextWorkout: nextWorkout,
                nutritionSummary: nutritionSummary,
                healthSnapshot: healthSnapshot,
                latestReward: latestReward,
                dockSummary: dockSummary,
                pacCue: PACCommandCue.today(
                    readinessScore: healthSnapshot?.readinessScore,
                    nextWorkoutTitle: nextWorkout?.title.replacingOccurrences(of: "Rebuild", with: "Mabuo"),
                    mealCount: nutritionSummary?.mealCount ?? meals.count,
                    rank: profile?.rank ?? "D"
                ),
                isHeroBooting: isHeroBooting,
                onQuickAction: handleQuickAction,
                onCommandIntent: handleCommandIntent,
                onTopAction: { onRoute(.sheet($0)) },
                onHeroBootComplete: handleHeroBootComplete,
                onToggleQuest: toggleQuest
            )
            .toolbar(.hidden, for: .navigationBar)
            .onAppear {
                PersistenceController.seedQuestsIfNeeded(in: modelContext)
                profile = PersistenceController.fetchOrCreateProfile(in: modelContext)
                nextWorkout = PersistenceController.fetchOrCreateTodayWorkout(in: modelContext)
                nutritionSummary = nutritionService.summary(for: meals, target: .defaultRecomp)
                refreshHealthSnapshot()
                bootCoordinator.hasBootedThisSession = hasBootedTodaySession
                isHeroBooting = bootCoordinator.shouldBootOnAppear(now: .now)
                hasBootedTodaySession = bootCoordinator.hasBootedThisSession
            }
            .onChange(of: meals.map(\.id)) { _, _ in
                nutritionSummary = nutritionService.summary(for: meals, target: .defaultRecomp)
            }
            .onChange(of: scenePhase) { _, newPhase in
                handleScenePhaseChange(newPhase)
            }
            .task(id: profile?.id) {
                guard let profile else { return }
                coachBrief = await coachService.generateTodayBrief(
                    profile: profile,
                    quests: quests,
                    meals: meals,
                    workouts: workouts,
                    notes: ["Mabuo MVP vertical slice: train clean, log fuel, protect shoulder/elbow/sciatica constraints."]
                )
            }
        }
    }

    private func toggleQuest(_ quest: DailyQuest) {
        guard let profile else { return }

        withAnimation(.snappy) {
            if quest.isCompleted {
                rewardEngine.undoQuest(quest, for: profile)
                latestReward = "Proof unchecked"
            } else {
                rewardEngine.completeQuest(quest, for: profile)
                latestReward = "+\(quest.xpReward) \(quest.stat.rawValue) XP"
                onAopEvent(.questCompleted(stat: quest.stat, xp: quest.xpReward))
            }
        }

        try? modelContext.save()
    }

    private var dockSummary: TodayActivityDockSummary? {
        guard profile != nil else { return nil }
        let unfinishedCount = quests.filter { $0.isCompleted == false }.count
        let xpGainedToday = quests
            .filter { $0.isCompleted }
            .reduce(0) { $0 + $1.xpReward }
        let completedWorkouts = workouts.filter { workout in
            workout.isComplete && Calendar.current.isDate(workout.startedAt, inSameDayAs: .now)
        }.count

        return dashboardService.chooseTodayDockMode(
            unfinishedQuestCount: unfinishedCount,
            recoveryGuardrailActive: false,
            recoveryReadinessScore: healthSnapshot?.readinessScore ?? 72,
            latestRewardText: latestReward,
            completedWorkoutCount: completedWorkouts,
            loggedMealCount: nutritionSummary?.mealCount ?? meals.count,
            xpGainedToday: xpGainedToday,
            newUnlockIDs: []
        )
    }

    private func handleHeroBootComplete() {
        bootCoordinator.markBootComplete()
        hasBootedTodaySession = true
        withAnimation(.smooth(duration: 0.32)) {
            isHeroBooting = false
        }
    }

    private func refreshHealthSnapshot() {
        Task {
            let snapshot = (try? await healthProvider.dailySnapshot(for: .now)) ?? HealthDailySnapshot(date: .now)
            await MainActor.run {
                healthSnapshot = snapshot
            }
        }
    }

    private func handleScenePhaseChange(_ phase: ScenePhase) {
        switch phase {
        case .background:
            bootCoordinator.didEnterBackground(at: .now)
        case .active:
            if bootCoordinator.shouldBootOnForeground(at: .now) {
                hasBootedTodaySession = bootCoordinator.hasBootedThisSession
                withAnimation(.smooth(duration: 0.32)) {
                    isHeroBooting = true
                }
            }
        case .inactive:
            break
        @unknown default:
            break
        }
    }

    private func handleQuickAction(_ action: TodayQuickAction) {
        handleCommandIntent(.quickAction(action))
    }

    private func handleCommandIntent(_ intent: TodayCommandIntent) {
        let response = intent.response
        withAnimation(.snappy) {
            latestReward = response.rewardText
            onAopEvent(response.aopEvent)
            onRoute(response.route)
        }
    }
}

#Preview {
    TodayView()
}
