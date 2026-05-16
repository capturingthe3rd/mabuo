# PAC Live Workout Coach UX Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the first phone-app phase of Mabuo as a live PAC-guided workout cockpit with an actionable conversation layer.

**Architecture:** Keep the existing Coach setup flow and TrainingCockpitView, but add a small state/action layer that lets PAC responses produce visible chat messages and tappable workout actions. The cockpit remains workout-first; the PAC conversation floats over it only when invoked or when PAC needs to confirm an action.

**Tech Stack:** SwiftUI, SwiftData, XCTest, existing PACVoiceSessionController, PACWorkoutCommandRouter, WorkoutSession, CoachService, AuroraTheme.

---

## File Structure

- Modify `RebuildMode/Services/PACWorkoutCommandRouter.swift`
  - Extend router context with current/next exercise names.
  - Return actionable PAC responses that can be rendered as chips.

- Modify `RebuildMode/Services/PACVoiceSessionController.swift`
  - Extend voice command parsing for feeling-heavy, pain, lower-load, keep-weight, and start-rest language.

- Create `RebuildMode/Features/Coach/PACWorkoutConversationModels.swift`
  - Own lightweight UI models for PAC chat messages and action chips.
  - Keep this independent from SwiftUI view layout.

- Create `RebuildMode/Features/Coach/PACWorkoutConversationBubble.swift`
  - Render the floating PAC chat layer, message list, action chips, and compact text entry.

- Modify `RebuildMode/Features/Coach/TrainingCockpitView.swift`
  - Add conversation state.
  - Wire Talk to PAC to open the conversation layer.
  - Convert router responses into chat messages and action chips.
  - Keep quick workout controls visible and contained on iPhone 15.

- Modify `RebuildModeTests/PACWorkoutCommandRouterTests.swift`
  - Cover new router responses and structured chips.

- Create `RebuildModeTests/PACWorkoutConversationModelsTests.swift`
  - Cover chip identity, labels, and expected confirmation copy.

---

### Task 1: Add Structured PAC Workout Actions

**Files:**
- Modify: `RebuildMode/Services/PACWorkoutCommandRouter.swift`
- Modify: `RebuildModeTests/PACWorkoutCommandRouterTests.swift`

- [ ] **Step 1: Write failing router tests**

Add these tests to `RebuildModeTests/PACWorkoutCommandRouterTests.swift`:

```swift
func testWhatsNextResponseUsesCurrentAndNextExerciseNames() {
    let result = PACWorkoutCommandRouter.response(
        for: .whatsNext,
        context: .init(
            completedSets: 2,
            targetSets: 8,
            suggestedRestSeconds: 90,
            currentExerciseName: "Back Squat",
            nextExerciseName: "Bench Press"
        )
    )

    XCTAssertEqual(
        result,
        .speakWithActions(
            text: "Current move is Back Squat. Next up is Bench Press.",
            actions: [.openCurrentExercise, .startRest]
        )
    )
}

func testFeelingHeavyOffersRPEAndLoadActions() {
    let result = PACWorkoutCommandRouter.response(
        for: .feelingHeavy,
        context: .init(
            completedSets: 1,
            targetSets: 8,
            suggestedRestSeconds: 90,
            currentExerciseName: "Back Squat",
            nextExerciseName: "Bench Press"
        )
    )

    XCTAssertEqual(
        result,
        .speakWithActions(
            text: "Got it. I can bank this as a heavier set and lower the next attempt slightly.",
            actions: [.logRPE(8), .dropLoad, .keepWeight, .startRest]
        )
    )
}

func testPainSignalOffersSaferActions() {
    let result = PACWorkoutCommandRouter.response(
        for: .painSignal,
        context: .init(
            completedSets: 1,
            targetSets: 8,
            suggestedRestSeconds: 90,
            currentExerciseName: "Back Squat",
            nextExerciseName: "Bench Press"
        )
    )

    XCTAssertEqual(
        result,
        .speakWithActions(
            text: "I heard a pain signal. Stop the set, keep it safe, and choose the next move deliberately.",
            actions: [.skipExercise, .openCurrentExercise, .addNote]
        )
    )
}
```

