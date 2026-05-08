import Foundation
import SwiftData

@MainActor
enum PersistenceController {
    static func fetchOrCreateProfile(in context: ModelContext) -> RebuildProfile {
        let descriptor = FetchDescriptor<RebuildProfile>()
        if let existing = try? context.fetch(descriptor).first {
            return existing
        }

        let profile = RebuildProfile()
        context.insert(profile)
        try? context.save()
        return profile
    }

    static func seedQuestsIfNeeded(in context: ModelContext) {
        let descriptor = FetchDescriptor<DailyQuest>()
        let existing = (try? context.fetch(descriptor)) ?? []
        guard existing.isEmpty else { return }

        for quest in SampleData.makeQuests() {
            context.insert(quest)
        }
        try? context.save()
    }

    static func fetchOrCreateActiveTrainingProgram(in context: ModelContext, date: Date = .now) -> TrainingProgram {
        let descriptor = FetchDescriptor<TrainingProgram>()
        let programs = (try? context.fetch(descriptor)) ?? []
        if let active = programs.first(where: \.isActive) {
            return active
        }

        let program = SampleData.makeTrainingProgram(startedAt: date)
        context.insert(program)
        try? context.save()
        return program
    }

    static func fetchOrCreateTodayAdjustment(in context: ModelContext, date: Date = .now) -> DailyTrainingAdjustment {
        let key = WorkoutSession.dayKey(for: date)
        let descriptor = FetchDescriptor<DailyTrainingAdjustment>()
        let adjustments = (try? context.fetch(descriptor)) ?? []
        if let existing = adjustments.first(where: { $0.dayKey == key }) {
            return existing
        }

        let adjustment = DailyTrainingAdjustment(date: date, note: "")
        context.insert(adjustment)
        try? context.save()
        return adjustment
    }

    static func fetchOrCreateTodayWorkout(in context: ModelContext, date: Date = .now) -> WorkoutSession {
        let key = WorkoutSession.dayKey(for: date)
        let descriptor = FetchDescriptor<WorkoutSession>()
        let workouts = (try? context.fetch(descriptor)) ?? []
        if let existing = workouts.first(where: { $0.scheduledForDayKey == key }) {
            return existing
        }

        let program = fetchOrCreateActiveTrainingProgram(in: context, date: date)
        let adjustment = fetchOrCreateTodayAdjustment(in: context, date: date)
        let note = adjustment.note.trimmingCharacters(in: .whitespacesAndNewlines)
        let workout = CoachService().buildWorkout(
            from: program,
            date: date,
            adjustment: note.isEmpty ? nil : adjustment
        )
        context.insert(workout)
        try? context.save()
        return workout
    }
}
