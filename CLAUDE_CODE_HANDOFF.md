# Claude Code Handoff: Rebuild Mode

Date: 2026-05-07  
Workspace: `/Users/paologonzales/Documents/Computer Files/Codex/2026-05-04/i-want-to-make-something-fun`

## Product Direction

Rebuild Mode is a native iOS SwiftUI app for Paolo's athlete comeback. It is an AI fitness/nutrition coach wrapped in a motivating companion game.

Core line: **the app makes invisible compounding visible.**

The app is personal-first. Build for Paolo, a pro athlete who is rebuilding with AI, strength training, hybrid athlete conditioning, nutrition guidance, and habits. If other people like it later, great, but do not dilute the product into generic fitness SaaS.

## Current App Shape

Native SwiftUI project:

- Xcode project: `RebuildMode.xcodeproj`
- App source: `RebuildMode/`
- Tests: `RebuildModeTests/`
- Main tabs: Today, Coach, Meal, Avatar, Progress

Important files:

- `RebuildMode/AppRootView.swift`: tab shell
- `RebuildMode/Features/Today/AvatarSpriteView.swift`: Aop card/rendering
- `RebuildMode/Models/AvatarAsset.swift`: avatar pose-to-asset mapping and companion name
- `RebuildMode/Models/CoachBrief.swift`: structured daily Coach output model
- `RebuildMode/Services/CoachAI.swift`: Coach prompt builder, `CoachAI` protocol, and current `ClaudeCoachAI` skeleton
- `RebuildMode/Services/CoachService.swift`: placeholder AI coach workout generator
- `RebuildMode/Services/MealAnalysisService.swift`: placeholder photo-first nutrition analysis
- `RebuildMode/Services/RewardEngine.swift`: profile/avatar progression logic
- `RebuildMode/Services/PersistenceController.swift`: SwiftData seed/fetch setup

Known command-line verification:

```bash
swiftc -parse $(find RebuildMode RebuildModeTests -name '*.swift' | sort)
```

This parse check currently passes.

Current Xcode verification also passes:

```bash
xcodebuild -project RebuildMode.xcodeproj -scheme RebuildMode -configuration Debug -destination 'generic/platform=iOS Simulator' -derivedDataPath .build/DerivedData build CODE_SIGNING_ALLOWED=NO
xcodebuild -project RebuildMode.xcodeproj -scheme RebuildMode -configuration Debug -destination 'id=EA6F5599-6D7F-4F1C-9593-460A41BDBD83' -derivedDataPath .build/DerivedData test CODE_SIGNING_ALLOWED=NO
```

Last full test pass: 2026-05-07 on iPhone 17 Pro simulator.

Simulator build/run now works from CLI:

```bash
xcodebuild -project RebuildMode.xcodeproj -scheme RebuildMode -configuration Debug -destination 'id=EA6F5599-6D7F-4F1C-9593-460A41BDBD83' -derivedDataPath .build/DerivedData build
xcrun simctl install EA6F5599-6D7F-4F1C-9593-460A41BDBD83 .build/DerivedData/Build/Products/Debug-iphonesimulator/RebuildMode.app
xcrun simctl launch EA6F5599-6D7F-4F1C-9593-460A41BDBD83 com.paologonzales.RebuildMode
```

Last successful simulator target: booted iPhone 17 Pro, iOS 26.4.  
Bundle id: `com.paologonzales.RebuildMode`

## Locked Visual Direction

The companion avatar is named **Aop**.

Aop is the approved model direction:

- pet-like companion energy, similar in spirit to Codex `/pet`
- tiny/chibi athlete avatar
- dark messy hair, blue eyes, teal hoodie/coat, maroon inner shirt
- expressive, polished, readable in small iOS UI
- motivating game-companion, not generic anime mascot

Do not return to the warped 360 model attempts. They were rejected. The approved source of truth is:

- `mockups/avatar-model/avatar-companion-sprite-sheet-approved.png`
- `RebuildMode/Assets.xcassets/AvatarCompanionSpriteSheet.imageset/avatar-companion-sprite-sheet-approved.png`

The app now has individual Aop frame assets and animation sequences.

Currently important individual assets:

- `AopIdleFront`
- `AopIdleThreeQuarter`
- `AopJog1`
- `AopJog2`
- `AopRun`
- `AopStrengthTraining`
- `AopFocused`
- `AopMealCheckin`
- `AopAICoach`
- `AopRecoveryTired`
- `AopSleepRest`
- `AopLevelUp`
- `AopPowerUp`

