import Foundation
#if canImport(HealthKit)
import HealthKit
#endif

struct HealthDailySnapshot: Codable, Equatable, Sendable {
    var date: Date
    var activeEnergyCalories: Double?
    var stepCount: Int?
    var sleepHours: Double?
    var restingHeartRate: Double?
    var workoutMinutes: Int?
}

extension HealthDailySnapshot {
    var hasAnyHealthData: Bool {
        activeEnergyCalories != nil
            || stepCount != nil
            || sleepHours != nil
            || restingHeartRate != nil
            || workoutMinutes != nil
    }

    var stepText: String {
        guard let stepCount else { return "--" }
        if stepCount >= 1_000 {
            return "\((Double(stepCount) / 1_000).formatted(.number.precision(.fractionLength(0...1))))k"
        }
        return "\(stepCount)"
    }

    var activeEnergyText: String {
        guard let activeEnergyCalories else { return "--" }
        return "\(Int(activeEnergyCalories.rounded()))"
    }

    var sleepText: String {
        guard let sleepHours else { return "--" }
        return String(format: "%.1fh", sleepHours + 0.0001)
    }

    var restingHeartRateText: String {
        guard let restingHeartRate else { return "--" }
        return "\(Int(restingHeartRate.rounded()))"
    }

    var workoutMinutesText: String {
        guard let workoutMinutes else { return "--" }
        return "\(workoutMinutes)m"
    }

    var readinessScore: Int {
        guard hasAnyHealthData else { return 50 }

        var score = 48
        if let sleepHours {
            if sleepHours >= 7 { score += 20 }
            else if sleepHours >= 6 { score += 12 }
            else { score -= 8 }
        }
        if let stepCount {
            if stepCount >= 8_000 { score += 12 }
            else if stepCount >= 4_000 { score += 6 }
        }
        if let workoutMinutes, workoutMinutes > 0 {
            score += min(12, max(4, workoutMinutes / 8))
        }
        if let activeEnergyCalories, activeEnergyCalories >= 450 {
            score += 8
        }
        if let restingHeartRate {
            if restingHeartRate <= 62 { score += 8 }
            else if restingHeartRate >= 78 { score -= 8 }
        }

        return min(100, max(0, score))
    }

    var guardrailText: String {
        guard hasAnyHealthData else {
            return "Connect Apple Health to make readiness automatic."
        }
        if readinessScore >= 75 {
            return "Body signal looks ready. Keep the guardrails visible."
        }
        if readinessScore >= 55 {
            return "Moderate signal. Warm up longer before loading."
        }
        return "Recovery signal is low. Protect intensity today."
    }
}

protocol HealthSnapshotProviding: Sendable {
    func requestAuthorization() async throws -> Bool
    func dailySnapshot(for date: Date) async throws -> HealthDailySnapshot
}

struct SystemHealthSnapshotProvider: HealthSnapshotProviding {
#if canImport(HealthKit)
    private let healthStore = HKHealthStore()
#endif

    func requestAuthorization() async throws -> Bool {
#if canImport(HealthKit)
        guard HKHealthStore.isHealthDataAvailable() else { return false }
        let types = readTypes
        return try await withCheckedThrowingContinuation { continuation in
            healthStore.requestAuthorization(toShare: [], read: types) { success, error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume(returning: success)
                }
            }
        }
#else
        return false
#endif
    }

    func dailySnapshot(for date: Date) async throws -> HealthDailySnapshot {
#if canImport(HealthKit)
        guard HKHealthStore.isHealthDataAvailable() else {
            return HealthDailySnapshot(date: date)
        }

        async let steps = quantitySum(identifier: .stepCount, unit: .count(), date: date)
        async let activeEnergy = quantitySum(identifier: .activeEnergyBurned, unit: .kilocalorie(), date: date)
        async let restingHeartRate = quantityAverage(identifier: .restingHeartRate, unit: HKUnit.count().unitDivided(by: .minute()), date: date)
        async let sleepHours = sleepDurationHours(for: date)
        async let workoutMinutes = workoutMinutes(for: date)

        return HealthDailySnapshot(
            date: date,
            activeEnergyCalories: try await activeEnergy,
            stepCount: try await steps.map { Int($0.rounded()) },
            sleepHours: try await sleepHours,
            restingHeartRate: try await restingHeartRate,
            workoutMinutes: try await workoutMinutes
        )
#else
        return HealthDailySnapshot(date: date)
#endif
    }
}

