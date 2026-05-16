# PAC Live Workout Coach UX Design

Date: 2026-05-17

## Direction

Mabuo should feel like a live AI workout coach, not a static tracker with an AI feature bolted on.

The primary experience is a hybrid of:

- PAC Operating System: a sleek, Jarvis-style presence with a small glowing orb, glass surfaces, voice readiness, and intelligent session state.
- Coach Timeline: a practical guided workout flow where PAC knows the current exercise, what is next, how many sets remain, rest timing, and how the athlete is feeling.

The app should default to a workout-first cockpit while the user is training, then expand into a chat-first coaching layer when the user needs to talk, adjust, or ask questions.

## Experience Principles

1. PAC is present throughout the session.
   PAC should not feel like a separate chatbot. It should feel like the operating layer of the workout: listening when summoned, cueing at the right time, and staying quiet when focus matters.

2. The session is alive.
   The UI should react to state changes: session start, current movement, rest countdown, set logged, load adjusted, movement skipped, and workout completed.

3. Chat creates actions.
   PAC conversation should not only answer text. It should translate intent into workout updates, such as logging a set, changing RPE, lowering load, starting rest, or swapping an exercise.

4. Buttons support voice.
   During a workout, tapping must be as fast as talking. PAC responses should surface quick action chips like Log Set, Drop Load, Keep Weight, Start Rest, Skip, Swap, or Add Note.

5. Less dashboard, more guidance.
   The app should avoid feeling like a 2012 dashboard made of static cards. It should prioritize flow, hierarchy, motion, and progressive disclosure.

## Core Flow

### Session Entry

The initial workout card is hidden until the user chooses a session path.

The user taps Start Session and PAC presents two choices:

- AI Designed Workout
- Design Personal Workout

After the choice, PAC runs a compact pre-training scan as a popup conversation bubble. The scan collects energy, soreness, available time, equipment, guardrail, and training intent.

Once the scan is complete, Mabuo reveals the selected workout card. The card reflects the selected path:

- AI Designed Workout shows the adjusted plan for the day.
- Design Personal Workout shows the custom workout the user created.

The user can review the selected workout, then enter the live cockpit.

### Live Cockpit

The live cockpit is the main training screen. It should show only what matters during the set:

- Current exercise
- Current set progress
- Total session timer
- Rest timer or current phase
- Target reps, load, and RPE
- PAC status orb
- Primary action button
- Compact Apple Music controls
- Next movement preview when useful

The cockpit should feel calm, premium, and fast. It should avoid oversized panels that push controls off screen.

### PAC Conversation Layer

The PAC layer can open from the orb, a Talk to PAC button, or voice.

When opened, it appears as a floating conversational layer over the cockpit, not as a separate page. The cockpit remains contextually visible behind it.

The conversation supports messages like:

- "That felt heavy."
- "My knee feels weird."
- "How many sets left?"
- "Log that as 5 reps at RPE 8."
- "Lower the next set."
- "Skip this movement."
- "What is coming next?"

PAC responds with guidance and action chips.

Example:

User: "That set felt heavier than expected."

PAC: "Got it. I’ll bank Set 1 as RPE 8 and bring the next set down slightly. Keep depth clean."

Action chips:

- Log RPE 8
- Drop Load
- Keep Weight
- Start Rest

## UI System Direction

### Visual Style

Use a modern dark glass system with controlled depth:

- Deep near-black background
- Subtle glass panels
- Thin luminous borders
- Cyan as the primary PAC accent
- Mint, gold, and red used only for meaningful state
- Less purple-blue dominance
- No decorative blobs or random gradients

Panels should feel like instruments, not decoration.

### Motion Style

Motion should communicate state and intent, not just look flashy.

Recommended animation patterns:

- Session boot sequence: soft staggered reveal of PAC orb, timer, current workout, and controls.
- Morphing surfaces: Start Session choice becomes pre-training bubble, then selected workout card.
- Floating PAC layer: bubble expands from the orb or Talk control.
- Action confirmation: set log chips compress into the workout state and increment set count.
- Rest transition: screen subtly shifts into rest mode with timer emphasis.
- Reduce motion support: all major animations need a stable non-motion fallback.

### Component Behavior

Reusable components should be designed around live states:

- PACStatusOrb: idle, listening, thinking, speaking, coaching, alert.
- CoachActionChip: selected, pending, confirmed, disabled.
- WorkoutPhaseHeader: ready, set active, rest, transition, completed.
- SessionTimerControl: tap to start, tap to pause, persists elapsed time across app switches.
- PACConversationBubble: compact, expanded, processing, actionable response.
- MovementControlPanel: collapsed summary and focused controls.

## Architecture Boundaries

### Session State

Create one clear source of truth for the live workout state:

- Selected workout path
- Current exercise
- Current set
- Completed sets
- Session timer
- Rest timer
- PAC conversation context
- Pending PAC action

The UI should render from this state instead of separate views guessing what happened.

### PAC Action Model

PAC responses should produce structured actions, not only strings.

Examples:

- logSet(exerciseID, reps, load, rpe)
- adjustLoad(exerciseID, nextLoad)
- startRest(seconds)
- skipExercise(exerciseID, reason)
- addNote(text)
- answerQuestion(text)

This keeps the UX conversational while the app remains reliable.

### Voice Path

Voice can ship in phases:

1. Tap-to-speak inside the app.
2. AirPods-friendly voice interaction while the app is foregrounded.
3. Deeper native audio session behavior.
4. Apple Watch companion and background-friendly workout integration.

The first implementation should focus on reliable foreground behavior before deeper native integrations.

## What Is Missing Today

The current app has useful pieces, but they do not yet feel unified:

- PAC exists as presence, but not enough as an active state manager.
- Workout controls exist, but they feel separate from PAC conversation.
- Pre-training input exists, but should feel more like PAC asking quick questions.
- Custom workout creation exists, but needs to flow cleanly into the same live session model.
- Apple Music controls exist, but should be visually integrated into the cockpit.
- The app needs stronger motion language: boot, morph, confirm, transition, and recover.

## First Implementation Phase

Phase 1 should not attempt full native background voice or Apple Watch. It should make the phone app feel coherent and alive first.

Scope:

- Redesign the Coach screen around session path selection, pre-training bubble, selected workout reveal, and live cockpit entry.
- Introduce a PAC conversation layer inside the workout cockpit.
- Add structured action chips for common training updates.
- Connect simple PAC inputs to real workout state: sets left, current exercise, log set, rest timer, RPE note, load adjustment.
- Improve visual hierarchy and motion across the start-to-workout flow.

Success criteria:

- The app no longer feels like a static dashboard.
- The user understands what to do next at every step.
- PAC feels involved throughout the workout.
- The user can converse with PAC and still operate the workout quickly with buttons.
- The live cockpit fits on iPhone 15 without overlapping or oversized panels.

## Explicit Non-Goals For Phase 1

- Full Apple Watch companion app
- True always-listening background voice
- Automatic heart-rate based set detection
- Full natural language workout programming engine
- Complete redesign of every app tab

Those remain roadmap items after the live phone workout experience feels good.
