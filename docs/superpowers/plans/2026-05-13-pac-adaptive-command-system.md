# PAC Adaptive Command System Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the first full-app PAC Adaptive Command System pass: PAC is present across Today, Train, Fuel, Progress, and Settings through a Siri-style orb, contextual cues, and voice-native preferences, while the avatar dashboard stops being a primary experience.

**Architecture:** Add a small shared PAC domain model first, then reuse it from focused UI surfaces. Keep existing training, fuel, progress, and reward foundations intact; only reframe user-facing Aop/avatar language and remove avatar-centric navigation from the core path. Treat voice as the future primary interface by adding settings and state now, but do not implement always-listening behavior in this phase.

**Tech Stack:** SwiftUI, SwiftData, XCTest, AppStorage, existing Mabuo Aurora design system.

---

## Sub-Agent Dispatch Matrix

Use one worker per task when executing with subagents. Workers are not alone in the codebase; they must not revert edits made by others, and they should adjust to nearby changes if another worker has landed first.

- **Worker 1 owns Task 1:** shared PAC model and tests. Files under `RebuildMode/Models`, `RebuildModeTests`.
- **Worker 2 owns Task 2:** reusable PAC orb UI. Files under `RebuildMode/Features/PAC`, `RebuildMode/Design`.
- **Worker 3 owns Task 3:** root navigation and menu/settings shell. File: `RebuildMode/AppRootView.swift`.
- **Worker 4 owns Task 4:** Today command center language and PAC command surface. Files under `RebuildMode/Features/Today`, `RebuildModeTests/TodayBootCoordinatorTests.swift`.
- **Worker 5 owns Task 5:** Train cockpit PAC state. Files under `RebuildMode/Features/Coach`, related train tests only if needed.
- **Worker 6 owns Task 6:** Fuel and Progress PAC panels/language. Files under `RebuildMode/Features/MealScan`, `RebuildMode/Features/Progress`, `RebuildMode/Services/MealAnalysisService.swift`, related tests.
- **Worker 7 owns Task 7:** integration verification and leftover user-facing Aop/avatar cleanup. Search-only first, then minimal edits across touched files.

Tasks 1 and 2 can run first in parallel only if Worker 2 defines a temporary local enum or waits for Task 1. Best sequence for low conflict: Task 1, Task 2, then Tasks 3-6 in parallel, then Task 7.

## File Structure

Create:

- `RebuildMode/Models/PACCommandPresence.swift`: PAC states, contexts, voice modes, listening policy, and deterministic cue helpers.
- `RebuildMode/Features/PAC/PACOrbView.swift`: reusable Siri-like orb/waveform and compact status row.
- `RebuildModeTests/PACCommandPresenceTests.swift`: unit tests for PAC state labels, cues, and privacy defaults.

Modify:

- `RebuildMode/AppRootView.swift`: remove Avatar Dashboard from root routing exposure, rename Aop-facing copy to PAC, add PAC settings controls in the menu.
- `RebuildMode/Features/Today/TodayView.swift`: compute the Today PAC context and pass it into the dashboard.
- `RebuildMode/Features/Today/TodayCommandDashboardView.swift`: replace AI Aop command bar/palette with PAC command surface and orb.
- `RebuildMode/Features/Coach/CoachView.swift`: replace anchored Aop operator language with PAC presence language.
- `RebuildMode/Features/Coach/TrainingCockpitView.swift`: add PAC session status in the workout cockpit and update timer/logging copy.
- `RebuildMode/Features/MealScan/FuelDashboardView.swift`: show PAC fuel analysis instead of AI Aop tile.
- `RebuildMode/Features/Progress/ProgressDashboardView.swift`: add PAC progress review surface near the rebuild core.
- `RebuildMode/Services/MealAnalysisService.swift`: rename `aopMealNudge` user-facing output to PAC wording while preserving compatibility if needed.
- `RebuildMode/Services/CoachAI.swift`: remove avatar companion positioning from prompts and describe PAC as an assistant/coach system.
- Tests touched by copy/API changes: `RebuildModeTests/TodayBootCoordinatorTests.swift`, `RebuildModeTests/MealAnalysisServiceTests.swift`, `RebuildModeTests/CoachAITests.swift`, `RebuildModeTests/MabuoV2DashboardServiceTests.swift`.

