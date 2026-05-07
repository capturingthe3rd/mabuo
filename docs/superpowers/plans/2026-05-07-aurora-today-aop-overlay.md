# Aurora Today + Aop Overlay Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Turn Rebuild Mode's Today tab into the first aurora-glass athlete command dashboard and introduce Aop as a small edge/corner living operator.

**Architecture:** Build this in two waves. Wave 1 creates independent foundations: the aurora visual system, the Aop overlay behavior model, and a quick asset/state audit. Wave 2 integrates those pieces into the Today screen and wires quest completion to Aop reactions. Keep the slice small enough to build and run on simulator after each integration step.

**Tech Stack:** SwiftUI, SwiftData, XCTest, existing RebuildMode iOS project.

---

## Agent Deployment Summary

Do not dispatch all tasks as code-writing agents at the same time. Use this order:

1. **Wave 1, parallel-safe**
   - Agent A: Task 1, visual system foundation.
   - Agent B: Task 2, Aop overlay behavior model.
   - Agent C: Task 3, Aop animation/state audit.
2. **Wave 2, after Wave 1 review**
   - Agent D: Task 4, Today dashboard component build.
   - Agent E: Task 5, Today integration and reward-to-Aop reactions.
3. **Wave 3, final**
   - Agent F: Task 6, verification, simulator run, and docs/vault update.

The main coordinator should review each agent's changed files before starting Wave 2.

## File Structure

Create:

- `RebuildMode/Design/AuroraTheme.swift`
  - Aurora colors, gradients, glass modifiers, metric tile style, and safe dark text colors.
- `RebuildMode/Features/AopOverlay/AopOverlayState.swift`
  - Pure state model for Aop edge position, pose, bubble text, and event reactions.
- `RebuildMode/Features/AopOverlay/AopOverlayView.swift`
  - SwiftUI overlay that renders Aop around safe edges.
- `RebuildMode/Features/Today/TodayCommandDashboardView.swift`
  - New screen composition for the aurora Today dashboard.
- `RebuildMode/Features/Today/TodayHeroStatusView.swift`
  - Top command panel: greeting, rank, rebuild progress, and next action.
- `RebuildMode/Features/Today/TodayMetricTile.swift`
  - Glass metric tiles for readiness, training, nutrition, and recovery.
- `RebuildMode/Features/Today/TodayQuestStack.swift`
  - Glass-styled quest list that preserves current quest completion behavior.
- `RebuildModeTests/AopOverlayStateTests.swift`
  - Tests for deterministic Aop reactions.
- `RebuildModeTests/AuroraThemeTests.swift`
  - Lightweight compile/reference tests for the visual API.

Modify:

- `RebuildMode/Features/Today/TodayView.swift`
  - Replace old light Today layout with `TodayCommandDashboardView`.
- `RebuildMode/Features/Today/AvatarSpriteView.swift`
  - Keep existing card usage for other tabs, but support compact rendering if needed by `AopOverlayView`.
- `RebuildMode/Models/AvatarAsset.swift`
  - Add overlay-friendly poses only if the audit confirms existing poses are insufficient.
- `RebuildMode.xcodeproj/project.pbxproj`
  - Add new Swift files to app/test targets.
- `/Users/paologonzales/Projects/obsidian-ct3/CT3/Brain/10-Projects/fitness-journey-game/Rebuild Mode - Build Log.md`
  - Log the completed implementation.

## Task 1: Aurora Visual System Foundation

**Owned by Agent A**

**Files:**
- Create: `RebuildMode/Design/AuroraTheme.swift`
- Create: `RebuildModeTests/AuroraThemeTests.swift`
- Modify: `RebuildMode.xcodeproj/project.pbxproj`

- [ ] **Step 1: Add a failing visual API reference test**

Create `RebuildModeTests/AuroraThemeTests.swift`:

