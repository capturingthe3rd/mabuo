# Aop Sprite Concepts — for Codex / Image AI

Three new pose concepts ready for art generation. Use these prompts when generating PNGs to drop into `RebuildMode/Assets.xcassets/`.

## Style anchor (always reference these existing assets)

When prompting, anchor to the existing chibi style by referencing:
- `AopIdleFront` — base proportions, hoodie + shirt color reference
- `AopStrengthTraining` — focused-action posing
- `AopLevelUp` / `AopPowerUp` — celebration energy
- `AopAICoach` — calm presence

Aop's locked visual identity (per `Rebuild Mode - Claude Code Handoff.md`):
- Chibi athlete proportions
- Dark messy hair
- Blue eyes
- Teal hoodie / coat
- Maroon inner shirt
- Pet-like companion energy, similar in spirit to Codex `/pet`

---

## Pose 1 · AopCoding

**Purpose:** new pose for the Craft stat (the dev/AI-builder dimension we just shipped). Triggered when completing dev quests or tracking GitHub activity.

**Prompt for Codex:**

> Chibi athlete avatar Aop sitting cross-legged on floor with laptop on lap, hunched forward in focused concentration, dark messy spiky hair, blue eyes squinted slightly toward screen, teal hoodie with maroon inner shirt collar visible, screen glow lighting his face cyan, small coffee mug beside him, transparent background, same chibi proportions and art style as the existing AopStrengthTraining and AopAICoach assets.

**Suggested code wiring after PNG exists:**

```swift
// In Models/AvatarAsset.swift, AvatarPose enum:
case coding = "Coding"

// In animationFrameNames switch:
case .coding:
    ["AopCoding", "AopFocused", "AopCoding"]

// In frameDuration switch:
case .coding: 0.85
```

Generate frames if you want a 2-3 frame breathe-cycle, otherwise single frame is fine for v1.

---

## Pose 2 · AopCommitting

**Purpose:** triggered when Aop reacts to a successful commit/push. Surprise-joy energy. Could play as a brief one-shot animation when GitHub activity is detected.

**Prompt for Codex:**

> Chibi athlete avatar Aop standing with arms thrown upward in surprised triumph after just hitting a key, eyes wide open with sparkling whites in pupils, mouth open in happy gasp, dark messy hair flying slightly, teal hoodie with maroon inner shirt visible, hands open and fingers spread, small yellow excitement-burst lines radiating around body, optional speech bubble saying "PUSHED!", transparent background, same chibi style as existing AopLevelUp and AopPowerUp assets.

**Suggested code wiring:**

```swift
case committing = "Committing"

case .committing:
    ["AopCommitting", "AopCommittingHold", "AopCommitting"]
    // Or single frame: ["AopCommitting"]

case .committing: 0.45
```

---

## Pose 3 · AopShipping

**Purpose:** triggered when Aop reacts to a release/tag/deploy. Bigger celebration than committing — this is "we shipped a version" energy.

**Prompt for Codex:**

> Chibi athlete avatar Aop in confident V-victory pose with both arms raised triumphantly above head, eyes shut in pure joy as upward crescents, huge happy smile, dark messy hair, teal hoodie with maroon inner shirt collar visible, small brown package box at feet labeled "v1.0", optional small red rocket overhead with yellow flame, confetti pieces in cyan/yellow/pink scattered in air around him, transparent background, same chibi style as existing AopLevelUp asset.

**Suggested code wiring:**

```swift
case shipping = "Shipping"

case .shipping:
    ["AopShipping", "AopLevelUp", "AopShipping"]

case .shipping: 0.5
```

---

## How to drop the PNGs into the project

1. Generate PNG (or PNG sequence for animation) at the same resolution as existing Aop assets
2. In Xcode, select `Assets.xcassets` → right-click → `New Image Set`
3. Name it exactly as referenced above (e.g., `AopCoding`)
4. Drag PNGs into the 1x/2x/3x slots (or just 1x for vector-style art)
5. Add the new `AvatarPose` case + animation entries (code stubs above)
6. Build & run — new pose should be available wherever `pose: .coding` is passed to `AvatarSpriteView`

## How to test the new pose

After adding, modify `AvatarSpriteView` preview at the bottom of the file to test:

```swift
#Preview {
    AvatarSpriteView(form: .training, rank: "C", progress: 32, pose: .coding)
        .padding()
}
```

Or wire into `TodayView` so completing the Craft daily quest shows AopCoding.

---

## Reference: existing Aop pose inventory

| Pose | Frame count | Use case |
|---|---|---|
| `idle` | 3 | Default standing |
| `run` | 4 | Cardio / Engine |
| `strengthTraining` | 3 | Strength workouts |
| `mealCheckin` | 1 | Meal scan reaction |
| `coach` | 2 | AI coach moment |
| `recoveryTired` | 1 | Recovery tab |
| `sleepRest` | 1 | Sleep tracking |
| `celebrate` (LevelUp) | 3 | Rank up |
| `powerUp` | 3 | Power moment |

New additions would extend this to 12 poses.

---

*Generated 2026-05-05 from Rebuild Mode brainstorm session. Sketches available in CT3 vault: `Brain/10-Projects/fitness-journey-game/notes/2026-05-05-aop-sprite-concepts-for-codex.md` (cross-link only — primary file is here in the workspace).*
