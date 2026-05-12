# Aop Full Companion Animation Library Design

## Purpose

Aop should become Mabuo's living companion and AI presence across the app, not only a static avatar or occasional reaction image. The full companion animation library will turn the existing Aop reference sheets into clean, app-ready sprite strips with smooth timing, stable anchors, and polished transparent cutouts.

This design expands the earlier overlay slicing plan from a small follow-up into a production sprite pipeline and runtime animation model.

## Source Art

Use these existing source sheets as the primary production inputs:

- `mockups/avatar-model/aop-future-animation/aop-edge-companion-operator-v1.png`
- `mockups/avatar-model/aop-future-animation/aop-screen-movement-transport-v1.png`

Keep these existing app-ready poses as the fallback and visual identity anchor:

- `AopIdleFront`
- `AopIdleThreeQuarter`
- `AopFocused`
- `AopAICoach`
- `AopLevelUp`
- `AopPowerUp`
- `AopJog1`
- `AopJog2`
- `AopRun`

The production rule is continuity first: every new frame must preserve Aop's chibi athlete proportions, dark messy hair, blue eyes, teal outerwear, maroon inner shirt, and small expressive companion feeling.

## Animation Library Scope

The full library is organized into three production tiers.

### Tier 1: Companion Loops

These are the first strips to clean, preview, and wire into the app because they make Aop feel alive without requiring complex pathing.

| Animation | Source | Runtime Use |
| --- | --- | --- |
| `PeekInspect` | edge companion operator | Aop peeks from an edge, checks a card, reacts to a new state. |
| `PointDirect` | edge companion operator | Aop points toward a quest, button, meal insight, or coach action. |
| `EdgeWalk` | edge companion operator | Aop takes small steps along screen/card edges. |
| `IdleEdge` | edge companion operator | Aop waits at the UI edge with subtle motion. |
| `Arrive` | screen movement transport | Aop enters an overlay zone. |
| `Exit` | screen movement transport | Aop leaves without visually popping away. |

### Tier 2: Movement Magic

These add personality and UI traversal once anchors and scale are proven.

| Animation | Source | Runtime Use |
| --- | --- | --- |
| `JumpDrop` | screen movement transport | Short drop, landing, hop between UI regions. |
| `Climb` | screen movement transport | Vertical movement along a panel or screen side. |
| `TeleportPhase` | screen movement transport | Magical transport between dashboard regions. |
| `ScreenTraverse` | screen movement transport | Larger movement sequence across screen zones. |

### Tier 3: AI Reactions

These are expressive app moments that can use existing frames plus newly sliced frames.

| Animation | Runtime Use |
| --- | --- |
| `Thinking` | AI coach composing or evaluating context. |
| `Alert` | important recovery, nutrition, or workout warning. |
| `CelebrateAssist` | Aop celebrates a completed user action. |
| `GuideUser` | Aop nudges the user toward the next best action. |
| `ScanUI` | Aop inspects a meal, stat, or dashboard card. |

## Sprite Production Pipeline

Each animation strip should be produced through the same repeatable pipeline:

1. Choose the exact source frames from the sheet.
2. Create a manifest with crop boxes, app asset names, durations, grouping, and anchor metadata.
3. Slice frames into transparent PNGs.
4. Clean each frame for background removal, edge quality, and neighboring-frame contamination.
5. Normalize all frames in a strip to a consistent canvas size.
6. Align frames to a stable anchor.
7. Generate a local preview showing frames, looping animation, and app-scale render sizes.
8. Promote only passing strips into `RebuildMode/Assets.xcassets`.
9. Wire promoted strips into Swift runtime definitions.

Avoid grid-only slicing. The source sheets are visual concept sheets, so every crop should be validated by image preview and adjusted if the frame catches neighboring artwork.

## Quality Bar

A frame is app-ready only when all of these checks pass:

- Transparent PNG output with fully transparent corners.
- No source sheet background, white halo, gray fringe, or rough cutout edge.
- No neighboring-frame carryover.
- Full intended body/pose is visible unless the animation is intentionally peeking from an edge.
- Aop's face, hair silhouette, hoodie shape, and pose remain readable at overlay size.
- Frame-to-frame scale stays consistent.
- Anchor position does not jitter.
- Loop timing feels smooth at real app speed.
- One-shot animations have clean first and last frames so they can enter and exit gracefully.

