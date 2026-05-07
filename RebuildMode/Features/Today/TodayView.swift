import SwiftUI
import SwiftData

struct TodayView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \DailyQuest.createdAt) private var quests: [DailyQuest]
    @Query(sort: \MealScan.createdAt, order: .reverse) private var meals: [MealScan]
    @Query(sort: \WorkoutSession.startedAt, order: .reverse) private var workouts: [WorkoutSession]
    @State private var profile: RebuildProfile?
    @State private var coachBrief: CoachBrief?
    @State private var nextWorkout: WorkoutSession?
    @State private var latestReward: String?
    var onAopEvent: (AopOverlayEvent) -> Void = { _ in }
    var onQuickNavigation: (AppRootTab) -> Void = { _ in }
    private let rewardEngine = RewardEngine()
    private let coachService = CoachService()

    var body: some View {
        NavigationStack {
            TodayCommandDashboardView(
                profile: profile,
                quests: quests,
                coachBrief: coachBrief,
                nextWorkout: nextWorkout,
                latestReward: latestReward,
                onQuickAction: handleQuickAction,
                onCompleteQuest: completeQuest
            )
            .toolbar(.hidden, for: .navigationBar)
            .onAppear {
                PersistenceController.seedQuestsIfNeeded(in: modelContext)
                profile = PersistenceController.fetchOrCreateProfile(in: modelContext)
                nextWorkout = coachService.buildTodayWorkout()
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

    private func completeQuest(_ quest: DailyQuest) {
        guard let profile, !quest.isCompleted else { return }

        withAnimation(.snappy) {
            rewardEngine.completeQuest(quest, for: profile)
            latestReward = "+\(quest.xpReward) \(quest.stat.rawValue) XP"
            onAopEvent(.questCompleted(stat: quest.stat, xp: quest.xpReward))
        }

        try? modelContext.save()
    }

    private func handleQuickAction(_ action: TodayQuickAction) {
        withAnimation(.snappy) {
            switch action {
            case .train:
                latestReward = "Training is queued. Start with the next clean set."
                onAopEvent(.nextWorkout)
                onQuickNavigation(.coach)
            case .mealScan:
                latestReward = "Fuel check queued. Photo first, precision second."
                onAopEvent(.mealReminder)
                onQuickNavigation(.meal)
            case .recovery:
                latestReward = "Recovery check queued. Move clean, then load."
                onAopEvent(.recoveryWarning)
                onQuickNavigation(.progress)
            case .habit:
                latestReward = "Discipline rep queued. Small proof counts."
                onAopEvent(.questCompleted(stat: .discipline, xp: 5))
                onQuickNavigation(.avatar)
            }
        }
    }
}

#Preview {
    TodayView()
}
