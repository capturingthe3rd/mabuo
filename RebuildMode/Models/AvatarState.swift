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
    let id: String
    let name: String
    let description: String
    let requiredStat: AthleteStat
    let requiredXP: Int
    let type: UnlockType
    let isUnlocked: Bool

    enum UnlockType: String, Codable, Hashable {
        case accessory
        case aura
        case title
        case pose
        case operatorSkill
        case animation
        case gear
        case chamber
    }

    init(
        id: String,
        name: String,
        description: String,
        requiredStat: AthleteStat,
        requiredXP: Int,
        type: UnlockType,
        isUnlocked: Bool = false
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.requiredStat = requiredStat
        self.requiredXP = requiredXP
        self.type = type
        self.isUnlocked = isUnlocked
    }
}

enum AopProgressionCatalog {
    static let spriteProductionAnchorPath = "mockups/avatar-model/aop-body-base-generated/aop-base-body-360-master-v1.png"

    static let definitions: [AvatarUnlock] = [
        AvatarUnlock(
            id: "comeback-operator",
            name: "Comeback Operator",
            description: "Base title for the first rebuild arc.",
            requiredStat: .discipline,
            requiredXP: 0,
            type: .title
        ),
        AvatarUnlock(
            id: "base-kit",
            name: "Base Kit",
            description: "Starter Aop gear calibrated from the master body reference.",
            requiredStat: .strength,
            requiredXP: 0,
            type: .gear
        ),
        AvatarUnlock(
            id: "base-aura",
            name: "Base Glow",
            description: "Default chamber glow while the rebuild signal comes online.",
            requiredStat: .fuel,
            requiredXP: 0,
            type: .aura
        ),
        AvatarUnlock(
            id: "base-chamber",
            name: "Core Chamber",
            description: "Default Aop chamber anchored to the master base model.",
            requiredStat: .recovery,
            requiredXP: 0,
            type: .chamber
        ),
        AvatarUnlock(
            id: "wraps",
            name: "Training Wraps",
            description: "Unlocked by showing up for strength work.",
            requiredStat: .strength,
            requiredXP: 200,
            type: .accessory
        ),
        AvatarUnlock(
            id: "fuel-aura",
            name: "Fuel Aura",
            description: "Unlocked by stacking better meal ranks.",
            requiredStat: .fuel,
            requiredXP: 180,
            type: .aura
        ),
        AvatarUnlock(
            id: "discipline-title",
            name: "Discipline Title",
            description: "Unlocked by building a real streak.",
            requiredStat: .discipline,
            requiredXP: 250,
            type: .title
        ),
        AvatarUnlock(
            id: "operator-focus",
            name: "Operator Focus",
            description: "Unlocked by protecting recovery while training.",
            requiredStat: .recovery,
            requiredXP: 160,
            type: .pose
        ),
        AvatarUnlock(
            id: "fuel-scout",
            name: "Fuel Scout",
            description: "Aop watches Fuel OS for the next protein anchor.",
            requiredStat: .fuel,
            requiredXP: 160,
            type: .operatorSkill
        ),
        AvatarUnlock(
            id: "training-spotter",
            name: "Training Spotter",
            description: "Aop reacts to training intent and actual set logs.",
            requiredStat: .strength,
            requiredXP: 200,
            type: .operatorSkill
        ),
        AvatarUnlock(
            id: "recovery-guard",
            name: "Recovery Guard",
            description: "Aop flags recovery before intensity climbs.",
            requiredStat: .recovery,
            requiredXP: 160,
            type: .operatorSkill
        ),
        AvatarUnlock(
            id: "streak-keeper",
            name: "Streak Keeper",
            description: "Aop keeps daily proof visible before the day closes.",
            requiredStat: .discipline,
            requiredXP: 240,
            type: .operatorSkill
        ),
        AvatarUnlock(
            id: "celebration-loop",
            name: "Celebration Loop",
            description: "Aop gets a sharper post-proof animation.",
            requiredStat: .discipline,
            requiredXP: 180,
            type: .animation
        ),
        AvatarUnlock(
            id: "operator-kit",
            name: "Operator Kit",
            description: "Aop equips practical comeback gear.",
            requiredStat: .strength,
            requiredXP: 180,
            type: .gear
        ),
        AvatarUnlock(
            id: "aurora-chamber",
            name: "Aurora Chamber",
            description: "Aop's chamber gains a brighter rebuild signal.",
            requiredStat: .fuel,
            requiredXP: 180,
            type: .chamber
        ),
        AvatarUnlock(
            id: "screen-walk",
            name: "Screen Walk",
            description: "Aop learns clean edge movement for app-side appearances.",
            requiredStat: .engine,
            requiredXP: 140,
            type: .animation
        ),
        AvatarUnlock(
            id: "teleport-pop",
            name: "Teleport Pop",
            description: "Aop can hop to the next relevant UI zone.",
            requiredStat: .discipline,
            requiredXP: 320,
            type: .animation
        )
    ]

