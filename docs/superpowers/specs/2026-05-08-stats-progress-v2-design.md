# Mabuo Stats / Progress V2 Design

## Purpose

Stats should become Mabuo's performance truth board: a visual proof-of-work page that shows whether Paolo is stacking the behaviors that rebuild him.

The page should feel like a performance analytics board first. When the user taps into a section, it becomes an accountability report card that explains what happened, why it matters, and what to correct next.

## Product Identity

The page identity is **Comeback Signal** / **Performance Board**, not a generic analytics dashboard.

The first screen should emphasize behavioral proof over raw numbers:

- days stacked
- best behavior of the week
- immediate correction
- rebuild score as supporting context

The emotional tone is honest and motivating. The page celebrates proof while clearly calling out the bottleneck.

## Header Rule

No final Mabuo page should rely on boring text-only headers.

Stats headers should become system surfaces with motion, signal visuals, proof grids, tiny charts, or other module-specific visual feedback. MVP can use stable text, but the product direction is visual-first.

## Main Hero

The hero is the **Comeback Signal**.

It should show a stacked-days proof grid for the last 7 days.

Each day uses separate colored layers for completed behavior lanes:

- Training / Strength
- Fuel
- Recovery
- Discipline
- Engine

The grid should make strong days visibly stack higher. Missed or incomplete days should be quiet, not shame-colored.

Hero copy should always include both:

- **Best Signal:** the strongest behavior from the week.
- **Next Correction:** the most important bottleneck to fix immediately.

Example:

- `You stacked 4 strong days this week.`
- `Best signal: Strength showed up 3x.`
- `Next correction: Fuel consistency is the bottleneck.`

## Supporting Metrics

The Rebuild Score is supporting context, not the headline.

Recommended supporting cards:

- `18% rebuilt`
- `Rank D`
- `4-day streak`
- `Comeback Mode`

The score should feel like a summary of compounding behavior, not a judgment.

## MVP Score Rules

The MVP Rebuild Score can remain deterministic and local-first.

Inputs:

- Strength XP
- Engine XP
- Fuel XP
- Recovery XP
- Discipline XP
- Current streak
- Completed daily quests
- Completed workouts
- Logged meals

Initial MVP formula:

- Start with the persisted `bodyRebuiltPercent`.
- Clamp to `0...100`.
- Use rank and form as supporting labels from the existing profile.
- Do not overstate precision. Treat the score as a game/progress signal.

Future formula direction:

- Training completion contributes to Strength and Engine.
- Meal completion and protein progress contribute to Fuel.
- Recovery check-ins, sleep, HRV, and breath/posture work contribute to Recovery.
- Quest completion and streaks contribute to Discipline.
- Apple Health and Apple Watch data can improve confidence later.

## MVP Best Signal Rules

The Best Signal is the strongest positive behavior from the selected period.

For MVP, choose in this priority order:

1. Highest completed lane count over the last 7 days.
2. If tied, prefer the lane most central to the current phase.
3. If no strong lane exists, celebrate showing up at all with a truthful statement.

Examples:

- `Strength showed up 3x this week.`
- `Fuel was logged 5 times this week.`
- `Recovery protected your streak.`
- `You still created proof this week.`

## MVP Correction Rules

The Next Correction is the most important behavior bottleneck from the selected period.

For MVP, choose in this priority order:

1. Any critical recovery guardrail.
2. Lowest core lane completion count.
3. Fuel/protein inconsistency if nutrition logs are missing.
4. Training inconsistency if planned sessions were missed.
5. Discipline inconsistency if daily proof items are incomplete.

Examples:

- `Fuel consistency is the bottleneck.`
- `Recovery needs protection before intensity goes up.`
- `Training missed twice. Rebuild the floor.`
- `Discipline is thin. Complete the smallest proof today.`

Correction language should be direct but never shamey.

## Performance Board

Below the hero, show a compact analytics board.

Core components:

- Rebuild Score
- streak/momentum
- performance balance bars
- strongest lane
- weakest lane

The board should be scan-friendly and avoid dense SaaS-style charts.

## Drilldown Report Cards

The main report cards are:

- Training Report
- Fuel Report
- Recovery Report
- Discipline Report
- Overall Comeback Report

Each report card can open a deeper full-screen page later.

For MVP, tapping can open a glass sheet or simple drilldown view.

Each report should explain:

- what improved
- what was inconsistent
- why Mabuo chose the signal
- what to correct next
- what action to take today

## Popup / Glass Sheet Details

Small explanations should use glass sheets instead of full navigation.

Use glass sheets for:

- Best Signal explanation
- Next Correction explanation
- Rebuild Score formula
- Streak rules
- Performance Balance lane explanation
- Individual day proof details

## Full-Screen Report Pages

Full-screen pages are reserved for deeper modes:

- Training Report: workout history, volume trends, PRs, adherence, suggested correction.
- Fuel Report: protein consistency, meal completion, macro trends, missed meal slots.
- Recovery Report: sleep, readiness, HR, HRV, soreness, recovery guardrails.
- Discipline Report: streaks, habit completion, missed proofs, consistency.
- Overall Comeback Report: summary across all lanes and next weekly focus.

These can be scaffolded after the main Stats page works.

## Aop Connection

Stats is the truth board, so Aop should not overpower it.

Aop can react to:

- best signal
- next correction
- weekly summary
- unlocked progression

But the page should remain data-forward and honest.

## Future Data Lanes

Future HealthKit / Apple Watch metrics:

- sleep
- heart rate
- HRV/readiness
- steps
- training load
- active energy
- resting heart rate trends

Future app metrics:

- workout adherence
- exercise volume trends
- protein target adherence
- meal completion
- recovery check-ins
- posture/breathing resets
- Aop unlock progress

## Acceptance Criteria

The Stats V2 implementation is accepted when:

- the hero leads with a stacked-days proof grid
- each day can show separate behavior layers
- the hero always shows both Best Signal and Next Correction
- Rebuild Score is visible but secondary
- Performance Balance shows lane health
- report cards exist for Training, Fuel, Recovery, Discipline, and Overall Comeback
- small explanations use glass sheets
- deeper report pages can be scaffolded without rebuilding the main page
- language is direct, useful, and non-shamey
- the page visually feels like Mabuo, not a generic analytics dashboard

## Scope Boundaries

This spec does not require real HealthKit data.

This spec does not require advanced score math.

This spec does not require full historical analytics beyond the local data available in the MVP.

This spec does not require all report pages to be fully implemented immediately.
