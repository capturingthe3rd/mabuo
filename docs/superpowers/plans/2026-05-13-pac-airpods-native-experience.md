# PAC AirPods-Native Experience Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make PAC feel native through AirPods by adding audio-route awareness, AirPods-aware PAC status, safer shared workout command routing, and Siri/App Shortcut entry points.

**Architecture:** Add a focused audio route service that classifies the current input/output route and feeds PAC voice/session UI. Move workout command execution out of `TrainingCockpitView` into a testable router, then expose conservative App Intents that either perform safe actions through shared services or deep-link/open Mabuo instead of guessing.

**Tech Stack:** SwiftUI, SwiftData, AVFoundation `AVAudioSession`, Speech, AppIntents, XCTest, existing PAC orb/status UI.

---

## File Structure

- Create `RebuildMode/Services/PACAudioRouteService.swift`: owns route classification, route-change observation, AirPods/Bluetooth detection, and route status labels.
- Create `RebuildModeTests/PACAudioRouteServiceTests.swift`: covers AirPods, Bluetooth, built-in, and route status copy.
- Modify `RebuildMode/Services/PACVoiceSessionController.swift`: inject route service, use it for status text, stop listening on route loss, centralize audio session configuration through route-aware helpers.
- Modify `RebuildMode/Features/Today/TodayCommandDashboardView.swift`: show AirPods/PAC route status in the compact Talk to PAC row.
- Modify `RebuildMode/Features/Coach/TrainingCockpitView.swift`: use route-aware status and delegate workout command side effects to a router.
- Create `RebuildMode/Services/PACWorkoutCommandRouter.swift`: maps `PACWorkoutVoiceCommand` to safe workout actions without SwiftUI dependencies.
- Create `RebuildModeTests/PACWorkoutCommandRouterTests.swift`: covers start rest, log set, sets left, adjustment, what's next, and end-session confirmation requirement.
- Create `RebuildMode/AppIntents/PACWorkoutIntents.swift`: exposes Siri/Shortcuts actions.
- Create `RebuildModeTests/PACWorkoutIntentTests.swift`: covers safe fallbacks and intent metadata where testable.
- Modify `RebuildMode/AppRootView.swift`: add AirPods/PAC voice settings surface and Siri shortcuts status copy.
- Modify `RebuildMode.xcodeproj/project.pbxproj`: add created Swift files to app and test targets.

---

### Task 1: Add PAC Audio Route Service

**Files:**
- Create: `RebuildMode/Services/PACAudioRouteService.swift`
- Create: `RebuildModeTests/PACAudioRouteServiceTests.swift`
- Modify: `RebuildMode.xcodeproj/project.pbxproj`

- [ ] **Step 1: Write the failing route classification tests**

Create `RebuildModeTests/PACAudioRouteServiceTests.swift`:

```swift
import AVFoundation
import XCTest
@testable import RebuildMode

final class PACAudioRouteServiceTests: XCTestCase {
    func testClassifiesAirPodsLikeBluetoothRoutesAsAirPodsReady() {
        let route = PACAudioRouteSnapshot(
            inputPortType: .bluetoothHFP,
            inputName: "Paolo's AirPods Pro",
            outputPortType: .bluetoothA2DP,
            outputName: "Paolo's AirPods Pro"
        )

        let status = PACAudioRouteStatus(snapshot: route)

        XCTAssertTrue(status.isBluetoothAudio)
        XCTAssertTrue(status.isLikelyAirPods)
        XCTAssertEqual(status.headline, "AirPods connected")
        XCTAssertEqual(status.detail, "PAC audio is routed through Paolo's AirPods Pro.")
    }

    func testClassifiesGenericBluetoothWithoutCallingItAirPods() {
        let route = PACAudioRouteSnapshot(
            inputPortType: .bluetoothHFP,
            inputName: "Powerbeats",
            outputPortType: .bluetoothA2DP,
            outputName: "Powerbeats"
        )

        let status = PACAudioRouteStatus(snapshot: route)

        XCTAssertTrue(status.isBluetoothAudio)
        XCTAssertFalse(status.isLikelyAirPods)
        XCTAssertEqual(status.headline, "Bluetooth audio connected")
    }

    func testClassifiesBuiltInRouteAsPhoneAudio() {
        let route = PACAudioRouteSnapshot(
            inputPortType: .builtInMic,
            inputName: "iPhone Microphone",
            outputPortType: .builtInSpeaker,
            outputName: "Speaker"
        )

        let status = PACAudioRouteStatus(snapshot: route)

        XCTAssertFalse(status.isBluetoothAudio)
        XCTAssertFalse(status.isLikelyAirPods)
        XCTAssertEqual(status.headline, "Phone audio active")
        XCTAssertEqual(status.detail, "PAC will use the iPhone microphone and speaker.")
    }
}
```

