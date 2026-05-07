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
}
