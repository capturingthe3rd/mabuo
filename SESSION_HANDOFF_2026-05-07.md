# Session Handoff - 2026-05-07

## Current North Star

Rebuild Mode is Paolo's native iOS AI athlete OS: serious enough to guide training, nutrition, recovery, posture, breathing, and habit execution, but playful enough to make the comeback feel alive every day.

Core product line:

**Make invisible compounding visible.**

Latest visual line:

**Rebuild Mode is an AI athlete OS with a living operator.**

## Locked Product Direction

- Personal-first app for Paolo, not generic fitness SaaS.
- Native Apple ecosystem first: SwiftUI, iOS, later HealthKit and Apple Watch.
- Focus pillars: gym strength training, hybrid athlete conditioning, body recomposition, nutrition guidance, habits, posture/breathing, recovery.
- AI coach should be direct, athlete-aware, safety-conscious, and not condescending.
- Game loop exists to keep Paolo engaged in real life: real work improves Aop, rank, streaks, and unlocks.

## Current App Code State

Project:

`/Users/paologonzales/Documents/Computer Files/Codex/2026-05-04/i-want-to-make-something-fun/RebuildMode.xcodeproj`

Implemented:

- SwiftUI app shell with Today, Coach, Meal, Avatar, Progress tabs.
- SwiftData model boundary for profile, quests, workouts, meals.
- Reward engine for XP, ranks, streaks, avatar progression.
- Photo-first meal scan placeholder.
- Workout/coach placeholder.
- Coach AI skeleton with `CoachBrief`, `CoachAI`, `CoachPromptBuilder`, and deterministic local `ClaudeCoachAI`.
- Paolo-specific coach prompt: December 31, 2026 body comp goal, 1-2 hr/day training, injury guardrails, posture/breathing/APT/hunchback/sciatica-aware constraints.

Recent verification passed:

- Swift parser check for app and tests.
- Generic iOS simulator build.
- Full test suite on booted iPhone 17 Pro simulator.

## Aop Direction

Aop is the approved companion model name.

Current character identity:

- tiny/chibi athlete companion
- dark messy hair, blue eyes, teal hoodie/coat, maroon inner shirt
- pet-like Codex `/pet` energy
- expressive, readable, motivational

Do not go back to the rejected warped 360 attempts. Use the approved Aop direction and latest generated sheets as references.

## Latest UI Direction

Paolo approved the Aura AI-style reference as the general UX/UI feeling, not exact color.

Target:

- futuristic aurora glass dashboard
- dark premium background is okay if it feels luminous and polished
- frosted glass panels, soft glow, blur, spacious command-center feel
- useful app dashboard, not a landing page
- avoid generic AI chat app and generic fitness tracker vibes

## Aop As Living Operator

Aop should not live in the middle of the screen as a mascot card.

Desired feel:

- Desktop Ash on an iPhone screen
- small Aop around the edges/corners
- walks around the perimeter
- climbs panel edges
- peeks out from behind modules
- jumps/drops/teleports between screen sides
- gives short bubbles with suggestions/reminders
- reacts to workouts, meals, habits, streaks, recovery, and coach moments
- carefully avoids covering primary UI

Reference checked:

`/Users/paologonzales/Projects/Desktop_Ash`

Useful behavior pattern:

- persistent overlay
- state pushes with time-to-live
- idle/wander/sleep/reaction states
- small scale around 0.75x
- brief speech bubble stack

## Latest Sprite References Preserved

Saved in project:

`/Users/paologonzales/Documents/Computer Files/Codex/2026-05-04/i-want-to-make-something-fun/mockups/avatar-model/aop-future-animation/`

Files:

- `aop-360-model-v1.png`
- `aop-animation-pack-a-e-v1.png`
- `aop-animation-pack-a-e-expanded-v1.png`
- `aop-edge-companion-operator-v1.png`
- `aop-screen-movement-transport-v1.png`

These are reference sheets. Next step is to slice/clean them into transparent animation strips with manifests.

## Current Preview Context

Browser preview server was active at:

`http://localhost:51317`

Latest Superpowers preview session:

`.superpowers/brainstorm/74569-1778131204/`

Recent preview files included:

- `rebuild-mode-futuristic-dashboard-v1.html`
- `rebuild-mode-aop-ash-like-overlay.html`
- `rebuild-mode-future-cockpit-v2.html`
- `rebuild-mode-aura-inspired-v3.html`
- `rebuild-mode-aurora-aop-v4.html`
- `rebuild-mode-aurora-aop-edge-v5.html`

The newest accepted direction is `rebuild-mode-aurora-aop-edge-v5.html`.

## Next Best Step

1. Write a concise design spec for the Aurora home dashboard and Aop overlay behavior.
2. Implement Today as a glassy command dashboard in SwiftUI.
3. Build `AopOverlay` with safe zones, edge anchors, event reactions, and short bubbles.
4. Connect existing reward events to Aop states.
5. Slice the new Aop sheets into app-ready transparent animation strips.
6. Re-run parser, simulator build, and tests.

## Obsidian Vault

Project vault folder:

`/Users/paologonzales/Projects/obsidian-ct3/CT3/Brain/10-Projects/fitness-journey-game/`

Key files:

- `Fitness Journey Game.md`
- `Rebuild Mode - Product Spec.md`
- `Rebuild Mode - First SwiftUI Prototype Plan.md`
- `Rebuild Mode - Build Log.md`
- `Rebuild Mode - Claude Code Handoff.md`

Keep saving major direction and build decisions there.