- [ ] **Step 2: Run the route tests to verify RED**

Run:

```bash
xcodebuild test -scheme RebuildMode -destination 'platform=iOS Simulator,id=8F2AC545-13C1-456D-A281-B9570BB6FA47' -only-testing:RebuildModeTests/PACAudioRouteServiceTests
```

Expected: build fails because `PACAudioRouteSnapshot`, `PACAudioRouteStatus`, and `PACAudioRouteService` do not exist.

- [ ] **Step 3: Implement minimal route status types and service**

Create `RebuildMode/Services/PACAudioRouteService.swift`:

```swift
import AVFoundation
import Foundation

struct PACAudioRouteSnapshot: Equatable {
    var inputPortType: AVAudioSession.Port?
    var inputName: String?
    var outputPortType: AVAudioSession.Port?
    var outputName: String?

    static let phone = PACAudioRouteSnapshot(
        inputPortType: .builtInMic,
        inputName: "iPhone Microphone",
        outputPortType: .builtInSpeaker,
        outputName: "Speaker"
    )
}

struct PACAudioRouteStatus: Equatable {
    var snapshot: PACAudioRouteSnapshot

    var isBluetoothAudio: Bool {
        [snapshot.inputPortType, snapshot.outputPortType].contains { port in
            port == .bluetoothHFP || port == .bluetoothA2DP || port == .bluetoothLE
        }
    }

    var isLikelyAirPods: Bool {
        let names = [snapshot.inputName, snapshot.outputName]
            .compactMap { $0?.lowercased() }
            .joined(separator: " ")
        return names.contains("airpods")
    }

    var headline: String {
        if isLikelyAirPods { return "AirPods connected" }
        if isBluetoothAudio { return "Bluetooth audio connected" }
        return "Phone audio active"
    }

    var detail: String {
        if isLikelyAirPods {
            return "PAC audio is routed through \(snapshot.outputName ?? "AirPods")."
        }
        if isBluetoothAudio {
            return "PAC will use \(snapshot.outputName ?? "Bluetooth audio") when iOS allows it."
        }
        return "PAC will use the iPhone microphone and speaker."
    }
}

@MainActor
final class PACAudioRouteService: ObservableObject {
    @Published private(set) var status: PACAudioRouteStatus

    private let audioSession: AVAudioSession
    private var observer: NSObjectProtocol?

    init(audioSession: AVAudioSession = .sharedInstance()) {
        self.audioSession = audioSession
        self.status = PACAudioRouteStatus(snapshot: Self.snapshot(from: audioSession.currentRoute))
        observer = NotificationCenter.default.addObserver(
            forName: AVAudioSession.routeChangeNotification,
            object: audioSession,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.refresh()
            }
        }
    }

    deinit {
        if let observer {
            NotificationCenter.default.removeObserver(observer)
        }
    }

    func refresh() {
        status = PACAudioRouteStatus(snapshot: Self.snapshot(from: audioSession.currentRoute))
    }

    func configureForPACListening() {
        try? audioSession.setCategory(
            .playAndRecord,
            mode: .measurement,
            options: [.duckOthers, .allowBluetooth, .allowBluetoothA2DP, .defaultToSpeaker]
        )
        if #available(iOS 26.0, *) {
            try? audioSession.setCategory(
                .playAndRecord,
                mode: .measurement,
                options: [.duckOthers, .allowBluetooth, .allowBluetoothA2DP, .defaultToSpeaker, .bluetoothHighQualityRecording]
            )
        }
        try? audioSession.setActive(true, options: .notifyOthersOnDeactivation)
    }

    func deactivatePACAudio() {
        try? audioSession.setActive(false, options: .notifyOthersOnDeactivation)
    }

    private static func snapshot(from route: AVAudioSessionRouteDescription) -> PACAudioRouteSnapshot {
        PACAudioRouteSnapshot(
            inputPortType: route.inputs.first?.portType,
            inputName: route.inputs.first?.portName,
            outputPortType: route.outputs.first?.portType,
            outputName: route.outputs.first?.portName
        )
    }
}
```

- [ ] **Step 4: Add files to Xcode project**

Modify `RebuildMode.xcodeproj/project.pbxproj` to add:

```text
01000000000000000000004B /* PACAudioRouteService.swift in Sources */
02000000000000000000004D /* PACAudioRouteService.swift */
01000000000000000000004C /* PACAudioRouteServiceTests.swift in Sources */
02000000000000000000004E /* PACAudioRouteServiceTests.swift */
```

