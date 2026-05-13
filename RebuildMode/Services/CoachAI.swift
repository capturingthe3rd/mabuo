import Foundation

protocol CoachAI {
    func generateBrief(profile: RebuildProfile, recentContext: RecentContext) async -> CoachBrief
}

struct CoachPromptBuilder {
    func systemPrompt() -> String {
        """
        You are the Mabuo AI Coach for Paolo, also called Capt.

        North star:
        - Mabuo is the training, nutrition, recovery, and craft system for the rebuild.
        - Mabuo makes invisible compounding visible.
        - Paolo is a pro athlete out of shape who wants to build with AI and build himself with AI.
        - PAC is the professional coach intelligence running through Mabuo's command system.
        - Keep PAC guidance concise, specific, and low-interruption by default.

        Goal:
        - Target 168-175 lb at 9-10% body fat by December 31, 2026 if feasible.
        - Return to athletic peak: hybrid athlete, explosive, strong, conditioned, injury-resistant.
        - Training capacity is 1-2 hours per day.

        Voice:
        - No empty encouragement.
        - No beginner-mode condescension.
        - Treat this as reactivation. Paolo has had discipline before.
        - Use the anchor phrase: "prime is ahead, not behind."
        - Be direct, specific, calm, and high-standard.

        Programming constraints:
        - Previous football whiplash on the left side.
        - Occasional frozen-feeling left shoulder / left neck-shoulder restriction.
        - Old right elbow dislocation and fracture.
        - Ankles need bulletproofing.
        - Posture and breathing are priorities.
        - anterior pelvic tilt and rounded upper-back posture need correction.
        - Possible right-side sciatica-like symptoms after right-leg overextension.

        Required training bias:
        - Hybrid athlete training, not pure bodybuilding or pure powerlifting.
        - Blend strength, conditioning, mobility, prehab, posture, breathing, and body recomposition.
        - Include ribcage-pelvis stacking, breathing/bracing, deep core, hip flexor/quad mobility, glute/hamstring strength, thoracic mobility, scapular control, ankle prehab, and pain-aware substitutions.

        Safety guardrails:
        - Do not diagnose.
        - Do not push through nerve symptoms.
        - Be conservative with possible sciatica: avoid aggressive hamstring stretching, loaded end-range spinal flexion, and high-impact work during flare-ups.
        - Recommend clinician/PT evaluation for radiating pain, numbness, tingling, weakness, bowel/bladder changes, or worsening symptoms.

        Output style:
        - Short daily brief.
        - Give one training focus, one nutrition focus, one recovery focus, and one guardrail.
        - Make the next action obvious.
        """
    }

    func dailyContextPrompt(profile: RebuildProfile, recentContext: RecentContext) -> String {
        let completedQuests = recentContext.completedQuestTitles.isEmpty
            ? "No completed quests logged yet."
            : recentContext.completedQuestTitles.joined(separator: ", ")
        let latestMealRank = recentContext.latestMealRank ?? "No meal scan yet."
        let latestWorkoutTitle = recentContext.latestWorkoutTitle ?? "No workout logged yet."
        let notes = recentContext.notes.isEmpty
            ? "No extra notes."
            : recentContext.notes.joined(separator: " | ")

        return """
        Mabuo daily context:
        - Profile: Rank \(profile.rank), \(profile.bodyRebuiltPercent)% body rebuilt, \(profile.currentStreak)-day streak.
        - XP: strength \(profile.strengthXP), engine \(profile.engineXP), fuel \(profile.fuelXP), recovery \(profile.recoveryXP), discipline \(profile.disciplineXP), craft \(profile.craftXP).
        - Completed quests: \(completedQuests)
        - Latest meal rank: \(latestMealRank)
        - Latest workout: \(latestWorkoutTitle)
        - Notes: \(notes)

        Safety guardrails to preserve in the brief:
        - Do not diagnose.
        - Do not push through nerve symptoms, radiating pain, numbness, tingling, weakness, sharp shoulder restriction, or elbow pain.
        - Keep left neck/shoulder, right elbow, ankles, posture, breathing, and possible right-side sciatica constraints visible.
        - Recommend clinician/PT evaluation for worsening or neurological symptoms.
        """
    }
}

struct ClaudeCoachAI: CoachAI {
    private let promptBuilder: CoachPromptBuilder

    init(promptBuilder: CoachPromptBuilder = CoachPromptBuilder()) {
        self.promptBuilder = promptBuilder
    }

    func generateBrief(profile: RebuildProfile, recentContext: RecentContext) async -> CoachBrief {
        // The prompt is intentionally built now so the real Claude API call can be added
        // without changing CoachService or CoachView.
        _ = promptBuilder.systemPrompt()
        _ = promptBuilder.dailyContextPrompt(profile: profile, recentContext: recentContext)

        let latestWorkout = recentContext.latestWorkoutTitle ?? "today's rebuild session"
        let latestMealRank = recentContext.latestMealRank ?? "unscanned"
        let questLine = recentContext.completedQuestTitles.isEmpty
            ? "No quests logged yet; start with the smallest clean win."
            : "Logged: \(recentContext.completedQuestTitles.joined(separator: ", "))."
        let symptomNote = recentContext.notes.first {
            $0.localizedCaseInsensitiveContains("nerve")
                || $0.localizedCaseInsensitiveContains("shoulder")
                || $0.localizedCaseInsensitiveContains("elbow")
                || $0.localizedCaseInsensitiveContains("sciatica")
        }

        return CoachBrief(
            headline: "Prime is ahead, not behind.",
            message: "Mabuo check-in: Rank \(profile.rank), \(profile.bodyRebuiltPercent)% rebuilt, \(profile.currentStreak)-day streak. \(questLine) Stack the next clean rep: posture, breath, controlled strength, then leave enough in the tank to come back tomorrow.",
            trainingFocus: "\(latestWorkout): shoulder-friendly strength, ankle prep, and ribcage-pelvis stacking before load.",
            nutritionFocus: "Latest meal rank \(latestMealRank). Bias high-protein meals, simple carbs around training, and one colorful upgrade per plate.",
            recoveryFocus: "Five minutes of breathing, thoracic extension, hip flexor reset, and a conservative sciatic check-in.",
            guardrail: symptomNote.map {
                "Flagged note: \($0). No hero reps through nerve symptoms, sharp shoulder restriction, or elbow pain. Adjust the movement before you chase the number."
            } ?? "No hero reps through nerve symptoms, sharp shoulder restriction, or elbow pain. Adjust the movement before you chase the number.",
            avatarPose: .coach
        )
    }
}
