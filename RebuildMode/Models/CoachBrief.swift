import Foundation

struct RecentContext: Codable, Hashable {
    var completedQuestTitles: [String]
    var latestMealRank: String?
    var latestWorkoutTitle: String?
    var notes: [String]

    init(
        completedQuestTitles: [String] = [],
        latestMealRank: String? = nil,
        latestWorkoutTitle: String? = nil,
        notes: [String] = []
    ) {
        self.completedQuestTitles = completedQuestTitles
        self.latestMealRank = latestMealRank
        self.latestWorkoutTitle = latestWorkoutTitle
        self.notes = notes
    }
}

struct CoachBrief: Codable, Hashable {
    let headline: String
    let message: String
    let trainingFocus: String
    let nutritionFocus: String
    let recoveryFocus: String
    let guardrail: String
    let avatarPose: AvatarPose
}
