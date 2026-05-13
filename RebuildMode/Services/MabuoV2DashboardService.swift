import Foundation

enum TodayActivityDockMode: String, CaseIterable, Identifiable, Codable {
    case health = "Health"
    case activity = "Activity"
    case quests = "Quests"

    var id: String { rawValue }
}

struct TodayActivityDockSummary: Equatable {
    var mode: TodayActivityDockMode
    var reason: String
    var activitySignal: String
    var unfinishedQuestCount: Int
}

struct FuelDaySummary {
    var date: Date
    var loggedMealCount: Int
    var expectedMealCount: Int
    var calories: Int
    var protein: Int
    var carbs: Int
    var fat: Int
    var target: NutritionTarget
    var readiness: RecompReadiness
    var mealsBySlot: [MealSlot: MealScan]

    var remainingProtein: Int {
        max(0, target.protein - protein)
    }

    var proteinProgress: Double {
        guard target.protein > 0 else { return 0 }
        return min(1, max(0, Double(protein) / Double(target.protein)))
    }
}

struct RecompReadiness: Equatable {
    var score: Int
    var title: String
    var nextMove: String
    var proteinProgress: Double
    var mealCompletionProgress: Double
}

struct ComebackSignalSummary: Equatable {
    var headline: String
    var bestSignal: String
    var nextCorrection: String
    var rebuildScore: Int
    var rank: String
    var currentStreak: Int
    var proofDays: [ProofDaySummary]
    var laneSummaries: [PerformanceLaneSummary]
    var strongestLane: AthleteStat
    var weakestLane: AthleteStat
    var reportCards: [ComebackReportCardSummary]

    var formLabel: String {
        if rebuildScore >= 70 { return "Breakthrough Mode" }
        if rebuildScore >= 40 { return "Builder Mode" }
        return "Comeback Mode"
    }

    var proofRippleCount: Int {
        proofDays.reduce(0) { $0 + $1.completedLanes.count }
    }

    var proofRippleText: String {
        let ripple = proofRippleCount == 1 ? "proof ripple" : "proof ripples"
        return "\(proofRippleCount) \(ripple) across the seven-day board."
    }

    var todayCorrectionTitle: String {
        "Fix \(weakestLane.rawValue)"
    }

    var momentumLabel: String {
        let recentProofDays = proofDays.suffix(3).filter { $0.completedLanes.isEmpty == false }.count
        if recentProofDays >= 3 { return "Momentum building" }
        if recentProofDays == 2 { return "Momentum holding" }
        if recentProofDays == 1 { return "Momentum needs a spark" }
        return "Momentum reset"
    }

    var bestProofText: String {
        let count = laneSummaries.first(where: { $0.stat == strongestLane })?.completedDays ?? 0
        return "\(strongestLane.rawValue) proof leads the week at \(count)/7."
    }

    var nextMilestoneText: String {
        let nextTarget: Int
        switch rebuildScore {
        case ..<40:
            nextTarget = 40
        case ..<70:
            nextTarget = 70
        case ..<100:
            nextTarget = 100
        default:
            return "Max signal reached. Maintain the standard."
        }
        return "\(nextTarget - rebuildScore)% until the next rebuild tier."
    }
}

struct ProofDaySummary: Identifiable, Equatable {
    var id: String { dayKey }
    var date: Date
    var dayKey: String
    var completedLanes: [AthleteStat]
}

struct PerformanceLaneSummary: Identifiable, Equatable {
    var id: String { stat.id }
    var stat: AthleteStat
    var completedDays: Int
    var targetDays: Int

    var progress: Double {
        guard targetDays > 0 else { return 0 }
        return min(1, max(0, Double(completedDays) / Double(targetDays)))
    }
}

struct ComebackReportCardSummary: Identifiable, Equatable {
    var id: String { title }
    var title: String
    var stat: AthleteStat?
    var scoreText: String
    var whatImproved: String
    var whatWasInconsistent: String
    var signalReason: String
    var correction: String
    var todayAction: String
}

struct AopGrowthSnapshot: Equatable {
    var currentForm: AvatarForm
    var rank: String
    var rebuiltPercent: Int
    var nextUnlock: AvatarUnlock?
    var evolutionPath: [AopEvolutionStep]
    var operatorSkills: [AopOperatorSkill]
    var recentRewards: [String]
}

struct AopEvolutionStep: Identifiable, Equatable {
    var id: String { form.id }
    var form: AvatarForm
    var isCurrent: Bool
    var isUnlocked: Bool
}

struct MabuoV2DashboardService {
    var calendar: Calendar = .current

