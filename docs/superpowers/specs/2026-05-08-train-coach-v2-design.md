# Mabuo Train / Coach V2 Design

## Purpose

Train should become Mabuo's training command center: a planner-first page that shows the bigger program, makes today's protocol obvious, and enters a separate focused workout mode only after the user intentionally starts training.

The page should feel like an AI-powered athlete operating system, not a generic workout logger. It should help Paolo understand what he is doing today, why Mabuo selected it, where it fits in the current phase, and how to log the actual work fast enough to stay locked in.

## Product Identity

The page identity is **Training Program** / **Coach OS**.

Default state:

- calm
- strategic
- planner-oriented
- focused on the week and the current training phase

Workout state:

- full-screen
- minimal
- locked-in
- built for fast execution and accurate logging

Core principle:

**Planner first. Cockpit only after intentional Start Workout.**

## Header Rule

No final Mabuo page should rely on boring text-only headers.

Train headers should feel like module surfaces with program status, readiness signals, phase markers, subtle motion, or training-map visuals. MVP can use stable text, but the product direction is visual-first and futuristic.

## Page Modes

### Program Planner

The Training page opens in Program Planner mode.

This mode answers:

- What is today's workout?
- Why did Mabuo pick it?
- What does this week look like?
- Where am I in the 4-week comeback phase?
- What should I adjust before starting?

### Locked-In Athlete Mode

Starting a workout enters a separate full-screen mode.

This mode answers:

- What exercise am I doing now?
- What did Mabuo suggest?
- What did I actually complete?
- What is the next set?
- What cue, timer, or adjustment do I need?

The bottom nav should disappear in this mode. The screen should feel like Mabuo entered training mode, not like the user opened another dashboard tab.

## Program Planner Structure

### Top System Area

The top should identify the current training context:

- `Training Program`
- current phase, such as `Foundation Rebuild`
- current week, such as `Week 2 of 4`
- readiness or recovery guardrail signal
- small Mabuo/Aop operator presence near the edge

The header should be practical and visual, not only a title.

### Today's Protocol

Today's Protocol must be visible near the top as the primary action signal.

It should not be hidden inside the carousel.

This card should include:

- workout name
- training type
- purpose of the session
- estimated duration
- AI adjustment note
- recovery or injury guardrail
- short exercise preview
- `Start Workout` primary action
- secondary actions such as adjust, preview, or review cues

Example content:

- `Upper Strength + Zone 2`
- `Build pressing strength without aggravating shoulder/elbow history.`
- `48 min · 5 movements · Target RPE 7`
- `Guardrail: keep overhead work controlled.`

### Planner Carousel / Context Sections

Below Today's Protocol, the page can use a carousel or horizontally swipeable context sections.

Approved sections:

- This Week Map
- 4-Week Phase
- Coach Reasoning
- Exercise Library / Movement Bank later

The carousel is context, not the primary action. Today's Protocol remains outside it.

## Rebuild Week Map

The weekly map is inspired by GitHub contribution tracking, but redesigned for training.

The map should show this week by default.

Each day tile can represent:

- planned workout type
- completed workout state
- recovery day
- fuel signal
- mobility/posture/breathing work
- missed or modified sessions

Visual behavior:

- today glows
- completed days have stronger fill
- upcoming days are outlined
- recovery days are calm and dim
- missed or modified days are factual, not shame-colored
- tiny icons, dots, or layers can indicate Strength, Engine, Mobility, Recovery, and Fuel

The map should make consistency visible without feeling like a calendar app.

## 4-Week Phase View

The weekly map shows this week first, but the planner should also let the user see the broader 4-week phase.

Purpose:

- show where Paolo has been
- show where he is now
- show where he is headed

The 4-week phase view should include:

- four week blocks
- current week highlighted
- past weeks summarized
- upcoming weeks lightly previewed
- phase goal
- progression intent

Example phase:

- `Foundation Rebuild`
- Week 1: baseline and movement quality
- Week 2: consistency and controlled loading
- Week 3: strength and engine build
- Week 4: deload, assessment, and next phase setup

## Coach Reasoning

Coach Reasoning explains why Mabuo recommended today's workout.

Inputs can include:

- recent workout completion
- actual reps, weight, and RPE from prior sessions
- soreness or recovery notes
- nutrition/fuel history
- posture, breathing, shoulder, elbow, and sciatica guardrails
- available time and equipment

MVP can be rule-based or mock AI-shaped text, but it should be structured so real AI can replace it later.

Example:

`Mabuo kept pressing volume moderate because recovery is thin and your left shoulder needs controlled range today. Strength work stays in, but intensity caps at RPE 7.`

## Exercise Library / Movement Bank

The Exercise Library / Movement Bank is a future section or carousel lane.

It should eventually include:

- exercise database
- short video clips
- infographics
- form cues
- injury modifications
- equipment alternatives
- posture and breathing drills

For MVP, this can be represented as local metadata and clearly labeled entry points. It should not block the main Train page.

## Locked-In Athlete Mode

Starting a workout opens a separate full-screen training cockpit.

