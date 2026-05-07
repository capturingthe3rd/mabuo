import Foundation
import SwiftData

@Model
final class DailyQuest {
    var id: UUID
    var title: String
    var detail: String
    var statRawValue: String
    var xpReward: Int
    var isCompleted: Bool
    var createdAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        detail: String,
        stat: AthleteStat,
        xpReward: Int,
        isCompleted: Bool = false,
        createdAt: Date = .now
    ) {
        self.id = id
        self.title = title
        self.detail = detail
        self.statRawValue = stat.rawValue
        self.xpReward = xpReward
        self.isCompleted = isCompleted
        self.createdAt = createdAt
    }

    var stat: AthleteStat {
        AthleteStat(rawValue: statRawValue) ?? .discipline
    }
}