Add the service file reference under the `Services` group and app `Sources` build phase. Add the test file reference under the `RebuildModeTests` group and test `Sources` build phase. If an ID is already taken, use the next unused hex-like ID and keep the comments exact.

- [ ] **Step 5: Run route tests to verify GREEN**

Run:

```bash
xcodebuild test -scheme RebuildMode -destination 'platform=iOS Simulator,id=8F2AC545-13C1-456D-A281-B9570BB6FA47' -only-testing:RebuildModeTests/PACAudioRouteServiceTests
```

Expected: all `PACAudioRouteServiceTests` pass.

- [ ] **Step 6: Commit**

```bash
git add RebuildMode/Services/PACAudioRouteService.swift RebuildModeTests/PACAudioRouteServiceTests.swift RebuildMode.xcodeproj/project.pbxproj
git commit -m "Add PAC audio route service"
```

---

### Task 2: Make PAC Voice Route-Aware

**Files:**
- Modify: `RebuildMode/Services/PACVoiceSessionController.swift`
- Modify: `RebuildModeTests/PACVoiceSessionTests.swift`

- [ ] **Step 1: Write failing route-aware voice tests**

Append to `PACVoiceSessionTests`:

```swift
func testTapToTalkUsesRouteStatusInListeningCopy() {
    let speaker = SpyPACSpeaker()
    let recognizer = SpyPACSpeechRecognizer(transcript: "")
    let routeService = PACAudioRouteServiceStub(
        status: PACAudioRouteStatus(snapshot: PACAudioRouteSnapshot(
            inputPortType: .bluetoothHFP,
            inputName: "Paolo's AirPods Pro",
            outputPortType: .bluetoothA2DP,
            outputName: "Paolo's AirPods Pro"
        ))
    )
    let controller = PACVoiceSessionController(
        speaker: speaker,
        speechRecognizer: recognizer,
        routeService: routeService
    )

    controller.startTapToTalk(policy: .tapToTalk)

    XCTAssertEqual(controller.statusText, "Listening through AirPods")
    XCTAssertTrue(routeService.didConfigureForListening)
}

func testRouteLossStopsListeningAndReturnsOnline() {
    let speaker = SpyPACSpeaker()
    let recognizer = SpyPACSpeechRecognizer(transcript: "")
    let routeService = PACAudioRouteServiceStub(status: PACAudioRouteStatus(snapshot: .phone))
    let controller = PACVoiceSessionController(
        speaker: speaker,
        speechRecognizer: recognizer,
        routeService: routeService
    )

    controller.startTapToTalk(policy: .tapToTalk)
    controller.handleAudioRouteChanged(PACAudioRouteStatus(snapshot: .phone))

    XCTAssertTrue(recognizer.didStopListening)
    XCTAssertEqual(controller.presenceState, .online)
    XCTAssertEqual(controller.statusText, "Phone audio active")
}
```

Add this test stub in the test file:

```swift
@MainActor
private final class PACAudioRouteServiceStub: PACAudioRouting {
    var status: PACAudioRouteStatus
    private(set) var didConfigureForListening = false
    private(set) var didDeactivate = false

    init(status: PACAudioRouteStatus) {
        self.status = status
    }

    func configureForPACListening() {
        didConfigureForListening = true
    }

    func deactivatePACAudio() {
        didDeactivate = true
    }
}
```

- [ ] **Step 2: Run voice tests to verify RED**

Run:

```bash
xcodebuild test -scheme RebuildMode -destination 'platform=iOS Simulator,id=8F2AC545-13C1-456D-A281-B9570BB6FA47' -only-testing:RebuildModeTests/PACVoiceSessionTests
```

Expected: build fails because `PACAudioRouting`, `routeService`, and `handleAudioRouteChanged` do not exist.

- [ ] **Step 3: Add the routing protocol and inject it**

In `PACAudioRouteService.swift`, add:

```swift
@MainActor
protocol PACAudioRouting: AnyObject {
    var status: PACAudioRouteStatus { get }
    func configureForPACListening()
    func deactivatePACAudio()
}

extension PACAudioRouteService: PACAudioRouting {}
```

In `PACVoiceSessionController`, add:

```swift
private let routeService: any PACAudioRouting

init(
    speaker: (any PACSpeaking)? = nil,
    speechRecognizer: (any PACSpeechRecognizing)? = nil,
    routeService: (any PACAudioRouting)? = nil
) {
    self.speaker = speaker ?? Self.sharedSpeaker
    self.speechRecognizer = speechRecognizer ?? SystemPACSpeechRecognizer()
    self.routeService = routeService ?? PACAudioRouteService()
}
```