Do not delete avatar assets or avatar model files in this phase. The goal is to remove them from the core experience, not to break existing data/progression code.

---

### Task 1: Shared PAC Command Presence Model

**Files:**
- Create: `RebuildMode/Models/PACCommandPresence.swift`
- Create: `RebuildModeTests/PACCommandPresenceTests.swift`

- [ ] **Step 1: Write failing tests for PAC defaults and cue behavior**

Add `RebuildModeTests/PACCommandPresenceTests.swift`:

```swift
import XCTest
@testable import RebuildMode

final class PACCommandPresenceTests: XCTestCase {
    func testBalancedVoiceModeIsDefaultJarvisStyle() {
        XCTAssertEqual(PACVoiceMode.defaultMode, .balanced)
        XCTAssertEqual(PACVoiceMode.balanced.title, "Balanced")
        XCTAssertTrue(PACVoiceMode.balanced.detail.localizedCaseInsensitiveContains("quiet"))
    }

    func testListeningPolicyDefaultsToTapToTalk() {
        XCTAssertEqual(PACListeningPolicy.defaultPolicy, .tapToTalk)
        XCTAssertTrue(PACListeningPolicy.tapToTalk.detail.localizedCaseInsensitiveContains("control"))
    }

    func testPresenceStateLabelsMatchOrbStates() {
        XCTAssertEqual(PACPresenceState.online.title, "Online")
        XCTAssertEqual(PACPresenceState.listening.symbolName, "waveform")
        XCTAssertEqual(PACPresenceState.timing.title, "Timing")
        XCTAssertEqual(PACPresenceState.muted.title, "Quiet")
    }

    func testContextCueUsesTrainingDataWhenWorkoutIsQueued() {
        let cue = PACCommandCue.today(
            readinessScore: 78,
            nextWorkoutTitle: "Upper Rebuild",
            mealCount: 2,
            rank: "D"
        )

        XCTAssertEqual(cue.state, .online)
        XCTAssertEqual(cue.context, .today)
        XCTAssertTrue(cue.headline.localizedCaseInsensitiveContains("Upper"))
        XCTAssertTrue(cue.detail.localizedCaseInsensitiveContains("78"))
    }

    func testWorkoutCueSwitchesToLoggingWhenSetIsRecorded() {
        let cue = PACCommandCue.workout(
            completedSets: 3,
            targetSets: 12,
            timerPhase: "Rest",
            didJustLogSet: true
        )

        XCTAssertEqual(cue.state, .logging)
        XCTAssertTrue(cue.headline.localizedCaseInsensitiveContains("recorded"))
        XCTAssertTrue(cue.detail.localizedCaseInsensitiveContains("3/12"))
    }
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run:

```bash
xcodebuild test -scheme RebuildMode -destination 'platform=iOS Simulator,name=iPhone 15 Pro Max' -only-testing:RebuildModeTests/PACCommandPresenceTests
```

Expected: fail because `PACVoiceMode`, `PACListeningPolicy`, `PACPresenceState`, and `PACCommandCue` do not exist yet.

- [ ] **Step 3: Implement PAC command model**

Add `RebuildMode/Models/PACCommandPresence.swift`:

```swift
import Foundation

enum PACVoiceMode: String, CaseIterable, Codable, Identifiable {
    case minimal
    case balanced
    case coach

    static let defaultMode: PACVoiceMode = .balanced

    var id: String { rawValue }

    var title: String {
        switch self {
        case .minimal: "Minimal"
        case .balanced: "Balanced"
        case .coach: "Coach Mode"
        }
    }

    var detail: String {
        switch self {
        case .minimal:
            "Essential cues only: starts, timers, transitions, and summaries."
        case .balanced:
            "Quiet Jarvis-style guidance. PAC speaks when it matters."
        case .coach:
            "More active coaching with extra prompts, reminders, and encouragement."
        }
    }
}

enum PACListeningPolicy: String, CaseIterable, Codable, Identifiable {
    case muted
    case tapToTalk
    case sessionListening

    static let defaultPolicy: PACListeningPolicy = .tapToTalk

    var id: String { rawValue }

    var title: String {
        switch self {
        case .muted: "Muted"
        case .tapToTalk: "Tap to Talk"
        case .sessionListening: "Session Listening"
        }
    }