Entry behavior:

- tap `Start Workout`
- smooth glass dissolve or training-mode transition
- bottom nav disappears
- Aop moves to an edge/operator position
- workout sheet becomes the main surface

Exit behavior:

- `End Session`
- `Pause`
- `Exit Workout`
- confirmation if unsaved logs exist

The cockpit should feel focused, not decorative.

## Workout Sheet

The cockpit shows the whole workout sheet.

Each exercise appears as a collapsed row by default.

Exercise row should show:

- exercise name
- suggested sets and reps
- suggested weight if available
- target RPE
- rest time
- completion state
- cue/video shortcut when available

Tap behavior:

- tapping an exercise smoothly expands a glass dropdown
- suggested prescription remains visible
- actual logging fields appear

Actual logging fields:

- reps completed
- weight used
- RPE

Suggested values are already present. The user should only need to enter what actually happened.

## Actual vs Suggested Logging

Actual vs suggested logging is critical.

Mabuo needs to distinguish:

- what the AI coach planned
- what Paolo actually completed
- what should change next time

Each completed set should preserve:

- suggested reps
- actual reps
- suggested weight
- actual weight
- target RPE
- actual RPE
- completion timestamp
- optional note later

This data should drive future workout recommendations, progression, deloads, and recovery guardrails.

## Timer And Training Utilities

The cockpit should support a workout/rest timer.

MVP:

- start/pause/reset rest timer
- show suggested rest from the exercise
- allow quick manual adjustment

Future:

- Apple Music controls
- haptic prompts
- set-by-set timer automation
- voice or command input
- live Apple Watch metrics

## Aop Behavior

Aop acts as a training operator, not a mascot card.

Rules:

- one visible Aop presence at a time
- edge-based position
- avoid covering logs, buttons, or timers
- subtle training reactions
- no repeated duplicate Aops on the same screen

Possible workout reactions:

- points at the next set
- celebrates completed exercise
- warns on recovery guardrail
- appears tired if recovery is poor
- unlocks training-related animations later

## Interaction Model

Primary interactions:

- open Train tab
- review Today's Protocol
- inspect Rebuild Week Map
- swipe to 4-Week Phase or Coach Reasoning
- tap a day to inspect session details
- tap `Start Workout`
- enter Locked-In Athlete Mode
- tap exercise row
- log actual reps, weight, and RPE
- complete exercise
- complete workout
- return to Program Planner

Secondary interactions:

- adjust today's workout note
- preview movement cues
- open exercise info
- pause or exit workout
- inspect coach reasoning

## Data Needs

MVP data:

- active training program
- current phase name
- current week index
- weekly program days
- today's workout session
- exercise list
- suggested sets, reps, weight, RPE, rest
- actual reps, weight, RPE
- workout completion state
- daily adjustment note
- recovery guardrail text
- Aop reaction event

Future data:

- exercise video URLs or bundled clips
- infographic assets
- movement cue database
- injury modification rules
- Apple Watch heart rate
- Apple Health readiness, sleep, and training load
- AI coach recommendation history

## Visual Design

The Train page should maintain the Mabuo aurora glass system:

- dark indigo/violet atmosphere
- frosted glass panels
- soft luminous gradients
- subtle glow
- premium iOS-native rounded surfaces
- restrained typography
- readable training data

It should feel futuristic and athletic, not cyberpunk clutter and not a generic fitness app.

The locked-in cockpit can be darker and more focused than the planner, but it should still belong to the same Mabuo visual system.

## Scope Boundaries

In scope for the next implementation wave:

- Program Planner hierarchy
- Today's Protocol as primary card
- Rebuild Week Map
- 4-Week Phase context
- Coach Reasoning section
- full-screen Locked-In Athlete Mode
- whole workout sheet
- expandable exercise rows
- actual reps, weight, and RPE logging
- basic timer polish
- Aop edge behavior

Out of scope for MVP:

- full HealthKit integration
- full Apple Music integration
- production-grade exercise video library
- paid shop mechanics
- cloud syncing
- real on-device LLM dependency
- advanced periodization engine

These should be scaffolded with clean boundaries where useful, but not required to make the Train page usable.

## Acceptance Criteria

- Train opens to Program Planner mode, not the live workout cockpit.
- Today's Protocol is visible near the top without swiping.
- Rebuild Week Map shows the current week by default.
- 4-Week Phase context is reachable from the planner.
- Coach Reasoning explains why today's workout was selected.
- `Start Workout` opens a separate full-screen Locked-In Athlete Mode.
- Bottom nav is hidden in Locked-In Athlete Mode.
- Cockpit shows the whole workout sheet.
- Exercise rows are collapsed by default.
- Tapping an exercise expands a smooth dropdown.
- Expanded exercise logging captures actual reps, weight, and RPE.
- Suggested sets, reps, rest, and target RPE stay visible.
- Completing a workout preserves actual vs suggested data.
- Aop remains edge-based and does not overlap important controls.
- Headers and hero areas follow Mabuo's futuristic system-surface direction rather than boring text-only final headers.
