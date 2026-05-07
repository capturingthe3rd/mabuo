# Mabuo V2 Integrated Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build Mabuo V2's approved page direction into the native SwiftUI app through scoped waves.

**Architecture:** Mabuo V2 keeps the internal `RebuildMode` Xcode target, SwiftUI feature folders, SwiftData persistence, and local mock/protocol-backed service boundary. Shared V2 behavior is added as small deterministic model/service/view-model layers that page views consume, while full-screen focused modes are presented from the owning SwiftUI feature. Aop remains coordinated through `AopOverlayState`, `AppRootView`, and per-page anchor visibility so only one Aop presence is visible at a time.

**Tech Stack:** SwiftUI, SwiftData, XCTest, Xcode simulator, local mock/protocol-backed services.

---

## Source Context

Read these specs before coding:

- `docs/superpowers/specs/2026-05-08-today-hero-v2-design.md`
- `docs/superpowers/specs/2026-05-08-train-coach-v2-design.md`
- `docs/superpowers/specs/2026-05-08-fuel-os-v2-design.md`
- `docs/superpowers/specs/2026-05-08-aop-core-chamber-v2-design.md`
- `docs/superpowers/specs/2026-05-08-stats-progress-v2-design.md`

Current repo facts from inspection:

- Project and scheme are both `RebuildMode`; keep them that way.
- Bundle id is `com.paologonzales.RebuildMode`.
- Current visible display name is still configured in `RebuildMode.xcodeproj/project.pbxproj`; V2 may set display name to `Mabuo` while preserving target/scheme names.
- The worktree is already dirty across many app and test files. Agents must not revert unrelated changes, must inspect write scopes before editing, and must never use `git add -A`.

## Ownership Map

Shared project ownership:

- Modify: `RebuildMode.xcodeproj/project.pbxproj`
  - One designated project-file owner adds all new Swift files to the `RebuildMode` or `RebuildModeTests` targets.
  - All other agents avoid editing the project file unless explicitly assigned.
- Modify: `RebuildMode/AppRootView.swift`
  - One integration owner coordinates scene phase, full-screen nav hiding, and Aop one-presence behavior.
- Modify: `RebuildMode/RebuildModeApp.swift`
  - Shared model-container owner adds new SwiftData models only if this plan's model wave introduces persisted types.

Shared design and logic:

- Create: `RebuildMode/Design/MabuoSystemSurfaces.swift`
  - Reusable visual surfaces: module status strip, proof grid primitives, glass segmented controls, compact metric rows.
- Modify: `RebuildMode/Design/AuroraTheme.swift`
  - Add only shared theme tokens/helpers needed by more than one V2 page.
- Create: `RebuildMode/Services/MabuoV2DashboardService.swift`
  - Deterministic summary builders for Today dock, Stats proof board, Fuel readiness, and Aop growth snapshots.
- Modify: `RebuildMode/Models/WorkoutSession.swift`
  - Add actual-vs-suggested logging fields while preserving existing JSON decode compatibility.
- Modify: `RebuildMode/Models/MealScan.swift`
  - Add meal slots, photo data, confidence/status fields, and derived day-summary support.
- Modify: `RebuildMode/Models/AvatarState.swift`
  - Add operator skills, unlock categories, evolution path definitions, and animation definitions.
- Modify: `RebuildMode/Services/CoachService.swift`
  - Keep local deterministic workout planning; add week/phase summaries and richer log APIs.
- Modify: `RebuildMode/Services/MealAnalysisService.swift`
  - Keep mock analysis; add Fuel OS summary/readiness and save/edit behavior.
- Modify: `RebuildMode/Services/RewardEngine.swift`
  - Preserve one-time XP rules; expose unlock deltas for Aop cross-app behavior.
- Modify: `RebuildMode/Services/SampleData.swift`
  - Seed V2-friendly local data for simulator usability.

Today ownership:

- Modify: `RebuildMode/Features/Today/TodayView.swift`
- Modify: `RebuildMode/Features/Today/TodayCommandDashboardView.swift`
- Modify: `RebuildMode/Features/Today/TodayHeroStatusView.swift`
- Create: `RebuildMode/Features/Today/SystemBootText.swift`
- Create: `RebuildMode/Features/Today/TodayBootCoordinator.swift`
- Create: `RebuildMode/Features/Today/TodayActivityDock.swift`
- Test: `RebuildModeTests/TodayBootCoordinatorTests.swift`
- Test: `RebuildModeTests/MabuoV2DashboardServiceTests.swift`

Train ownership:

- Modify: `RebuildMode/Features/Coach/CoachView.swift`
- Modify: `RebuildMode/Features/Coach/WorkoutCardView.swift`
- Modify: `RebuildMode/Features/Coach/ExerciseSetRow.swift`
- Create: `RebuildMode/Features/Coach/TrainingProgramPlannerView.swift`
- Create: `RebuildMode/Features/Coach/TrainingCockpitView.swift`
- Create: `RebuildMode/Features/Coach/RebuildWeekMapView.swift`
- Create: `RebuildMode/Features/Coach/TrainingPhaseView.swift`
- Test: `RebuildModeTests/CoachServiceTests.swift`

Fuel ownership:

- Modify: `RebuildMode/Features/MealScan/MealScanView.swift`
- Modify: `RebuildMode/Features/MealScan/MealResultCard.swift`
- Create: `RebuildMode/Features/MealScan/FuelDashboardView.swift`
- Create: `RebuildMode/Features/MealScan/FuelAnalysisSheet.swift`
- Create: `RebuildMode/Features/MealScan/MealTimelineView.swift`
- Test: `RebuildModeTests/MealAnalysisServiceTests.swift`

Aop ownership:

- Modify: `RebuildMode/Features/Avatar/AvatarView.swift`
- Modify: `RebuildMode/Features/Avatar/AvatarUnlockRow.swift`
- Modify: `RebuildMode/Features/AopOverlay/AopOverlayState.swift`
- Create: `RebuildMode/Features/Avatar/AopCoreChamberView.swift`
- Create: `RebuildMode/Features/Avatar/AopLoadoutLabView.swift`
- Create: `RebuildMode/Features/Avatar/AopUnlockVaultView.swift`
- Test: `RebuildModeTests/RewardEngineTests.swift`
- Test: `RebuildModeTests/AopOverlayStateTests.swift`

