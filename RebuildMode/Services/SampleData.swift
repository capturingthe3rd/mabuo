import Foundation

enum SampleData {
    static func makeProfile() -> RebuildProfile {
        RebuildProfile(
            rank: "D",
            avatarForm: .comeback,
            strengthXP: 120,
            engineXP: 80,
            fuelXP: 60,
            recoveryXP: 45,
            disciplineXP: 100,
            bodyRebuiltPercent: 12,
            currentStreak: 2
        )
    }

    static func makeQuests() -> [DailyQuest] {
        [
            DailyQuest(title: "Strength Session", detail: "Complete today's coach workout", stat: .strength, xpReward: 35),
            DailyQuest(title: "Move 8,000 Steps", detail: "Engine rebuild and conditioning", stat: .engine, xpReward: 25),
            DailyQuest(title: "Scan Two Meals", detail: "Get Fuel ranks from meal photos", stat: .fuel, xpReward: 30),
            DailyQuest(title: "Sleep Check", detail: "Log recovery quality", stat: .recovery, xpReward: 20),
            DailyQuest(title: "30 min on Rebuild Mode", detail: "Any meaningful work counts. Just show up.", stat: .craft, xpReward: 25)
        ]
    }

    static func makeTrainingProgram(startedAt: Date = Date(timeIntervalSinceReferenceDate: 0)) -> TrainingProgram {
        TrainingProgram(
            title: "Mabuo Comeback Athlete Base",
            isActive: true,
            startedAt: startedAt,
            programDays: [
                ProgramDay(
                    title: "Mabuo Base Day 1",
                    dayIndex: 0,
                    focus: "Strength base, Zone 2, posture reset",
                    exerciseNames: ["Back Squat", "Bench Press", "Incline Walk", "Couch Stretch Breathing"]
                ),
                ProgramDay(
                    title: "Mabuo Base Day 2",
                    dayIndex: 1,
                    focus: "Posterior chain, carry, breathing",
                    exerciseNames: ["Romanian Deadlift", "Dumbbell Row", "Farmer Carry", "Wall Slides"]
                ),
                ProgramDay(
                    title: "Mabuo Reset Day",
                    dayIndex: 2,
                    focus: "Mobility, recovery walk, APT reset",
                    exerciseNames: ["Recovery Walk", "Dead Bug", "World's Greatest Stretch", "Couch Stretch Breathing"]
                )
            ]
        )
    }

    static func makeFuelDay(date: Date = .now) -> [MealScan] {
        [
            MealAnalysisService().analyzeMeal(imageData: Data([1, 2, 3]), mealSlot: .breakfast),
            MealAnalysisService().analyzeMeal(imageData: Data([4, 5, 6]), mealSlot: .lunch)
        ].map { meal in
            meal.createdAt = date
            return meal
        }
    }

    static let exercises: [Exercise] = [
        Exercise(name: "Back Squat", category: .strength, primaryMuscles: ["Quads", "Glutes"], equipment: ["Barbell"], difficulty: "Intermediate", movementPattern: .squat, cues: ["Brace before descent", "Drive through midfoot"], substitutions: ["Goblet Squat", "Leg Press"]),
        Exercise(name: "Bench Press", category: .strength, primaryMuscles: ["Chest", "Triceps"], equipment: ["Barbell"], difficulty: "Intermediate", movementPattern: .push, cues: ["Set shoulder blades", "Press with control"], substitutions: ["Dumbbell Press", "Push-Up"]),
        Exercise(name: "Romanian Deadlift", category: .strength, primaryMuscles: ["Hamstrings", "Glutes"], equipment: ["Barbell"], difficulty: "Intermediate", movementPattern: .hinge, cues: ["Hips back", "Keep lats tight"], substitutions: ["Dumbbell RDL", "Hip Hinge Drill"]),
        Exercise(name: "Incline Walk", category: .conditioning, primaryMuscles: ["Calves", "Glutes"], equipment: ["Treadmill"], difficulty: "Beginner", movementPattern: .conditioning, cues: ["Tall posture", "Nasal breathing if possible"], substitutions: ["Outdoor Walk", "Bike Zone 2"]),
        Exercise(name: "Dumbbell Row", category: .strength, primaryMuscles: ["Lats", "Upper Back"], equipment: ["Dumbbell"], difficulty: "Beginner", movementPattern: .pull, cues: ["Pull elbow to hip", "Keep ribs down"], substitutions: ["Cable Row", "Band Row"]),
        Exercise(name: "Farmer Carry", category: .strength, primaryMuscles: ["Grip", "Core", "Traps"], equipment: ["Dumbbells"], difficulty: "Beginner", movementPattern: .carry, cues: ["Walk tall", "Do not let weight sway"], substitutions: ["Suitcase Carry", "Trap Bar Carry"]),
        Exercise(name: "Dead Bug", category: .mobility, primaryMuscles: ["Core", "Hip Flexors"], equipment: ["Bodyweight"], difficulty: "Beginner", movementPattern: .core, cues: ["Low back stays heavy", "Exhale as leg reaches"], substitutions: ["Heel Tap", "Bird Dog"]),
        Exercise(name: "World's Greatest Stretch", category: .mobility, primaryMuscles: ["Hips", "T-Spine"], equipment: ["Bodyweight"], difficulty: "Beginner", movementPattern: .mobility, cues: ["Long spine", "Rotate through upper back"], substitutions: ["Lunge Stretch", "Open Book"]),
        Exercise(name: "Couch Stretch Breathing", category: .breathing, primaryMuscles: ["Hip Flexors", "Diaphragm"], equipment: ["Wall"], difficulty: "Beginner", movementPattern: .breathing, cues: ["Slow nasal inhale", "Long relaxed exhale"], substitutions: ["Half-Kneeling Hip Flexor Stretch", "Box Breathing"]),
        Exercise(name: "Wall Slides", category: .posture, primaryMuscles: ["Upper Back", "Shoulders"], equipment: ["Wall"], difficulty: "Beginner", movementPattern: .posture, cues: ["Ribs stacked over hips", "Slide without shrugging"], substitutions: ["Band Pull-Apart", "Prone Y Raise"]),
        Exercise(name: "Tempo Air Squat", category: .conditioning, primaryMuscles: ["Quads", "Glutes"], equipment: ["Bodyweight"], difficulty: "Beginner", movementPattern: .squat, cues: ["Three-second descent", "Stand with intent"], substitutions: ["Box Squat", "Goblet Squat"]),
        Exercise(name: "Recovery Walk", category: .recovery, primaryMuscles: ["Calves", "Hips"], equipment: ["Bodyweight"], difficulty: "Beginner", movementPattern: .conditioning, cues: ["Easy pace", "Finish fresher than you started"], substitutions: ["Easy Bike", "Gentle Swim"])
    ]
}
