# Mabuo Onboarding Design

## Purpose

Design the first-run Mabuo onboarding for a small trusted beta group: Paolo and friends.

The onboarding should make entering Mabuo feel like gaining access to a private athlete operating system, then quickly assemble the first version of a personal comeback protocol. It should be cinematic, high-energy, and futuristic, while still staying short enough that a user can finish setup and reach the app without fatigue.

The first version should support:

- beta invite-code access
- local profile setup
- user-defined AI companion name
- user preferred name
- comeback goal selection
- lightweight starting-state intake
- AI-assisted plan review
- first-session guided exploration

Aop companion setup is intentionally deferred. The AI companion in this flow is referred to as PAC, short for Personal AI Companion.

## Product Feel

The onboarding should feel like:

1. entering a private warp portal
2. linking identity with a personal AI companion
3. calibrating a comeback system
4. receiving a first plan
5. booting into Mabuo with PAC guiding the first exploration

The visual direction can be intense and cinematic, inspired by code-rain, cybernetic portals, system boot diagnostics, and reality-bending tunnel motion. It should not copy any specific film shot-for-shot. Mabuo's own identity should lead: aurora glass, dark operating-system surfaces, crisp system text, athletic comeback language, and a premium AI-coach tone.

## Core Flow

### 1. Warp Portal Access Gate

The first screen is a full-screen access gate.

The user sees a dark, dimensional portal field with aurora energy rings, falling code-like data streams, training-stat fragments, and subtle particle motion pulling toward the center. The invite-code input lives inside the portal core.

Primary system text:

```text
PRIVATE ACCESS REQUIRED
```

Action:

- user enters beta invite code
- app validates against an initial local allowlist or local rule
- later versions can move validation to backend-backed invite records

Success state:

```text
MABUO ACCESS GRANTED
```

The portal stabilizes, the energy aperture opens, and the next screen transitions as if the user is pulled through the system gate.

Failure state:

```text
SIGNAL NOT RECOGNIZED
```

The failure state should feel calm and recoverable. Avoid harsh red alarm language unless abuse prevention is later needed.

### 2. Name Your PAC

The user names their Personal AI Companion.

Prompt:

```text
Name your personal AI companion.
```

The screen can offer a few suggested names, while keeping custom naming primary:

- Atlas
- Nova
- Kairo
- Coach
- Mabuo
- Custom

As the user types, the PAC name forms a glowing voice core or identity signature from particles. Each character can add a pulse, orbit line, or small wave through the portal environment.

The chosen name becomes the label used throughout onboarding, coach review, and first-session guidance.

### 3. What Should PAC Call You?

The user chooses their own preferred name.

Prompt:

```text
What should [PAC Name] call you?
```

Fields:

- preferred name
- optional nickname

Confirmation example:

```text
USER SIGNAL CONFIRMED
```

or:

```text
[PAC Name] online. Paolo recognized.
```

This should feel like identity registration inside Mabuo, not a generic profile form.

### 4. Rebuild Target

The user sets the emotional and practical north star.

Prompt:

```text
What are you rebuilding toward?
```

Options:

- Strength
- Athleticism
- Fat Loss
- Consistency
- Conditioning
- Injury Comeback
- Confidence
- Custom

The user chooses one primary target and can add an optional short note. Goal options should appear as floating protocol nodes. Selecting one ignites that node and connects it to the center of the calibration system.

### 5. Starting State Snapshot

The user answers a short intake so Mabuo can make day-one recommendations.

Questions:

- Training experience: beginner, returning, intermediate, advanced
- Weekly availability: 2, 3, 4, 5+ days
- Equipment: gym, home, bodyweight, mixed
- Current energy: low, okay, strong
- Caution areas: knees, back, shoulders, none, custom
- Fuel focus: protein, calories, meal consistency, not sure
- Recovery confidence: poor, okay, solid

Design principle:

Each question should feel like a calibration dial or system lane, not paperwork. After each answer, a corresponding lane can light up: training, fuel, recovery, schedule, caution, or readiness.

The flow should stay progressive. Mabuo should ask deeper follow-ups later through PAC when context makes them useful, instead of demanding every detail up front.

### 6. PAC Calibration Moment

After the intake, Mabuo processes the setup.

The user sees a short cinematic sequence, ideally 3-5 seconds:

```text
GOAL SIGNAL DETECTED
TRAINING CONSTRAINTS MAPPED
RECOVERY GUARDRAILS PENDING
FIRST PROTOCOL ASSEMBLING
```

Visual behavior:

- scanlines sweep across the screen
- orbital rings map around the selected goal
- calibration lanes connect into a compact profile graph
- PAC's voice core pulses as the plan is assembled

This moment should communicate intelligence and care without making the user wait too long.

### 7. Comeback Plan Summary

Mabuo presents the first version of the user's comeback plan.

Sections:

- Current phase: Foundation, Rebuild, or Momentum
- First-week focus: one clear training priority
- Training rhythm: recommended days per week
- Fuel priority: one nutrition focus
- Recovery guardrail: one caution or protection rule
- Today command: the first immediate action

Primary action:

```text
Review With [PAC Name]
```

Secondary action:

```text
Adjust Setup
```

The visual tone should shift from energetic chaos into clarity. The system has finished rendering the first protocol, and the user should feel ready rather than overwhelmed.

### 8. Coach Review With PAC

PAC explains the plan conversationally and asks one final high-value follow-up.

