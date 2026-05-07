import Foundation

struct HealthDailySnapshot: Codable, Equatable, Sendable {
    var date: Date
    var activeEnergyCalories: Double?
    var stepCount: Int?
    var sleepHours: Double?
    var restingHeartRate: Double?
    var workoutMinutes: Int?
}

protocol HealthSnapshotProviding: Sendable {
    func dailySnapshot(for date: Date) async throws -> HealthDailySnapshot
}

struct MusicFocusTrack: Identifiable, Codable, Equatable, Sendable {
    let id: String
    var title: String
    var artist: String
    var duration: TimeInterval?
    var moodTags: [String]
}

protocol MusicQueueProviding: Sendable {
    func tracks(for mood: MusicFocusMood, limit: Int) async throws -> [MusicFocusTrack]
}

enum MusicFocusMood: String, CaseIterable, Codable, Sendable {
    case warmup
    case focus
    case recovery
    case windDown
}

struct TrainingVideoAsset: Identifiable, Codable, Equatable, Sendable {
    let id: UUID
    var title: String
    var createdAt: Date
    var duration: TimeInterval
    var localBookmark: Data?
    var tags: [String]

    init(
        id: UUID = UUID(),
        title: String,
        createdAt: Date,
        duration: TimeInterval,
        localBookmark: Data? = nil,
        tags: [String] = []
    ) {
        self.id = id
        self.title = title
        self.createdAt = createdAt
        self.duration = duration
        self.localBookmark = localBookmark
        self.tags = tags
    }
}

protocol TrainingVideoLibraryProviding: Sendable {
    func recentVideos(limit: Int) async throws -> [TrainingVideoAsset]
    func videos(tagged tag: String, limit: Int) async throws -> [TrainingVideoAsset]
}

struct CueCard: Identifiable, Codable, Equatable, Sendable {
    enum Category: String, CaseIterable, Codable, Sendable {
        case workout
        case nutrition
        case recovery
        case mindset
    }

    let id: UUID
    var title: String
    var body: String
    var category: Category
    var priority: Int

    init(
        id: UUID = UUID(),
        title: String,
        body: String,
        category: Category,
        priority: Int = 0
    ) {
        self.id = id
        self.title = title
        self.body = body
        self.category = category
        self.priority = priority
    }
}

protocol CueCardProviding: Sendable {
    func cueCards(for date: Date, limit: Int) async throws -> [CueCard]
}