```swift
import XCTest
import SwiftUI
@testable import RebuildMode

final class AuroraThemeTests: XCTestCase {
    func testAuroraThemeExposesDashboardTokens() {
        _ = AuroraTheme.backgroundBase
        _ = AuroraTheme.primaryText
        _ = AuroraTheme.secondaryText
        _ = AuroraTheme.trainingAccent
        _ = AuroraTheme.fuelAccent
        _ = AuroraTheme.recoveryAccent
        _ = AuroraTheme.disciplineAccent
    }

    func testAuroraThemeMapsStatsToReadableAccents() {
        for stat in AthleteStat.allCases {
            _ = AuroraTheme.accent(for: stat)
        }
    }
}
```

- [ ] **Step 2: Run the targeted test and confirm it fails**

Run:

```bash
xcodebuild -project RebuildMode.xcodeproj -scheme RebuildMode -configuration Debug -destination 'id=EA6F5599-6D7F-4F1C-9593-460A41BDBD83' -derivedDataPath .build/DerivedData test CODE_SIGNING_ALLOWED=NO
```

Expected: fails because `AuroraTheme` does not exist.

- [ ] **Step 3: Create `AuroraTheme`**

Create `RebuildMode/Design/AuroraTheme.swift`:

```swift
import SwiftUI

enum AuroraTheme {
    static let backgroundBase = Color(red: 0.03, green: 0.03, blue: 0.07)
    static let backgroundLift = Color(red: 0.09, green: 0.07, blue: 0.16)
    static let primaryText = Color.white
    static let secondaryText = Color.white.opacity(0.70)
    static let tertiaryText = Color.white.opacity(0.52)

    static let violet = Color(red: 0.57, green: 0.42, blue: 1.0)
    static let cyan = Color(red: 0.25, green: 0.86, blue: 1.0)
    static let magenta = Color(red: 1.0, green: 0.36, blue: 0.68)
    static let gold = Color(red: 1.0, green: 0.78, blue: 0.32)
    static let mint = Color(red: 0.34, green: 0.93, blue: 0.66)

    static let trainingAccent = magenta
    static let engineAccent = cyan
    static let fuelAccent = gold
    static let recoveryAccent = violet
    static let disciplineAccent = mint
    static let craftAccent = Color(red: 0.48, green: 0.72, blue: 1.0)

    static var dashboardBackground: some ShapeStyle {
        LinearGradient(
            colors: [backgroundBase, backgroundLift, backgroundBase],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var auroraWash: some ShapeStyle {
        RadialGradient(
            colors: [violet.opacity(0.46), cyan.opacity(0.16), .clear],
            center: .topLeading,
            startRadius: 20,
            endRadius: 520
        )
    }

    static func accent(for stat: AthleteStat) -> Color {
        switch stat {
        case .strength: trainingAccent
        case .engine: engineAccent
        case .fuel: fuelAccent
        case .recovery: recoveryAccent
        case .discipline: disciplineAccent
        case .craft: craftAccent
        }
    }
}

struct AuroraGlassCard: ViewModifier {
    var cornerRadius: CGFloat = 22
    var opacity: Double = 0.12

    func body(content: Content) -> some View {
        content
            .padding(16)
            .background(.white.opacity(opacity), in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(.white.opacity(0.16), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.26), radius: 28, y: 16)
    }
}

extension View {
    func auroraGlassCard(cornerRadius: CGFloat = 22, opacity: Double = 0.12) -> some View {
        modifier(AuroraGlassCard(cornerRadius: cornerRadius, opacity: opacity))
    }
}
```

- [ ] **Step 4: Add the files to the Xcode project**

Add `AuroraTheme.swift` to the app target and `AuroraThemeTests.swift` to the test target. Follow the existing `project.pbxproj` file reference/build file pattern.

- [ ] **Step 5: Verify**

Run:

```bash
swiftc -parse $(find RebuildMode RebuildModeTests -name '*.swift' | sort)
xcodebuild -project RebuildMode.xcodeproj -scheme RebuildMode -configuration Debug -destination 'generic/platform=iOS Simulator' -derivedDataPath .build/DerivedData build CODE_SIGNING_ALLOWED=NO
```

Expected: both pass.

## Task 2: Aop Overlay Behavior Model

**Owned by Agent B**

