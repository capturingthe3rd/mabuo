# Aop Overlay Sprite Slicing Next Plan - 2026-05-07

## Scope

This is a lightweight follow-up plan for slicing Aop overlay sprites after the Aurora Today overlay integration lands. The current SwiftUI overlay should keep using app-ready poses first; future movement strips can be sliced once the overlay behavior, scale, and anchor points feel stable in the app.

## Current App-Ready Poses

Use these existing catalog assets now:

| Overlay need | Current poses |
| --- | --- |
| idle/listening | `AopIdleFront`, `AopIdleThreeQuarter` |
| celebrate/power-up | `AopLevelUp`, `AopPowerUp` |
| training/run | `AopJog1`, `AopJog2`, `AopRun`, `AopStrengthTraining` |
| nutrition scan/check | `AopMealCheckin` |
| recovery/rest | `AopRecoveryTired`, `AopSleepRest` |
| focused/coach support | `AopFocused`, `AopAICoach` |

These are already represented by the current `AvatarPose` model and are enough for the first Aurora Today integration.

## Future Sprite Strips Needed

Reference sheets live in `mockups/avatar-model/aop-future-animation/`.

| Future strip | Primary source sheet | Notes |
| --- | --- | --- |
| edge walk | `aop-edge-companion-operator-v1.png` | Small steps along card/screen edges. |
| climb/ladder | `aop-screen-movement-transport-v1.png` | Vertical movement for entering/leaving overlay zones. |
| jump/drop | `aop-screen-movement-transport-v1.png` | Short arcs, drops, and landing poses. |
| teleport/phase | `aop-screen-movement-transport-v1.png` | Optional transition between dashboard regions. |
| peek/inspect | `aop-edge-companion-operator-v1.png` | Heads-up, checking, curiosity, and scan moments. |
| point/direct | `aop-edge-companion-operator-v1.png` | Guidance toward rings, tasks, buttons, or insights. |

## Proposed Naming Convention

Use one stable set name per action strip:

- Asset set folder: `AopOverlay<Action>Strip`
- Frame asset name: `AopOverlay<Action><FrameNumber>`
- Manifest key: `aop_overlay_<action>_<frame_number>`
- Preview label: `Aop Overlay - <Action> <FrameNumber>`

Examples:

- `AopOverlayEdgeWalkStrip/AopOverlayEdgeWalk01`
- `AopOverlayClimbStrip/AopOverlayClimb03`
- `AopOverlayTeleportStrip/AopOverlayTeleport02`

Keep action names short and product-facing: `EdgeWalk`, `Climb`, `JumpDrop`, `Teleport`, `PeekInspect`, `PointDirect`.

## Proposed Manifest Shape

Use a slicing manifest that records crop bounds, grouping, app asset names, and per-frame timing. Keep frame durations explicit so the app can later support uneven timing without changing asset names.

```json
{
  "set": "AopOverlayEdgeWalkStrip",
  "source": "mockups/avatar-model/aop-future-animation/aop-edge-companion-operator-v1.png",
  "defaultFrameDuration": 0.16,
  "anchor": {
    "x": 0.5,
    "y": 0.92,
    "meaning": "bottom-center safe foot/contact point"
  },
  "frames": [
    {
      "key": "aop_overlay_edge_walk_01",
      "assetName": "AopOverlayEdgeWalk01",
      "label": "Aop Overlay - Edge Walk 01",
      "box": [0, 0, 0, 0],
      "group": "overlay_movement",
      "duration": 0.16,
      "includeSmall": true
    }
  ]
}
```

For deterministic slicing, each `box` should use `[left, top, right, bottom]` source-pixel coordinates. `duration` may be omitted only when the strip uses `defaultFrameDuration`.

## Recommended Order

1. Slice `peek/inspect` first. It is the safest visual upgrade because it can reuse mostly stationary overlay behavior.
2. Slice `point/direct` next. It adds guidance moments without requiring pathing or collision behavior.
3. Slice `edge walk`. Validate tiny-size readability and bottom-center anchoring before using it in motion.
4. Slice `jump/drop`. Tune landing frames after edge-walk scale and anchor are accepted.
5. Slice `climb/ladder`. Use after vertical overlay movement rules are clearer.
6. Slice `teleport/phase` last. It is expressive, but least necessary for the first practical overlay.

## Risks And Quality Bar

- Transparent PNG output only; corners should stay fully transparent with no sheet background contamination.
- Keep scale consistent across every frame in a strip and across related strips.
- Use a safe anchor point, preferably bottom-center near the feet/contact point, so the overlay does not jitter.
- Verify every frame at tiny dashboard size; face, pose, and direction should remain readable.
- Avoid neighboring-frame carryover. If a crop catches adjacent art, re-slice by connected component or tighter bounds.
- Preserve Aop's silhouette, color palette, and expressive companion feel instead of over-polishing into a different character.
