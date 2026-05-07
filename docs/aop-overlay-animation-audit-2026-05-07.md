# Aop Overlay Animation Audit - 2026-05-07

## App-Ready Now

| Overlay Need | Existing Asset/Pose | Use Now? |
| --- | --- | --- |
| idle/listening | AopIdleFront, AopIdleThreeQuarter | yes |
| celebrate/power-up | AopLevelUp, AopPowerUp | yes |
| training/run | AopJog1, AopJog2, AopRun, AopStrengthTraining | yes |
| nutrition scan/check | AopMealCheckin | yes |
| recovery/rest | AopRecoveryTired, AopSleepRest | yes |

Additional app-ready support exists for focused/coach moments through AopFocused and AopAICoach. These can support listening, inspecting, or prompt/bubble states without requiring new sprite slicing.

## Reference-Only For Later Slicing

| Overlay Need | Reference Sheet |
| --- | --- |
| edge walk | mockups/avatar-model/aop-future-animation/aop-edge-companion-operator-v1.png |
| climb/ladder | mockups/avatar-model/aop-future-animation/aop-screen-movement-transport-v1.png |
| jump/drop | mockups/avatar-model/aop-future-animation/aop-screen-movement-transport-v1.png |
| teleport/phase | mockups/avatar-model/aop-future-animation/aop-screen-movement-transport-v1.png |
| peek/inspect | mockups/avatar-model/aop-future-animation/aop-edge-companion-operator-v1.png |
| point/direct | mockups/avatar-model/aop-future-animation/aop-edge-companion-operator-v1.png |

## Recommendation

For the first SwiftUI overlay, use existing app-ready poses only. Do not block the dashboard work on slicing new sprites. After the overlay behavior feels right, create a separate sprite-slicing task for edge walk, climb, jump, teleport, peek, and point strips.