Stats ownership:

- Modify: `RebuildMode/Features/Progress/ProgressDashboardView.swift`
- Modify: `RebuildMode/Features/Progress/StatProgressRow.swift`
- Create: `RebuildMode/Features/Progress/ComebackSignalHeroView.swift`
- Create: `RebuildMode/Features/Progress/PerformanceReportCardView.swift`
- Test: `RebuildModeTests/RewardEngineTests.swift`
- Test: `RebuildModeTests/MabuoV2DashboardServiceTests.swift`

## Coordination Rules

- Before editing a wave, run: `git status --short`
- If a file in the wave already has unrelated modifications, inspect it with: `git diff -- <path>`
- Do not run `git checkout --`, `git reset --hard`, or broad formatting across the repository.
- Do not rename the `RebuildMode` target, scheme, test bundle, product module, or `@testable import RebuildMode`.
- Keep real HealthKit, MusicKit, CloudKit, real AI, Apple Watch, and App Store readiness out of the MVP path.
- Use local deterministic data and mock/protocol-backed services so the simulator remains usable offline.
- Keep Aop edge-based; if a page has an anchored Aop, the floating overlay must hide.

## Verification Commands

Run these from `/Users/paologonzales/Projects/mabuo`.

Parser/typecheck and build:

```bash
xcodebuild build-for-testing \
  -project RebuildMode.xcodeproj \
  -scheme RebuildMode \
  -destination 'platform=iOS Simulator,name=iPhone 15 Pro Max' \
  -configuration Debug \
  -derivedDataPath .build/DerivedData \
  CODE_SIGNING_ALLOWED=NO
```

Full test pass:

```bash
xcodebuild test \
  -project RebuildMode.xcodeproj \
  -scheme RebuildMode \
  -destination 'platform=iOS Simulator,name=iPhone 15 Pro Max' \
  -configuration Debug \
  -derivedDataPath .build/DerivedData \
  CODE_SIGNING_ALLOWED=NO
```

Simulator launch and screenshot pass:

```bash
DEVICE_NAME='iPhone 15 Pro Max'
xcrun simctl boot "$DEVICE_NAME" || true
xcrun simctl install "$DEVICE_NAME" .build/DerivedData/Build/Products/Debug-iphonesimulator/RebuildMode.app
xcrun simctl launch "$DEVICE_NAME" com.paologonzales.RebuildMode
mkdir -p docs/superpowers/artifacts/mabuo-v2-screens
xcrun simctl io "$DEVICE_NAME" screenshot docs/superpowers/artifacts/mabuo-v2-screens/01-today.png
```

For the screenshot pass, manually visit each tab in the simulator and capture:

```bash
xcrun simctl io "$DEVICE_NAME" screenshot docs/superpowers/artifacts/mabuo-v2-screens/02-train.png
xcrun simctl io "$DEVICE_NAME" screenshot docs/superpowers/artifacts/mabuo-v2-screens/03-fuel.png
xcrun simctl io "$DEVICE_NAME" screenshot docs/superpowers/artifacts/mabuo-v2-screens/04-aop.png
xcrun simctl io "$DEVICE_NAME" screenshot docs/superpowers/artifacts/mabuo-v2-screens/05-stats.png
```

Targeted test examples:

```bash
xcodebuild test -project RebuildMode.xcodeproj -scheme RebuildMode -destination 'platform=iOS Simulator,name=iPhone 15 Pro Max' -derivedDataPath .build/DerivedData -only-testing:RebuildModeTests/TodayBootCoordinatorTests CODE_SIGNING_ALLOWED=NO
xcodebuild test -project RebuildMode.xcodeproj -scheme RebuildMode -destination 'platform=iOS Simulator,name=iPhone 15 Pro Max' -derivedDataPath .build/DerivedData -only-testing:RebuildModeTests/CoachServiceTests CODE_SIGNING_ALLOWED=NO
xcodebuild test -project RebuildMode.xcodeproj -scheme RebuildMode -destination 'platform=iOS Simulator,name=iPhone 15 Pro Max' -derivedDataPath .build/DerivedData -only-testing:RebuildModeTests/MealAnalysisServiceTests CODE_SIGNING_ALLOWED=NO
```

## Safe Git Checkpoint Strategy

- Start each wave with `git status --short` and record dirty files in the wave notes.
- Commit after each wave only if the changed files are owned by that wave and no unrelated user changes are staged.
- Use path-specific staging, for example:

```bash
git add RebuildMode/Features/Today RebuildModeTests/TodayBootCoordinatorTests.swift RebuildModeTests/MabuoV2DashboardServiceTests.swift
git commit -m "feat: build Mabuo Today V2 command surface"
```

- If a wave modifies a file that was dirty before the wave started, do not commit that file without coordination. Instead, leave a checkpoint summary with `git diff --stat -- <paths>` and ask the integration owner to combine it.
- The project-file owner should make small project-registration commits because `RebuildMode.xcodeproj/project.pbxproj` is shared and conflict-prone.

## Parallelization Plan

Sequential first:

- Wave 0 must run first because it registers new files and coordinates project-file ownership.
- Wave 1 must run before feature waves because it defines shared V2 summaries, model fields, and service APIs.

Parallel after Wave 1:

- Wave 2 Today, Wave 3 Train, Wave 4 Fuel, Wave 5 Aop, and Wave 6 Stats can run mostly in parallel if each agent stays inside its assigned feature folder and test file.
- Wave 7 integration and visual QA must run last because it resolves AppRoot navigation, Aop overlay coordination, simulator screenshots, and cross-page acceptance.

Shared-file conflict notes:

- `RebuildMode/AppRootView.swift` should be edited only by Wave 7 unless Wave 2 needs scene phase boot state. If Wave 2 needs it, Wave 2 adds a narrow `scenePhase` hook and Wave 7 owns all nav/full-screen polish.
- `RebuildMode/Services/MabuoV2DashboardService.swift` is shared; prefer adding independent functions in one Wave 1 pass before feature agents begin.
- `RebuildModeTests/RewardEngineTests.swift` is shared by Aop and Stats. If parallel agents collide, split new tests into `AopProgressionCatalogTests.swift` and `ComebackSignalMetricsTests.swift`.

## Wave 0: Project Registration And Baseline Discipline

**Files:**

- Modify: `RebuildMode.xcodeproj/project.pbxproj`
- Modify: `RebuildMode/RebuildModeApp.swift`
- Create file references for all new Swift files listed in the ownership map.

- [ ] **Step 1: Capture the starting worktree state**

Run:

```bash
git status --short
```

Expected: dirty app/test files may already exist. Do not revert them.

- [ ] **Step 2: Add new Swift files to the correct Xcode targets**

Create empty compileable Swift files for the planned new app and test files, then add them to `RebuildMode.xcodeproj/project.pbxproj`.

Each app file starts with:

```swift
import SwiftUI
```

Each service/model test file starts with:

```swift
import XCTest
@testable import RebuildMode
```

Expected: app files are members of the `RebuildMode` target; test files are members of `RebuildModeTests`.

- [ ] **Step 3: Keep the internal target as RebuildMode and visible product as Mabuo**

If the display name is still `RebuildMode`, change only `INFOPLIST_KEY_CFBundleDisplayName` to `Mabuo` in Debug and Release build settings. Keep `PRODUCT_BUNDLE_IDENTIFIER = com.paologonzales.RebuildMode`, target `RebuildMode`, scheme `RebuildMode`, and `@testable import RebuildMode`.

- [ ] **Step 4: Register any new SwiftData models only after Wave 1 defines them**

If Wave 1 creates persisted model classes, add them to:

```swift
.modelContainer(for: [
    RebuildProfile.self,
    DailyQuest.self,
    WorkoutSession.self,
    TrainingProgram.self,
    DailyTrainingAdjustment.self,
    MealScan.self
])
```

Expected for the preferred MVP path: no new persisted model class is required; existing models get additive fields.

- [ ] **Step 5: Verify empty scaffold builds**

Run:

```bash
xcodebuild build-for-testing -project RebuildMode.xcodeproj -scheme RebuildMode -destination 'platform=iOS Simulator,name=iPhone 15 Pro Max' -configuration Debug -derivedDataPath .build/DerivedData CODE_SIGNING_ALLOWED=NO
```

Expected: build succeeds or fails only because later wave files are intentionally empty with unused imports. If it fails for missing target membership, fix project registration before continuing.

## Wave 1: Shared V2 Data, Summaries, And Visual Primitives

**Files:**

- Create: `RebuildMode/Design/MabuoSystemSurfaces.swift`
- Create: `RebuildMode/Services/MabuoV2DashboardService.swift`
- Modify: `RebuildMode/Design/AuroraTheme.swift`
- Modify: `RebuildMode/Models/WorkoutSession.swift`
- Modify: `RebuildMode/Models/MealScan.swift`
- Modify: `RebuildMode/Models/AvatarState.swift`
- Modify: `RebuildMode/Services/CoachService.swift`
- Modify: `RebuildMode/Services/MealAnalysisService.swift`
- Modify: `RebuildMode/Services/RewardEngine.swift`
- Modify: `RebuildMode/Services/SampleData.swift`
- Test: `RebuildModeTests/MabuoV2DashboardServiceTests.swift`
- Test: `RebuildModeTests/CoachServiceTests.swift`
- Test: `RebuildModeTests/MealAnalysisServiceTests.swift`
- Test: `RebuildModeTests/RewardEngineTests.swift`

- [ ] **Step 1: Write shared dashboard tests first**

Add tests for deterministic summary builders:

```swift
func testActivityDockDefaultsToHealthWhenRecoveryGuardrailIsActive()
func testActivityDockDefaultsToQuestsWhenUnfinishedProofExists()
func testActivityDockDefaultsToActivityAfterRewardEvent()
func testComebackSignalChoosesBestSignalAndNextCorrection()
func testRecompReadinessPrioritizesProteinAndMealCompletion()
func testAopGrowthSnapshotIncludesEvolutionPathAndOperatorSkills()
```

Expected initial result:

```bash
xcodebuild test -project RebuildMode.xcodeproj -scheme RebuildMode -destination 'platform=iOS Simulator,name=iPhone 15 Pro Max' -derivedDataPath .build/DerivedData -only-testing:RebuildModeTests/MabuoV2DashboardServiceTests CODE_SIGNING_ALLOWED=NO
```

Expected: tests fail because `MabuoV2DashboardService` and summary types are not implemented yet.

- [ ] **Step 2: Add additive workout logging fields**

Modify `PlannedExercise` to include `targetRPE: Int` with default `7`.

Modify `LoggedSet` add optional actual-vs-suggested fields while keeping existing fields:

```swift
var suggestedReps: Int?
var actualReps: Int?
var suggestedWeight: Double?
var actualWeight: Double?
var targetRPE: Int?
var actualRPE: Int?
```

Keep `reps`, `weight`, `effort`, `isComplete`, and `completedAt` so existing tests and stored JSON remain readable. Add service tests proving logs preserve suggested values and actual values separately.

- [ ] **Step 3: Add Fuel OS day fields**

Modify `MealScan` with additive fields:

```swift
var mealSlotRawValue: String
var photoData: Data?
var confidenceLabel: String
```

Add `MealSlot: String, CaseIterable, Codable, Identifiable` with cases `breakfast`, `lunch`, `dinner`, `snack`, and `postWorkout`. Add a computed `mealSlot` getter/setter on `MealScan`.

- [ ] **Step 4: Add Aop progression concepts**

Keep the existing `AvatarUnlock.UnlockType` cases for accessory, aura, title, and pose, then add the missing V2 categories `operatorSkill`, `animation`, `gear`, and `chamber`. Add local definitions for operator skills:

