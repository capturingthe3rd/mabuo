# Session Handoff — 2026-05-05 (Claude Code → Codex)

**Read this first when resuming.** Self-contained handoff so Codex (or any next session) picks up without re-running the design conversation.

## Where we stopped

Q1-Q4 and the injury list are now answered for the **A+C personalization slice** (goal-specificity + no-BS Coach voice). **Next action: draft the Coach system prompt + CoachAI / ClaudeCoachAI skeleton.**

After Q3+Q4: draft the AI Coach's system prompt with everything baked in, define the `CoachAI` protocol in Swift, build the `ClaudeCoachAI` skeleton, ship it.

## What shipped today (in code)

**Craft v0.1 — the 6th stat for dev/AI-builder progression.** Verified via `xcodebuild`, BUILD SUCCEEDED. Capt has not yet smoke-tested in Xcode locally — outstanding action.

| File | Change |
|---|---|
| `RebuildMode/Models/AthleteStat.swift` | Added `case craft = "Craft"` + `chevron.left.forwardslash.chevron.right` SF Symbol |
| `RebuildMode/Models/RebuildProfile.swift` | Added `craftXP: Int` field + init param + assignment + 2 switch cases |
| `RebuildMode/Services/SampleData.swift` | Added "30 min on Rebuild Mode" daily quest, `stat: .craft, xpReward: 25` |
| `RebuildMode/Design/RebuildTheme.swift` | Added `case .craft: .cyan` to `statColor` switch (compiler caught this; exhaustive-switch fix) |

**No GitHub integration yet.** Stage 1 of the Craft staged delivery (A→B→C→D = Activity→Ships→AI multiplier→Calibrate) is deferred until manual Craft quest tracking validates the stat structure visually. Per rule of three.

## What's locked (decisions)

### Architecture
- **Claude Agent SDK** for the v1 AI Coach — uses Capt's $500 hackathon credits, leverages FixMyWorkflow SDK fluency, best coach-text quality
- **`CoachAI` protocol abstraction** from day 1 (Dependency Inversion) — future Gemma 4 local / on-device MLX swaps are one new file, no other changes:
  ```swift
  protocol CoachAI {
      func generateBrief(profile: RebuildProfile, recentContext: RecentContext) async -> CoachBrief
  }

  struct ClaudeCoachAI: CoachAI { /* Anthropic API */ }
  // Future: GemmaLocalCoachAI, OnDeviceMLXCoachAI
  ```
- **Single Coach agent** v1, NOT multi-agent. Specialist agents (Nutrition / Recovery / Strength) deferred until single Coach proves it.

### Sequencing — six dimensions of "more personal"
1. **A + C together** (FIRST) — Goal-specificity + no-BS voice. Same code path (system prompt construction).
2. **B** — Memory & continuity (Aop knows yesterday)
3. **E** — PH context (Filipino food, Tagalog when natural)
4. **D** — Apple Health integration (HealthKit biometrics)
5. **F** — Avatar evolution (Aop visually morphs as rebuild progresses)
6. **Post-ship** — Daily improvement cycle (recurring workflow, set up via `loop` or `schedule` skill once v1 is in daily use)