    static let statNodes: [AopStatNode] = [
        AopStatNode(stat: .strength, title: "Strength", symbolName: "figure.strengthtraining.traditional"),
        AopStatNode(stat: .engine, title: "Engine", symbolName: "bolt.heart.fill"),
        AopStatNode(stat: .fuel, title: "Fuel", symbolName: "fork.knife"),
        AopStatNode(stat: .recovery, title: "Recovery", symbolName: "moon.zzz.fill"),
        AopStatNode(stat: .discipline, title: "Discipline", symbolName: "flame.fill")
    ]

    static let animationDefinitions: [AopAnimationDefinition] = [
        AopAnimationDefinition(id: "idle", name: "Idle", category: .idle, unlockID: "base-kit", appPlacement: "Core Chamber and edge idle"),
        AopAnimationDefinition(id: "walk-run", name: "Walk / Run", category: .walkRun, unlockID: "screen-walk", appPlacement: "Screen edges and transitions"),
        AopAnimationDefinition(id: "train", name: "Train", category: .train, unlockID: "training-spotter", appPlacement: "Train cockpit"),
        AopAnimationDefinition(id: "fuel-scan", name: "Fuel Scan", category: .fuelScan, unlockID: "fuel-scout", appPlacement: "Fuel OS scans"),
        AopAnimationDefinition(id: "point", name: "Point", category: .point, unlockID: "coach-bubble", appPlacement: "Coach prompts and next moves"),
        AopAnimationDefinition(id: "celebrate", name: "Celebrate", category: .celebrate, unlockID: "celebration-loop", appPlacement: "Proof and unlock moments"),
        AopAnimationDefinition(id: "recovery", name: "Recovery", category: .recovery, unlockID: "recovery-guard", appPlacement: "Recovery guardrails"),
        AopAnimationDefinition(id: "sleep", name: "Sleep", category: .sleep, unlockID: "recovery-guard", appPlacement: "Evening recovery state"),
        AopAnimationDefinition(id: "teleport", name: "Teleport", category: .teleport, unlockID: "teleport-pop", appPlacement: "Relevant UI zone jumps"),
        AopAnimationDefinition(id: "ladder-edge", name: "Ladder / Edge", category: .ladderEdge, unlockID: "screen-walk", appPlacement: "Later screen-edge movement")
    ]

    static func unlocks(for profile: RebuildProfile) -> [AvatarUnlock] {
        definitions.map { definition in
            AvatarUnlock(
                id: definition.id,
                name: definition.name,
                description: definition.description,
                requiredStat: definition.requiredStat,
                requiredXP: definition.requiredXP,
                type: definition.type,
                isUnlocked: profile.xp(for: definition.requiredStat) >= definition.requiredXP
            )
        }
    }

    static func unlockedIDs(for profile: RebuildProfile) -> Set<String> {
        Set(unlocks(for: profile).filter(\.isUnlocked).map(\.id))
    }

    static func validEquippedTitle(for profile: RebuildProfile) -> String {
        validLoadoutSelection(for: profile).title.name
    }

    static func validLoadoutSelection(for profile: RebuildProfile) -> AopLoadoutSelection {
        let unlockedByID = Dictionary(uniqueKeysWithValues: unlocks(for: profile).map { ($0.id, $0) })
        return AopLoadoutSelection(
            gear: validUnlock(id: profile.selectedAccessoryID, fallbackID: "base-kit", types: [.gear, .accessory], unlockedByID: unlockedByID),
            aura: validUnlock(id: profile.selectedAuraID, fallbackID: "base-aura", type: .aura, unlockedByID: unlockedByID),
            title: validUnlock(id: profile.selectedTitleID, fallbackID: "comeback-operator", type: .title, unlockedByID: unlockedByID),
            behaviorStyle: firstUnlockedOperatorSkill(for: profile)?.name ?? "Quiet Edge Companion",
            animationStyle: validAnimation(for: profile).name,
            chamber: validUnlock(id: "aurora-chamber", fallbackID: "base-chamber", type: .chamber, unlockedByID: unlockedByID),
            operatorSkills: operatorSkills(for: profile).filter(\.isUnlocked)
        )
    }

