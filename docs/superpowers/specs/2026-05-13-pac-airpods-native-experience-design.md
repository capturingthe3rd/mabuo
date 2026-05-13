# PAC AirPods-Native Experience Design

## Purpose

Make PAC feel native and seamless for a user wearing AirPods Pro while training, without pretending AirPods can run a third-party app or support a custom "Hey PAC" wake word.

The product goal:

```text
AirPods are the headset. iPhone runs Mabuo. PAC feels like the coach in your ear.
```

This design extends the PAC adaptive command system. The next phase should focus on an AirPods-aware workout experience plus Apple-native voice entry points through Siri and App Intents.

## Platform Reality

Mabuo cannot install an app directly onto AirPods. AirPods do not expose a normal third-party app runtime, custom wake word, or custom stem gesture API for a fitness coach.

Mabuo can still feel AirPods-native by using:

- iPhone app session state
- AirPods as Bluetooth microphone and speaker
- iOS Speech framework for explicit tap-to-talk
- AVAudioSession for route detection, recording, TTS, and music-friendly audio behavior
- App Intents and App Shortcuts for Siri and Shortcuts entry points
- HealthKit and workout state later for more adaptive session awareness

The design must be honest about user control. PAC should never imply that it is always listening unless Mabuo later implements an explicit, reviewable, privacy-safe session listening mode.

## Recommended Experience Path

Build **A + B now**, then graduate into **C later**.

### A. In-App AirPods Session

This is the best immediate MVP.

The user flow:

1. The user puts in AirPods.
2. The user opens Mabuo.
3. Mabuo detects the active audio route and shows a compact "AirPods connected" PAC state when relevant.
4. The user starts a workout.
5. PAC speaks through AirPods and listens only after an explicit tap.
6. The workout cockpit stays usable by touch at all times.

The desired feeling is not a phone app shouting instructions. It should feel like PAC quietly comes online in the earbuds, then stays available while the visual dashboard remains the command center.

### B. Siri + App Shortcuts

This is the most Apple-native hands-free layer.

Mabuo should expose App Intents for the highest-value PAC workout actions:

- Start PAC workout
- Ask PAC what's next
- Start rest timer
- Log set
- How many sets left
- Open workout adjustment
- Open PAC command center

These actions should appear in Shortcuts and Siri surfaces. Users can trigger them through AirPods using Siri. The wake phrase remains Siri's platform phrase, not "Hey PAC."

Siri should act as the front door. Once Mabuo is open or a workout session is active, PAC handles the focused coaching experience.

### C. Session Listening Mode

This is a later phase.

Session Listening should not be true always-listening. It should be a privacy-safe workout mode with short listening windows:

- after the user taps Talk to PAC
- after a rest timer completes and PAC asks a short question
- after Siri launches a PAC command
- after the user explicitly enables session listening for the workout

Each window should auto-close after a command, timeout, screen exit, or route change. The UI must always show when PAC is listening.

## Core User Experience

### First AirPods Connection Moment

When AirPods are connected and the user opens Mabuo, PAC should show a subtle connection state:

- PAC orb pulses once
- status row says "AirPods connected" or "PAC audio routed"
- if voice is muted, status says "AirPods connected. PAC voice muted."
- no blocking modal

This should feel like the system noticing the user's setup, not like a setup wizard.

### Workout Start

When the user starts a workout with AirPods connected:

- PAC gives one short session cue
- Mabuo confirms the active audio route
- the Talk to PAC control is available in the cockpit
- Siri/App Shortcut actions can deep-link into the active session where possible

Example cue:

```text
PAC online. Workout is live. First clean set when ready.
```

### During Training

PAC should stay mostly quiet.

PAC can speak for:

- session start
- rest timer complete
- set recorded
- sets remaining
- adjustment confirmation
- session complete
- safety or recovery warnings

PAC should not speak every minor UI event. The default should remain Balanced/Jarvis mode.

### Voice Command Loop

The in-app tap-to-talk loop:

1. User taps Talk to PAC.
2. PAC orb changes to Listening.
3. Mabuo records through the current microphone route when available.
4. Transcript appears in the status row.
5. User taps Send or PAC auto-resolves in a later phase.
6. PAC executes the command or asks for confirmation.
7. PAC speaks a concise response.
8. Listening stops.

The Siri/App Intent loop:

1. User says a Siri phrase through AirPods.
2. Siri invokes a Mabuo App Intent.
3. If a live workout exists, the intent updates that session or opens the workout cockpit.
4. If no live workout exists, the intent opens Mabuo to the correct screen and gives a safe fallback.

## Interaction Rules

### Always Safe

These can execute directly:

- start rest timer
- ask what's next
- ask sets left
- open adjustment panel
- open command center

### Confirm Before Committing

These should either be reversible or require confirmation:

- end session
- delete or undo logs
- replace a planned exercise
- large workout adjustments
- saving health data to Apple Health

Set logging can be direct in the workout cockpit when it logs the next planned set with existing target values, because the app already supports undo. PAC should say what it logged.

## Audio Design

### Route Awareness