    var detail: String {
        switch self {
        case .muted:
            "PAC stays visual and text-only until you turn voice back on."
        case .tapToTalk:
            "You stay in control. PAC listens only after an explicit tap."
        case .sessionListening:
            "Future voice-native mode for workouts after privacy and battery checks."
        }
    }
}

enum PACPresenceContext: String, CaseIterable, Codable, Identifiable {
    case today
    case onboarding
    case workout
    case fuel
    case progress
    case recovery
    case settings

    var id: String { rawValue }
}

enum PACPresenceState: String, CaseIterable, Codable, Identifiable {
    case online
    case listening
    case thinking
    case speaking
    case timing
    case logging
    case reviewing
    case muted

    var id: String { rawValue }

    var title: String {
        switch self {
        case .online: "Online"
        case .listening: "Listening"
        case .thinking: "Thinking"
        case .speaking: "Speaking"
        case .timing: "Timing"
        case .logging: "Logging"
        case .reviewing: "Reviewing"
        case .muted: "Quiet"
        }
    }

    var symbolName: String {
        switch self {
        case .online: "sparkles"
        case .listening: "waveform"
        case .thinking: "brain.head.profile"
        case .speaking: "quote.bubble.fill"
        case .timing: "timer"
        case .logging: "checkmark.seal.fill"
        case .reviewing: "chart.line.uptrend.xyaxis"
        case .muted: "speaker.slash.fill"
        }
    }
}

struct PACCommandCue: Equatable {
    var context: PACPresenceContext
    var state: PACPresenceState
    var headline: String
    var detail: String

    static func today(
        readinessScore: Int?,
        nextWorkoutTitle: String?,
        mealCount: Int,
        rank: String
    ) -> PACCommandCue {
        let readinessText = readinessScore.map { "\($0)% readiness" } ?? "readiness pending"
        let workoutText = nextWorkoutTitle ?? "today's command"
        return PACCommandCue(
            context: .today,
            state: .online,
            headline: "PAC online. \(workoutText) is queued.",
            detail: "Rank \(rank). \(readinessText). \(mealCount) fuel logs today."
        )
    }

    static func workout(
        completedSets: Int,
        targetSets: Int,
        timerPhase: String,
        didJustLogSet: Bool
    ) -> PACCommandCue {
        PACCommandCue(
            context: .workout,
            state: didJustLogSet ? .logging : .timing,
            headline: didJustLogSet ? "Set recorded." : "Session timing active.",
            detail: "\(completedSets)/\(targetSets) sets banked. Current phase: \(timerPhase)."
        )
    }

    static func fuel(nextMove: String, proteinRemaining: Int) -> PACCommandCue {
        PACCommandCue(
            context: .fuel,
            state: .reviewing,
            headline: "PAC fuel review ready.",
            detail: "\(nextMove) \(proteinRemaining)g protein remains."
        )
    }

    static func progress(rank: String, rebuildScore: Int, nextCorrection: String) -> PACCommandCue {
        PACCommandCue(
            context: .progress,
            state: .reviewing,
            headline: "Rank \(rank). Rebuild signal \(rebuildScore)%.",
            detail: nextCorrection
        )
    }
}
```

- [ ] **Step 4: Run PAC model tests**

Run:

```bash
xcodebuild test -scheme RebuildMode -destination 'platform=iOS Simulator,name=iPhone 15 Pro Max' -only-testing:RebuildModeTests/PACCommandPresenceTests
```

Expected: pass.

- [ ] **Step 5: Commit Task 1**

```bash
git add RebuildMode/Models/PACCommandPresence.swift RebuildModeTests/PACCommandPresenceTests.swift
git commit -m "Add PAC command presence model"
```

---

### Task 2: Reusable PAC Orb UI

**Files:**
- Create: `RebuildMode/Features/PAC/PACOrbView.swift`
- Modify if needed: `RebuildMode.xcodeproj/project.pbxproj`

- [ ] **Step 1: Create PAC orb view**

Add `RebuildMode/Features/PAC/PACOrbView.swift`:

```swift
import SwiftUI