**Files:**
- Create: `RebuildMode/Features/AopOverlay/AopOverlayState.swift`
- Create: `RebuildModeTests/AopOverlayStateTests.swift`
- Modify: `RebuildMode.xcodeproj/project.pbxproj`

- [ ] **Step 1: Add failing behavior tests**

Create `RebuildModeTests/AopOverlayStateTests.swift`:

```swift
import XCTest
@testable import RebuildMode

final class AopOverlayStateTests: XCTestCase {
    func testQuestCompletionMovesAopToCelebrationWithoutCenteringHim() {
        var state = AopOverlayState()

        state.react(to: .questCompleted(stat: .strength, xp: 35))

        XCTAssertEqual(state.pose, .powerUp)
        XCTAssertEqual(state.edge, .bottomTrailing)
        XCTAssertEqual(state.bubble, "+35 Strength XP. Stack it.")
        XCTAssertEqual(state.blocksPrimaryControls, false)
    }

    func testMealReminderUsesFuelPoseAndLeadingEdge() {
        var state = AopOverlayState()

        state.react(to: .mealReminder)

        XCTAssertEqual(state.pose, .mealCheckin)
        XCTAssertEqual(state.edge, .midTrailing)
        XCTAssertEqual(state.bubble, "Photo first. I’ll help clean it up.")
    }

    func testRecoveryWarningUsesRecoveryPose() {
        var state = AopOverlayState()

        state.react(to: .recoveryWarning)

        XCTAssertEqual(state.pose, .recoveryTired)
        XCTAssertEqual(state.edge, .midLeading)
        XCTAssertEqual(state.bubble, "Move clean today. No ego reps.")
    }
}
```

- [ ] **Step 2: Run targeted tests and confirm failure**

Run:

```bash
xcodebuild -project RebuildMode.xcodeproj -scheme RebuildMode -configuration Debug -destination 'id=EA6F5599-6D7F-4F1C-9593-460A41BDBD83' -derivedDataPath .build/DerivedData test CODE_SIGNING_ALLOWED=NO
```

Expected: fails because `AopOverlayState` does not exist.

- [ ] **Step 3: Implement the model**

Create `RebuildMode/Features/AopOverlay/AopOverlayState.swift`:

```swift
import Foundation

enum AopOverlayEdge: String, Codable, Equatable {
    case topLeading
    case topTrailing
    case midLeading
    case midTrailing
    case bottomLeading
    case bottomTrailing
}

enum AopOverlayEvent: Equatable {
    case idle
    case questCompleted(stat: AthleteStat, xp: Int)
    case mealReminder
    case recoveryWarning
    case nextWorkout
}

struct AopOverlayState: Equatable {
    var pose: AvatarPose = .idle
    var edge: AopOverlayEdge = .bottomTrailing
    var bubble: String? = "Ready when you are."
    var blocksPrimaryControls = false

    mutating func react(to event: AopOverlayEvent) {
        switch event {
        case .idle:
            pose = .idle
            edge = .bottomTrailing
            bubble = "Ready when you are."
        case let .questCompleted(stat, xp):
            pose = .powerUp
            edge = .bottomTrailing
            bubble = "+\(xp) \(stat.rawValue) XP. Stack it."
        case .mealReminder:
            pose = .mealCheckin
            edge = .midTrailing
            bubble = "Photo first. I’ll help clean it up."
        case .recoveryWarning:
            pose = .recoveryTired
            edge = .midLeading
            bubble = "Move clean today. No ego reps."
        case .nextWorkout:
            pose = .strengthTraining
            edge = .topTrailing
            bubble = "Start with the next clean set."
        }

        blocksPrimaryControls = false
    }
}
```

- [ ] **Step 4: Add files to Xcode project**

Add `AopOverlayState.swift` to the app target and `AopOverlayStateTests.swift` to the test target.

- [ ] **Step 5: Verify**

Run:

```bash
swiftc -parse $(find RebuildMode RebuildModeTests -name '*.swift' | sort)
xcodebuild -project RebuildMode.xcodeproj -scheme RebuildMode -configuration Debug -destination 'generic/platform=iOS Simulator' -derivedDataPath .build/DerivedData build CODE_SIGNING_ALLOWED=NO
```

Expected: both pass.

## Task 3: Aop Animation and State Audit

**Owned by Agent C**

**Files:**
- Read only: `RebuildMode/Models/AvatarAsset.swift`
- Read only: `RebuildMode/Assets.xcassets`
- Read only: `mockups/avatar-model/aop-future-animation`
- Create: `docs/aop-overlay-animation-audit-2026-05-07.md`

- [ ] **Step 1: Audit existing app-ready Aop states**

Check that the asset catalog contains app-ready image sets for these states:

```text
AopIdleFront
AopIdleThreeQuarter
AopJog1
AopJog2
AopRun
AopStrengthTraining
AopFocused
AopMealCheckin
AopAICoach
AopRecoveryTired
AopSleepRest
AopLevelUp
AopPowerUp
```

- [ ] **Step 2: Compare against desired overlay states**

Use this desired state list:

```text
idle/listening
edge walk
climb/ladder
jump/drop
teleport/phase
peek/inspect
point/direct
celebrate/power-up
training/run
nutrition scan/check
recovery/rest
```

- [ ] **Step 3: Write the audit doc**

Create `docs/aop-overlay-animation-audit-2026-05-07.md` with this structure:

```markdown
# Aop Overlay Animation Audit - 2026-05-07

## App-Ready Now

| Overlay Need | Existing Asset/Pose | Use Now? |
| --- | --- | --- |
| idle/listening | AopIdleFront, AopIdleThreeQuarter | yes |
| celebrate/power-up | AopLevelUp, AopPowerUp | yes |
| training/run | AopJog1, AopJog2, AopRun, AopStrengthTraining | yes |
| nutrition scan/check | AopMealCheckin | yes |
| recovery/rest | AopRecoveryTired, AopSleepRest | yes |

## Reference-Only For Later Slicing

| Overlay Need | Reference Sheet |
| --- | --- |
| edge walk | mockups/avatar-model/aop-future-animation/aop-edge-companion-operator-v1.png |
| climb/ladder | mockups/avatar-model/aop-future-animation/aop-screen-movement-transport-v1.png |
| jump/drop | mockups/avatar-model/aop-future-animation/aop-screen-movement-transport-v1.png |
| teleport/phase | mockups/avatar-model/aop-future-animation/aop-screen-movement-transport-v1.png |
| peek/inspect | mockups/avatar-model/aop-future-animation/aop-edge-companion-operator-v1.png |
| point/direct | mockups/avatar-model/aop-future-animation/aop-edge-companion-operator-v1.png |

## Recommendation

For the first SwiftUI overlay, use existing app-ready poses only. Do not block the dashboard work on slicing new sprites. After the overlay behavior feels right, create a separate sprite-slicing task for edge walk, climb, jump, teleport, peek, and point strips.
```

- [ ] **Step 4: Verify the audit is honest**

Run:

```bash
test -f docs/aop-overlay-animation-audit-2026-05-07.md
rg -n "Recommendation|Reference-Only|App-Ready" docs/aop-overlay-animation-audit-2026-05-07.md
```

Expected: finds all three sections.

## Task 4: Today Dashboard Component Build

**Owned by Agent D**

**Depends on:** Task 1.

**Files:**
- Create: `RebuildMode/Features/Today/TodayHeroStatusView.swift`
- Create: `RebuildMode/Features/Today/TodayMetricTile.swift`
- Create: `RebuildMode/Features/Today/TodayQuestStack.swift`
- Modify: `RebuildMode.xcodeproj/project.pbxproj`

- [ ] **Step 1: Build the hero status component**

Create `RebuildMode/Features/Today/TodayHeroStatusView.swift`:

```swift
import SwiftUI

struct TodayHeroStatusView: View {
    let profile: RebuildProfile
    let nextAction: String

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("REBUILD MODE")
                        .font(.caption2.weight(.heavy))
                        .foregroundStyle(AuroraTheme.gold)
                    Text("Today Command")
                        .font(.largeTitle.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                    Text("Rank \(profile.rank) · \(profile.bodyRebuiltPercent)% rebuilt")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AuroraTheme.secondaryText)
                }

                Spacer()

                Text(profile.rank)
                    .font(.title3.weight(.black))
                    .foregroundStyle(.black)
                    .frame(width: 46, height: 46)
                    .background(AuroraTheme.gold, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Next useful move")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AuroraTheme.tertiaryText)
                Text(nextAction)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(AuroraTheme.primaryText)
            }

            ProgressView(value: Double(profile.bodyRebuiltPercent), total: 100)
                .tint(AuroraTheme.cyan)
        }
        .auroraGlassCard(cornerRadius: 28, opacity: 0.14)
    }
}
```

- [ ] **Step 2: Build the metric tile**

Create `RebuildMode/Features/Today/TodayMetricTile.swift`:

```swift
import SwiftUI

struct TodayMetricTile: View {
    let title: String
    let value: String
    let caption: String
    let symbolName: String
    let accent: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: symbolName)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(accent)
                Spacer()
            }

            Text(value)
                .font(.title.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)
                .contentTransition(.numericText())

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AuroraTheme.primaryText)
                Text(caption)
                    .font(.caption)
                    .foregroundStyle(AuroraTheme.secondaryText)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .auroraGlassCard(cornerRadius: 20, opacity: 0.10)
    }
}
```

- [ ] **Step 3: Build the quest stack**

Create `RebuildMode/Features/Today/TodayQuestStack.swift`:

```swift
import SwiftUI

struct TodayQuestStack: View {
    let quests: [DailyQuest]
    let onComplete: (DailyQuest) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Daily Quests")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(AuroraTheme.primaryText)
                Spacer()
                Text("\(quests.filter(\\.isCompleted).count)/\(quests.count)")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AuroraTheme.secondaryText)
            }

            ForEach(quests) { quest in
                Button {
                    onComplete(quest)
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: quest.isCompleted ? "checkmark.circle.fill" : "circle")
                            .font(.title3.weight(.bold))
                            .foregroundStyle(quest.isCompleted ? AuroraTheme.mint : AuroraTheme.accent(for: quest.stat))

                        VStack(alignment: .leading, spacing: 4) {
                            Text(quest.title)
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(AuroraTheme.primaryText)
                            Text(quest.detail)
                                .font(.caption)
                                .foregroundStyle(AuroraTheme.secondaryText)
                        }

                        Spacer(minLength: 8)

                        Text("+\(quest.xpReward)")
                            .font(.caption.weight(.black))
                            .foregroundStyle(AuroraTheme.accent(for: quest.stat))
                    }
                    .padding(12)
                    .background(.white.opacity(quest.isCompleted ? 0.06 : 0.10), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(.white.opacity(0.10), lineWidth: 1)
                    }
                }
                .buttonStyle(.plain)
                .disabled(quest.isCompleted)
            }
        }
        .auroraGlassCard(cornerRadius: 24, opacity: 0.10)
    }
}
```

- [ ] **Step 4: Add files to Xcode project**

Add all three new Swift files to the app target.

- [ ] **Step 5: Verify parse/build**

Run:

```bash
swiftc -parse $(find RebuildMode RebuildModeTests -name '*.swift' | sort)
xcodebuild -project RebuildMode.xcodeproj -scheme RebuildMode -configuration Debug -destination 'generic/platform=iOS Simulator' -derivedDataPath .build/DerivedData build CODE_SIGNING_ALLOWED=NO
```

Expected: both pass.

## Task 5: Today Integration + Aop Overlay View

**Owned by Agent E**

**Depends on:** Tasks 1, 2, and 4.

**Files:**
- Create: `RebuildMode/Features/AopOverlay/AopOverlayView.swift`
- Create: `RebuildMode/Features/Today/TodayCommandDashboardView.swift`
- Modify: `RebuildMode/Features/Today/TodayView.swift`
- Modify: `RebuildMode/Features/Today/AvatarSpriteView.swift` only if compact rendering is needed.
- Modify: `RebuildMode.xcodeproj/project.pbxproj`