```swift
Fuel Scout
Training Spotter
Recovery Guard
Streak Keeper
Coach Bubble
Screen Walker
Teleport
Reminder Sense
```

Keep unlock requirements simple: XP thresholds, rank, or current form. Do not add currency or paid-shop mechanics.

- [ ] **Step 5: Implement `MabuoV2DashboardService`**

Implement deterministic structs and functions:

```swift
struct TodayActivityDockSummary
enum TodayActivityDockMode { case quests, activity, health }
struct FuelDaySummary
struct RecompReadiness
struct ComebackSignalSummary
struct ProofDaySummary
struct AopGrowthSnapshot

func chooseTodayDockMode(...)
func fuelSummary(for meals: [MealScan], target: NutritionTarget, date: Date) -> FuelDaySummary
func comebackSignal(profile: RebuildProfile, quests: [DailyQuest], meals: [MealScan], workouts: [WorkoutSession], calendar: Calendar) -> ComebackSignalSummary
func aopGrowthSnapshot(profile: RebuildProfile, recentRewards: [String]) -> AopGrowthSnapshot
```

Rules:

- Today dock defaults to Health when a recovery guardrail flag or low recovery scaffold is present.
- Today dock defaults to Quests when unfinished quests exist and no urgent health signal exists.
- Today dock defaults to Activity when a latest reward, completed workout, meal award, XP gain, or unlock exists.
- Fuel readiness starts from protein progress, adds meal completion credit, and uses direct non-shame language.
- Comeback Signal always returns best signal and next correction.

- [ ] **Step 6: Add reusable system surfaces**

Create small SwiftUI primitives used by pages:

```swift
struct MabuoSystemStatusSurface: View
struct MabuoGlassSegmentedControl<Selection: Hashable>: View
struct MabuoLayeredProofGrid: View
struct MabuoMetricPill: View
struct MabuoVisualHeaderSurface: View
```

Keep them generic and focused. Do not move existing page-specific components into this file unless more than one V2 page uses them.

- [ ] **Step 7: Run shared tests**

Run:

```bash
xcodebuild test -project RebuildMode.xcodeproj -scheme RebuildMode -destination 'platform=iOS Simulator,name=iPhone 15 Pro Max' -derivedDataPath .build/DerivedData -only-testing:RebuildModeTests/MabuoV2DashboardServiceTests -only-testing:RebuildModeTests/CoachServiceTests -only-testing:RebuildModeTests/MealAnalysisServiceTests -only-testing:RebuildModeTests/RewardEngineTests CODE_SIGNING_ALLOWED=NO
```

Expected: all shared service/model tests pass.

## Wave 2: Today Hero V2, System Strip, And Activity Dock

**Files:**

- Modify: `RebuildMode/Features/Today/TodayView.swift`
- Modify: `RebuildMode/Features/Today/TodayCommandDashboardView.swift`
- Modify: `RebuildMode/Features/Today/TodayHeroStatusView.swift`
- Create: `RebuildMode/Features/Today/SystemBootText.swift`
- Create: `RebuildMode/Features/Today/TodayBootCoordinator.swift`
- Create: `RebuildMode/Features/Today/TodayActivityDock.swift`
- Test: `RebuildModeTests/TodayBootCoordinatorTests.swift`
- Test: `RebuildModeTests/MabuoV2DashboardServiceTests.swift`

- [ ] **Step 1: Write boot coordinator tests**

Add tests:

```swift
func testColdLaunchRequestsBoot()
func testTabSwitchDoesNotReplayBoot()
func testForegroundReturnBeforeThresholdDoesNotReplayBoot()
func testForegroundReturnAfterThresholdRequestsBoot()
func testBootCompletionSettlesIntoActiveCommandState()
```

Use a 45-second default threshold. Expected initial result: failing tests because `TodayBootCoordinator` is not implemented.

- [ ] **Step 2: Implement `TodayBootCoordinator`**

Create a plain testable type with no SwiftUI dependency:

```swift
struct TodayBootCoordinator {
    var foregroundReplayThreshold: TimeInterval = 45
    var hasBootedThisSession = false
    var backgroundedAt: Date?

    mutating func shouldBootOnAppear(now: Date) -> Bool
    mutating func didEnterBackground(at date: Date)
    mutating func shouldBootOnForeground(at date: Date) -> Bool
    mutating func markBootComplete()
}
```

Cold launch returns true once. Tab switching must not call `didEnterBackground` and must not replay.

- [ ] **Step 3: Implement `SystemBootText`**

Build a reusable native SwiftUI text component with:

```swift
let startText: String
let finalText: String
let speed: TimeInterval
let delay: TimeInterval
let onComplete: () -> Void
```

Use a local character set such as `#@$%&*+01MABUO` for the scramble, then reveal the final text character by character. The final resolved text is `MABUO SYSTEM IS ONLINE`.

- [ ] **Step 4: Replace old Today hero copy**

Remove the final user-facing `Mabuo is online.` copy from `TodayHeroStatusView`. The boot state shows `SYSTEMS CHECK`, scrambles, resolves to `MABUO SYSTEM IS ONLINE`, then the active state shows:

```text
Today Command
Next protocol: Upper Strength + Zone 2
Recover, review, and keep the streak alive.
```

Use actual `nextWorkout.title` when present; otherwise use the protocol text above.

- [ ] **Step 5: Evolve the top bar into a Mabuo system strip**

Refactor `TodayTopControlBar` into a top-center capsule with menu, version, notifications, and settings affordances behind the existing `AppRootSheet` routing. Keep it native SwiftUI and safe-area aware; do not add web dependencies.

- [ ] **Step 6: Implement `TodayActivityDock`**

Replace separate static `Your Activity` and `Daily Quests` sections with one expandable dock:

```swift
enum TodayActivityDockMode: String, CaseIterable, Identifiable {
    case quests = "Quests"
    case activity = "Activity"
    case health = "Health"
}
```

