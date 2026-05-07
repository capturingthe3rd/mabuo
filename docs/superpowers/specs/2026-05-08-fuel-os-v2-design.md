# Mabuo Fuel OS V2 Design

## Purpose

Meal Scan should become **Fuel OS**: Mabuo's nutrition discipline and body recomposition command page.

The page should not feel like a standalone meal scanner. It should help Paolo see whether he is fueling the rebuild across the full day, make protein impossible to ignore, and turn each logged meal into practical next-best guidance.

## Product Identity

Fuel OS is a recomp guidance system, not a calorie tracker.

The page should feel:

- accountable
- direct
- no-shame
- futuristic
- athlete-focused
- useful every day

The core promise is:

`Fuel the rebuild. Complete the day. Make the next meal better.`

## Header Rule

No final Mabuo page should rely on boring text-only headers.

Fuel OS headers should eventually feel like nutrition system surfaces with scan pulses, macro/protein signal visuals, glass status chips, or Aop fuel-operator behavior. MVP can use stable text, but the product direction is visual-first and module-specific.

## Default Page

Fuel OS opens with the **Daily Fuel Dashboard**, not a scan-only screen.

The first viewport should answer:

- How much protein have I hit?
- How many meals have I logged?
- Am I fueling body recomp today?
- What is the next best nutrition move?
- What meal slot still needs discipline?

Photo scanning remains a primary action, but the page identity is daily fuel discipline.

## Daily Fuel Dashboard

The dashboard prioritizes protein.

Primary metric:

- protein progress
- grams consumed
- grams remaining
- next meal protein target

Example:

- `92g / 170g protein`
- `78g left`
- `Next meal target: 45g protein`

Secondary metric:

- Recomp Readiness

Recomp Readiness is a compact score or status derived from available local data:

- protein progress
- meals logged
- training day vs rest day
- macro estimate
- recovery guardrail
- meal consistency

Example:

- `Recomp Readiness: 68%`
- `Good direction. Needs one protein anchor meal.`

The dashboard should feel like:

`Am I eating like the athlete I am rebuilding into?`

## Full-Day Meal Discipline

Fuel OS tracks all meals because building nutrition discipline is a core Mabuo goal.

Default meal slots:

- Breakfast
- Lunch
- Dinner
- Snack
- Post-workout

The app can show snack and post-workout as relevant rather than forcing every slot every day.

Logged meals should show:

- scanned/manual/edited state
- protein estimate
- macro estimate
- time logged
- Fuel XP status

Unlogged meals should show as neutral missing slots, not shame states.

Language should be firm and useful:

- `Lunch not logged yet. Complete the signal.`
- `Protein is thin. Anchor the next meal.`
- `Dinner can close the day.`

Avoid:

- `Bad meal`
- `Failed`
- `Cheated`
- guilt-heavy calorie language

## Quick Actions

Fuel OS should always make the most important action easy.

Primary quick action:

- `Scan Meal`

Secondary / later quick actions:

- `Quick Add`
- `Saved Meal`
- `Frequent Meal`
- `Adjust Target`

For MVP, `Scan Meal` should be prominent and `Quick Add` can be scaffolded or planned.

## Scan Meal Flow

The scan flow should be photo-first and low-friction:

1. User taps `Scan Meal`.
2. User chooses or takes a meal photo.
3. Mabuo enters a focused full-screen `Fuel Analysis` mode.
4. User reviews AI-shaped estimates and guidance.
5. User saves, adjusts, or retakes.
6. Fuel OS updates daily dashboard, meal timeline, Fuel XP, and strategy.

The scan action should feel like an athlete command workflow, not a generic image upload form.

## Fuel Analysis Result Sheet

Meal analysis opens as a full-screen glass result sheet.

The result sheet should feel like a short focused mode:

- dark aurora glass background
- scanned meal image or empty image stage before a photo is selected
- clean macro/protein readout
- practical guidance
- clear save/adjust/retake actions

Required content:

- scanned image
- rank or confidence indicator
- protein estimate
- macro estimate
- body recomposition interpretation
- improvement suggestion
- next best meal recommendation
- `Save Fuel Log`
- `Adjust Estimate`
- `Retake`

Example sections:

- `Fuel Analysis`
- `Protein estimate: 42g`
- `Macros: 610 cal · 42P · 58C · 21F`
- `Recomp read: solid protein base, low fiber`
- `Improve: add greens or fruit later`
- `Next best meal: lean protein + vegetables`

The sheet should never punish the user. It should explain what the meal does and what to do next.

## Carousel Lanes

Fuel OS uses a carousel or segmented glass module for its main nutrition views.

The approved lanes are:

- `Today Fuel`
- `Meal Timeline`
- `Fuel Strategy`

### Today Fuel

Shows the current day at a glance:

- protein progress
- Recomp Readiness
- meals logged vs expected
- remaining meal slots
- Fuel XP earned
- next best move

This is the default lane unless another lane needs immediate attention.

### Meal Timeline

Shows the day's meals in order:

- Breakfast
- Lunch
- Dinner
- Snack
- Post-workout