    func chooseTodayDockMode(
        unfinishedQuestCount: Int,
        recoveryGuardrailActive: Bool = false,
        recoveryReadinessScore: Int? = nil,
        latestRewardText: String? = nil,
        completedWorkoutCount: Int = 0,
        loggedMealCount: Int = 0,
        xpGainedToday: Int = 0,
        newUnlockIDs: [String] = []
    ) -> TodayActivityDockSummary {
        let lowRecovery = recoveryReadinessScore.map { $0 < 45 } ?? false
        if recoveryGuardrailActive || lowRecovery {
            return TodayActivityDockSummary(
                mode: .health,
                reason: "Recovery needs the first check before more intensity.",
                activitySignal: "Readiness \(recoveryReadinessScore ?? 0)%",
                unfinishedQuestCount: unfinishedQuestCount
            )
        }

        let hasActivitySignal = latestRewardText?.isEmpty == false
            || completedWorkoutCount > 0
            || loggedMealCount > 0
            || xpGainedToday > 0
            || newUnlockIDs.isEmpty == false

        if hasActivitySignal {
            let signal = latestRewardText ?? activitySignalText(
                completedWorkoutCount: completedWorkoutCount,
                loggedMealCount: loggedMealCount,
                xpGainedToday: xpGainedToday,
                newUnlockIDs: newUnlockIDs
            )
            return TodayActivityDockSummary(
                mode: .activity,
                reason: "Recent proof should stay visible.",
                activitySignal: signal,
                unfinishedQuestCount: unfinishedQuestCount
            )
        }

        return TodayActivityDockSummary(
            mode: .health,
            reason: unfinishedQuestCount > 0 ? "Health stays first; proof can wait behind readiness." : "Start from readiness, then decide the next move.",
            activitySignal: unfinishedQuestCount > 0 ? "\(unfinishedQuestCount) proofs waiting" : "No reward event yet",
            unfinishedQuestCount: unfinishedQuestCount
        )
    }

    func fuelSummary(for meals: [MealScan], target: NutritionTarget, date: Date) -> FuelDaySummary {
        let dayMeals = meals.filter { calendar.isDate($0.createdAt, inSameDayAs: date) }
        let protein = dayMeals.reduce(0) { $0 + $1.protein }
        let expectedMealCount = 4
        let readiness = recompReadiness(
            protein: protein,
            mealCount: dayMeals.count,
            expectedMealCount: expectedMealCount,
            target: target
        )

        return FuelDaySummary(
            date: date,
            loggedMealCount: dayMeals.count,
            expectedMealCount: expectedMealCount,
            calories: dayMeals.reduce(0) { $0 + $1.calories },
            protein: protein,
            carbs: dayMeals.reduce(0) { $0 + $1.carbs },
            fat: dayMeals.reduce(0) { $0 + $1.fat },
            target: target,
            readiness: readiness,
            mealsBySlot: dayMeals.reduce(into: [:]) { result, meal in
                result[meal.mealSlot] = meal
            }
        )
    }

    func comebackSignal(
        profile: RebuildProfile,
        quests: [DailyQuest],
        meals: [MealScan],
        workouts: [WorkoutSession],
        calendar: Calendar? = nil,
        now: Date = .now
    ) -> ComebackSignalSummary {
        let activeCalendar = calendar ?? self.calendar
        let proofDays = (0..<7).reversed().compactMap { offset -> ProofDaySummary? in
            guard let date = activeCalendar.date(byAdding: .day, value: -offset, to: now) else { return nil }
            return proofDaySummary(date: date, quests: quests, meals: meals, workouts: workouts, calendar: activeCalendar)
        }
        let laneCounts = laneCounts(in: proofDays)
        let bestLane = bestLane(from: laneCounts)
        let correctionLane = correctionLane(from: laneCounts, meals: meals, now: now, calendar: activeCalendar)
        let strongDays = proofDays.filter { $0.completedLanes.isEmpty == false }.count
        let laneSummaries = coreLanes.map { lane in
            PerformanceLaneSummary(
                stat: lane,
                completedDays: laneCounts[lane, default: 0],
                targetDays: 7
            )
        }

        return ComebackSignalSummary(
            headline: "You stacked \(strongDays) proof days this week.",
            bestSignal: bestSignalText(for: bestLane, count: laneCounts[bestLane, default: 0]),
            nextCorrection: correctionText(for: correctionLane),
            rebuildScore: min(100, max(0, profile.bodyRebuiltPercent)),
            rank: profile.rank,
            currentStreak: profile.currentStreak,
            proofDays: proofDays,
            laneSummaries: laneSummaries,
            strongestLane: bestLane,
            weakestLane: correctionLane,
            reportCards: reportCards(
                laneSummaries: laneSummaries,
                bestLane: bestLane,
                correctionLane: correctionLane,
                strongDays: strongDays
            )
        )
    }

