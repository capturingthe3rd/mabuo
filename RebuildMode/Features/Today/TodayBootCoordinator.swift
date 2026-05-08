import Foundation

struct TodayBootCoordinator {
    var foregroundReplayThreshold: TimeInterval = 45
    var hasBootedThisSession = false
    var backgroundedAt: Date?

    mutating func shouldBootOnAppear(now: Date) -> Bool {
        guard hasBootedThisSession == false else { return false }
        hasBootedThisSession = true
        backgroundedAt = nil
        return true
    }

    mutating func didEnterBackground(at date: Date) {
        backgroundedAt = date
    }

    mutating func shouldBootOnForeground(at date: Date) -> Bool {
        guard let backgroundedAt else { return false }
        self.backgroundedAt = nil

        if date.timeIntervalSince(backgroundedAt) >= foregroundReplayThreshold {
            hasBootedThisSession = true
            return true
        }

        return false
    }

    mutating func markBootComplete() {
        hasBootedThisSession = true
        backgroundedAt = nil
    }
}