Each row should support:

- logged/unlogged state
- scanned/manual/edited state
- protein estimate
- Fuel XP status
- tap to review or edit

Fuel XP should only be awarded once per meal log.

### Fuel Strategy

Shows coach-style interpretation:

- what is working
- what is missing
- how today's training changes fuel needs
- next best meal suggestion
- protein correction
- body recomp guidance

Example:

- `Training day carbs are useful today.`
- `Protein is behind pace. Build dinner around 45g protein.`
- `Calories are not the issue right now; consistency is.`

Strategy language should be plain, direct, and actionable.

## Aop Behavior

Aop is the Fuel OS operator.

Aop should:

- remain edge-based
- stay as one visible Aop presence
- avoid overpowering the page
- react near the scan or result flow when useful
- reinforce the next best move

Possible states:

- plate check
- fuel scout
- protein reminder
- saved meal celebration
- gentle missing meal reminder

Aop should not sit centered as a mascot card. He is an operator inside the interface.

## Interaction Model

Use full-screen modes for focused nutrition actions.

Full-screen:

- Fuel Analysis result sheet
- future detailed meal editor if it becomes complex

Glass sheets / smaller popups:

- explain Recomp Readiness
- explain protein target
- edit a simple meal estimate
- explain Fuel XP
- show a missing meal reminder

Inline / carousel:

- Today Fuel overview
- Meal Timeline
- Fuel Strategy

Navigation should feel smooth and calm:

- soft dissolve
- glass sheet slide
- no abrupt page push where avoidable

## Data Needs

MVP data should remain local-first.

Required local data:

- meal id
- meal slot
- meal timestamp
- photo reference or empty image stage before a photo is selected
- protein estimate
- calorie estimate
- carb estimate
- fat estimate
- confidence/rank
- AI-shaped guidance text
- next best meal text
- manually edited flag
- Fuel XP awarded flag
- daily nutrition target
- daily protein target
- meal history for the selected day

Derived daily summary:

- total protein
- protein remaining
- estimated macros
- meals logged count
- missing meal slots
- Recomp Readiness
- Fuel XP earned
- next best move

Future data can come from HealthKit, Apple Watch, barcode/manual entry, saved meals, and richer AI analysis.

## MVP Logic Rules

Protein is the highest-priority visible metric.

For MVP:

- calculate protein progress from logged meal estimates
- show Recomp Readiness as a simple local heuristic
- count logged meal slots toward discipline
- award Fuel XP once per saved meal
- do not re-award XP when editing an already saved meal
- missing meals reduce discipline signal but should not use shame language

Simple Recomp Readiness heuristic:

1. Start from protein target progress.
2. Add credit for meals logged.
3. Add credit if training-day fuel looks adequate.
4. Subtract or warn if meal slots are missing late in the day.
5. Keep the label approximate and explainable.

The MVP does not need perfect nutrition accuracy. It needs useful direction and consistent logging behavior.

## Future Good Ideas

Backlog items:

- saved meals
- frequent meals
- grocery ideas
- meal prep suggestions
- barcode scanning
- manual food entry
- Apple Health nutrition context
- HealthKit/Apple Watch recovery context for fueling recommendations
- protein anchor meal templates
- body recomp meal plans
- grocery list from target macros

These are good future lanes, but they should not block Fuel OS V2.

## Visual Design

Fuel OS should keep the Mabuo aurora glass style:

- dark indigo/violet base
- frosted panels
- thin glass borders
- soft cyan/magenta/purple gradients
- clear readable typography
- compact iPhone-native controls
- futuristic but calm nutrition command system

Avoid:

- generic calorie tracker visuals
- bright orange/green fitness-app palette as the main identity
- shame-red missing states
- stock diet-app feeling
- boring text-only final headers

## Acceptance Criteria

Fuel OS V2 is accepted when:

- the page is renamed/reframed from Meal Scan to Fuel OS
- the default view opens with a Daily Fuel Dashboard
- protein is the hero metric
- Recomp Readiness is visible as secondary context
- all relevant meal slots can be represented
- missing meals are visible without shame language
- `Scan Meal` is a prominent quick action
- scan results open in a full-screen glass Fuel Analysis sheet
- Fuel Analysis shows image, confidence/rank, protein, macros, recomp guidance, improvement suggestion, next best meal, save, adjust, and retake actions
- carousel lanes exist for Today Fuel, Meal Timeline, and Fuel Strategy
- meal history and edits preserve one-time Fuel XP behavior
- Aop appears as an edge-based fuel operator
- future nutrition ideas are captured as backlog, not required for MVP
- the page feels like Mabuo's athlete OS, not a generic meal scanner

## Scope Boundaries

This spec does not require real food recognition or production AI accuracy.

This spec does not require barcode scanning.

This spec does not require saved meals or meal prep generation.

This spec does not require Apple Health or HealthKit integration.

This spec does not require perfect macro calculations.

This spec does not require a full nutrition database.

For MVP, AI output can remain protocol-backed and mock/cloud-ready as long as the interface and data model support future real analysis.