Collapsed state: three mode buttons in a frosted capsule. Expanded state: selected content appears above the capsule with height animation and opacity dissolve.

- [ ] **Step 7: Wire deterministic dock default**

Use `MabuoV2DashboardService.chooseTodayDockMode(...)` from `TodayView` inputs:

- unfinished quest count
- latest reward text
- nutrition summary
- workout completion state
- profile XP/streak fields
- scaffolded health/recovery placeholder

Expected: Health wins only for guardrail/low recovery, Quests wins when proof is unfinished, Activity wins after a reward/completion signal.

- [ ] **Step 8: Verify Today behavior**

Run:

```bash
xcodebuild test -project RebuildMode.xcodeproj -scheme RebuildMode -destination 'platform=iOS Simulator,name=iPhone 15 Pro Max' -derivedDataPath .build/DerivedData -only-testing:RebuildModeTests/TodayBootCoordinatorTests -only-testing:RebuildModeTests/MabuoV2DashboardServiceTests CODE_SIGNING_ALLOWED=NO
```

Then run a build and screenshot Today:

```bash
xcodebuild build-for-testing -project RebuildMode.xcodeproj -scheme RebuildMode -destination 'platform=iOS Simulator,name=iPhone 15 Pro Max' -configuration Debug -derivedDataPath .build/DerivedData CODE_SIGNING_ALLOWED=NO
DEVICE_NAME='iPhone 15 Pro Max'
xcrun simctl boot "$DEVICE_NAME" || true
xcrun simctl install "$DEVICE_NAME" .build/DerivedData/Build/Products/Debug-iphonesimulator/RebuildMode.app
xcrun simctl launch "$DEVICE_NAME" com.paologonzales.RebuildMode
mkdir -p docs/superpowers/artifacts/mabuo-v2-screens
xcrun simctl io "$DEVICE_NAME" screenshot docs/superpowers/artifacts/mabuo-v2-screens/01-today.png
```

Expected: Today is readable on iPhone 15 Pro Max, boot appears on fresh launch, normal tab changes do not replay boot, Aop stays edge-based and does not overlap hero text.

## Wave 3: Train / Coach OS Program Planner And Locked-In Mode

**Files:**

- Modify: `RebuildMode/Features/Coach/CoachView.swift`
- Modify: `RebuildMode/Features/Coach/WorkoutCardView.swift`
- Modify: `RebuildMode/Features/Coach/ExerciseSetRow.swift`
- Create: `RebuildMode/Features/Coach/TrainingProgramPlannerView.swift`
- Create: `RebuildMode/Features/Coach/TrainingCockpitView.swift`
- Create: `RebuildMode/Features/Coach/RebuildWeekMapView.swift`
- Create: `RebuildMode/Features/Coach/TrainingPhaseView.swift`
- Modify: `RebuildMode/Services/CoachService.swift`
- Modify: `RebuildMode/Models/WorkoutSession.swift`
- Test: `RebuildModeTests/CoachServiceTests.swift`

- [ ] **Step 1: Write Train V2 service tests**

Add tests:

```swift
func testTrainingProgramSummaryShowsFoundationRebuildWeekTwoOfFour()
func testWeekMapMarksTodayCompletedUpcomingAndRecoveryDays()
func testCoachReasoningIncludesAdjustmentAndGuardrail()
func testActualSetLogPreservesSuggestedAndActualValues()
func testCompletingWorkoutKeepsActualVsSuggestedHistory()
```

Expected initial result: failures for missing week/phase summaries and actual-vs-suggested helpers.

- [ ] **Step 2: Add planner summary APIs**

Extend `CoachService` with deterministic local APIs:

```swift
func trainingProgramSummary(program: TrainingProgram, date: Date, workouts: [WorkoutSession]) -> TrainingProgramSummary
func weekMap(program: TrainingProgram, date: Date, workouts: [WorkoutSession], meals: [MealScan]) -> [TrainingDayTile]
func coachReasoning(for workout: WorkoutSession, profile: RebuildProfile, adjustment: DailyTrainingAdjustment?) -> String
```

MVP copy must include phase, week, today's protocol, guardrail, and why the workout was selected.

- [ ] **Step 3: Add richer set logging API**

Add:

```swift
func logActualSet(
    for plannedExercise: PlannedExercise,
    in workout: WorkoutSession,
    actualReps: Int,
    actualWeight: Double?,
    actualRPE: Int,
    completedAt date: Date
)
```

The created `LoggedSet` stores suggested reps, actual reps, suggested weight, actual weight, target RPE, actual RPE, completion timestamp, and existing compatibility fields.

- [ ] **Step 4: Build Program Planner mode**

Refactor `CoachView` so it opens in planner mode with:

- visual system-surface header: `Training Program`, `Foundation Rebuild`, `Week 2 of 4`
- Aop edge operator signal through existing `CoachAopOperatorCard` or a refined anchor
- Today's Protocol primary card near the top, outside any carousel
- Rebuild Week Map
- segmented/carousel area for `This Week Map`, `4-Week Phase`, and `Coach Reasoning`

Do not open the live workout cockpit by default.

- [ ] **Step 5: Build Today's Protocol card**

Show workout name, type, purpose, duration estimate, AI adjustment note, recovery guardrail, exercise preview, and `Start Workout`. Secondary actions can be native buttons for `Adjust`, `Preview`, and `Cues` with local behavior or sheets.

- [ ] **Step 6: Build Locked-In Athlete Mode**

Create `TrainingCockpitView` presented with `fullScreenCover` after tapping `Start Workout`.

Cockpit requirements:

- bottom nav hidden while full-screen cover is active
- full workout sheet visible
- exercise rows collapsed by default
- tapping a row expands a glass dropdown
- expanded row shows suggested prescription plus fields for actual reps, actual weight, and actual RPE
- timer supports start, pause, reset, and rest duration
- `End Session`, `Pause`, and `Exit Workout` controls exist

- [ ] **Step 7: Keep Aop one-visible-presence**