struct PACOrbView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let state: PACPresenceState
    var size: CGFloat = 34

    var body: some View {
        TimelineView(.animation) { timeline in
            let pulse = reduceMotion ? 0.5 : pulseValue(at: timeline.date)
            ZStack {
                Circle()
                    .fill(.black.opacity(0.24))

                Circle()
                    .fill(orbGradient)
                    .blur(radius: size * 0.05)
                    .scaleEffect(0.72 + pulse * 0.08)

                Circle()
                    .stroke(AuroraTheme.alabaster.opacity(0.26), lineWidth: 1)

                Image(systemName: state.symbolName)
                    .font(.system(size: max(11, size * 0.34), weight: .bold))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .symbolEffect(.pulse, value: state)
            }
            .frame(width: size, height: size)
            .shadow(color: accent.opacity(0.26 + pulse * 0.18), radius: 10 + pulse * 8)
            .accessibilityLabel("PAC \(state.title)")
        }
    }

    private var accent: Color {
        switch state {
        case .online: AuroraTheme.cyan
        case .listening: AuroraTheme.mint
        case .thinking: AuroraTheme.violet
        case .speaking: AuroraTheme.cyan
        case .timing: AuroraTheme.gold
        case .logging: AuroraTheme.mint
        case .reviewing: AuroraTheme.violet
        case .muted: AuroraTheme.tertiaryText
        }
    }

    private var orbGradient: some ShapeStyle {
        RadialGradient(
            colors: [
                AuroraTheme.primaryText.opacity(state == .muted ? 0.10 : 0.72),
                accent.opacity(state == .muted ? 0.22 : 0.84),
                AuroraTheme.electricBlue.opacity(state == .muted ? 0.08 : 0.38)
            ],
            center: .topLeading,
            startRadius: 1,
            endRadius: size
        )
    }

    private func pulseValue(at date: Date) -> CGFloat {
        let speed = state == .muted ? 0.8 : 1.35
        return (sin(date.timeIntervalSinceReferenceDate * speed) + 1) / 2
    }
}

struct PACStatusRow: View {
    let cue: PACCommandCue
    var compact: Bool = false

    var body: some View {
        HStack(spacing: 10) {
            PACOrbView(state: cue.state, size: compact ? 30 : 38)

            VStack(alignment: .leading, spacing: 2) {
                Text(cue.headline)
                    .font((compact ? Font.caption : Font.subheadline).weight(.black))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .lineLimit(2)
                    .minimumScaleFactor(0.78)

                Text(cue.detail)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(AuroraTheme.secondaryText)
                    .lineLimit(compact ? 1 : 2)
                    .minimumScaleFactor(0.76)
            }

            Spacer(minLength: 0)
        }
        .padding(compact ? 10 : 12)
        .background(AuroraTheme.alabaster.opacity(0.065), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(AuroraTheme.alabaster.opacity(0.10), lineWidth: 1)
        }
    }
}

#Preview {
    VStack(spacing: 12) {
        PACStatusRow(cue: .today(readinessScore: 82, nextWorkoutTitle: "Upper Rebuild", mealCount: 1, rank: "D"))
        PACStatusRow(cue: .workout(completedSets: 3, targetSets: 12, timerPhase: "Rest", didJustLogSet: true), compact: true)
    }
    .padding()
    .background(AuroraPageBackground())
}
```

- [ ] **Step 2: Ensure Xcode includes the file**

If the project does not use filesystem-synchronized groups, add `RebuildMode/Features/PAC/PACOrbView.swift` to the RebuildMode target in `RebuildMode.xcodeproj/project.pbxproj`. Follow the existing entries for nearby SwiftUI files.

- [ ] **Step 3: Build**

Run:

```bash
xcodebuild build -scheme RebuildMode -destination 'platform=iOS Simulator,name=iPhone 15 Pro Max'
```

Expected: build succeeds.

- [ ] **Step 4: Commit Task 2**

```bash
git add RebuildMode/Features/PAC/PACOrbView.swift RebuildMode.xcodeproj/project.pbxproj
git commit -m "Add reusable PAC orb view"
```

---

### Task 3: Root Navigation And PAC Settings Shell

**Files:**
- Modify: `RebuildMode/AppRootView.swift`

- [ ] **Step 1: Update root sheet copy from AI Aop to PAC**

In `AppRootSheet.title`, change `.coachCommand` from:

```swift
case .coachCommand: "AI Aop"
```

to:

```swift
case .coachCommand: "PAC Command"
```

In `AppRootSheet.message`, change `.coachCommand` to:

```swift
case .coachCommand:
    "Tell PAC what is true today: soreness, time, equipment, mood, or food situation. PAC will help choose the next move."