- [ ] **Step 1: Create Aop overlay view**

Create `RebuildMode/Features/AopOverlay/AopOverlayView.swift`:

```swift
import SwiftUI

struct AopOverlayView: View {
    @Environment(\\.accessibilityReduceMotion) private var reduceMotion

    let state: AopOverlayState

    var body: some View {
        GeometryReader { proxy in
            let position = position(for: state.edge, in: proxy.size)

            ZStack(alignment: .topLeading) {
                if let bubble = state.bubble {
                    Text(bubble)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AuroraTheme.primaryText)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 9)
                        .background(.black.opacity(0.54), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(.white.opacity(0.16), lineWidth: 1)
                        }
                        .frame(width: 178, alignment: .trailing)
                        .position(x: bubbleX(for: state.edge, avatarX: position.x), y: max(44, position.y - 42))
                }

                AnimatedAopOverlayFrame(
                    frameNames: state.pose.animationFrameNames,
                    frameDuration: state.pose.frameDuration,
                    isAnimationEnabled: !reduceMotion
                )
                .frame(width: 72, height: 72)
                .position(position)
            }
            .allowsHitTesting(false)
        }
        .accessibilityHidden(true)
    }

    private func position(for edge: AopOverlayEdge, in size: CGSize) -> CGPoint {
        let inset: CGFloat = 48
        switch edge {
        case .topLeading:
            return CGPoint(x: inset, y: 82)
        case .topTrailing:
            return CGPoint(x: size.width - inset, y: 82)
        case .midLeading:
            return CGPoint(x: inset, y: size.height * 0.48)
        case .midTrailing:
            return CGPoint(x: size.width - inset, y: size.height * 0.48)
        case .bottomLeading:
            return CGPoint(x: inset, y: max(100, size.height - 110))
        case .bottomTrailing:
            return CGPoint(x: size.width - inset, y: max(100, size.height - 110))
        }
    }

    private func bubbleX(for edge: AopOverlayEdge, avatarX: CGFloat) -> CGFloat {
        switch edge {
        case .topLeading, .midLeading, .bottomLeading:
            return avatarX + 104
        case .topTrailing, .midTrailing, .bottomTrailing:
            return avatarX - 104
        }
    }
}

private struct AnimatedAopOverlayFrame: View {
    let frameNames: [String]
    let frameDuration: TimeInterval
    let isAnimationEnabled: Bool

    var body: some View {
        TimelineView(.animation) { context in
            Image(frameName(at: context.date))
                .resizable()
                .scaledToFit()
                .shadow(color: .black.opacity(0.28), radius: 10, y: 7)
        }
    }

    private func frameName(at date: Date) -> String {
        guard isAnimationEnabled, frameNames.count > 1 else {
            return frameNames.first ?? "AopIdleFront"
        }

        let duration = max(frameDuration, 0.1)
        let frameIndex = Int(date.timeIntervalSinceReferenceDate / duration) % frameNames.count
        return frameNames[frameIndex]
    }
}
```

- [ ] **Step 2: Create the command dashboard composition**

Create `RebuildMode/Features/Today/TodayCommandDashboardView.swift`:

```swift
import SwiftUI

struct TodayCommandDashboardView: View {
    let profile: RebuildProfile?
    let quests: [DailyQuest]
    let latestReward: String?
    let aopState: AopOverlayState
    let onCompleteQuest: (DailyQuest) -> Void

    var body: some View {
        ZStack {
            AuroraTheme.dashboardBackground
                .ignoresSafeArea()

            AuroraTheme.auroraWash
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if let profile {
                        TodayHeroStatusView(profile: profile, nextAction: nextActionText)

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            TodayMetricTile(title: "Training", value: "\(profile.strengthXP)", caption: "Strength XP", symbolName: "figure.strengthtraining.traditional", accent: AuroraTheme.trainingAccent)
                            TodayMetricTile(title: "Fuel", value: "\(profile.fuelXP)", caption: "Nutrition XP", symbolName: "fork.knife", accent: AuroraTheme.fuelAccent)
                            TodayMetricTile(title: "Recovery", value: "\(profile.recoveryXP)", caption: "Recovery XP", symbolName: "moon.stars.fill", accent: AuroraTheme.recoveryAccent)
                            TodayMetricTile(title: "Discipline", value: "\(profile.disciplineXP)", caption: "Consistency XP", symbolName: "checkmark.seal.fill", accent: AuroraTheme.disciplineAccent)
                        }
                    }

                    if let latestReward {
                        Label(latestReward, systemImage: "sparkles")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(AuroraTheme.gold)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .auroraGlassCard(cornerRadius: 18, opacity: 0.12)
                            .transition(.move(edge: .top).combined(with: .opacity))
                    }

                    TodayQuestStack(quests: quests, onComplete: onCompleteQuest)
                }
                .padding(.horizontal, 16)
                .padding(.top, 18)
                .padding(.bottom, 120)
            }

            AopOverlayView(state: aopState)
        }
    }

    private var nextActionText: String {
        quests.first(where: { !$0.isCompleted })?.title ?? "Recover, review, and keep the streak alive."
    }
}
```

- [ ] **Step 3: Integrate into `TodayView`**

Replace the body content in `RebuildMode/Features/Today/TodayView.swift` with this shape:

```swift
import SwiftUI
import SwiftData

struct TodayView: View {
    @Environment(\\.modelContext) private var modelContext
    @Query(sort: \\DailyQuest.createdAt) private var quests: [DailyQuest]
    @State private var profile: RebuildProfile?
    @State private var latestReward: String?
    @State private var aopState = AopOverlayState()
    private let rewardEngine = RewardEngine()

    var body: some View {
        NavigationStack {
            TodayCommandDashboardView(
                profile: profile,
                quests: quests,
                latestReward: latestReward,
                aopState: aopState,
                onCompleteQuest: completeQuest
            )
            .navigationTitle("Today")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .onAppear {
                PersistenceController.seedQuestsIfNeeded(in: modelContext)
                profile = PersistenceController.fetchOrCreateProfile(in: modelContext)
            }
        }
    }

    private func completeQuest(_ quest: DailyQuest) {
        guard let profile else { return }

        withAnimation(.snappy) {
            rewardEngine.completeQuest(quest, for: profile)
            latestReward = "+\\(quest.xpReward) \\(quest.stat.rawValue) XP"
            aopState.react(to: .questCompleted(stat: quest.stat, xp: quest.xpReward))
        }

        try? modelContext.save()
    }
}

#Preview {
    TodayView()
}
```

- [ ] **Step 4: Add new file to Xcode project**

Add `AopOverlayView.swift` and `TodayCommandDashboardView.swift` to the app target.

- [ ] **Step 5: Verify**

Run:

```bash
swiftc -parse $(find RebuildMode RebuildModeTests -name '*.swift' | sort)
xcodebuild -project RebuildMode.xcodeproj -scheme RebuildMode -configuration Debug -destination 'generic/platform=iOS Simulator' -derivedDataPath .build/DerivedData build CODE_SIGNING_ALLOWED=NO
xcodebuild -project RebuildMode.xcodeproj -scheme RebuildMode -configuration Debug -destination 'id=EA6F5599-6D7F-4F1C-9593-460A41BDBD83' -derivedDataPath .build/DerivedData test CODE_SIGNING_ALLOWED=NO
```

Expected: parser, build, and tests pass.

## Task 6: Simulator Visual Check and Documentation

**Owned by Agent F or main coordinator**

**Depends on:** Task 5.

**Files:**
- Modify: `/Users/paologonzales/Projects/obsidian-ct3/CT3/Brain/10-Projects/fitness-journey-game/Rebuild Mode - Build Log.md`
- Modify: `SESSION_HANDOFF_2026-05-07.md` if the implementation materially changes next steps.
- Create: `.build/screenshots/rebuild-mode-aurora-today.png`