- [ ] **Step 2: Run router tests to verify failure**

Run:

```bash
xcodebuild test -scheme RebuildMode -destination 'platform=iOS Simulator,name=iPhone 16 Pro' -only-testing:RebuildModeTests/PACWorkoutCommandRouterTests
```

Expected: FAIL because `.feelingHeavy`, `.painSignal`, `.speakWithActions`, and action cases do not exist yet.

- [ ] **Step 3: Implement router actions and context**

Update `RebuildMode/Services/PACWorkoutCommandRouter.swift` so the declarations look like this:

```swift
enum PACWorkoutCommandRouter {
    struct Context: Equatable {
        var completedSets: Int
        var targetSets: Int
        var suggestedRestSeconds: Int
        var currentExerciseName: String = "the current move"
        var nextExerciseName: String? = nil

        var remainingSets: Int {
            max(0, targetSets - completedSets)
        }
    }

    enum Action: Equatable {
        case logSet
        case logRPE(Int)
        case dropLoad
        case keepWeight
        case startRest
        case openCurrentExercise
        case skipExercise
        case addNote
    }

    enum Response: Equatable {
        case startRest(seconds: Int, spokenText: String)
        case logSet
        case speak(String)
        case speakWithActions(text: String, actions: [Action])
        case openAdjustment(String)
        case requestEndSessionConfirmation(String)
        case unknown(String)
    }
}
```

Update `response(for:context:)`:

```swift
case .whatsNext:
    let nextText = context.nextExerciseName.map { " Next up is \($0)." } ?? " I do not see another planned movement after this."
    return .speakWithActions(
        text: "Current move is \(context.currentExerciseName).\(nextText)",
        actions: [.openCurrentExercise, .startRest]
    )
case .feelingHeavy:
    return .speakWithActions(
        text: "Got it. I can bank this as a heavier set and lower the next attempt slightly.",
        actions: [.logRPE(8), .dropLoad, .keepWeight, .startRest]
    )
case .painSignal:
    return .speakWithActions(
        text: "I heard a pain signal. Stop the set, keep it safe, and choose the next move deliberately.",
        actions: [.skipExercise, .openCurrentExercise, .addNote]
    )
```

Remove `.resolveWhatsNext` from `Response` and from the switch.

- [ ] **Step 4: Run router tests to verify pass**

Run:

```bash
xcodebuild test -scheme RebuildMode -destination 'platform=iOS Simulator,name=iPhone 16 Pro' -only-testing:RebuildModeTests/PACWorkoutCommandRouterTests
```

Expected: PASS.

---

### Task 2: Teach PAC More Workout Conversation Intents

**Files:**
- Modify: `RebuildMode/Services/PACVoiceSessionController.swift`
- Modify: `RebuildModeTests/PACVoiceSessionTests.swift`

- [ ] **Step 1: Write failing parser tests**

Add to the PACWorkoutVoiceCommand parsing test in `RebuildModeTests/PACVoiceSessionTests.swift`:

```swift
XCTAssertEqual(PACWorkoutVoiceCommand.parse("that felt heavy"), .feelingHeavy)
XCTAssertEqual(PACWorkoutVoiceCommand.parse("this is too heavy"), .feelingHeavy)
XCTAssertEqual(PACWorkoutVoiceCommand.parse("my knee hurts"), .painSignal)
XCTAssertEqual(PACWorkoutVoiceCommand.parse("sharp pain in my shoulder"), .painSignal)
XCTAssertEqual(PACWorkoutVoiceCommand.parse("lower the next set"), .lowerLoad)
XCTAssertEqual(PACWorkoutVoiceCommand.parse("keep the same weight"), .keepWeight)
```