    func aopGrowthSnapshot(profile: RebuildProfile, recentRewards: [String]) -> AopGrowthSnapshot {
        let unlocks = AopProgressionCatalog.unlocks(for: profile)
        let nextUnlock = unlocks
            .filter { $0.isUnlocked == false }
            .sorted { $0.requiredXP < $1.requiredXP }
            .first

        return AopGrowthSnapshot(
            currentForm: profile.avatarForm,
            rank: profile.rank,
            rebuiltPercent: profile.bodyRebuiltPercent,
            nextUnlock: nextUnlock,
            evolutionPath: AvatarForm.allCases.map { form in
                AopEvolutionStep(
                    form: form,
                    isCurrent: form == profile.avatarForm,
                    isUnlocked: isForm(form, unlockedFor: profile.avatarForm)
                )
            },
            operatorSkills: AopProgressionCatalog.operatorSkills(for: profile),
            recentRewards: recentRewards
        )
    }

    private func recompReadiness(protein: Int, mealCount: Int, expectedMealCount: Int, target: NutritionTarget) -> RecompReadiness {
        let proteinProgress = target.protein > 0 ? min(1, max(0, Double(protein) / Double(target.protein))) : 0
        let mealProgress = expectedMealCount > 0 ? min(1, Double(mealCount) / Double(expectedMealCount)) : 0
        let score = Int((proteinProgress * 70 + mealProgress * 30).rounded())

        let nextMove: String
        let title: String
        if proteinProgress < 0.65 {
            title = "Protein needs an anchor"
            nextMove = "Anchor the next meal with protein and keep the day moving."
        } else if mealProgress < 0.75 {
            title = "Good direction"
            nextMove = "Complete another meal slot so the day has enough fuel."
        } else {
            title = "Recomp signal is steady"
            nextMove = "Hold the line and close the remaining slot cleanly."
        }

        return RecompReadiness(
            score: score,
            title: title,
            nextMove: nextMove,
            proteinProgress: proteinProgress,
            mealCompletionProgress: mealProgress
        )
    }

    private func proofDaySummary(
        date: Date,
        quests: [DailyQuest],
        meals: [MealScan],
        workouts: [WorkoutSession],
        calendar: Calendar
    ) -> ProofDaySummary {
        var lanes: [AthleteStat] = []

        if workouts.contains(where: { calendar.isDate($0.startedAt, inSameDayAs: date) && $0.isComplete }) {
            lanes.append(.strength)
        }
        if meals.contains(where: { calendar.isDate($0.createdAt, inSameDayAs: date) }) {
            lanes.append(.fuel)
        }
        let completedQuests = quests.filter { $0.isCompleted && calendar.isDate($0.createdAt, inSameDayAs: date) }
        for stat in [AthleteStat.recovery, .discipline, .engine] where completedQuests.contains(where: { $0.stat == stat }) {
            lanes.append(stat)
        }

        return ProofDaySummary(
            date: date,
            dayKey: WorkoutSession.dayKey(for: date, calendar: calendar),
            completedLanes: lanes
        )
    }

    private func laneCounts(in proofDays: [ProofDaySummary]) -> [AthleteStat: Int] {
        proofDays.reduce(into: [:]) { counts, day in
            for lane in Set(day.completedLanes) {
                counts[lane, default: 0] += 1
            }
        }
    }

    private func bestLane(from counts: [AthleteStat: Int]) -> AthleteStat {
        coreLanes.max { left, right in
            counts[left, default: 0] < counts[right, default: 0]
        } ?? .discipline
    }

    private func correctionLane(from counts: [AthleteStat: Int], meals: [MealScan], now: Date, calendar: Calendar) -> AthleteStat {
        if meals.contains(where: { calendar.isDate($0.createdAt, inSameDayAs: now) }) == false {
            return .fuel
        }

        let priority: [AthleteStat] = [.recovery, .fuel, .strength, .discipline, .engine]
        return priority.min { left, right in
            counts[left, default: 0] < counts[right, default: 0]
        } ?? .discipline
    }

    private var coreLanes: [AthleteStat] {
        [.strength, .fuel, .recovery, .discipline, .engine]
    }