- [ ] **Step 1: Build, install, and launch on simulator**

Run:

```bash
xcodebuild -project RebuildMode.xcodeproj -scheme RebuildMode -configuration Debug -destination 'id=EA6F5599-6D7F-4F1C-9593-460A41BDBD83' -derivedDataPath .build/DerivedData build
xcrun simctl install EA6F5599-6D7F-4F1C-9593-460A41BDBD83 .build/DerivedData/Build/Products/Debug-iphonesimulator/RebuildMode.app
xcrun simctl launch EA6F5599-6D7F-4F1C-9593-460A41BDBD83 com.paologonzales.RebuildMode
```

Expected: app launches to Today.

- [ ] **Step 2: Capture screenshot**

Run:

```bash
mkdir -p .build/screenshots
xcrun simctl io EA6F5599-6D7F-4F1C-9593-460A41BDBD83 screenshot .build/screenshots/rebuild-mode-aurora-today.png
```

Expected: screenshot file exists.

- [ ] **Step 3: Visual sanity check**

Open or inspect `.build/screenshots/rebuild-mode-aurora-today.png` and verify:

```text
Text is readable.
Dashboard is dark aurora/glass, not plain white.
Aop appears near an edge/corner.
Aop bubble does not cover the primary quest controls.
Quest rows remain tappable.
No major text overlaps or clipped buttons.
```

- [ ] **Step 4: Update Obsidian build log**

Append to `/Users/paologonzales/Projects/obsidian-ct3/CT3/Brain/10-Projects/fitness-journey-game/Rebuild Mode - Build Log.md`:

```markdown
## 2026-05-07 - Aurora Today Dashboard + Aop Overlay Prototype

- Reworked Today into the first aurora-glass command dashboard direction.
- Added reusable aurora visual tokens and glass card styling.
- Added Aop overlay state behavior for quest completion, meal reminder, recovery warning, and next workout prompts.
- Added a first SwiftUI Aop overlay that positions Aop around the screen edge and keeps it non-interactive so it does not block app controls.
- Wired quest completion to Aop power-up reactions and reward bubbles.
- Verified parser, simulator build, and tests.
- Captured simulator screenshot: `.build/screenshots/rebuild-mode-aurora-today.png`.
```

- [ ] **Step 5: Final verification**

Run:

```bash
swiftc -parse $(find RebuildMode RebuildModeTests -name '*.swift' | sort)
xcodebuild -project RebuildMode.xcodeproj -scheme RebuildMode -configuration Debug -destination 'generic/platform=iOS Simulator' -derivedDataPath .build/DerivedData build CODE_SIGNING_ALLOWED=NO
xcodebuild -project RebuildMode.xcodeproj -scheme RebuildMode -configuration Debug -destination 'id=EA6F5599-6D7F-4F1C-9593-460A41BDBD83' -derivedDataPath .build/DerivedData test CODE_SIGNING_ALLOWED=NO
```

Expected: all pass.

## Self-Review

Spec coverage:

- Aurora glass dashboard is covered by Tasks 1, 4, and 5.
- Aop edge/corner operator behavior is covered by Tasks 2 and 5.
- Reward-to-Aop reaction is covered by Task 5.
- New animation sheet slicing is intentionally deferred and documented by Task 3.
- Simulator verification and Obsidian memory are covered by Task 6.

Placeholder scan:

- No TBD/TODO placeholders.
- Each code-writing task includes concrete file paths, code blocks, verification commands, and expected results.

Type consistency:

- `AopOverlayState`, `AopOverlayEvent`, `AopOverlayEdge`, `AuroraTheme`, `TodayCommandDashboardView`, `TodayHeroStatusView`, `TodayMetricTile`, and `TodayQuestStack` are defined before integration.
- `AopOverlayView` uses `AvatarPose.animationFrameNames`, which already exists in `AvatarAsset.swift`.

Risk:

- The Xcode project file updates are the most conflict-prone part. The coordinator should review project file changes after each agent.
- This workspace is not currently a git repository, so agents should list changed files instead of committing.