If a frame fails quality, keep it in mockups and do not wire it into the app yet.

## Asset Organization

Use one asset set per animation strip:

- `AopOverlayPeekInspectStrip`
- `AopOverlayPointDirectStrip`
- `AopOverlayEdgeWalkStrip`
- `AopOverlayIdleEdgeStrip`
- `AopOverlayArriveStrip`
- `AopOverlayExitStrip`
- `AopOverlayJumpDropStrip`
- `AopOverlayClimbStrip`
- `AopOverlayTeleportPhaseStrip`
- `AopOverlayScreenTraverseStrip`

Use stable frame names:

- `AopOverlayPeekInspect01`
- `AopOverlayPeekInspect02`
- `AopOverlayPointDirect01`
- `AopOverlayEdgeWalk01`

Keep production manifests and previews under:

- `mockups/avatar-model/aop-overlay-animation-library/`

Recommended files:

- `aop-overlay-animation-library-manifest.json`
- `previews/aop-overlay-animation-library-preview.html`
- `strips/<animation-name>/*.png`

## Runtime Model

Add a dedicated overlay animation layer instead of stretching `AvatarPose` too far.

Suggested types:

- `AopOverlayAnimation`
- `AopOverlayAnimationDefinition`
- `AopOverlayPlaybackMode`
- `AopOverlayAnchor`

Each animation definition should include:

- `id`
- display label
- ordered frame names
- per-frame or default duration
- playback mode: loop, one shot, ping-pong, hold last
- anchor
- preferred edge or movement role
- minimum quality tier

`AvatarPose` can remain the broader avatar/chamber pose model. `AopOverlayAnimation` becomes the finer companion behavior model for cross-app AI movement.

## App Behavior

The overlay chooses animation by context:

| Context | Preferred Animation |
| --- | --- |
| Today idle | `IdleEdge` or existing idle fallback |
| Quest available | `PeekInspect` |
| User needs direction | `PointDirect` |
| Training active | `EdgeWalk` or existing strength pose |
| Meal scan | `ScanUI` or existing meal check-in fallback |
| AI coach thinking | `Thinking` or existing `AopAICoach` fallback |
| Reward | `CelebrateAssist` or existing `AopLevelUp`/`AopPowerUp` fallback |
| Moving between regions | `Arrive`, `Exit`, `JumpDrop`, or `TeleportPhase` |

The first app integration should wire Tier 1 only. Tier 2 and Tier 3 assets can exist in the library before they are active in the app, but runtime state should not depend on unverified strips.

## Error Handling And Fallbacks

If an animation has missing frames, the app should fall back to an existing safe Aop pose rather than rendering an empty image.

Fallback order:

1. Requested `AopOverlayAnimation`
2. Equivalent existing `AvatarPose`
3. `AopIdleFront`

If animation is disabled for accessibility or energy reasons, render the first stable frame for that animation.

## Testing And Verification

Asset verification:

- Check every generated PNG for alpha transparency.
- Render each strip as a loop in preview HTML.
- Preview at large source size, app overlay size, and tiny dashboard size.
- Confirm no frame changes canvas size within a strip.

App verification:

- Unit test animation definitions for non-empty frame lists and valid durations.
- Unit test fallback behavior for missing or disabled animations.
- Build the app after adding asset names.
- Run an iPhone simulator smoke check for overlay placement and animation readability.

## Implementation Order

1. Create `mockups/avatar-model/aop-overlay-animation-library/`.
2. Build the manifest shape for both source sheets.
3. Slice and clean Tier 1 strips.
4. Generate a preview page for Tier 1 with frame-by-frame and looping views.
5. Promote Tier 1 frames into `Assets.xcassets`.
6. Add `AopOverlayAnimation` runtime definitions.
7. Wire Tier 1 into the overlay with existing pose fallbacks.
8. Repeat the same pipeline for Tier 2.
9. Repeat the same pipeline for Tier 3.

## Acceptance Criteria

The full companion animation library is accepted when:

- Both requested source sheets are represented in the production library.
- Tier 1 strips are clean transparent PNGs with smooth preview loops.
- Each strip has manifest metadata, frame timing, and anchor data.
- App assets use stable names and do not replace existing Aop assets.
- The overlay can choose a companion animation by context.
- The app falls back safely when an animation is missing or disabled.
- Visual QA confirms no rough edges, background halos, scale popping, or anchor jitter at app size.