    private static func validUnlock(
        id: String,
        fallbackID: String,
        type: AvatarUnlock.UnlockType,
        unlockedByID: [String: AvatarUnlock]
    ) -> AvatarUnlock {
        validUnlock(id: id, fallbackID: fallbackID, types: [type], unlockedByID: unlockedByID)
    }

    static func animations(for profile: RebuildProfile) -> [AopAnimationDefinition] {
        let unlockedIDs = unlockedIDs(for: profile)
        return animationDefinitions.map { definition in
            var updated = definition
            updated.isUnlocked = unlockedIDs.contains(definition.unlockID)
            return updated
        }
    }

    static func operatorSkills(for profile: RebuildProfile) -> [AopOperatorSkill] {
        let unlocksByID = Dictionary(uniqueKeysWithValues: unlocks(for: profile).map { ($0.id, $0) })
        return AopOperatorSkill.definitions.map { skill in
            var updated = skill
            updated.isUnlocked = unlocksByID[skill.unlockID]?.isUnlocked ?? skill.isUnlocked
            return updated
        }
    }

    private static func validUnlock(
        id: String,
        fallbackID: String,
        types: Set<AvatarUnlock.UnlockType>,
        unlockedByID: [String: AvatarUnlock]
    ) -> AvatarUnlock {
        if let requested = unlockedByID[id], types.contains(requested.type), requested.isUnlocked {
            return requested
        }

        return unlockedByID[fallbackID] ?? definitions.first { $0.id == fallbackID }!
    }

    private static func firstUnlockedOperatorSkill(for profile: RebuildProfile) -> AopOperatorSkill? {
        operatorSkills(for: profile).first(where: \.isUnlocked)
    }

    private static func validAnimation(for profile: RebuildProfile) -> AopAnimationDefinition {
        animations(for: profile).last(where: \.isUnlocked) ?? animationDefinitions[0]
    }
}

struct AopOperatorSkill: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let behavior: String
    let unlockID: String
    var isUnlocked: Bool

    static let definitions: [AopOperatorSkill] = [
        AopOperatorSkill(id: "fuel-scout-skill", name: "Fuel Scout", behavior: "Reads the next useful Fuel OS move.", unlockID: "fuel-scout", isUnlocked: false),
        AopOperatorSkill(id: "training-spotter-skill", name: "Training Spotter", behavior: "Reacts to suggested versus actual set logs.", unlockID: "training-spotter", isUnlocked: false),
        AopOperatorSkill(id: "recovery-guard-skill", name: "Recovery Guard", behavior: "Raises a calm recovery guardrail.", unlockID: "recovery-guard", isUnlocked: false),
        AopOperatorSkill(id: "streak-keeper-skill", name: "Streak Keeper", behavior: "Keeps the smallest daily proof visible.", unlockID: "streak-keeper", isUnlocked: false),
        AopOperatorSkill(id: "coach-bubble-skill", name: "Coach Bubble", behavior: "Surfaces short coach prompts near key cards.", unlockID: "discipline-title", isUnlocked: false),
        AopOperatorSkill(id: "screen-walker-skill", name: "Screen Walker", behavior: "Lets Aop travel along app edges.", unlockID: "operator-focus", isUnlocked: false),
        AopOperatorSkill(id: "teleport-skill", name: "Teleport", behavior: "Moves Aop to the next relevant UI zone.", unlockID: "operator-kit", isUnlocked: false),
        AopOperatorSkill(id: "reminder-sense-skill", name: "Reminder Sense", behavior: "Points at missed proof without guilt.", unlockID: "aurora-chamber", isUnlocked: false)
    ]
}

struct AopStatNode: Identifiable, Codable, Hashable {
    var id: String { stat.rawValue }
    let stat: AthleteStat
    let title: String
    let symbolName: String
}

struct AopLoadoutSelection: Equatable {
    let gear: AvatarUnlock
    let aura: AvatarUnlock
    let title: AvatarUnlock
    let behaviorStyle: String
    let animationStyle: String
    let chamber: AvatarUnlock
    let operatorSkills: [AopOperatorSkill]
}

enum AopAnimationCategory: String, CaseIterable, Identifiable, Codable {
    case idle = "Idle"
    case walkRun = "Walk / Run"
    case train = "Train"
    case fuelScan = "Fuel Scan"
    case point = "Point"
    case celebrate = "Celebrate"
    case recovery = "Recovery"
    case sleep = "Sleep"
    case teleport = "Teleport"
    case ladderEdge = "Ladder / Edge"

    var id: String { rawValue }
}

struct AopAnimationDefinition: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let category: AopAnimationCategory
    let unlockID: String
    let appPlacement: String
    var isUnlocked = false
}