Example:

```text
Here is the first version of your rebuild. I am keeping the first week simple so we can build signal before intensity.
```

Final follow-up example:

```text
Any knee, shoulder, back, or recovery issue I should protect before I set your first workout?
```

The user can answer naturally. PAC can update the plan summary if the answer changes a safety guardrail, first workout, or recovery recommendation.

MVP behavior can use a local mock or existing coach service path if live AI is not ready. The interface should be designed as if AI follow-up is native.

### 9. Mabuo System Boot

After coach review, onboarding transitions into the app.

Boot sequence:

```text
SYSTEMS CHECK
PAC LINK ESTABLISHED
COMEBACK PLAN LOADED
MABUO SYSTEM IS ONLINE
```

The portal energy closes behind the user, the operating-system text resolves, and the Today dashboard appears with the first-day command already active.

This should connect visually to the existing Today Hero boot direction.

### 10. First-Time App Exploration With PAC

After onboarding, the user can freely explore the app. PAC guides smoothly during the first session without forcing a rigid tour.

Rules:

- first visit to each major tab gets one useful PAC moment
- PAC tips should appear as compact glass bubbles or bottom sheets
- tips should avoid blocking important controls
- user can dismiss, pause guidance, or ask "what is this?"
- once a tab has been introduced, PAC quiets down unless the user asks for help

Example tab guidance:

- Today: "This is your command center. I will keep the next useful move here."
- Train: "This is where your workouts adapt as we learn your pace."
- Fuel: "Meal scans and fuel notes help me tune recovery and progress."
- Stats: "This is where the rebuild becomes visible."
- Aop/Core Chamber later: "This is where companion progression will live."

This turns onboarding into a first-session relationship rather than a one-time form.

## Cinematic Motion System

The motion design should have three intensity levels.

### Hero Cinematic

Use for:

- Warp Portal Access Gate
- Access Granted transition
- Mabuo System Boot

Behavior:

- dimensional warp tunnel
- portal aperture rotation and stabilization
- code-rain particle streams
- system text scramble and resolve
- perspective pull through layers of glass and data

These moments are allowed to feel dramatic because they mark major thresholds.

### Medium Motion

Use for:

- PAC naming
- user identity confirmation
- rebuild target selection
- PAC calibration
- comeback plan generation

Behavior:

- glowing voice-core formation
- protocol nodes lighting up
- calibration lanes filling
- scan sweeps and ring pulses
- compact status text resolving into stable labels

These moments should feel alive and responsive, but shorter than the hero cinematic beats.

### Quiet Polish

Use for:

- intake questions
- plan summary controls
- coach review chat
- first-session PAC tips

Behavior:

- soft glass fades
- subtle typing pulses
- small plan-updated flashes
- smooth card transitions
- gentle ambient movement in the background

This keeps the experience premium without exhausting the user.

## Data Model Needs

The onboarding can initially store a local profile containing:

- invite code accepted flag
- PAC name
- user preferred name
- optional nickname
- primary rebuild target
- optional rebuild note
- training experience
- weekly availability
- equipment access
- current energy
- caution areas
- fuel focus
- recovery confidence
- generated phase
- first-week focus
- training rhythm
- fuel priority
- recovery guardrail
- today command
- first-session guidance completion state per major tab

This data can live in the current local persistence layer for the prototype. The model should be shaped so backend account and invite systems can replace local storage later without redesigning the flow.

## AI Behavior

PAC should use AI progressively, not as a blocker for every screen.

MVP can separate deterministic setup from AI-assisted review:

- structured answers generate a simple first plan
- PAC review uses AI or mocked coach text to explain and refine
- follow-up questions happen later when the user logs workouts, meals, soreness, or recovery context

This keeps onboarding fast while still making Mabuo feel intelligent.

## Error Handling

Invite-code errors:

- show calm retry language
- preserve typed input unless security rules later require clearing it
- avoid exposing internal validation details

Missing required answers:

- keep required fields minimal
- show inline prompts instead of blocking modal alerts

AI unavailable:

- show a deterministic plan summary
- use fallback PAC copy
- allow the user to continue into Today

Storage failure:

- keep the user on the current screen
- show a short recovery message
- allow retry

## Testing

Focused tests should cover:

- first-run state routes to onboarding
- accepted invite routes to profile setup
- invalid invite stays on access gate
- PAC name and user name persist
- intake answers persist
- generated plan fields are present after setup
- completed onboarding routes to Today
- first-session PAC guidance shows once per major tab
- fallback behavior works when AI plan review is unavailable

Visual verification should cover:

- portal screen fits on target iPhone sizes
- text remains readable over animated backgrounds
- controls remain tappable during animated states
- first-session guidance does not block tab navigation or primary controls

## Deferred

The first version should not include:

- production auth
- email/password accounts
- Sign in with Apple
- public waitlist management
- full backend invite administration
- Aop companion creation
- heavy medical intake
- full HealthKit authorization
- long nutrition questionnaires
- forced app tour

These can be layered in once the private beta onboarding proves the flow.

## Approval Notes

The approved direction is a structured onboarding with an AI coach review at the end:

- invite code plus local profile
- user names PAC
- PAC asks what to call the user
- comeback goal comes before body/training details
- intake stays progressive
- plan summary and coach review happen before Today
- first exploration is guided by PAC in a smooth, fun, non-blocking way
- the motion direction should feel like entering a futuristic Mabuo portal