Update `startTapToTalk`:

```swift
routeService.configureForPACListening()
presenceState = .listening
statusText = routeService.status.isLikelyAirPods ? "Listening through AirPods" : "Listening"
lastTranscript = ""
```

Update `stopTapToTalk`, `mute`, `speakText`, and recognizer cleanup paths to call:

```swift
routeService.deactivatePACAudio()
```

Add:

```swift
func handleAudioRouteChanged(_ status: PACAudioRouteStatus) {
    if presenceState == .listening {
        speechRecognizer.stopListening()
        routeService.deactivatePACAudio()
        presenceState = .online
        statusText = status.headline
    }
}
```

- [ ] **Step 4: Run voice tests to verify GREEN**

Run:

```bash
xcodebuild test -scheme RebuildMode -destination 'platform=iOS Simulator,id=8F2AC545-13C1-456D-A281-B9570BB6FA47' -only-testing:RebuildModeTests/PACVoiceSessionTests
```

Expected: all `PACVoiceSessionTests` pass.

- [ ] **Step 5: Commit**

```bash
git add RebuildMode/Services/PACAudioRouteService.swift RebuildMode/Services/PACVoiceSessionController.swift RebuildModeTests/PACVoiceSessionTests.swift
git commit -m "Make PAC voice route aware"
```

---

### Task 3: Show AirPods-Aware PAC Status In Today And Workout

**Files:**
- Modify: `RebuildMode/Features/Today/TodayCommandDashboardView.swift`
- Modify: `RebuildMode/Features/Coach/TrainingCockpitView.swift`
- Modify: `RebuildMode/Features/PAC/PACOrbView.swift`

- [ ] **Step 1: Add a compact audio status UI helper**

In `PACOrbView.swift`, add below `PACStatusRow`:

```swift
struct PACAudioStatusPill: View {
    let status: PACAudioRouteStatus

    var body: some View {
        Label(status.headline, systemImage: status.isLikelyAirPods ? "airpodspro" : "waveform")
            .font(.caption2.weight(.black))
            .foregroundStyle(status.isLikelyAirPods ? AuroraTheme.cyan : AuroraTheme.secondaryText)
            .lineLimit(1)
            .minimumScaleFactor(0.72)
            .padding(.horizontal, 10)
            .frame(height: 28)
            .background(AuroraTheme.alabaster.opacity(0.055), in: Capsule())
            .overlay {
                Capsule()
                    .stroke(AuroraTheme.alabaster.opacity(0.10), lineWidth: 1)
            }
            .accessibilityLabel(status.headline)
    }
}
```

- [ ] **Step 2: Wire route status into Today**

In `TodayCommandDashboardView`, add:

```swift
@StateObject private var pacAudioRoute = PACAudioRouteService()
```

Pass `pacAudioRoute.status` to `TodayPACVoiceControlRow`:

```swift
TodayPACVoiceControlRow(
    state: pacVoice.presenceState,
    statusText: pacVoice.statusText,
    policy: pacListeningPolicy,
    audioStatus: pacAudioRoute.status,
    onTap: handlePACTalk
)
```

Add route-change handling near the existing PAC voice lifecycle modifiers:

```swift
.onChange(of: pacAudioRoute.status) { _, status in
    pacVoice.handleAudioRouteChanged(status)
}
```

Update `TodayPACVoiceControlRow` to include `let audioStatus: PACAudioRouteStatus` and display `PACAudioStatusPill(status: audioStatus)` when not muted:

```swift
if policy != .muted {
    PACAudioStatusPill(status: audioStatus)
}
```

- [ ] **Step 3: Wire route status into workout**

In `TrainingCockpitView`, add:

```swift
@StateObject private var pacAudioRoute = PACAudioRouteService()
```

Add a compact pill below `PACStatusRow`:

```swift
PACAudioStatusPill(status: pacAudioRoute.status)
    .padding(.horizontal, 2)
```

On disappear, keep:

```swift
pacVoice.stopTapToTalk()
```

Also pass route changes into PAC voice:

```swift
.onChange(of: pacAudioRoute.status) { _, status in
    pacVoice.handleAudioRouteChanged(status)
}
```

- [ ] **Step 4: Build to verify UI compiles**

Run:

```bash
xcodebuild test -scheme RebuildMode -destination 'platform=iOS Simulator,id=8F2AC545-13C1-456D-A281-B9570BB6FA47' -only-testing:RebuildModeTests/PACAudioRouteServiceTests -only-testing:RebuildModeTests/PACVoiceSessionTests
```

Expected: route and voice tests pass, app compiles.

