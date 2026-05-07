import Foundation

struct Exercise: Identifiable, Codable, Hashable {
    enum Category: String, Codable, CaseIterable {
        case strength
        case cardio
        case conditioning
        case mobility
        case posture
        case breathing
        case skill
        case recovery
    }

    enum MovementPattern: String, Codable, CaseIterable {
        case push
        case pull
        case squat
        case hinge
        case carry
        case core
        case conditioning
        case mobility
        case posture
        case breathing
    }

    let id: UUID
    let name: String
    let category: Category
    let primaryMuscles: [String]
    let equipment: [String]
    let difficulty: String
    let movementPattern: MovementPattern
    let cues: [String]
    let substitutions: [String]

    init(
        id: UUID = UUID(),
        name: String,
        category: Category,
        primaryMuscles: [String],
        equipment: [String],
        difficulty: String,
        movementPattern: MovementPattern,
        cues: [String],
        substitutions: [String]
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.primaryMuscles = primaryMuscles
        self.equipment = equipment
        self.difficulty = difficulty
        self.movementPattern = movementPattern
        self.cues = cues
        self.substitutions = substitutions
    }
}