When cockpit has an anchored Aop operator, call `onAopAnchorVisibilityChanged(true)` from visible anchored Aop and reset to false on disappear. Avoid adding a second centered mascot.

- [ ] **Step 8: Verify Train**

Run:

```bash
xcodebuild test -project RebuildMode.xcodeproj -scheme RebuildMode -destination 'platform=iOS Simulator,name=iPhone 15 Pro Max' -derivedDataPath .build/DerivedData -only-testing:RebuildModeTests/CoachServiceTests CODE_SIGNING_ALLOWED=NO
```

Manual simulator acceptance:

- Coach tab opens planner, not cockpit.
- Today's Protocol is visible near top.
- Start Workout opens full-screen mode and hides bottom nav.
- Logging a set captures actual reps, weight, and RPE while suggested values remain visible.
- Completing workout persists actual-vs-suggested data.

## Wave 4: Fuel OS Daily Dashboard And Analysis Sheet

**Files:**

- Modify: `RebuildMode/Features/MealScan/MealScanView.swift`
- Modify: `RebuildMode/Features/MealScan/MealResultCard.swift`
- Create: `RebuildMode/Features/MealScan/FuelDashboardView.swift`
- Create: `RebuildMode/Features/MealScan/FuelAnalysisSheet.swift`
- Create: `RebuildMode/Features/MealScan/MealTimelineView.swift`
- Modify: `RebuildMode/Models/MealScan.swift`
- Modify: `RebuildMode/Services/MealAnalysisService.swift`
- Modify: `RebuildMode/Services/RewardEngine.swift`
- Test: `RebuildModeTests/MealAnalysisServiceTests.swift`

- [ ] **Step 1: Write Fuel OS tests**

Add tests:

```swift
func testFuelSummaryShowsProteinRemainingAndNextMealTarget()
func testRecompReadinessUsesProteinMealsAndTrainingDay()
func testMealSlotsIncludeBreakfastLunchDinnerSnackAndPostWorkout()
func testSavedMealStoresSlotPhotoConfidenceAndGuidance()
func testEditingMealDoesNotReawardFuelXP()
```

Expected initial result: failures for new summary and slot fields.

- [ ] **Step 2: Implement Fuel OS summary logic**

Extend `MealAnalysisService` or `MabuoV2DashboardService` with:

```swift
func fuelDaySummary(for meals: [MealScan], target: NutritionTarget, date: Date) -> FuelDaySummary
func nextMealTarget(summary: FuelDaySummary) -> Int
func recompReadiness(summary: FuelDaySummary, isTrainingDay: Bool) -> RecompReadiness
```

Protein is the primary visible metric. Missing meals use direct neutral language such as `Lunch not logged yet. Complete the signal.`

- [ ] **Step 3: Reframe `MealScanView` as Fuel OS**

The default page opens with `FuelDashboardView`, not a scan-only screen.

First viewport answers:

- protein consumed and remaining
- meals logged
- Recomp Readiness
- next best nutrition move
- missing meal slot
- prominent `Scan Meal`

- [ ] **Step 4: Build carousel lanes**

Add native segmented lanes:

- `Today Fuel`
- `Meal Timeline`
- `Fuel Strategy`

`Today Fuel` is default unless deterministic rules choose another lane. `Meal Timeline` shows Breakfast, Lunch, Dinner, Snack, and Post-workout. `Fuel Strategy` shows direct coach-style copy.

- [ ] **Step 5: Build full-screen Fuel Analysis sheet**

`Scan Meal` opens a focused full-screen glass sheet:

- selected image or empty image stage
- confidence/rank
- protein estimate
- macro estimate
- recomp interpretation
- improvement suggestion
- next best meal
- `Save Fuel Log`
- `Adjust Estimate`
- `Retake`

Keep `PhotosPicker` photo selection. Store selected image data in `MealScan.photoData` when available.

- [ ] **Step 6: Preserve one-time Fuel XP**

Use `RewardEngine.awardMeal(_:to:)` only when saving a new meal log. `MealAnalysisService.applyManualEdit` updates macros/guidance but leaves `hasAwardedFuelXP` and existing awarded XP untouched.

- [ ] **Step 7: Keep Aop as Fuel operator**

Aop remains edge-based near scan/result flow. The page must not show both anchored Fuel Aop and floating overlay at the same time.

- [ ] **Step 8: Verify Fuel**

Run:

```bash
xcodebuild test -project RebuildMode.xcodeproj -scheme RebuildMode -destination 'platform=iOS Simulator,name=iPhone 15 Pro Max' -derivedDataPath .build/DerivedData -only-testing:RebuildModeTests/MealAnalysisServiceTests CODE_SIGNING_ALLOWED=NO
```

Manual simulator acceptance:

- Fuel tab reads as `Fuel OS`, not a generic meal scanner.
- Protein is the hero metric.
- Scan Meal opens full-screen Fuel Analysis.
- Save, adjust, and retake controls are visible.
- Missing meals are visible without shame language.
- Editing a saved meal does not re-award Fuel XP.

## Wave 5: Aop Core Chamber, Loadout Lab, And Unlock Vault

**Files:**

- Modify: `RebuildMode/Features/Avatar/AvatarView.swift`
- Modify: `RebuildMode/Features/Avatar/AvatarUnlockRow.swift`
- Modify: `RebuildMode/Features/AopOverlay/AopOverlayState.swift`
- Create: `RebuildMode/Features/Avatar/AopCoreChamberView.swift`
- Create: `RebuildMode/Features/Avatar/AopLoadoutLabView.swift`
- Create: `RebuildMode/Features/Avatar/AopUnlockVaultView.swift`
- Modify: `RebuildMode/Models/AvatarState.swift`
- Modify: `RebuildMode/Services/RewardEngine.swift`
- Test: `RebuildModeTests/RewardEngineTests.swift`
- Test: `RebuildModeTests/AopOverlayStateTests.swift`

- [ ] **Step 1: Write Aop progression tests**

Add tests:

```swift
func testAopEvolutionPathIsComebackTrainingLockedInPro()
func testOperatorSkillsAppearAsFunctionalUnlocks()
func testAopGrowthSnapshotIncludesNextUnlock()
func testAopOverlayIgnoresDuplicateAnchoredPresence()
func testLoadoutSelectionsUseUnlockedItemsOnly()
```

Expected initial result: failures for operator skills, snapshot, and loadout concepts.

- [ ] **Step 2: Expand progression catalog**

Update `AopProgressionCatalog` to include:

- evolution path: Comeback, Training, Locked-In, Pro
- stat nodes: Strength, Engine, Fuel, Recovery, Discipline
- operator skills as unlockable functional items
- animation definitions for idle, walk, train, fuel scan, point, celebrate, recovery, sleep, teleport
- sprite production anchor reference: `mockups/avatar-model/aop-body-base-generated/aop-base-body-360-master-v1.png`

MVP must avoid paid shop or complex currency.

- [ ] **Step 3: Build Core Chamber default page**

`AvatarView` should open to `AopCoreChamberView` with:

- large Aop showcase
- current form
- current rank
- rebuilt percentage
- evolution path
- next unlock preview
- stat nodes
- consistency/growth trajectory chart
- recent activity proof context

Do not present this as a generic profile page.

- [ ] **Step 4: Build Loadout Lab destination**

Create a full-screen destination from Core Chamber with equipped:

- gear
- aura
- title
- behavior style
- animation style
- chamber style
- current operator skills

Use unlocked items only. Locked items are visible as disabled choices with their requirement.

- [ ] **Step 5: Build Unlock Vault and Animation Library**

Create a connected full-screen destination from Loadout Lab. It shows categories for gear, outfits/accessories, animations, operator skills, titles, aura effects, and chamber backgrounds. Animation Library can be a category inside the vault.

- [ ] **Step 6: Connect Aop across the app without duplicate presence**

Update `AopOverlayState` only if needed for new operator skill reactions. Preserve existing priority and TTL behavior. Never add more than one visible Aop on a screen.

- [ ] **Step 7: Verify Aop**

Run:

```bash
xcodebuild test -project RebuildMode.xcodeproj -scheme RebuildMode -destination 'platform=iOS Simulator,name=iPhone 15 Pro Max' -derivedDataPath .build/DerivedData -only-testing:RebuildModeTests/RewardEngineTests -only-testing:RebuildModeTests/AopOverlayStateTests CODE_SIGNING_ALLOWED=NO
```

Manual simulator acceptance:

- Aop tab opens to Core Chamber.
- Progression and Aop are one seamless hero.
- Loadout Lab and Unlock Vault are reachable.
- Operator Skills are represented as functional unlocks.
- The base body master asset path is referenced for future sprite consistency.

## Wave 6: Stats / Progress Comeback Signal Performance Board

**Files:**

- Modify: `RebuildMode/Features/Progress/ProgressDashboardView.swift`
- Modify: `RebuildMode/Features/Progress/StatProgressRow.swift`
- Create: `RebuildMode/Features/Progress/ComebackSignalHeroView.swift`
- Create: `RebuildMode/Features/Progress/PerformanceReportCardView.swift`
- Modify: `RebuildMode/Services/MabuoV2DashboardService.swift`
- Test: `RebuildModeTests/MabuoV2DashboardServiceTests.swift`
- Test: `RebuildModeTests/RewardEngineTests.swift`

- [ ] **Step 1: Write Stats tests**

Add tests:

```swift
func testComebackSignalBuildsSevenDayProofGrid()
func testBestSignalChoosesStrongestCompletedLane()
func testNextCorrectionChoosesLowestCoreLane()
func testRebuildScoreClampsProfilePercent()
func testReportCardsExistForCoreLanes()
```

Expected initial result: failures for proof grid and signal selection.

- [ ] **Step 2: Implement proof grid summaries**

In `MabuoV2DashboardService`, produce seven `ProofDaySummary` values with behavior layers:

- Training / Strength
- Fuel
- Recovery
- Discipline
- Engine

Use local quests, meals, workouts, and profile fields. Missing days are quiet, not shame-colored.

- [ ] **Step 3: Build Comeback Signal hero**

Replace the old score-first hero with `ComebackSignalHeroView`:

- stacked-days proof grid for last 7 days
- `Best Signal`
- `Next Correction`
- supporting score pills for rebuilt percent, rank, streak, and form

The Rebuild Score is visible but secondary.

- [ ] **Step 4: Build Performance Board**

Below the hero, show scan-friendly cards:

- Rebuild Score
- streak/momentum
- performance balance bars
- strongest lane
- weakest lane

- [ ] **Step 5: Build report cards and glass explanations**

Add `PerformanceReportCardView` for:

- Training Report
- Fuel Report
- Recovery Report
- Discipline Report
- Overall Comeback Report

Tapping a card opens a glass sheet with what improved, what was inconsistent, why Mabuo chose the signal, what to correct, and what to do today.

- [ ] **Step 6: Verify Stats**

Run:

```bash
xcodebuild test -project RebuildMode.xcodeproj -scheme RebuildMode -destination 'platform=iOS Simulator,name=iPhone 15 Pro Max' -derivedDataPath .build/DerivedData -only-testing:RebuildModeTests/MabuoV2DashboardServiceTests -only-testing:RebuildModeTests/RewardEngineTests CODE_SIGNING_ALLOWED=NO
```

Manual simulator acceptance:

- Stats reads as `Comeback Signal` or `Performance Board`.
- The hero leads with a stacked proof grid, not a giant raw score.
- Best Signal and Next Correction are always present.
- Language is direct, useful, and non-shamey.

## Wave 7: App Integration, Aop Rule Audit, And Visual QA

**Files:**

- Modify: `RebuildMode/AppRootView.swift`
- Modify: `RebuildMode/RebuildModeApp.swift` only if Wave 1 introduced new SwiftData model classes.
- Modify: any feature file only for integration fixes discovered by build/test/screenshot verification.
- Test: update the smallest affected XCTest files.

- [ ] **Step 1: Integrate scene phase for Today boot**