```

- [ ] **Step 2: Keep avatar route non-primary and defensive**

Leave `case avatar` in `AppRootTab` only if existing persistence/tests still need it, but ensure `allCases` excludes it:

```swift
static let allCases: [AppRootTab] = [.today, .coach, .meal, .progress]
```

Add a comment directly above the `avatar` case:

```swift
// Legacy route kept for compatibility; Avatar Dashboard is no longer a primary destination.
case avatar
```

- [ ] **Step 3: Rename visible tab titles**

Update `AppRootTab.title`:

```swift
case .meal: "Fuel"
case .progress: "Progress"
case .avatar: "Legacy"
```

- [ ] **Step 4: Add PAC voice controls to the menu panel**

In `MabuoSystemPanelView`, add AppStorage properties:

```swift
@AppStorage("mabuo.pacVoiceMode") private var pacVoiceModeRaw = PACVoiceMode.defaultMode.rawValue
@AppStorage("mabuo.pacListeningPolicy") private var pacListeningPolicyRaw = PACListeningPolicy.defaultPolicy.rawValue
```

Add computed values:

```swift
private var pacVoiceMode: PACVoiceMode {
    PACVoiceMode(rawValue: pacVoiceModeRaw) ?? .defaultMode
}

private var pacListeningPolicy: PACListeningPolicy {
    PACListeningPolicy(rawValue: pacListeningPolicyRaw) ?? .defaultPolicy
}
```

Place `pacControlsPanel` above `aiProviderPanel` in the body.

Add:

```swift
private var pacControlsPanel: some View {
    VStack(alignment: .leading, spacing: 10) {
        PACStatusRow(
            cue: PACCommandCue(
                context: .settings,
                state: pacListeningPolicy == .muted ? .muted : .online,
                headline: "PAC voice controls",
                detail: "\(pacVoiceMode.title). \(pacListeningPolicy.title)."
            ),
            compact: true
        )

        Text("PAC is being prepared as Mabuo's voice-native coach system. This version keeps listening explicit and user-controlled.")
            .font(.caption2.weight(.semibold))
            .foregroundStyle(AuroraTheme.secondaryText)
            .fixedSize(horizontal: false, vertical: true)

        settingPicker(
            title: "Voice Mode",
            options: PACVoiceMode.allCases,
            selection: $pacVoiceModeRaw
        )

        settingPicker(
            title: "Listening",
            options: PACListeningPolicy.allCases,
            selection: $pacListeningPolicyRaw
        )
    }
    .padding(10)
    .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    .overlay {
        RoundedRectangle(cornerRadius: 18, style: .continuous)
            .stroke(AuroraTheme.cyan.opacity(0.18), lineWidth: 1)
    }
}

private func settingPicker<Option: CaseIterable & Identifiable>(
    title: String,
    options: Option.AllCases,
    selection: Binding<String>
) -> some View where Option: RawRepresentable, Option.RawValue == String, Option: Equatable, Option: PACSettingDisplayable {
    VStack(alignment: .leading, spacing: 6) {
        Text(title)
            .font(.caption.weight(.black))
            .foregroundStyle(AuroraTheme.primaryText)

        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 2), spacing: 8) {
            ForEach(Array(options)) { option in
                Button {
                    selection.wrappedValue = option.rawValue
                } label: {
                    Text(option.title)
                        .font(.caption2.weight(.black))
                        .foregroundStyle(selection.wrappedValue == option.rawValue ? .black : AuroraTheme.primaryText)
                        .frame(maxWidth: .infinity)
                        .frame(height: 30)
                        .background(selection.wrappedValue == option.rawValue ? AuroraTheme.cyan : .white.opacity(0.08), in: Capsule())
                }
                .buttonStyle(.plain)
            }
        }
    }
}
```

If Swift rejects the generic helper, replace it with two explicit pickers for `PACVoiceMode` and `PACListeningPolicy`. Do not spend time over-abstracting the settings UI.

- [ ] **Step 5: Add display protocol if using the generic helper**

Add near the bottom of `AppRootView.swift`:

```swift
private protocol PACSettingDisplayable {
    var title: String { get }
}