- [ ] **Step 5: Commit**

```bash
git add RebuildMode/Features/PAC/PACOrbView.swift RebuildMode/Features/Today/TodayCommandDashboardView.swift RebuildMode/Features/Coach/TrainingCockpitView.swift
git commit -m "Show PAC AirPods route status"
```

---

### Task 4: Extract PAC Workout Command Router

**Files:**
- Create: `RebuildMode/Services/PACWorkoutCommandRouter.swift`
- Create: `RebuildModeTests/PACWorkoutCommandRouterTests.swift`
- Modify: `RebuildMode/Features/Coach/TrainingCockpitView.swift`
- Modify: `RebuildMode.xcodeproj/project.pbxproj`

- [ ] **Step 1: Write failing router tests**

Create `RebuildModeTests/PACWorkoutCommandRouterTests.swift`:

```swift
import XCTest
@testable import RebuildMode

final class PACWorkoutCommandRouterTests: XCTestCase {
    func testSetsLeftResponseUsesRemainingSetCount() {
        let result = PACWorkoutCommandRouter.response(
            for: .setsLeft,
            context: .init(completedSets: 4, targetSets: 12, suggestedRestSeconds: 90)
        )

        XCTAssertEqual(result, .speak("8 sets left."))
    }

    func testEndSessionRequestsConfirmationInsteadOfCompletingImmediately() {
        let result = PACWorkoutCommandRouter.response(
            for: .endSession,
            context: .init(completedSets: 4, targetSets: 12, suggestedRestSeconds: 90)
        )

        XCTAssertEqual(result, .requestEndSessionConfirmation("Confirm on screen to end and bank this session."))
    }

    func testStartRestTimerCarriesSuggestedSeconds() {
        let result = PACWorkoutCommandRouter.response(
            for: .startRestTimer,
            context: .init(completedSets: 4, targetSets: 12, suggestedRestSeconds: 75)
        )

        XCTAssertEqual(result, .startRest(seconds: 75, spokenText: "Rest timer started for 75 seconds."))
    }
}
```

- [ ] **Step 2: Run router tests to verify RED**

Run:

```bash
xcodebuild test -scheme RebuildMode -destination 'platform=iOS Simulator,id=8F2AC545-13C1-456D-A281-B9570BB6FA47' -only-testing:RebuildModeTests/PACWorkoutCommandRouterTests
```

Expected: build fails because `PACWorkoutCommandRouter` does not exist.

- [ ] **Step 3: Implement router**

Create `RebuildMode/Services/PACWorkoutCommandRouter.swift`:

```swift
import Foundation

enum PACWorkoutCommandRouter {
    struct Context: Equatable {
        var completedSets: Int
        var targetSets: Int
        var suggestedRestSeconds: Int

        var remainingSets: Int {
            max(0, targetSets - completedSets)
        }
    }

    enum Response: Equatable {
        case startRest(seconds: Int, spokenText: String)
        case logSet
        case speak(String)
        case openAdjustment(String)
        case resolveWhatsNext
        case requestEndSessionConfirmation(String)
        case unknown(String)
    }

    static func response(for command: PACWorkoutVoiceCommand, context: Context) -> Response {
        switch command {
        case .startRestTimer:
            return .startRest(
                seconds: context.suggestedRestSeconds,
                spokenText: "Rest timer started for \(context.suggestedRestSeconds) seconds."
            )
        case .logSet:
            return .logSet
        case .setsLeft:
            let setWord = context.remainingSets == 1 ? "set" : "sets"
            return .speak("\(context.remainingSets) \(setWord) left.")
        case .endSession:
            return .requestEndSessionConfirmation("Confirm on screen to end and bank this session.")
        case .whatsNext:
            return .resolveWhatsNext
        case .adjustWorkout:
            return .openAdjustment("Opening the next adjustable exercise.")
        case let .unknown(transcript):
            return .unknown(transcript)
        }
    }
}
```

- [ ] **Step 4: Add router files to Xcode project**

Modify `RebuildMode.xcodeproj/project.pbxproj` to add app and test files with next unused IDs, for example:

```text
01000000000000000000004D /* PACWorkoutCommandRouter.swift in Sources */
02000000000000000000004F /* PACWorkoutCommandRouter.swift */
01000000000000000000004E /* PACWorkoutCommandRouterTests.swift in Sources */
020000000000000000000050 /* PACWorkoutCommandRouterTests.swift */
```

- [ ] **Step 5: Replace cockpit switch with router response**

In `TrainingCockpitView.executeWorkoutVoiceCommand`, replace the direct switch body with:

```swift
let response = PACWorkoutCommandRouter.response(
    for: command,
    context: PACWorkoutCommandRouter.Context(
        completedSets: workout.completedSetTotal,
        targetSets: workout.targetSetTotal,
        suggestedRestSeconds: suggestedRestSeconds
    )
)
executeWorkoutRouterResponse(response)
```

Add:

```swift
private func executeWorkoutRouterResponse(_ response: PACWorkoutCommandRouter.Response) {
    switch response {
    case let .startRest(seconds, spokenText):
        startSessionIfNeeded()
        timer.startRest(seconds: seconds)
        isPaused = false
        scheduleTimerFinishedNotification(seconds: seconds, phase: "Rest")
        pacVoice.speakResponse(spokenText, policy: pacListeningPolicy)
    case .logSet:
        quickLogNextAvailableSetFromPAC()
    case let .speak(text):
        pacVoice.speakResponse(text, policy: pacListeningPolicy)
    case .openAdjustment:
        expandNextEditableExerciseFromPAC()
    case .resolveWhatsNext:
        pacVoice.resolveTapToTalk(
            transcript: pacVoice.lastTranscript,
            baseCue: workoutPACCommandCue,
            voiceMode: pacVoiceMode,
            policy: pacListeningPolicy
        )
    case let .requestEndSessionConfirmation(text):
        showsEndSessionConfirmation = true
        pacVoice.speakResponse(text, policy: pacListeningPolicy)
    case .unknown:
        pacVoice.speakResponse("I heard you, but I do not have that workout command yet.", policy: pacListeningPolicy)
    }
}
```

- [ ] **Step 6: Run router and voice tests**

Run:

```bash
xcodebuild test -scheme RebuildMode -destination 'platform=iOS Simulator,id=8F2AC545-13C1-456D-A281-B9570BB6FA47' -only-testing:RebuildModeTests/PACWorkoutCommandRouterTests -only-testing:RebuildModeTests/PACVoiceSessionTests
```

Expected: router and voice tests pass.

- [ ] **Step 7: Commit**

```bash
git add RebuildMode/Services/PACWorkoutCommandRouter.swift RebuildModeTests/PACWorkoutCommandRouterTests.swift RebuildMode/Features/Coach/TrainingCockpitView.swift RebuildMode.xcodeproj/project.pbxproj
git commit -m "Extract PAC workout command router"
```

---

### Task 5: Add Siri/App Shortcut Intents

**Files:**
- Create: `RebuildMode/AppIntents/PACWorkoutIntents.swift`
- Create: `RebuildModeTests/PACWorkoutIntentTests.swift`
- Modify: `RebuildMode.xcodeproj/project.pbxproj`

- [ ] **Step 1: Write compile-focused intent tests**

Create `RebuildModeTests/PACWorkoutIntentTests.swift`:

```swift
import AppIntents
import XCTest
@testable import RebuildMode

final class PACWorkoutIntentTests: XCTestCase {
    func testShortcutProviderExposesPACWorkoutPhrases() {
        let shortcuts = PACAppShortcutsProvider.appShortcuts

        XCTAssertFalse(shortcuts.isEmpty)
        XCTAssertTrue(shortcuts.contains { shortcut in
            String(describing: shortcut).localizedCaseInsensitiveContains("PAC")
        })
    }

    func testIntentTitlesUsePACLanguage() {
        XCTAssertEqual(StartPACWorkoutIntent.title, "Start PAC Workout")
        XCTAssertEqual(AskPACWhatsNextIntent.title, "Ask PAC What's Next")
        XCTAssertEqual(StartRestTimerIntent.title, "Start Rest Timer")
        XCTAssertEqual(LogWorkoutSetIntent.title, "Log Workout Set")
        XCTAssertEqual(GetSetsLeftIntent.title, "Get Sets Left")
        XCTAssertEqual(OpenWorkoutAdjustmentIntent.title, "Open Workout Adjustment")
        XCTAssertEqual(OpenPACCommandCenterIntent.title, "Open PAC Command Center")
    }
}
```

- [ ] **Step 2: Run intent tests to verify RED**

Run:

```bash
xcodebuild test -scheme RebuildMode -destination 'platform=iOS Simulator,id=8F2AC545-13C1-456D-A281-B9570BB6FA47' -only-testing:RebuildModeTests/PACWorkoutIntentTests
```

Expected: build fails because intent types do not exist.

- [ ] **Step 3: Implement conservative App Intents**

Create `RebuildMode/AppIntents/PACWorkoutIntents.swift`:

```swift
import AppIntents
import Foundation

struct StartPACWorkoutIntent: AppIntent {
    static var title: LocalizedStringResource = "Start PAC Workout"
    static var description = IntentDescription("Open Mabuo to start the next PAC-guided workout.")
    static var openAppWhenRun = true

    func perform() async throws -> some IntentResult {
        .result(dialog: "Opening Mabuo. Start the next workout when ready.")
    }
}

struct AskPACWhatsNextIntent: AppIntent {
    static var title: LocalizedStringResource = "Ask PAC What's Next"
    static var description = IntentDescription("Open Mabuo so PAC can show the next training move.")
    static var openAppWhenRun = true

    func perform() async throws -> some IntentResult {
        .result(dialog: "Opening PAC command center.")
    }
}

struct StartRestTimerIntent: AppIntent {
    static var title: LocalizedStringResource = "Start Rest Timer"
    static var description = IntentDescription("Open Mabuo to start or confirm a rest timer.")
    static var openAppWhenRun = true

    func perform() async throws -> some IntentResult {
        .result(dialog: "Opening Mabuo to the workout timer.")
    }
}

struct LogWorkoutSetIntent: AppIntent {
    static var title: LocalizedStringResource = "Log Workout Set"
    static var description = IntentDescription("Open Mabuo to log the next workout set.")
    static var openAppWhenRun = true

    func perform() async throws -> some IntentResult {
        .result(dialog: "Opening Mabuo to log your set.")
    }
}

struct GetSetsLeftIntent: AppIntent {
    static var title: LocalizedStringResource = "Get Sets Left"
    static var description = IntentDescription("Open Mabuo to check remaining workout sets.")
    static var openAppWhenRun = true

    func perform() async throws -> some IntentResult {
        .result(dialog: "Opening Mabuo to check the session.")
    }
}

struct OpenWorkoutAdjustmentIntent: AppIntent {
    static var title: LocalizedStringResource = "Open Workout Adjustment"
    static var description = IntentDescription("Open Mabuo to adjust the current workout.")
    static var openAppWhenRun = true

    func perform() async throws -> some IntentResult {
        .result(dialog: "Opening workout adjustments.")
    }
}

struct OpenPACCommandCenterIntent: AppIntent {
    static var title: LocalizedStringResource = "Open PAC Command Center"
    static var description = IntentDescription("Open Mabuo to the PAC command center.")
    static var openAppWhenRun = true

    func perform() async throws -> some IntentResult {
        .result(dialog: "Opening PAC command center.")
    }
}

struct PACAppShortcutsProvider: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: StartPACWorkoutIntent(),
            phrases: [
                "Start PAC workout in \(.applicationName)",
                "Start Mabuo workout with \(.applicationName)"
            ],
            shortTitle: "Start PAC Workout",
            systemImageName: "figure.strengthtraining.traditional"
        )
        AppShortcut(
            intent: AskPACWhatsNextIntent(),
            phrases: [
                "Ask PAC what's next in \(.applicationName)",
                "What's next in \(.applicationName)"
            ],
            shortTitle: "Ask PAC",
            systemImageName: "sparkles"
        )
        AppShortcut(
            intent: StartRestTimerIntent(),
            phrases: ["Start rest timer in \(.applicationName)"],
            shortTitle: "Start Rest",
            systemImageName: "timer"
        )
        AppShortcut(
            intent: LogWorkoutSetIntent(),
            phrases: ["Log set in \(.applicationName)"],
            shortTitle: "Log Set",
            systemImageName: "checkmark.seal.fill"
        )
        AppShortcut(
            intent: GetSetsLeftIntent(),
            phrases: ["How many sets left in \(.applicationName)"],
            shortTitle: "Sets Left",
            systemImageName: "list.number"
        )
        AppShortcut(
            intent: OpenWorkoutAdjustmentIntent(),
            phrases: ["Adjust workout in \(.applicationName)"],
            shortTitle: "Adjust Workout",
            systemImageName: "slider.horizontal.3"
        )
        AppShortcut(
            intent: OpenPACCommandCenterIntent(),
            phrases: ["Open PAC command center in \(.applicationName)"],
            shortTitle: "PAC Command",
            systemImageName: "waveform"
        )
    }
}
```

- [ ] **Step 4: Add intent files to Xcode project**

Add an `AppIntents` group under `RebuildMode`, add `PACWorkoutIntents.swift`, and include it in the app target. Add `PACWorkoutIntentTests.swift` to the test target.

- [ ] **Step 5: Run intent tests**

Run:

```bash
xcodebuild test -scheme RebuildMode -destination 'platform=iOS Simulator,id=8F2AC545-13C1-456D-A281-B9570BB6FA47' -only-testing:RebuildModeTests/PACWorkoutIntentTests
```