Add to the auto-resolve test:

```swift
XCTAssertFalse(PACWorkoutVoiceCommand.feelingHeavy.shouldAutoResolve)
XCTAssertFalse(PACWorkoutVoiceCommand.painSignal.shouldAutoResolve)
XCTAssertFalse(PACWorkoutVoiceCommand.lowerLoad.shouldAutoResolve)
XCTAssertFalse(PACWorkoutVoiceCommand.keepWeight.shouldAutoResolve)
```

- [ ] **Step 2: Run PAC voice tests to verify failure**

Run:

```bash
xcodebuild test -scheme RebuildMode -destination 'platform=iOS Simulator,name=iPhone 16 Pro' -only-testing:RebuildModeTests/PACVoiceSessionTests
```

Expected: FAIL because the new command cases do not exist.

- [ ] **Step 3: Implement command parsing**

Update `PACWorkoutVoiceCommand` in `RebuildMode/Services/PACVoiceSessionController.swift`:

```swift
case feelingHeavy
case painSignal
case lowerLoad
case keepWeight
```

Update `shouldAutoResolve`:

```swift
case .setsLeft, .whatsNext:
    return true
case .startRestTimer, .logSet, .endSession, .adjustWorkout, .feelingHeavy, .painSignal, .lowerLoad, .keepWeight, .unknown:
    return false
```

Add parsing before `.unknown`:

```swift
if normalized.contains("pain") || normalized.contains("hurt") || normalized.contains("hurts") || normalized.contains("sharp") {
    return .painSignal
}
if normalized.contains("heavy") || normalized.contains("harder than expected") || normalized.contains("too much") {
    return .feelingHeavy
}
if normalized.contains("lower") || normalized.contains("drop") || normalized.contains("decrease") {
    return .lowerLoad
}
if normalized.contains("keep") && (normalized.contains("weight") || normalized.contains("load")) {
    return .keepWeight
}
```

- [ ] **Step 4: Run PAC voice tests to verify pass**

Run:

```bash
xcodebuild test -scheme RebuildMode -destination 'platform=iOS Simulator,name=iPhone 16 Pro' -only-testing:RebuildModeTests/PACVoiceSessionTests
```

Expected: PASS.

---

### Task 3: Add PAC Conversation UI Models

**Files:**
- Create: `RebuildMode/Features/Coach/PACWorkoutConversationModels.swift`
- Create: `RebuildModeTests/PACWorkoutConversationModelsTests.swift`

- [ ] **Step 1: Write model tests**

Create `RebuildModeTests/PACWorkoutConversationModelsTests.swift`:

```swift
import XCTest
@testable import RebuildMode

final class PACWorkoutConversationModelsTests: XCTestCase {
    func testActionChipTitlesAreWorkoutFriendly() {
        XCTAssertEqual(PACWorkoutActionChip(action: .logSet).title, "Log Set")
        XCTAssertEqual(PACWorkoutActionChip(action: .logRPE(8)).title, "Log RPE 8")
        XCTAssertEqual(PACWorkoutActionChip(action: .dropLoad).title, "Drop Load")
        XCTAssertEqual(PACWorkoutActionChip(action: .keepWeight).title, "Keep Weight")
        XCTAssertEqual(PACWorkoutActionChip(action: .startRest).title, "Start Rest")
        XCTAssertEqual(PACWorkoutActionChip(action: .openCurrentExercise).title, "Open Controls")
        XCTAssertEqual(PACWorkoutActionChip(action: .skipExercise).title, "Skip Move")
        XCTAssertEqual(PACWorkoutActionChip(action: .addNote).title, "Add Note")
    }

    func testMessageFactoryBuildsPACActionResponse() {
        let message = PACWorkoutConversationMessage.pac(
            "8 sets left.",
            actions: [.init(action: .startRest)]
        )

        XCTAssertFalse(message.isUser)
        XCTAssertEqual(message.text, "8 sets left.")
        XCTAssertEqual(message.actions.map(\.title), ["Start Rest"])
    }
}
```

