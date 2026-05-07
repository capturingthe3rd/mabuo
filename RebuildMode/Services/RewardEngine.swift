import Foundation

struct RewardEngine {
    func completeQuest(_ quest: DailyQuest, for profile: RebuildProfile) {
        guard quest.isCompleted == false else { return }
        quest.isCompleted = true
        profile.addXP(quest.xpReward, to: quest.stat)
        profile.addBodyRebuildProgress(max(1, quest.xpReward / 25))
        recalculateRank(for: profile)
        recalculateAvatarForm(for: profile)
    }

    func awardMeal(_ meal: MealScan, to profile: RebuildProfile) {
        profile.addXP(meal.fuelXP, to: .fuel)
        profile.addBodyRebuildProgress(max(1, meal.fuelXP / 20))
        recalculateRank(for: profile)
        recalculateAvatarForm(for: profile)
    }

    func awardWorkout(_ workout: WorkoutSession, to profile: RebuildProfile) {
        let completedSets = workout.loggedSets.values.flatMap { $0 }.filter(\.isComplete).count
        profile.addXP(20 + completedSets * 3, to: .strength)
        profile.addXP(15, to: .discipline)
        profile.addBodyRebuildProgress(2)
        recalculateRank(for: profile)
        recalculateAvatarForm(for: profile)
    }

    func recalculateRank(for profile: RebuildProfile) {
        switch profile.totalXP {
        case 0..<500: profile.rank = "D"
        case 500..<1200: profile.rank = "C"
        case 1200..<2500: profile.rank = "B"
        case 2500..<5000: profile.rank = "A"
        default: profile.rank = "S"
        }
    }

    func recalculateAvatarForm(for profile: RebuildProfile) {
        switch profile.totalXP {
        case 0..<600: profile.avatarForm = .comeback
        case 600..<1600: profile.avatarForm = .training
        case 1600..<3600: profile.avatarForm = .lockedIn
        default: profile.avatarForm = .proForm
        }
    }
}