Expected: intent tests pass and App Intents metadata extraction runs without fatal errors.

- [ ] **Step 6: Commit**

```bash
git add RebuildMode/AppIntents/PACWorkoutIntents.swift RebuildModeTests/PACWorkoutIntentTests.swift RebuildMode.xcodeproj/project.pbxproj
git commit -m "Add PAC Siri app shortcuts"
```

---

### Task 6: Add AirPods/PAC Settings Surface

**Files:**
- Modify: `RebuildMode/AppRootView.swift`

- [ ] **Step 1: Update PAC settings panel copy and controls**

In `AppRootView.pacControlsPanel`, after the existing listening policy section, add:

```swift
VStack(alignment: .leading, spacing: 10) {
    Text("AirPods + Siri")
        .font(.caption.weight(.black))
        .textCase(.uppercase)
        .foregroundStyle(AuroraTheme.tertiaryText)

    Text("For the most native flow, wear AirPods, start a Mabuo workout, then use Talk to PAC or Siri shortcuts like “Start PAC workout” and “Log set in Mabuo.” PAC does not use a custom wake word and only listens after an explicit action.")
        .font(.caption.weight(.semibold))
        .foregroundStyle(AuroraTheme.secondaryText)
        .fixedSize(horizontal: false, vertical: true)

    Label("Listening remains tap-to-talk by default.", systemImage: "mic.badge.plus")
        .font(.caption.weight(.black))
        .foregroundStyle(AuroraTheme.cyan)
}
```

- [ ] **Step 2: Run a build/test slice**

Run:

```bash
xcodebuild test -scheme RebuildMode -destination 'platform=iOS Simulator,id=8F2AC545-13C1-456D-A281-B9570BB6FA47' -only-testing:RebuildModeTests/RebuildModeTests/testAppRootViewCanBeReferenced
```

Expected: app compiles and the root view reference test passes.

- [ ] **Step 3: Commit**

```bash
git add RebuildMode/AppRootView.swift
git commit -m "Add PAC AirPods settings guidance"
```

---

### Task 7: Full Verification And Device QA Notes

**Files:**
- Create: `docs/superpowers/specs/2026-05-13-pac-airpods-native-device-qa.md`

- [ ] **Step 1: Run full tests**

Run:

```bash
xcodebuild test -scheme RebuildMode -destination 'platform=iOS Simulator,id=8F2AC545-13C1-456D-A281-B9570BB6FA47'
```

Expected: full suite passes.

- [ ] **Step 2: Create device QA checklist**

Create `docs/superpowers/specs/2026-05-13-pac-airpods-native-device-qa.md`:

```markdown
# PAC AirPods-Native Device QA

## Required Device

- iPhone paired with AirPods Pro 3
- Mabuo development build installed

## Checks

- AirPods connected before opening Mabuo shows an AirPods/PAC status.
- Opening Today does not start listening.
- Tapping Talk to PAC asks for microphone/speech permissions if needed.
- With permissions accepted, PAC listens through the active route.
- Speaking "how many sets left" in a workout returns a spoken/text response.
- Speaking "start rest timer" starts the rest timer and speaks confirmation.
- Speaking "log this set" logs the next set and keeps undo available.
- Speaking "end session" opens the confirmation dialog instead of ending immediately.
- Removing AirPods while listening stops listening or falls back safely.
- Muted PAC mode keeps the experience visual/text-only.
- Siri phrases appear in Shortcuts after install.
- Siri phrase "Start PAC workout in Mabuo" opens Mabuo.

## Known Limits

- No custom "Hey PAC" wake word.
- No AirPods-only app runtime.
- No custom stem gesture control.
- No always-listening mode.
```

- [ ] **Step 3: Check diff hygiene**

Run:

```bash
git diff --check
git status --short
```

Expected: no whitespace errors; only intended files are modified or untracked.

- [ ] **Step 4: Commit QA checklist**

```bash
git add docs/superpowers/specs/2026-05-13-pac-airpods-native-device-qa.md
git commit -m "Add PAC AirPods device QA checklist"
```

---

## Self-Review

- Spec coverage: Tasks cover route awareness, AirPods status, PAC voice route integration, workout command safety, App Intents/Siri entry points, settings copy, privacy boundaries, and device QA. Session Listening Mode is intentionally deferred per spec.
- Placeholder scan: This plan contains no TBD/TODO placeholders. Each code task includes concrete test and implementation snippets.
- Type consistency: `PACAudioRouteSnapshot`, `PACAudioRouteStatus`, `PACAudioRouting`, `PACWorkoutCommandRouter`, and App Intent names are consistent across tasks.