    private func reportCards(
        laneSummaries: [PerformanceLaneSummary],
        bestLane: AthleteStat,
        correctionLane: AthleteStat,
        strongDays: Int
    ) -> [ComebackReportCardSummary] {
        let summaryByLane = Dictionary(uniqueKeysWithValues: laneSummaries.map { ($0.stat, $0) })
        let training = reportCard(
            title: "Training Report",
            stat: .strength,
            summary: summaryByLane[.strength],
            bestLane: bestLane,
            correctionLane: correctionLane
        )
        let fuel = reportCard(
            title: "Fuel Report",
            stat: .fuel,
            summary: summaryByLane[.fuel],
            bestLane: bestLane,
            correctionLane: correctionLane
        )
        let recovery = reportCard(
            title: "Recovery Report",
            stat: .recovery,
            summary: summaryByLane[.recovery],
            bestLane: bestLane,
            correctionLane: correctionLane
        )
        let discipline = reportCard(
            title: "Discipline Report",
            stat: .discipline,
            summary: summaryByLane[.discipline],
            bestLane: bestLane,
            correctionLane: correctionLane
        )
        let overall = ComebackReportCardSummary(
            title: "Overall Comeback Report",
            stat: nil,
            scoreText: "\(strongDays)/7 proof days",
            whatImproved: strongDays > 0 ? "You created visible proof on \(strongDays) days." : "The board is quiet, which makes today's first proof obvious.",
            whatWasInconsistent: "The lowest lane is \(correctionLane.rawValue). That is the first bottleneck to clean up.",
            signalReason: "Mabuo chose \(bestLane.rawValue) as the strongest signal and \(correctionLane.rawValue) as the next correction.",
            correction: correctionText(for: correctionLane),
            todayAction: todayAction(for: correctionLane)
        )
        return [training, fuel, recovery, discipline, overall]
    }

    private func reportCard(
        title: String,
        stat: AthleteStat,
        summary: PerformanceLaneSummary?,
        bestLane: AthleteStat,
        correctionLane: AthleteStat
    ) -> ComebackReportCardSummary {
        let count = summary?.completedDays ?? 0
        let improved = count > 0
            ? "\(stat.rawValue) showed up \(count)x in the proof grid."
            : "\(stat.rawValue) has not landed yet this week."
        let inconsistent = count >= 4
            ? "Consistency is holding. Keep the floor repeatable."
            : "\(stat.rawValue) needs more repeatable proof before the week closes."
        let reason: String
        if stat == bestLane {
            reason = "This lane has the strongest completed count in the seven-day window."
        } else if stat == correctionLane {
            reason = "This lane is the current bottleneck Mabuo wants corrected first."
        } else {
            reason = "This lane supports the comeback but is not the leading signal today."
        }

        return ComebackReportCardSummary(
            title: title,
            stat: stat,
            scoreText: "\(count)/7 days",
            whatImproved: improved,
            whatWasInconsistent: inconsistent,
            signalReason: reason,
            correction: stat == correctionLane ? correctionText(for: stat) : "Keep this lane simple and repeatable.",
            todayAction: todayAction(for: stat)
        )
    }

    private func todayAction(for lane: AthleteStat) -> String {
        switch lane {
        case .strength: return "Complete the smallest planned strength session."
        case .engine: return "Add a short Zone 2 or walk proof."
        case .fuel: return "Anchor the next meal with protein."
        case .recovery: return "Protect sleep, breathing, or mobility before more intensity."
        case .discipline: return "Close one daily quest without making it dramatic."
        case .craft: return "Improve one small system you will reuse."
        }
    }

    private func bestSignalText(for lane: AthleteStat, count: Int) -> String {
        guard count > 0 else { return "You still created proof this week." }
        switch lane {
        case .strength: return "Strength showed up \(count)x this week."
        case .engine: return "Engine work showed up \(count)x this week."
        case .fuel: return "Fuel was logged \(count)x this week."
        case .recovery: return "Recovery protected the rebuild \(count)x this week."
        case .discipline: return "Discipline proof landed \(count)x this week."
        case .craft: return "Craft proof landed \(count)x this week."
        }
    }

    private func correctionText(for lane: AthleteStat) -> String {
        switch lane {
        case .strength: return "Training consistency is the bottleneck. Rebuild the floor."
        case .engine: return "Engine work is thin. Add the smallest Zone 2 proof."
        case .fuel: return "Fuel consistency is the bottleneck. Anchor the next meal with protein."
        case .recovery: return "Recovery needs protection before intensity goes up."
        case .discipline: return "Discipline is thin. Complete the smallest proof today."
        case .craft: return "Craft is quiet. Make one useful thing easier to repeat."
        }
    }

    private func activitySignalText(completedWorkoutCount: Int, loggedMealCount: Int, xpGainedToday: Int, newUnlockIDs: [String]) -> String {
        if xpGainedToday > 0 { return "+\(xpGainedToday) XP today" }
        if completedWorkoutCount > 0 { return "\(completedWorkoutCount) workout proof complete" }
        if loggedMealCount > 0 { return "\(loggedMealCount) fuel logs complete" }
        if newUnlockIDs.isEmpty == false { return "\(newUnlockIDs.count) Aop unlocks" }
        return "Progress signal active"
    }

    private func isForm(_ form: AvatarForm, unlockedFor current: AvatarForm) -> Bool {
        guard let formIndex = AvatarForm.allCases.firstIndex(of: form),
              let currentIndex = AvatarForm.allCases.firstIndex(of: current) else {
            return false
        }
        return formIndex <= currentIndex
    }
}
