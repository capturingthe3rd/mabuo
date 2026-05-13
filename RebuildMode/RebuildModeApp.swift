import SwiftUI
import SwiftData

@main
struct RebuildModeApp: App {
    var body: some Scene {
        WindowGroup {
            AppRootView()
        }
        .modelContainer(for: [
            RebuildProfile.self,
            DailyQuest.self,
            WorkoutSession.self,
            TrainingProgram.self,
            DailyTrainingAdjustment.self,
            MealScan.self,
            FoodMemory.self
        ])
    }
}