extension PACVoiceMode: PACSettingDisplayable {}
extension PACListeningPolicy: PACSettingDisplayable {}
```

- [ ] **Step 6: Build**

Run:

```bash
xcodebuild build -scheme RebuildMode -destination 'platform=iOS Simulator,name=iPhone 15 Pro Max'
```

Expected: build succeeds and no primary tab exposes Avatar/Aop.

- [ ] **Step 7: Commit Task 3**

```bash
git add RebuildMode/AppRootView.swift
git commit -m "Reframe root navigation around PAC"
```

---

### Task 4: Today Command Center PAC Surface

**Files:**
- Modify: `RebuildMode/Features/Today/TodayView.swift`
- Modify: `RebuildMode/Features/Today/TodayCommandDashboardView.swift`
- Modify: `RebuildModeTests/TodayBootCoordinatorTests.swift`

- [ ] **Step 1: Update Today dashboard input**

In `TodayCommandDashboardView`, add:

```swift
let pacCue: PACCommandCue
```

Pass it from `TodayView`:

```swift
pacCue: PACCommandCue.today(
    readinessScore: healthSnapshot?.readinessScore,
    nextWorkoutTitle: nextWorkout?.title.replacingOccurrences(of: "Rebuild", with: "Mabuo"),
    mealCount: nutritionSummary?.mealCount ?? meals.count,
    rank: profile?.rank ?? "D"
),
```

- [ ] **Step 2: Replace Today command bar**

Rename `TodayCommandBar` to `TodayPACCommandBar` and change its signature:

```swift
private struct TodayPACCommandBar: View {
    let cue: PACCommandCue
    let coachBrief: CoachBrief?
    let isExpanded: Bool
    let onCommand: () -> Void
```

Replace the leading sparkles icon with:

```swift
PACOrbView(state: cue.state, size: 34)
```

Replace the labels with:

```swift
Text("PAC")
    .font(.caption2.weight(.black))
    .textCase(.uppercase)
    .foregroundStyle(AuroraTheme.tertiaryText)
Text(coachBrief?.headline ?? cue.headline)
    .font(.subheadline.weight(.semibold))
    .foregroundStyle(AuroraTheme.primaryText)
    .lineLimit(1)
```

In the dashboard body, call:

```swift
TodayPACCommandBar(coachBrief: coachBrief, cue: pacCue, isExpanded: isAopCommandExpanded) {
    withAnimation(reduceMotion ? nil : AuroraTheme.motionStandard) {
        isAopCommandExpanded.toggle()
    }
    onCommandIntent(.quickAction(.coachCommand))
}
```

If the argument order differs, use the struct's actual initializer order.

- [ ] **Step 3: Rename command prompt types for PAC**

Rename:

```swift
TodayAopCommandPrompt
TodayAopInlineCommandPanel
```

to:

```swift
TodayPACCommandPrompt
TodayPACInlineCommandPanel
```

Update visible strings:

```swift
"AI Aop" -> "PAC"
"AI Aop Command Palette" -> "PAC Command"
"Tell Aop what changed..." -> "Tell PAC what changed..."
"Aop" -> "PAC"
```

Keep old callback names like `onAopEvent` for this phase if changing them would cause broad churn.

- [ ] **Step 4: Update quick action copy**

In `TodayQuickAction.title`, change:

```swift
case .coachCommand: "PAC"
```

In `TodayCommandIntent.response(for:)`, change the coach command response:

```swift
case .coachCommand:
    return TodayCommandResponse(
        rewardText: "PAC ready. Tell Mabuo what is true today.",
        aopEvent: .coachCommandOpened,
        route: AppRootRoute.quickActionRoute(for: action)
    )
```

- [ ] **Step 5: Update tests**

In `RebuildModeTests/TodayBootCoordinatorTests.swift`, update assertions that mention `AI Aop` or `TodayAopCommandPrompt`:

```swift
XCTAssertTrue(response.rewardText.contains("PAC ready"))
let prompts = TodayPACCommandPrompt.allCases
```

- [ ] **Step 6: Run Today tests**

Run:

```bash
xcodebuild test -scheme RebuildMode -destination 'platform=iOS Simulator,name=iPhone 15 Pro Max' -only-testing:RebuildModeTests/TodayBootCoordinatorTests
```

Expected: pass.

- [ ] **Step 7: Commit Task 4**

```bash
git add RebuildMode/Features/Today/TodayView.swift RebuildMode/Features/Today/TodayCommandDashboardView.swift RebuildModeTests/TodayBootCoordinatorTests.swift
git commit -m "Bring PAC into Today command center"
```

---

### Task 5: Train And Workout PAC Session Presence

**Files:**
- Modify: `RebuildMode/Features/Coach/CoachView.swift`
- Modify: `RebuildMode/Features/Coach/TrainingCockpitView.swift`

- [ ] **Step 1: Replace coach operator card language**

In `CoachAopOperatorCard`, preserve the struct name for compatibility if desired, but replace the avatar pod with `PACOrbView`:

```swift
PACOrbView(state: .online, size: 58)
    .onAppear { onAopAnchorVisibilityChanged(false) }
```

Update visible text:

```swift
Text("PAC is tracking the session")
Text("Timers, set logging, and guardrails stay within reach while you train. PAC stays quiet unless a cue matters.")
```

- [ ] **Step 2: Add workout PAC cue**

In `TrainingCockpitView`, add:

```swift
@State private var didJustLogSet = false
```

Add computed cue:

```swift
private var pacWorkoutCue: PACCommandCue {
    PACCommandCue.workout(
        completedSets: workout.completedSetTotal,
        targetSets: workout.targetSetTotal,
        timerPhase: timer.phaseLabel,
        didJustLogSet: didJustLogSet
    )
}
```

- [ ] **Step 3: Show PAC in cockpit header**

In the main cockpit `VStack`, place after `cockpitHeader`:

```swift
PACStatusRow(cue: pacWorkoutCue)
```

- [ ] **Step 4: Flip logging state after set changes**

In every set logging path where `persistChange()` is called after logging or adding a set, set:

```swift
didJustLogSet = true
```

Then add in `.onReceive(Timer.publish...)`:

```swift
if didJustLogSet {
    Task { @MainActor in
        try? await Task.sleep(for: .seconds(2))
        didJustLogSet = false
    }
}
```

If this creates repeated tasks every tick, instead reset `didJustLogSet = false` inside `persistChange()` using a single `Task` after setting it in the logging closures.

- [ ] **Step 5: Update timer notification copy**

In `scheduleTimerFinishedNotification`, change body:

```swift
body: "PAC is ready for your next move.",
```

- [ ] **Step 6: Build**

Run:

```bash
xcodebuild build -scheme RebuildMode -destination 'platform=iOS Simulator,name=iPhone 15 Pro Max'
```

Expected: build succeeds.

- [ ] **Step 7: Commit Task 5**

```bash
git add RebuildMode/Features/Coach/CoachView.swift RebuildMode/Features/Coach/TrainingCockpitView.swift
git commit -m "Add PAC session presence to training"
```

---

### Task 6: Fuel And Progress PAC Reviews

**Files:**
- Modify: `RebuildMode/Features/MealScan/FuelDashboardView.swift`
- Modify: `RebuildMode/Features/Progress/ProgressDashboardView.swift`
- Modify: `RebuildMode/Services/MealAnalysisService.swift`
- Modify: `RebuildModeTests/MealAnalysisServiceTests.swift`
- Modify if needed: `RebuildModeTests/MabuoV2DashboardServiceTests.swift`

- [ ] **Step 1: Update MealAnalysisService user-facing PAC copy**

Find strings returning Aop meal nudges, currently like:

```swift
return "Aop can build a fast plate around \(nextMealProteinTarget)g protein."
return "Aop can help choose a light closeout meal."
```

Change to:

```swift
return "PAC can build a fast plate around \(nextMealProteinTarget)g protein."
return "PAC can help choose a light closeout meal."
```

Keep property names like `aopMealNudge` if renaming them would cascade too far in this phase. The visible product copy is the important change.

- [ ] **Step 2: Update fuel dashboard tile**

In `FuelDashboardView`, replace the `NutritionSignalTile` title `"AI Aop"` with `"PAC"` and use a PAC cue when possible:

```swift
NutritionSignalTile(
    title: "PAC",
    text: summary.aopMealNudge,
    symbolName: "sparkles",
    accent: AuroraTheme.mint
)
```

If the layout has room above `nutritionFillPanel`, add:

```swift
PACStatusRow(
    cue: .fuel(
        nextMove: summary.nextBestMove,
        proteinRemaining: summary.remainingProtein
    ),
    compact: true
)
```

- [ ] **Step 3: Add PAC review to Progress**

In `StatsRebuildCoreView.body`, place `PACStatusRow` after `coreHeader`:

```swift
PACStatusRow(
    cue: .progress(
        rank: summary.rank,
        rebuildScore: summary.rebuildScore,
        nextCorrection: summary.nextCorrection
    ),
    compact: true
)
```

Keep it compact so it does not overpower the rebuild core.

- [ ] **Step 4: Update tests**

In `RebuildModeTests/MealAnalysisServiceTests.swift`, update expectations:

```swift
XCTAssertTrue(summary.aopMealNudge.localizedCaseInsensitiveContains("PAC"))
```

If any progress tests assert exact ordering of child labels, update them only for the added PAC row.

- [ ] **Step 5: Run relevant tests**

Run:

```bash
xcodebuild test -scheme RebuildMode -destination 'platform=iOS Simulator,name=iPhone 15 Pro Max' -only-testing:RebuildModeTests/MealAnalysisServiceTests -only-testing:RebuildModeTests/MabuoV2DashboardServiceTests
```

Expected: pass.

- [ ] **Step 6: Commit Task 6**

```bash
git add RebuildMode/Features/MealScan/FuelDashboardView.swift RebuildMode/Features/Progress/ProgressDashboardView.swift RebuildMode/Services/MealAnalysisService.swift RebuildModeTests/MealAnalysisServiceTests.swift RebuildModeTests/MabuoV2DashboardServiceTests.swift
git commit -m "Add PAC reviews to fuel and progress"
```

---

### Task 7: Integration Cleanup And Verification

**Files:**
- Modify only files already touched in Tasks 1-6 unless a user-facing Aop/avatar string is still visible in an active surface.
- Do not delete files or assets.

- [ ] **Step 1: Search for user-facing Aop/avatar leftovers**

Run:

```bash
rg -n '"[^"]*(AI Aop|Aop is|Ask Aop|Tell Aop|Aop can|avatar dashboard|companion avatar|Aop upgraded)[^"]*"' RebuildMode RebuildModeTests
```

Expected: either no active user-facing results, or results only in legacy avatar files/tests that are not in primary navigation.

- [ ] **Step 2: Update active user-facing strings only**

For active Today, Train, Fuel, Progress, Settings, CoachAI prompt strings:

```swift
"AI Aop" -> "PAC"
"Aop is tracking..." -> "PAC is tracking..."
"Tell Aop..." -> "Tell PAC..."
"Ask Aop..." -> "Ask PAC..."
"Aop can..." -> "PAC can..."
"companion avatar" -> "coach system"
```

Do not rename internal Aop overlay types in this phase unless the compiler requires it.

- [ ] **Step 3: Update CoachAI prompt**

In `RebuildMode/Services/CoachAI.swift`, replace any system prompt sentence that says Aop is a companion avatar with:

```swift
- PAC is the professional coach intelligence running through Mabuo's command system.
- Keep guidance concise, specific, and low-interruption by default.
```

- [ ] **Step 4: Run full test suite**

Run:

```bash
xcodebuild test -scheme RebuildMode -destination 'platform=iOS Simulator,name=iPhone 15 Pro Max'
```

Expected: all tests pass.

- [ ] **Step 5: Run final build**

Run:

```bash
xcodebuild build -scheme RebuildMode -destination 'platform=iOS Simulator,name=iPhone 15 Pro Max'
```

Expected: build succeeds.

- [ ] **Step 6: Commit Task 7**

```bash
git add RebuildMode RebuildModeTests
git commit -m "Clean up PAC command system integration"
```

---

## Final Review Checklist

- [ ] Today opens with PAC language and a PAC orb/status row.
- [ ] Root navigation primary tabs are Today, Train, Fuel, and Progress.
- [ ] Avatar Dashboard is not exposed as a primary destination.
- [ ] Train cockpit shows PAC as a quiet session operator.
- [ ] Fuel uses PAC analysis copy.
- [ ] Progress includes a compact PAC review.
- [ ] Settings exposes voice mode and listening controls.
- [ ] Tests pass with `xcodebuild test -scheme RebuildMode -destination 'platform=iOS Simulator,name=iPhone 15 Pro Max'`.
- [ ] No active user-facing surface still positions PAC as an avatar companion.

## Out Of Scope For This Plan

- Always-listening voice capture.
- Speech-to-text command execution.
- Audio ducking with music.
- HealthKit/motion-based automatic set inference.
- Deleting avatar assets, old avatar tests, or legacy avatar model fields.
- Backend PAC memory or long-term personalization.
