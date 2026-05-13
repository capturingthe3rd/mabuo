import Foundation

struct RewardDelta: Equatable {
    var awardedXP: Int = 0
    var oldRank: String
    var newRank: String
    var oldForm: AvatarForm
    var newForm: AvatarForm
    var newUnlockIDs: [String] = []
}

struct RewardEngine {
    @discardableResult
    func completeQuest(_ quest: DailyQuest, for profile: RebuildProfile) -> RewardDelta {
        let before = snapshot(profile)
        guard quest.isCompleted == false else { return delta(from: before, to: profile, awardedXP: 0) }
        quest.isCompleted = true
        profile.addXP(quest.xpReward, to: quest.stat)
        profile.addBodyRebuildProgress(max(1, quest.xpReward / 25))
        recalculateRank(for: profile)
        recalculateAvatarForm(for: profile)
        return delta(from: before, to: profile, awardedXP: quest.xpReward)
    }

    @discardableResult
    func undoQuest(_ quest: DailyQuest, for profile: RebuildProfile) -> RewardDelta {
        let before = snapshot(profile)
        guard quest.isCompleted else { return delta(from: before, to: profile, awardedXP: 0) }
        quest.isCompleted = false
        profile.addXP(-quest.xpReward, to: quest.stat)
        profile.addBodyRebuildProgress(-max(1, quest.xpReward / 25))
        recalculateRank(for: profile)
        recalculateAvatarForm(for: profile)
        return delta(from: before, to: profile, awardedXP: -quest.xpReward)
    }

    @discardableResult
    func awardMeal(_ meal: MealScan, to profile: RebuildProfile) -> RewardDelta {
        let before = snapshot(profile)
        guard meal.hasAwardedFuelXP == false else { return delta(from: before, to: profile, awardedXP: 0) }
        meal.hasAwardedFuelXP = true
        profile.addXP(meal.fuelXP, to: .fuel)
        profile.addBodyRebuildProgress(max(1, meal.fuelXP / 20))
        recalculateRank(for: profile)
        recalculateAvatarForm(for: profile)
        return delta(from: before, to: profile, awardedXP: meal.fuelXP)
    }

    @discardableResult
    func awardWorkout(_ workout: WorkoutSession, to profile: RebuildProfile) -> RewardDelta {
        let before = snapshot(profile)
        guard workout.hasAwardedWorkoutXP == false else { return delta(from: before, to: profile, awardedXP: 0) }
        let completedSets = workout.loggedSets.values.flatMap { $0 }.filter(\.isComplete).count
        let strengthAward = 20 + completedSets * 3
        workout.hasAwardedWorkoutXP = true
        profile.addXP(strengthAward, to: .strength)
        profile.addXP(15, to: .discipline)
        profile.addBodyRebuildProgress(2)
        recalculateRank(for: profile)
        recalculateAvatarForm(for: profile)
        return delta(from: before, to: profile, awardedXP: strengthAward + 15)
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

    private func snapshot(_ profile: RebuildProfile) -> (rank: String, form: AvatarForm, unlockIDs: Set<String>) {
        (profile.rank, profile.avatarForm, AopProgressionCatalog.unlockedIDs(for: profile))
    }

    private func delta(from before: (rank: String, form: AvatarForm, unlockIDs: Set<String>), to profile: RebuildProfile, awardedXP: Int) -> RewardDelta {
        let afterUnlocks = AopProgressionCatalog.unlockedIDs(for: profile)
        return RewardDelta(
            awardedXP: awardedXP,
            oldRank: before.rank,
            newRank: profile.rank,
            oldForm: before.form,
            newForm: profile.avatarForm,
            newUnlockIDs: Array(afterUnlocks.subtracting(before.unlockIDs)).sorted()
        )
    }
}