Legacy/earlier assets still exist in the catalog, but the new Aop assets are the direction to use.

## Latest UI Direction: Aurora Athlete OS

Paolo shared an Aura AI-style mobile UI reference and approved that general feel. The target is no longer a plain light prototype. The new direction is:

- futuristic native iOS athlete dashboard
- dark premium aurora/glass atmosphere, not a flat purple theme
- frosted glass panels, soft luminous edges, deep blur, restrained glow
- compact useful modules rather than marketing sections
- big confident typography where appropriate, but still practical for daily use
- visible AI presence without feeling like a generic chatbot app

Important taste note: Paolo is okay with darkness if it gives the app the aura/glass feeling. Avoid making it look like a typical fitness tracker, finance dashboard, or generic AI assistant. Rebuild Mode should feel like an AI athlete OS.

Current visual line:

**Rebuild Mode is an AI athlete OS with a living operator.**

## Aop Edge Companion Direction

Aop should not sit in the center as a mascot card. Paolo wants him to feel more like Desktop Ash inside an iPhone app:

- miniature Aop lives around the edges/corners of the interface
- he walks around the perimeter, peeks from behind panels, climbs along card edges, hops to the bottom nav, and reacts to logged actions
- he gives short suggestions/reminders through small bubbles
- he should feel careful around the real UI, not pasted on top of it
- he must avoid covering primary controls, especially start/log buttons, metrics, tabs, and input areas

Desktop Ash reference checked locally:

`/Users/paologonzales/Projects/Desktop_Ash`

Useful patterns from Desktop Ash:

- small persistent overlay
- state pushes with time-to-live behavior
- idle/wander/sleep/reaction states
- unobtrusive scale preference around 0.75x
- speech bubbles that stack briefly and disappear

Future SwiftUI direction: create an `AopOverlay` system that knows screen safe zones and module anchor points. The overlay should be driven by app events: workout due, meal scan needed, recovery warning, habit completion, streak hit, or coach insight.

Grouped Aop sheets:

- `mockups/avatar-model/aop-action-library/aop-base-turnaround-sheet.png`
- `mockups/avatar-model/aop-action-library/aop-movement-sheet.png`
- `mockups/avatar-model/aop-action-library/aop-training-nutrition-coach-sheet.png`
- `mockups/avatar-model/aop-action-library/aop-recovery-reward-sheet.png`
- `mockups/avatar-model/aop-action-library/aop-full-action-library-sheet.png`

Latest future-facing generated sprite references:

- `mockups/avatar-model/aop-future-animation/aop-360-model-v1.png`
- `mockups/avatar-model/aop-future-animation/aop-animation-pack-a-e-v1.png`
- `mockups/avatar-model/aop-future-animation/aop-animation-pack-a-e-expanded-v1.png`
- `mockups/avatar-model/aop-future-animation/aop-edge-companion-operator-v1.png`
- `mockups/avatar-model/aop-future-animation/aop-screen-movement-transport-v1.png`

These are concept/reference sheets, not final sliced app assets yet. Use them to produce clean transparent animation strips for:

- idle/listening
- edge walk
- climb/ladder
- jump/drop
- teleport/phase
- peek/inspect
- point/direct
- celebrate/power-up
- training/run
- nutrition scan/check
- recovery/rest

Preview file:

- `.superpowers/brainstorm/86902-1777952016/content/avatar-approved-model.html`

That preview is file-friendly now, so relative image paths should render from `file://`.

## New Reusable Skill

We created a reusable Codex skill for future character-model work:

`/Users/paologonzales/.codex/skills/build-character-sprites`

Use it when making new character models or slicing sprite sheets. It captures the Aop workflow and includes a slicer script:

`/Users/paologonzales/.codex/skills/build-character-sprites/scripts/slice_sprite_sheet.py`

## Product Notes

Obsidian vault project notes live here:

`/Users/paologonzales/Projects/obsidian-ct3/CT3/Brain/10-Projects/fitness-journey-game/`

Important notes:

- `Fitness Journey Game.md`
- `Rebuild Mode - Product Spec.md`
- `Rebuild Mode - First SwiftUI Prototype Plan.md`
- `Rebuild Mode - Build Log.md`

Keep logging material decisions there.

## What Not To Redo

Do not:

- rebuild the visual identity from scratch
- use the rejected rough crop / warped 360 assets as the main direction
- make the UI dark/heavy by default; Paolo liked the white/light base
- turn the app into a generic public-market fitness app
- over-focus on 360 turnarounds before app states and gameplay loops

