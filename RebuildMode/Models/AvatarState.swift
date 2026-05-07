import Foundation

enum AvatarForm: String, CaseIterable, Codable, Identifiable {
    case comeback = "Comeback Mode"
    case training = "Training Mode"
    case lockedIn = "Locked-In Mode"
    case proForm = "Pro Form"

    var id: String { rawValue }

    var next: AvatarForm? {
        switch self {
        case .comeback: .training
        case .training: .lockedIn
        case .lockedIn: .proForm
        case .proForm: nil
        }
    }
}

struct AvatarUnlock: Identifiable, Codable, Hashable {
    let id: UUID
    let name: String
    let description: String
    let requiredStat: AthleteStat
    let requiredXP: Int
    let isUnlocked: Bool

    init(
        id: UUID = UUID(),
        name: String,
        description: String,
        requiredStat: AthleteStat,
        requiredXP: Int,
        isUnlocked: Bool = false
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.requiredStat = requiredStat
        self.requiredXP = requiredXP
        self.isUnlocked = isUnlocked
    }
}
