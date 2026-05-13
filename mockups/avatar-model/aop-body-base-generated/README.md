# Aop BASE MODEL

This folder stores the approved Aop **BASE MODEL**.

When Paolo or Codex says `BASE MODEL`, it means this specific bald 360 body reference:
`mockups/avatar-model/aop-body-base-generated/aop-base-body-360-master-v1.png`.

This is the canonical source of truth for future Aop character sprites. Older hoodie/chibi/action sheets can be used as style references, but they are not the base model.

## Files

- `aop-base-body-360-master-v1.png` - official approved Aop BASE MODEL turnaround sheet.

## Production Rule

Future Aop body models, hairstyles, clothes, gear, and animation sprites must preserve the master sheet's sizing, proportions, baseline, and skin tone:

- Use a consistent `256 x 256 px` frame per character view.
- Keep character height around `190-210 px` inside each frame.
- Keep feet on the same baseline across every view and animation frame.
- Avoid scale drift between angles, poses, and sheets.
- Do not warp front-facing art into side/back views.
- Keep full body visible with no cropped limbs.
- Use clean padding and no overlapping neighboring frames.
- Match the master body proportions before designing hair, outfits, gear, or animations.
- Match the master skin tone: warm peach/tan chibi sprite skin with soft highlights and warm brown/orange outline shading. Avoid drifting into pale pink, gray, saturated orange, or dark bronze unless intentionally creating a separate skin-tone option.

This master sheet is the body base reference, not a final app-sliced asset yet.

## Skin Tone Notes

Use this visual description when prompting or reviewing future generated Aop body assets:

- warm light tan / peach skin
- golden peach highlights
- soft orange-brown shadow pixels
- dark warm brown sprite outline
- subtle blush warmth on face and joints
- not pink, not desaturated beige, not overly orange

Approximate palette guidance for future manual cleanup:

- highlight: `#F8C58D`
- midtone: `#E6A66E`
- soft shadow: `#C97B45`
- outline/shadow accent: `#6B3A22`

These hex values are approximate art-direction anchors, not strict sampled production colors.

## Replication Prompt

Use this prompt when generating or regenerating the body base:

```text
Create a refined pixel-art / chibi mobile app companion avatar base body 360 turnaround sheet.

Character:
- neutral bald base character
- compact athletic chibi proportions
- warm light tan / peach skin tone with golden peach highlights, soft orange-brown shadows, and dark warm brown sprite outlines
- simple friendly face
- plain dark gray boxer-brief shorts/underwear
- completely non-sexual
- no nudity details, no anatomy detail
- no hair, no outfit, no accessories
- production base mannequin for future hairstyles, clothes, gear, and animation sprites

Critical uniformity:
- all 8 views must be the same character with no design drift
- exact same scale and proportions in every view
- each view fits inside a 256 x 256 px frame
- character height about 200 px in every frame
- feet on the exact same baseline in every frame
- consistent head size, torso, arms, legs, and feet across all angles
- clean evenly spaced 8-frame turnaround sheet in one row
- no frame larger or smaller than the others
- no cropped limbs, no overlapping frames, no text labels, no props
- transparent padding around each figure

Views in order:
1. front
2. front three-quarter right
3. right side
4. back three-quarter right
5. back
6. back three-quarter left
7. left side
8. front three-quarter left

Style:
- clean pixel-art inspired sprite reference with soft modern polish
- readable at small iPhone UI sizes
- full body visible
- neutral standing pose
- arms slightly away from body for outfit layering
- clean edges suitable for later slicing into transparent PNG sprites
- plain transparent or flat neutral background
```