- [ ] **Step 2: Run tests to verify failure**

Run:

```bash
xcodebuild test -scheme RebuildMode -destination 'platform=iOS Simulator,name=iPhone 16 Pro' -only-testing:RebuildModeTests/PACWorkoutConversationModelsTests
```

Expected: FAIL because the model file does not exist.

- [ ] **Step 3: Implement models**

Create `RebuildMode/Features/Coach/PACWorkoutConversationModels.swift`:

```swift
import Foundation

struct PACWorkoutActionChip: Identifiable, Equatable {
    let id: String
    let action: PACWorkoutCommandRouter.Action

    init(action: PACWorkoutCommandRouter.Action) {
        self.action = action
        self.id = action.identity
    }

    var title: String {
        switch action {
        case .logSet: "Log Set"
        case let .logRPE(value): "Log RPE \(value)"
        case .dropLoad: "Drop Load"
        case .keepWeight: "Keep Weight"
        case .startRest: "Start Rest"
        case .openCurrentExercise: "Open Controls"
        case .skipExercise: "Skip Move"
        case .addNote: "Add Note"
        }
    }
}

struct PACWorkoutConversationMessage: Identifiable, Equatable {
    let id: UUID
    let isUser: Bool
    let text: String
    let actions: [PACWorkoutActionChip]

    static func user(_ text: String) -> PACWorkoutConversationMessage {
        PACWorkoutConversationMessage(id: UUID(), isUser: true, text: text, actions: [])
    }

    static func pac(_ text: String, actions: [PACWorkoutActionChip] = []) -> PACWorkoutConversationMessage {
        PACWorkoutConversationMessage(id: UUID(), isUser: false, text: text, actions: actions)
    }
}

extension PACWorkoutCommandRouter.Action {
    var identity: String {
        switch self {
        case .logSet: "log-set"
        case let .logRPE(value): "log-rpe-\(value)"
        case .dropLoad: "drop-load"
        case .keepWeight: "keep-weight"
        case .startRest: "start-rest"
        case .openCurrentExercise: "open-current-exercise"
        case .skipExercise: "skip-exercise"
        case .addNote: "add-note"
        }
    }
}
```

- [ ] **Step 4: Run model tests**

Run:

```bash
xcodebuild test -scheme RebuildMode -destination 'platform=iOS Simulator,name=iPhone 16 Pro' -only-testing:RebuildModeTests/PACWorkoutConversationModelsTests
```

Expected: PASS.

---

### Task 4: Build the Floating PAC Conversation Bubble

**Files:**
- Create: `RebuildMode/Features/Coach/PACWorkoutConversationBubble.swift`

- [ ] **Step 1: Create the view component**

Create `RebuildMode/Features/Coach/PACWorkoutConversationBubble.swift`:

```swift
import SwiftUI

struct PACWorkoutConversationBubble: View {
    let messages: [PACWorkoutConversationMessage]
    let presenceState: PACPresenceState
    @Binding var draftText: String
    var onSend: (String) -> Void
    var onAction: (PACWorkoutActionChip) -> Void
    var onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            header
            messageList
            inputRow
        }
        .padding(14)
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(AuroraTheme.cyan.opacity(0.24), lineWidth: 1)
        }
        .shadow(color: AuroraTheme.cyan.opacity(0.18), radius: 22, y: 10)
    }

    private var header: some View {
        HStack(spacing: 10) {
            PACOrbView(state: presenceState, size: 36)
            VStack(alignment: .leading, spacing: 2) {
                Text("PAC Training Chat")
                    .font(.headline.weight(.black))
                    .foregroundStyle(AuroraTheme.primaryText)
                Text("Ask, adjust, or log without leaving the set.")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AuroraTheme.secondaryText)
            }
            Spacer()
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.caption.weight(.black))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .frame(width: 34, height: 34)
                    .background(AuroraTheme.alabaster.opacity(0.08), in: Circle())
            }
            .buttonStyle(.plain)
        }
    }

    private var messageList: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(messages) { message in
                        PACWorkoutMessageRow(message: message, onAction: onAction)
                            .id(message.id)
                    }
                }
                .padding(.vertical, 2)
            }
            .frame(maxHeight: 280)
            .onChange(of: messages.count) { _, _ in
                if let last = messages.last {
                    withAnimation(AuroraTheme.motionQuick) {
                        proxy.scrollTo(last.id, anchor: .bottom)
                    }
                }
            }
        }
    }

    private var inputRow: some View {
        HStack(spacing: 10) {
            TextField("Tell PAC what changed...", text: $draftText)
                .textInputAutocapitalization(.sentences)
                .submitLabel(.send)
                .onSubmit { sendDraft() }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AuroraTheme.primaryText)
                .padding(.horizontal, 12)
                .frame(height: 46)
                .background(AuroraTheme.alabaster.opacity(0.075), in: RoundedRectangle(cornerRadius: 17, style: .continuous))

            Button(action: sendDraft) {
                Image(systemName: "arrow.up")
                    .font(.headline.weight(.black))
                    .foregroundStyle(AuroraTheme.onyx)
                    .frame(width: 46, height: 46)
                    .background(AuroraTheme.cyan, in: Circle())
            }
            .buttonStyle(.plain)
            .disabled(draftText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .opacity(draftText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.45 : 1)
        }
    }

    private func sendDraft() {
        let trimmed = draftText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.isEmpty == false else { return }
        draftText = ""
        onSend(trimmed)
    }
}

private struct PACWorkoutMessageRow: View {
    let message: PACWorkoutConversationMessage
    var onAction: (PACWorkoutActionChip) -> Void

    var body: some View {
        VStack(alignment: message.isUser ? .trailing : .leading, spacing: 8) {
            Text(message.text)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AuroraTheme.primaryText)
                .padding(.horizontal, 13)
                .padding(.vertical, 11)
                .background(messageBackground, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .frame(maxWidth: 310, alignment: message.isUser ? .trailing : .leading)

            if message.actions.isEmpty == false {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 118), spacing: 8)], spacing: 8) {
                    ForEach(message.actions) { chip in
                        Button {
                            onAction(chip)
                        } label: {
                            Text(chip.title)
                                .font(.caption.weight(.black))
                                .foregroundStyle(AuroraTheme.onyx)
                                .frame(maxWidth: .infinity)
                                .frame(height: 38)
                                .background(AuroraTheme.cyan, in: Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: message.isUser ? .trailing : .leading)
    }

    private var messageBackground: Color {
        message.isUser ? AuroraTheme.alabaster.opacity(0.10) : AuroraTheme.cyan.opacity(0.14)
    }
}
```

- [ ] **Step 2: Build to verify component compiles**

Run:

```bash
xcodebuild build -scheme RebuildMode -destination 'id=00008130-001C11C60220001C'
```

Expected: BUILD SUCCEEDED.

---

### Task 5: Wire PAC Conversation Into TrainingCockpitView

**Files:**
- Modify: `RebuildMode/Features/Coach/TrainingCockpitView.swift`

- [ ] **Step 1: Add conversation state**

Add near the existing `@State` properties:

```swift
@State private var isShowingPACConversation = false
@State private var pacConversationDraft = ""
@State private var pacConversationMessages: [PACWorkoutConversationMessage] = [
    .pac("I’m with you. Ask me what’s next, how many sets are left, or tell me how the set felt.")
]
```

- [ ] **Step 2: Add the overlay**

In the root `ZStack`, below `exerciseControlBubbleOverlay`, add:

```swift
pacConversationOverlay
```

Add this view:

```swift
@ViewBuilder
private var pacConversationOverlay: some View {
    if isShowingPACConversation {
        GeometryReader { proxy in
            ZStack(alignment: .bottom) {
                Color.black.opacity(0.52)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(AuroraTheme.motionQuick) {
                            isShowingPACConversation = false
                        }
                    }

                PACWorkoutConversationBubble(
                    messages: pacConversationMessages,
                    presenceState: pacVoice.presenceState,
                    draftText: $pacConversationDraft,
                    onSend: handlePACConversationText,
                    onAction: handlePACActionChip,
                    onClose: {
                        withAnimation(AuroraTheme.motionQuick) {
                            isShowingPACConversation = false
                        }
                    }
                )
                .frame(maxWidth: min(proxy.size.width - 28, 520))
                .padding(.horizontal, 14)
                .padding(.bottom, max(proxy.safeAreaInsets.bottom + 16, 26))
                .transition(.scale(scale: 0.94, anchor: .bottom).combined(with: .opacity).combined(with: .move(edge: .bottom)))
            }
        }
        .zIndex(30)
    }
}
```

- [ ] **Step 3: Open conversation from PAC talk**

Update `handlePACTalk()` so tapping Talk to PAC also opens the layer:

```swift
private func handlePACTalk() {
    pacAutoResolveTask?.cancel()
    withAnimation(AuroraTheme.motionQuick) {
        isShowingPACConversation = true
    }
    if pacVoice.presenceState == .listening {
        let transcript = pacVoice.lastTranscript
        appendUserMessageIfNeeded(transcript)
        executeWorkoutVoiceCommand(PACWorkoutVoiceCommand.parse(transcript))
    } else {
        pacVoice.startTapToTalk(policy: pacListeningPolicy)
    }
}
```

- [ ] **Step 4: Add helpers for text and actions**

Add these helpers:

```swift
private func handlePACConversationText(_ text: String) {
    pacConversationMessages.append(.user(text))
    executeWorkoutVoiceCommand(PACWorkoutVoiceCommand.parse(text))
}

private func appendUserMessageIfNeeded(_ text: String) {
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    guard trimmed.isEmpty == false else { return }
    guard pacConversationMessages.last?.text != trimmed else { return }
    pacConversationMessages.append(.user(trimmed))
}

private func appendPACMessage(_ text: String, actions: [PACWorkoutCommandRouter.Action] = []) {
    pacConversationMessages.append(
        .pac(text, actions: actions.map(PACWorkoutActionChip.init(action:)))
    )
}

private func handlePACActionChip(_ chip: PACWorkoutActionChip) {
    switch chip.action {
    case .logSet:
        quickLogNextAvailableSetFromPAC()
    case let .logRPE(rpe):
        quickLogNextAvailableSetFromPAC(actualRPE: rpe)
    case .dropLoad:
        lowerNextAvailableExerciseLoadFromPAC()
    case .keepWeight:
        appendPACMessage("Keeping the next set at the planned load.")
        pacVoice.speakResponse("Keeping the next set at the planned load.", policy: pacListeningPolicy)
    case .startRest:
        executeWorkoutRouterResponse(.startRest(seconds: suggestedRestSeconds, spokenText: "Rest timer started for \(suggestedRestSeconds) seconds."))
    case .openCurrentExercise:
        expandNextEditableExerciseFromPAC()
    case .skipExercise:
        skipNextAvailableExerciseFromPAC()
    case .addNote:
        appendPACMessage("Note captured for review: watch this movement and prioritize clean reps.")
        pacVoice.speakResponse("Note captured for review.", policy: pacListeningPolicy)
    }
}
```

- [ ] **Step 5: Convert router responses into chat**

Update `executeWorkoutRouterResponse(_:)`:

```swift
case let .speak(text):
    appendPACMessage(text)
    pacVoice.speakResponse(text, policy: pacListeningPolicy)
case let .speakWithActions(text, actions):
    appendPACMessage(text, actions: actions)
    pacVoice.speakResponse(text, policy: pacListeningPolicy)
```