### Coach voice (C — half-locked)
- **No-BS, refuses empty encouragement, pushes to highest potential**
- Anchor philosophy: *"prime is ahead, not behind"* (Capt's exact words; goes verbatim into system prompt)
- Knows Capt had discipline before — this is **reactivation**, not beginner mode. Tone shift: less "learn to do this," more "remember what you can do"

## Capt's rebuild story (Q1 + Q2, structured)

### What he's rebuilding from (Q1 — answered)
- Long detraining period (compound: career sprint + injuries + identity shift)
- Specific injuries to program around: previous football whiplash on the left side; occasional frozen-feeling left shoulder / left neck-shoulder restriction; right elbow dislocation and fracture around age 16; ankles already flagged for bulletproofing
- Identity reset after career pivot (id2r / Vylera / AI era)
- Has to rebuild discipline and habits **again** — had them before

### What "rebuilt" looks like (Q2 — answered)
| Dimension | Target |
|---|---|
| Body comp | **168–175 lbs at 9–10% body fat** |
| Performance | PR tracking + progressive overload on lifts (specific lifts TBD) |
| Sport | None specifically right now — return to **athletic peak** is the goal |
| Functional capacity | Daily energy, recovery quality, "fitness you don't have to think about" |
| Movement quality | Move like an athlete, **explosive, athletic stamina, bulletproof ankles, injury-resistant** |


### Injury / movement context (answered)

- Previous football whiplash on the left side.
- Occasional frozen-feeling left shoulder / left neck-shoulder restriction.
- Right elbow dislocation and fracture around age 16.
- Ankles need bulletproofing.
- Posture and breathing are priorities. User reports APT/anterior pelvic tilt and wants to fix hunchback/rounded upper-back posture.
- Right leg overextended during an accidental split in training; user has felt possible sciatica-like symptoms since.

Programming implications: include neck/shoulder mobility, scapular control, gradual overhead/loading progressions, elbow-friendly pressing/pulling options, ankle prehab, breathing/bracing mechanics, ribcage-pelvis stacking, deep core, hip flexor/quad mobility, glute/hamstring strength, thoracic extension/rotation, and pain-aware substitutions. Treat this as intelligent reactivation, not fragility or beginner mode.

Safety guardrail: possible nerve/sciatica symptoms require conservative programming. Avoid aggressive hamstring stretching, loaded end-range spinal flexion, and high-impact work when symptoms flare. Recommend clinician/PT evaluation if radiating pain, numbness, tingling, weakness, bowel/bladder changes, or persistent/worsening symptoms appear.

### Programming implications (for the Coach system prompt)
- **Hybrid athlete training**, not pure powerlifting or pure aesthetics. Balance strength + conditioning + plyometrics + mobility + injury prevention + body recomp.
- **"Bulletproof ankles"** = ankle history flag. Every block needs explicit ankle prehab/mobility work, not just "rest day."
- **Body recomp from detraining is favorable** — newbie/comeback gains let muscle build while fat drops for ~3-6 months. Coach can lean into this window.
- **31 + detraining + 9-10% BF target** = moderate caloric deficit cycles, high protein (1g/lb body weight+), strength-preservation lifting through cuts.

### Q3 + Q4 (answered)

**Q3 — Timeline / anchor:**
End of year target, interpreted as **December 31, 2026**. Goal remains 168-175 @ 9-10% BF if feasible. Anchor enables periodization through the rest of 2026.

**Q4 — Training capacity:**
Capt can dedicate **1-2 hours per day** to training. Coach programming can assume meaningful daily capacity, but should still protect recovery because Vylera + id2r + KDAH.AI grind is high cognitive load.

Next: draft the system prompt and `ClaudeCoachAI` skeleton using the locked injury context.

## Open threads (not blocking)

- **Craft v0.1 smoke test** — Capt opens Xcode, runs on simulator, completes "30 min on Rebuild Mode" daily quest, sees cyan Craft bar appear in Progress tab. Just needs to happen once. (May require deleting simulator app first if SwiftData migration crashes — schema added `craftXP` field.)
- **Aop sprite generation** — 3 new pose concepts ready (AopCoding, AopCommitting, AopShipping). Prompts saved at [aop-sprite-concepts-for-codex.md](aop-sprite-concepts-for-codex.md) in this workspace. Run them when Codex usage resets, drop PNGs into `RebuildMode/Assets.xcassets/`, add the AvatarPose enum cases. Not blocking the personalization work.
- **Injury context locked** — left-side football whiplash, occasional frozen-feeling left shoulder / neck-shoulder restriction, old right elbow dislocation/fracture, ankles needing bulletproofing. Coach prompt should include mobility/prehab and pain-aware substitutions.

## Reference files

| File | Purpose |
|---|---|
| `~/Documents/Codex/2026-05-04/i-want-to-make-something-fun/aop-sprite-concepts-for-codex.md` | 3 pose prompts ready for Codex |
| `~/Documents/Codex/2026-05-04/i-want-to-make-something-fun/CLAUDE_CODE_HANDOFF.md` | General project handoff (older, not session-specific) |
| `~/Projects/obsidian-ct3/CT3/Brain/10-Projects/fitness-journey-game/notes/2026-05-05-craft-stat-brainstorm.md` | Full Craft brainstorm decisions |
| `~/Projects/obsidian-ct3/CT3/Brain/10-Projects/fitness-journey-game/notes/2026-05-05-personalization-roadmap.md` | Six-dimension roadmap + architecture |
| `~/Projects/obsidian-ct3/CT3/Brain/10-Projects/fitness-journey-game/notes/2026-05-05-aop-sprite-concepts-for-codex.md` | Vault cross-link to sprite handoff |

## Concrete next action when resuming

> "You answered Q1-Q4 and the injury list for personalization: rebuilding from detraining + identity reset; target is 168-175 @ 9-10% BF by **December 31, 2026** if feasible; hybrid athlete, return to athletic peak; available capacity is **1-2 hours/day**; injuries/constraints are left-side football whiplash with occasional frozen-feeling left shoulder, old right elbow dislocation/fracture, ankles needing bulletproofing, posture/breathing priorities, APT + hunchback correction, and possible right-side sciatica after right-leg overextension. Next, draft the Coach system prompt + `CoachAI` / `ClaudeCoachAI` skeleton."