#if canImport(HealthKit)
private extension SystemHealthSnapshotProvider {
    var readTypes: Set<HKObjectType> {
        var types: Set<HKObjectType> = []
        [
            HKQuantityType.quantityType(forIdentifier: .stepCount),
            HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned),
            HKQuantityType.quantityType(forIdentifier: .restingHeartRate),
            HKObjectType.categoryType(forIdentifier: .sleepAnalysis),
            HKObjectType.workoutType()
        ].forEach { type in
            if let type {
                types.insert(type)
            }
        }
        return types
    }

    func quantitySum(identifier: HKQuantityTypeIdentifier, unit: HKUnit, date: Date) async throws -> Double? {
        try await quantityStatistic(identifier: identifier, unit: unit, date: date, option: .cumulativeSum)
    }

    func quantityAverage(identifier: HKQuantityTypeIdentifier, unit: HKUnit, date: Date) async throws -> Double? {
        try await quantityStatistic(identifier: identifier, unit: unit, date: date, option: .discreteAverage)
    }

    func quantityStatistic(identifier: HKQuantityTypeIdentifier, unit: HKUnit, date: Date, option: HKStatisticsOptions) async throws -> Double? {
        guard let type = HKQuantityType.quantityType(forIdentifier: identifier) else { return nil }
        let predicate = sameDayPredicate(for: date)
        return try await withCheckedThrowingContinuation { continuation in
            let query = HKStatisticsQuery(quantityType: type, quantitySamplePredicate: predicate, options: option) { _, statistics, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }

                let quantity = option == .cumulativeSum
                    ? statistics?.sumQuantity()
                    : statistics?.averageQuantity()
                continuation.resume(returning: quantity?.doubleValue(for: unit))
            }
            healthStore.execute(query)
        }
    }

    func sleepDurationHours(for date: Date) async throws -> Double? {
        guard let type = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) else { return nil }
        let predicate = sameDayPredicate(for: date)
        return try await withCheckedThrowingContinuation { continuation in
            let query = HKSampleQuery(sampleType: type, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: nil) { _, samples, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }

                let seconds = (samples as? [HKCategorySample] ?? [])
                    .filter { sample in
                        sample.value == HKCategoryValueSleepAnalysis.asleepUnspecified.rawValue
                            || sample.value == HKCategoryValueSleepAnalysis.asleepCore.rawValue
                            || sample.value == HKCategoryValueSleepAnalysis.asleepDeep.rawValue
                            || sample.value == HKCategoryValueSleepAnalysis.asleepREM.rawValue
                    }
                    .reduce(0) { total, sample in
                        total + sample.endDate.timeIntervalSince(sample.startDate)
                    }
                continuation.resume(returning: seconds > 0 ? seconds / 3_600 : nil)
            }
            healthStore.execute(query)
        }
    }

    func workoutMinutes(for date: Date) async throws -> Int? {
        let predicate = sameDayPredicate(for: date)
        return try await withCheckedThrowingContinuation { continuation in
            let query = HKSampleQuery(sampleType: .workoutType(), predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: nil) { _, samples, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }

                let minutes = (samples as? [HKWorkout] ?? []).reduce(0.0) { total, workout in
                    total + workout.duration / 60
                }
                continuation.resume(returning: minutes > 0 ? Int(minutes.rounded()) : nil)
            }
            healthStore.execute(query)
        }
    }

    func sameDayPredicate(for date: Date) -> NSPredicate {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: date)
        let end = calendar.date(byAdding: .day, value: 1, to: start) ?? date
        return HKQuery.predicateForSamples(withStart: start, end: end, options: [.strictStartDate])
    }
}
#endif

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