Use Aop and the approved sprite sheets.

## Current Animation State

Implemented:

- `AvatarPose` in `RebuildMode/Models/AvatarAsset.swift` now includes app-meaningful states:
  `idle`, `run`, `strengthTraining`, `mealCheckin`, `coach`, `recoveryTired`, `sleepRest`, `celebrate`, `powerUp`.
- Each pose exposes `animationFrameNames` and `frameDuration`.
- `AvatarSpriteView` cycles frames with SwiftUI `TimelineView`.
- It respects Reduce Motion via `@Environment(\.accessibilityReduceMotion)`.
- Today uses idle animation.
- Coach uses strength training animation.
- Meal Scan uses meal check-in Aop.
- Avatar uses level-up / power-up style animation through `.celebrate`.

Latest simulator proof:

- Screenshot: `.build/screenshots/rebuild-mode-launch.png`
- Video: `.build/screenshots/rebuild-mode-aop-animation.mov`

## Current Coach AI State

Implemented:

- `CoachBrief` and `RecentContext` model structured daily Coach output.
- `CoachAI` protocol gives the app a clean seam for a real model call later.
- `CoachPromptBuilder` contains Paolo's locked personalization:
  - 168-175 lb at 9-10% body fat by December 31, 2026, if feasible.
  - 1-2 hours/day training capacity.
  - Voice: direct, no empty encouragement, no beginner-mode condescension, "prime is ahead, not behind."
  - Hybrid athlete training, body recomposition, nutrition, posture, breathing, APT, rounded upper-back correction, ankle prehab.
  - Injury constraints: left whiplash/shoulder restriction, old right elbow dislocation/fracture, possible right-side sciatica-like symptoms.
  - Safety guardrails around nerve symptoms, aggressive hamstring stretching, loaded end-range spinal flexion, and flare-ups.
- `ClaudeCoachAI` is currently deterministic and local. It does not call a network/API yet, but it returns a real `CoachBrief` so the UI/data flow is ready.
- Coach tab now displays a daily brief card with training, nutrition, recovery, and guardrail sections.
- Tests:
  - `RebuildModeTests/CoachAITests.swift`
  - Existing `CoachServiceTests` compile fix: one throwing unwrap test is now marked `throws`.

## Recommended Next Step

Best and fastest next step: **lock the new home dashboard direction and wire Aop as a living edge companion.**

Suggested first implementation:

1. Write a concise design spec for the Aura/Aurora glass home dashboard and Aop overlay behavior.
2. Implement the Today screen as a futuristic command dashboard with glass panels.
3. Add a prototype `AopOverlay` with safe zones, edge walking, short bubbles, and event-triggered reactions.
4. Connect quest completion/logged sets/meal scan to Aop reactions through existing `RewardEngine`.
5. Keep model/API integration mocked until the daily loop feels good.
6. Run parse check, simulator build, and full test suite.

## Near-Term Product Build Order

1. **Aop reactive moments**
   - Make Aop react when Paolo completes quests, logs sets, scans meals, or hits streaks.
   - This gives the game loop emotional payoff immediately.

2. **Workout logging ergonomics**
   - Full exercise database later, but first make daily workout input fast.
   - Strength training/hybrid athlete basics.
   - Easy set logging: reps, weight, effort, done.

3. **Nutrition photo-first loop**
   - Meal camera/photo placeholder now exists.
   - Later connect OpenAI vision for meal guidance.
   - Product behavior: rank meal, explain upgrade, give Fuel XP.

4. **Reward engine**
   - Connect real workout/meal/habit completion to XP, rank, streaks, and Aop states.
   - The feeling should be: real-life effort visibly compounds in Aop.

5. **Apple ecosystem**
   - HealthKit/Apple Watch sync later.
   - Native iOS first; avoid web app architecture drift.

## Design Taste

Visual direction:

- aurora glass iOS dashboard
- dark/premium is approved when it feels luminous, glassy, and futuristic
- not a one-note purple app, even though violet/aurora accents can be used
- polished native controls
- compact, useful screens
- Aop integrated into the interface edges rather than trapped in a card
- game accents through Aop, XP, ranks, rewards
- no oversized marketing hero
- no generic AI chatbot dashboard

This is a utility with a soul: quiet athlete OS plus dopamine companion.

## Useful Exact Phrase

Use this as product north star:

> Rebuild Mode helps Paolo actively improve by making the invisible compounding visible. Even when real-life results are slow to show, Aop shows the work stacking up.