Remove `.resolveWhatsNext`.

- [ ] **Step 6: Update router context creation**

Add computed properties:

```swift
private var nextAvailableExercise: PlannedExercise? {
    workout.plannedExercises.first(where: { workout.completedSetCount(for: $0) < $0.targetSets })
}

private var nextUpcomingExerciseAfterCurrent: PlannedExercise? {
    guard let current = nextAvailableExercise,
          let index = workout.plannedExercises.firstIndex(where: { $0.id == current.id }) else { return nil }
    return workout.plannedExercises.dropFirst(index + 1).first(where: { workout.completedSetCount(for: $0) < $0.targetSets })
}
```

Update the router context:

```swift
context: PACWorkoutCommandRouter.Context(
    completedSets: workout.completedSetTotal,
    targetSets: workout.targetSetTotal,
    suggestedRestSeconds: suggestedRestSeconds,
    currentExerciseName: nextAvailableExercise?.exercise.name ?? "the current move",
    nextExerciseName: nextUpcomingExerciseAfterCurrent?.exercise.name
)
```

- [ ] **Step 7: Add simple workout mutation helpers**

Change `quickLogNextAvailableSetFromPAC()` to accept an optional RPE:

```swift
private func quickLogNextAvailableSetFromPAC(actualRPE: Int? = nil) {
    guard let plannedExercise = nextAvailableExercise else {
        appendPACMessage("All planned sets are already banked.")
        pacVoice.speakResponse("All planned sets are already banked.", policy: pacListeningPolicy)
        return
    }

    coachService.logActualSet(
        for: plannedExercise,
        in: workout,
        actualReps: plannedExercise.targetReps,
        actualWeight: plannedExercise.suggestedWeight,
        actualRPE: actualRPE ?? plannedExercise.targetRPE
    )
    selectedExerciseSheet = SelectedCockpitExercise(id: plannedExercise.id)
    appendPACMessage("Banked \(plannedExercise.exercise.name). \(remainingSetTotal) sets left.")
    persistLoggedSet()
}
```

Add:

```swift
private func lowerNextAvailableExerciseLoadFromPAC() {
    guard let plannedExercise = nextAvailableExercise else {
        appendPACMessage("No remaining planned load to adjust.")
        return
    }
    let adjustedWeight = max(0, plannedExercise.suggestedWeight * 0.95)
    coachService.editPlannedExercise(
        plannedExercise.id,
        in: workout,
        targetSets: plannedExercise.targetSets,
        targetReps: plannedExercise.targetReps,
        suggestedWeight: adjustedWeight,
        targetRPE: plannedExercise.targetRPE,
        restSeconds: plannedExercise.restSeconds,
        coachNote: "PAC lowered the next attempt after a heavy set."
    )
    appendPACMessage("Lowered the next \(plannedExercise.exercise.name) attempt by 5%.")
    persistChange()
}

private func skipNextAvailableExerciseFromPAC() {
    guard let plannedExercise = nextAvailableExercise else {
        appendPACMessage("There is no remaining movement to skip.")
        return
    }
    coachService.editPlannedExercise(
        plannedExercise.id,
        in: workout,
        targetSets: 0,
        targetReps: plannedExercise.targetReps,
        suggestedWeight: plannedExercise.suggestedWeight,
        targetRPE: plannedExercise.targetRPE,
        restSeconds: plannedExercise.restSeconds,
        coachNote: "PAC skipped this movement after an in-session safety signal."
    )
    appendPACMessage("Skipped \(plannedExercise.exercise.name). Choose the next movement when ready.")
    persistChange()
}
```

- [ ] **Step 8: Build on device**

Run:

```bash
xcodebuild build -scheme RebuildMode -destination 'id=00008130-001C11C60220001C'
```

Expected: BUILD SUCCEEDED.

---

### Task 6: Tighten the Cockpit Visual Hierarchy

