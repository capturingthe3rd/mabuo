import Foundation
import SwiftData

@Model
final class RebuildProfile {
    var id: UUID
    var rank: String
    var avatarFormRawValue: String
    var strengthXP: Int
    var engineXP: Int
    var fuelXP: Int
    var recoveryXP: Int
    var disciplineXP: Int
    var craftXP: Int
    var bodyRebuiltPercent: Int
    var currentStreak: Int
    var selectedAuraID: String
    var selectedTitleID: String
    var selectedAccessoryID: String

    init(
        id: UUID = UUID(),
        rank: String = "D",
        avatarForm: AvatarForm = .comeback,
        strengthXP: Int = 0,
        engineXP: Int = 0,
        fuelXP: Int = 0,
        recoveryXP: Int = 0,
        disciplineXP: Int = 0,
        craftXP: Int = 0,
        bodyRebuiltPercent: Int = 0,
        currentStreak: Int = 0,
        selectedAuraID: String = "base-aura",
        selectedTitleID: String = "comeback-operator",
        selectedAccessoryID: String = "base-kit"
    ) {
        self.id = id
        self.rank = rank
        self.avatarFormRawValue = avatarForm.rawValue
        self.strengthXP = strengthXP
        self.engineXP = engineXP
        self.fuelXP = fuelXP
        self.recoveryXP = recoveryXP
        self.disciplineXP = disciplineXP
        self.craftXP = craftXP
        self.bodyRebuiltPercent = Self.clampedBodyRebuiltPercent(bodyRebuiltPercent)
        self.currentStreak = currentStreak
        self.selectedAuraID = selectedAuraID
        self.selectedTitleID = selectedTitleID
        self.selectedAccessoryID = selectedAccessoryID
    }

    var avatarForm: AvatarForm {
        get { AvatarForm(rawValue: avatarFormRawValue) ?? .comeback }
        set { avatarFormRawValue = newValue.rawValue }
    }

    func xp(for stat: AthleteStat) -> Int {
        switch stat {
        case .strength: strengthXP
        case .engine: engineXP
        case .fuel: fuelXP
        case .recovery: recoveryXP
        case .discipline: disciplineXP
        case .craft: craftXP
        }
    }

    func addXP(_ amount: Int, to stat: AthleteStat) {
        switch stat {
        case .strength: strengthXP = max(0, strengthXP + amount)
        case .engine: engineXP = max(0, engineXP + amount)
        case .fuel: fuelXP = max(0, fuelXP + amount)
        case .recovery: recoveryXP = max(0, recoveryXP + amount)
        case .discipline: disciplineXP = max(0, disciplineXP + amount)
        case .craft: craftXP = max(0, craftXP + amount)
        }
    }

    var totalXP: Int {
        AthleteStat.allCases.reduce(0) { partial, stat in
            partial + xp(for: stat)
        }
    }

    func addBodyRebuildProgress(_ amount: Int) {
        bodyRebuiltPercent = Self.clampedBodyRebuiltPercent(bodyRebuiltPercent + amount)
    }

    private static func clampedBodyRebuiltPercent(_ percent: Int) -> Int {
        min(100, max(0, percent))
    }
}
