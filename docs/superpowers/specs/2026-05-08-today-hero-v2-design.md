# Mabuo Today Hero V2 Design

## Purpose

Replace the static "Mabuo is online." Today hero with a more distinctive Mabuo boot moment that feels futuristic, useful, and native to the app's athlete operating system identity.

The hero should make opening Mabuo feel like entering a personal command center, while staying calm during normal in-app use.

## Approved Direction

When Mabuo launches fresh or returns from the background after being hidden, the Today hero runs a short system boot sequence:

1. Start with `SYSTEMS CHECK`.
2. Glitch/scramble through random system characters.
3. Resolve into `MABUO SYSTEM IS ONLINE`.
4. Settle into a practical Today command state.

While the app is already active, the boot animation should not repeat during normal tab changes or interactions.

## Behavior Rules

- Run the boot sequence when the app opens from a cold launch.
- Run the boot sequence when the app returns from the background after a meaningful pause.
- Do not replay the boot sequence when switching tabs inside Mabuo.
- Do not replay the boot sequence repeatedly while the user is actively using the app.
- After the boot completes, the hero becomes useful and calm rather than theatrical.

The first implementation can use a simple foreground-return threshold such as 30-60 seconds. The exact duration can be tuned later.

## Visual Design

The hero should keep the dark aurora glass direction already established:

- deep indigo and violet background atmosphere
- frosted glass surfaces
- restrained glow
- crisp monospaced system text for the boot line
- larger readable command text after the boot settles

The animation should feel like a polished system diagnostic, not a noisy cyberpunk effect.

## Hero Content States

### Boot State

Primary animated text:

`SYSTEMS CHECK`

Then resolves to:

`MABUO SYSTEM IS ONLINE`

Optional supporting status chips can fade in after resolution:

- Readiness
- Training
- Fuel
- Recovery

### Active State

After boot completion, the hero should shift into a practical command dashboard mode. Example content:

- `Today Command`
- `Next protocol: Upper Strength + Zone 2`
- `Recover, review, and keep the streak alive.`

The active state should prioritize the next useful move, not a generic brand statement.

## Native SwiftUI Component

Build a reusable native SwiftUI glitch text component inspired by the provided React `SpecialText` behavior.

Proposed component:

- `SystemBootText`
- Inputs:
  - final text
  - optional start text
  - speed
  - delay
  - completion callback
- Internal behavior:
  - phase 1: random character build
  - phase 2: character-by-character reveal
  - final: stable resolved text

Do not add React, shadcn, Tailwind, or web dependencies to the iOS app. The prompt is a visual/interaction reference only.

## Top Bar Direction

The Today top bar should evolve toward a Dynamic Island-inspired Mabuo system strip for iPhone 15 Pro Max and similar devices.

The strip should feel seamless with the top safe area:

- top center capsule near the island
- small system status/version affordance
- tap or drag opens a Mabuo System Panel
- menu, notifications, version status, Apple Health, Apple Music, and settings can live behind this panel over time

For the next implementation pass, the goal is to reduce toolbar feeling and make the top control feel like part of Mabuo's operating system.

## Aop Direction

Aop remains the edge operator:

- slightly larger than current
- nudged a few pixels left from the far edge
- context-aware but not centered
- never competing with the hero text or primary cards

Aop can react subtly during the boot sequence, but the hero text carries the main opening moment.

## Coach Command Direction

The coach command bar remains a core Today interaction.

Tap behavior should open a glass command interface where Paolo can type or eventually speak context such as:

- soreness
- time available
- equipment available
- food situation
- recovery state
- training confidence

This can remain mocked initially, but the interaction should feel intentional.

## Next Training Direction

The Today training card should become the main functional card.

Tap behavior should open a glass workout sheet showing:

- today's AI-suggested workout
- reason for the recommendation
- recent training context
- sets, reps, weight, RPE, and timer entry points
- options to start, adjust, or complete the workout

## Activity Dock Direction

Replace the separate static "Your Activity" and "Daily Quests" sections with a unified expandable Activity Dock inspired by the provided dynamic action bar concept.

The React example is a product interaction reference only. Mabuo should implement this as a native SwiftUI control, not as React, shadcn, Tailwind, or Framer Motion.

Proposed component:

- `TodayActivityDock`

Modes:

- `Quests`
- `Activity`
- `Health`

The dock should feel like a compact glass command module:

- collapsed state: three mode buttons in a frosted capsule
- expanded state: selected content appears above the capsule
- mode switches animate with smooth height changes and content dissolves
- the dock uses the same aurora glass language as the rest of Today
- the interaction is tap-based and thumb-friendly, not hover-based

### Intelligent Default

The Activity Dock should intelligently default to whatever needs attention most instead of always opening to the same mode.

Priority examples:

- Show `Health` if recovery/readiness is poor, sleep is low, heart-rate data needs attention, or a recovery guardrail is active.
- Show `Quests` if there are unfinished daily proof-of-work items and no urgent health signal.
- Show `Activity` if the user just completed training, scanned a meal, earned XP, unlocked an Aop item, or needs progress reinforcement.

For the first implementation, the intelligence can be rule-based using available local data:

- unfinished quest count
- latest reward text
- nutrition summary
- workout completion state
- profile XP/streak fields
- scaffolded health placeholders

Future implementations can add real Apple Health and AI coach context.

### Quests Mode

Shows today's proof-of-work list:

- train
- meal scan
- recovery reset
- posture/breathing
- habit check-in

Each quest row should stay actionable and compact.

### Activity Mode

Shows Mabuo progress and game feedback:

- XP gained today
- active streak
- completed workout signal
- fuel XP
- Aop reaction or unlock progress
- latest reward event

This mode should make invisible compounding visible without turning the app into a generic gamified dashboard.

### Health Mode

Shows current or planned body telemetry:

- heart rate
- readiness
- sleep/recovery
- steps
- hydration
- posture and breathing resets
- training load

For this phase, these can be local scaffold cards. Real HealthKit and Apple Watch data come later behind service boundaries.

## Health Metrics Direction

The lower Today screen should eventually support live or recent Apple Watch and Apple Health telemetry:

- heart rate
- readiness
- sleep/recovery
- steps
- hydration
- posture and breathing resets
- training load

For this phase, this can be represented as scaffolded health metric cards without real HealthKit wiring.

## Testing And Acceptance

The implementation should be accepted when:

- the old "Mabuo is online." hero is gone
- the boot sequence runs on cold launch
- the boot sequence can run on foreground return after a meaningful pause
- normal tab switching does not replay the boot
- the active Today hero shows useful next-action content
- the Activity Dock replaces scattered activity/quest sections with `Quests`, `Activity`, and `Health` modes
- the Activity Dock opens to the mode that needs attention most using deterministic local rules
- page transitions feel like a smooth dissolve rather than abrupt movement
- Aop remains visible at the edge without overlapping the hero
- the app builds and the Today screen remains readable on iPhone 15 Pro Max-style dimensions

## Scope Boundaries

This design does not implement real HealthKit, MusicKit, or real AI model calls.

This design does not redesign every Mabuo screen. It focuses on the Today opening experience, top strip direction, Aop placement, and Today hero behavior.
