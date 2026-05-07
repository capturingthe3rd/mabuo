import Foundation

enum AthleteStat: String, CaseIterable, Codable, Identifiable {
    case strength = "Strength"
    case engine = "Engine"
    case fuel = "Fuel"
    case recovery = "Recovery"
    case discipline = "Discipline"
    case craft = "Craft"

    var id: String { rawValue }

    var symbolName: String {
        switch self {
        case .strength: "dumbbell.fill"
        case .engine: "figure.run"
        case .fuel: "fork.knife"
        case .recovery: "moon.stars.fill"
        case .discipline: "checkmark.seal.fill"
        case .craft: "chevron.left.forwardslash.chevron.right"
        }
    }
}