Mabuo should track audio route changes:

- AirPods connected
- AirPods disconnected
- microphone route unavailable
- output moved to speaker
- Bluetooth route restored

PAC should update status quietly. If AirPods disconnect mid-session, PAC should stop listening and avoid speaking loudly through the phone speaker unless the user allows it.

### Audio Session

PAC voice should use an AVAudioSession setup that supports:

- Bluetooth input
- Bluetooth output
- high-quality Bluetooth recording when supported
- speech recognition
- speech synthesis
- music coexistence where possible

During tap-to-talk, Mabuo can duck other audio briefly. During PAC speech, it should be short enough not to fight the user's music. Later, Mabuo can add a setting for music ducking intensity.

### AirPods Preference

If AirPods are connected, Mabuo should prefer them for PAC input/output. It should still work with:

- iPhone mic and speaker
- wired headphones
- other Bluetooth headphones
- muted/text-only mode

## UI Design

### PAC Audio Status

Add a compact PAC audio status surface, not a large setup panel.

States:

- AirPods connected
- Listening through AirPods
- Speaking through AirPods
- PAC voice muted
- AirPods disconnected
- Microphone permission needed
- Speech recognition unavailable

The status should use the existing PAC orb language. It should feel like an Apple system status: compact, direct, and calm.

### Workout Cockpit

The cockpit should become the primary AirPods-native surface.

Additions:

- active audio route indicator near PAC status
- Talk to PAC button remains visible and reachable
- transcript/status line fits inside the PAC row
- command responses are spoken and mirrored in text
- "end session" voice command opens the existing confirmation dialog

### Settings

Settings should include an AirPods/PAC voice section:

- voice mode
- listening policy
- preferred audio route behavior
- music ducking behavior
- Siri shortcuts setup/status
- microphone and speech permission status
- test PAC audio button

## App Intents

Create App Intents that represent user actions, not UI details.

Initial intents:

- `StartPACWorkoutIntent`
- `AskPACWhatsNextIntent`
- `StartRestTimerIntent`
- `LogWorkoutSetIntent`
- `GetSetsLeftIntent`
- `OpenWorkoutAdjustmentIntent`
- `OpenPACCommandCenterIntent`

Intent behavior should be conservative:

- if an active session exists, act on it
- if multiple sessions exist, open Mabuo instead of guessing
- if no session exists, open the best next workout or command center
- if a command is destructive, ask for confirmation or open the app

Shortcuts should use natural phrases:

- "Start PAC workout"
- "Ask PAC what's next"
- "Start rest timer in Mabuo"
- "Log set in Mabuo"
- "How many sets left in Mabuo"

## Privacy

PAC must be explicit about listening.

Rules:

- no background always-listening in this phase
- no custom wake word claim
- listening starts only from tap, Siri/App Intent, or future explicit session listening mode
- listening stops on command, timeout, screen exit, route change, mute, or app background
- status must show Listening whenever the mic is active
- permission copy must say Mabuo listens only after user action

This should build trust. PAC can feel powerful without feeling sneaky.

## Technical Components

### PACAudioRouteService

Tracks audio route and publishes:

- current output route
- current input route
- whether AirPods or Bluetooth headphones are active
- whether Bluetooth high-quality recording is available
- route change events

### PACVoiceSessionController

Owns:

- tap-to-talk lifecycle
- speech recognition
- speech synthesis
- transcript
- speaking/listening/thinking state
- explicit stop behavior

It should consume route status from `PACAudioRouteService` rather than directly guessing route state.

### PACWorkoutCommandRouter

Maps parsed PAC commands to safe workout actions:

- start rest
- log next set
- report sets left
- open adjustment
- ask what's next
- request end-session confirmation

The router should be testable without SwiftUI.

### MabuoAppIntents

Expose Siri and Shortcuts actions. Intents should call shared command services where possible, not duplicate workout logic inside intent structs.

## Testing

Add focused tests for:

- AirPods/Bluetooth route classification
- route changes stop listening when required
- speech permission denial keeps PAC text-only
- tap-to-talk cannot start after cancellation
- workout command router side effects
- destructive commands require confirmation
- App Intents route to safe fallbacks when no active session exists

Manual device testing is required for AirPods behavior. Simulator tests can cover logic, but not real Bluetooth routing, microphone routing, Siri behavior, or audio session conflicts.

## Success Criteria

This phase is successful when:

- wearing AirPods and opening Mabuo feels acknowledged by PAC
- workout PAC audio routes through AirPods when available
- tap-to-talk reliably uses the AirPods microphone when iOS allows it
- Siri can trigger the core PAC workout actions
- the user can complete a workout with fewer screen taps
- no voice behavior feels hidden, surprising, or always-on
- touch remains a clean fallback

## Non-Goals

This phase will not include:

- custom "Hey PAC" wake word
- AirPods-only app runtime
- custom AirPods stem gesture handling
- true background always-listening
- automatic set detection from AirPods sensors
- full natural language coaching dialogue

Those ideas can be revisited later if Apple exposes more APIs or if Mabuo adds explicit session listening with clear user consent.