**Files:**
- Modify: `RebuildMode/Features/Coach/TrainingCockpitView.swift`

- [ ] **Step 1: Replace the separate PAC row with a cockpit header presence**

In the main `VStack`, remove this line:

```swift
PACStatusRow(cue: displayedWorkoutPACCommandCue, compact: true)
```

In `cockpitHeader`, add `PACOrbView(state: displayedWorkoutPACCommandCue.state, size: 42)` next to the session timer or title area. Use this compact copy under the title:

```swift
Text(displayedWorkoutPACCommandCue.detail)
    .font(.caption.weight(.semibold))
    .foregroundStyle(AuroraTheme.secondaryText)
    .lineLimit(2)
    .fixedSize(horizontal: false, vertical: true)
```

- [ ] **Step 2: Rename timer action labels to match the live coach direction**

Update the four timer buttons:

```swift
timerButton(systemName: timer.isRunning ? "pause.fill" : "play.fill", label: timer.isRunning ? "Pause timer" : "Start timer") { ... }
timerButton(systemName: "timer", label: "Start rest") { ... }
timerButton(systemName: pacVoice.presenceState == .listening ? "arrow.up.circle.fill" : "mic.fill", label: "Talk to PAC") { ... }
timerButton(systemName: "arrow.counterclockwise", label: "Reset timer") { ... }
```

- [ ] **Step 3: Build on device**

Run:

```bash
xcodebuild build -scheme RebuildMode -destination 'id=00008130-001C11C60220001C'
```

Expected: BUILD SUCCEEDED.

---

### Task 7: Verify and Install

**Files:**
- Verify app build output only.

- [ ] **Step 1: Run focused tests**

Run:

```bash
xcodebuild test -scheme RebuildMode -destination 'platform=iOS Simulator,name=iPhone 16 Pro' -only-testing:RebuildModeTests/PACWorkoutCommandRouterTests -only-testing:RebuildModeTests/PACVoiceSessionTests -only-testing:RebuildModeTests/PACWorkoutConversationModelsTests
```

Expected: all selected tests pass.

- [ ] **Step 2: Build for connected iPhone**

Run:

```bash
xcodebuild build -scheme RebuildMode -destination 'id=00008130-001C11C60220001C'
```

Expected: BUILD SUCCEEDED.

- [ ] **Step 3: Install on connected iPhone**

Run:

```bash
xcrun devicectl device install app --device 00008130-001C11C60220001C /Users/paologonzales/Library/Developer/Xcode/DerivedData/RebuildMode-eiajtrctcuctgfgmcqkwtunxutgp/Build/Products/Debug-iphoneos/RebuildMode.app
```

Expected: app installed successfully.

- [ ] **Step 4: Commit implementation**

Run:

```bash
git add RebuildMode/Services/PACWorkoutCommandRouter.swift RebuildMode/Services/PACVoiceSessionController.swift RebuildMode/Features/Coach/PACWorkoutConversationModels.swift RebuildMode/Features/Coach/PACWorkoutConversationBubble.swift RebuildMode/Features/Coach/TrainingCockpitView.swift RebuildModeTests/PACWorkoutCommandRouterTests.swift RebuildModeTests/PACVoiceSessionTests.swift RebuildModeTests/PACWorkoutConversationModelsTests.swift
git commit -m "Build PAC live workout conversation layer"
```

Expected: commit created with only this feature's files.

---

## Self-Review Notes

- Spec coverage: This plan covers the Phase 1 phone-app scope: cockpit-first UI, PAC conversation overlay, action chips, simple structured workout actions, sets-left/current/next responses, RPE/load adjustments, and iPhone build/install verification.
- Explicitly deferred: Apple Watch, background always-listening voice, heart-rate set detection, and full natural-language programming engine.
- Existing uncommitted setup-flow work is not included in this implementation commit unless the executor intentionally chooses to commit it separately first.
