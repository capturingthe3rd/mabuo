import Foundation

enum AvatarPose: String, CaseIterable, Codable, Identifiable {
    case idle = "Idle"
    case run = "Running"
    case strengthTraining = "Strength Training"
    case mealCheckin = "Meal Check-in"
    case coach = "AI Coach"
    case recoveryTired = "Recovery"
    case sleepRest = "Sleep"
    case celebrate = "Level Up"
    case powerUp = "Power Up"

    var id: String { rawValue }

    var assetName: String {
        animationFrameNames.first ?? "AopIdleFront"
    }

    var animationFrameNames: [String] {
        switch self {
        case .idle:
            ["AopIdleFront", "AopIdleThreeQuarter", "AopIdleFront"]
        case .run:
            ["AopJog1", "AopJog2", "AopRun", "AopJog2"]
        case .strengthTraining:
            ["AopStrengthTraining", "AopFocused", "AopStrengthTraining"]
        case .mealCheckin:
            ["AopMealCheckin"]
        case .coach:
            ["AopAICoach", "AopIdleThreeQuarter"]
        case .recoveryTired:
            ["AopRecoveryTired"]
        case .sleepRest:
            ["AopSleepRest"]
        case .celebrate:
            ["AopLevelUp", "AopPowerUp", "AopLevelUp"]
        case .powerUp:
            ["AopPowerUp", "AopLevelUp", "AopPowerUp"]
        }
    }

    var frameDuration: TimeInterval {
        switch self {
        case .idle: 1.2
        case .run: 0.22
        case .strengthTraining: 0.55
        case .coach: 1.0
        case .celebrate, .powerUp: 0.42
        case .mealCheckin, .recoveryTired, .sleepRest: 1.4
        }
    }
}

struct AvatarAsset: Identifiable, Hashable {
    static let companionName = "Aop"

    let id: UUID
    let form: AvatarForm
    let pose: AvatarPose
    let label: String
    let assetName: String
    let animationFrameNames: [String]
    let frameDuration: TimeInterval

    init(id: UUID = UUID(), form: AvatarForm, pose: AvatarPose) {
        self.id = id
        self.form = form
        self.pose = pose
        self.label = "\(Self.companionName) · \(pose.rawValue)"
        self.assetName = pose.assetName
        self.animationFrameNames = pose.animationFrameNames
        self.frameDuration = pose.frameDuration
    }
}