If Wave 2 did not already add this, add `@Environment(\.scenePhase)` to `AppRootView` or `TodayView` and pass foreground/background events to `TodayBootCoordinator`. Ensure tab switching does not count as backgrounding.

- [ ] **Step 2: Hide bottom nav only in focused full-screen modes**

Use `fullScreenCover` for `TrainingCockpitView` and `FuelAnalysisSheet` so the existing bottom tab bar is not visible behind focused modes. Do not remove the root tab bar from normal planner/dashboard pages.

- [ ] **Step 3: Audit one-visible-Aop across all pages**

For each tab:

- Today: edge overlay visible, no centered Aop competing with hero.
- Train planner: one edge/anchored Aop only.
- Train cockpit: one edge/anchored Aop only.
- Fuel OS: one edge/anchored Aop only.
- Fuel Analysis: one edge/anchored Aop only.
- Aop Core Chamber: the large Aop showcase counts as the one visible Aop; hide floating overlay.
- Stats: Aop can react subtly but must not overpower the proof board.

- [ ] **Step 4: Run full parser/build/test pass**

Run:

```bash
xcodebuild build-for-testing -project RebuildMode.xcodeproj -scheme RebuildMode -destination 'platform=iOS Simulator,name=iPhone 15 Pro Max' -configuration Debug -derivedDataPath .build/DerivedData CODE_SIGNING_ALLOWED=NO
xcodebuild test -project RebuildMode.xcodeproj -scheme RebuildMode -destination 'platform=iOS Simulator,name=iPhone 15 Pro Max' -configuration Debug -derivedDataPath .build/DerivedData CODE_SIGNING_ALLOWED=NO
```

Expected: build and all tests pass.

- [ ] **Step 5: Run simulator screenshot pass**

Run:

```bash
DEVICE_NAME='iPhone 15 Pro Max'
xcrun simctl boot "$DEVICE_NAME" || true
xcrun simctl install "$DEVICE_NAME" .build/DerivedData/Build/Products/Debug-iphonesimulator/RebuildMode.app
xcrun simctl launch "$DEVICE_NAME" com.paologonzales.RebuildMode
mkdir -p docs/superpowers/artifacts/mabuo-v2-screens
xcrun simctl io "$DEVICE_NAME" screenshot docs/superpowers/artifacts/mabuo-v2-screens/01-today.png
```

Manually navigate to each tab and mode, then capture:

```bash
xcrun simctl io "$DEVICE_NAME" screenshot docs/superpowers/artifacts/mabuo-v2-screens/02-train-planner.png
xcrun simctl io "$DEVICE_NAME" screenshot docs/superpowers/artifacts/mabuo-v2-screens/03-train-cockpit.png
xcrun simctl io "$DEVICE_NAME" screenshot docs/superpowers/artifacts/mabuo-v2-screens/04-fuel-dashboard.png
xcrun simctl io "$DEVICE_NAME" screenshot docs/superpowers/artifacts/mabuo-v2-screens/05-fuel-analysis.png
xcrun simctl io "$DEVICE_NAME" screenshot docs/superpowers/artifacts/mabuo-v2-screens/06-aop-core-chamber.png
xcrun simctl io "$DEVICE_NAME" screenshot docs/superpowers/artifacts/mabuo-v2-screens/07-stats-performance-board.png
```

Expected: no blank screens, unreadable text, clipped primary buttons, overlapping Aop, or text-only final headers.

## Acceptance Criteria Mapped To Specs

Today Hero V2:

- Old `Mabuo is online.` final hero copy is gone.
- Boot runs on cold launch and meaningful foreground return.
- Boot does not replay on tab switching.
- Active hero shows useful next-action content.
- Activity Dock replaces scattered activity and quest sections with Quests, Activity, and Health modes.
- Dock default is deterministic and local-data based.
- Aop remains at the edge and does not overlap hero or primary cards.

Train / Coach V2:

- Train opens to Program Planner mode.
- Today's Protocol is visible near top without swiping.
- Week Map and 4-Week Phase are reachable.
- Coach Reasoning explains the recommendation.
- Start Workout opens full-screen Locked-In Athlete Mode.
- Bottom nav is hidden in cockpit.
- Exercise rows are collapsed by default and expand smoothly.
- Actual reps, weight, and RPE are logged separately from suggested values.

Fuel OS V2:

- Meal Scan is reframed as Fuel OS.
- Default page is Daily Fuel Dashboard.
- Protein is the hero metric and Recomp Readiness is secondary.
- Meal slots are visible with neutral missing language.
- Scan Meal opens full-screen Fuel Analysis.
- Fuel Analysis includes image/stage, rank/confidence, protein, macros, recomp guidance, improvement, next best meal, save, adjust, and retake.
- Fuel XP is awarded once per meal log.

Aop Core Chamber V2:

- Aop tab opens to Core Chamber.
- Aop showcase and progression live in one hero.
- Current form, rank, rebuilt percent, next unlock, stat nodes, evolution path, and growth chart are visible.
- Loadout Lab and Unlock Vault exist as full-screen destinations.
- Operator Skills and Animation Library are represented.
- Heavy currency and paid-shop mechanics are absent.
- Future metric-informed evolution is documented as optional and not part of MVP.

Stats / Progress V2:

- Stats leads with Comeback Signal proof grid.
- Each day can show separate behavior layers.
- Best Signal and Next Correction are always visible.
- Rebuild Score is secondary.
- Performance Balance and report cards exist for Training, Fuel, Recovery, Discipline, and Overall Comeback.
- Explanations use glass sheets.
- Language is direct, useful, and non-shamey.

Cross-app:

- Internal target/scheme/module remain `RebuildMode`.
- Visible product direction is `Mabuo`.
- Native SwiftUI/SwiftData structure is preserved.
- No real HealthKit, MusicKit, CloudKit, Apple Watch, real AI, or App Store readiness is required.
- MVP is simulator-usable on iPhone 15 Pro Max dimensions.
- V2 pages use visual system surfaces instead of final text-only headers.
