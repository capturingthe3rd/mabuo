# Base Aop Model Package

This folder contains a clean Base Aop sprite/model package derived from the existing approved Aop assets in the repo. It is intended as a stable source handoff for future gear, outfit, animation, and layer cleanup work.

## Outputs

- `base-aop-front.png` - transparent front-facing Base Aop seed.
- `base-aop-three-quarter.png` - transparent three-quarter Base Aop seed.
- `base-aop-reference-sheet.png` - clean package sheet with the two normalized seeds and source turnaround context.
- `base-aop-preview.html` - local preview that uses only relative image paths and works from `file://`.

## Source Assets Used

- `../aop-action-library/aop-idle_front.png`
- `../aop-action-library/aop-idle_three_quarter.png`
- `../aop-action-library/aop-base-turnaround-sheet.png`
- Reviewed for identity context: `../aop-action-library/aop-full-action-library-sheet.png`
- Reviewed for 360 context: `../aop-aurora-operator/aop-clean-360-turnaround-v1.png`

## Visual Decisions

- Preserved Aop's core identity: small chibi app companion proportions, dark messy hair, blue eyes, teal outerwear, burgundy inner shirt, compact boots, and friendly determined expression.
- Kept the front and three-quarter frames as the clean Base Aop seeds because they are already full-body transparent cutouts with no neighbor carryover.
- Did not infer or manufacture new side/back views from the front pose. The existing turnaround sheet is included as reference context, but the named Base Aop outputs stay limited to the strongest clean source frames.
- Treated the teal outerwear as part of the current base identity shell for this pass. A later production rig can split body, coat, hair, face, hands, legs, shoes, and accessories into separate layer masks.

## Quality Notes

- The two named sprite seeds have transparent corners.
- Both sprite seeds are full-body readable at small app-companion scale.
- No adjacent-frame contamination was introduced because the seeds were copied from standalone approved PNGs, not re-sliced from a crowded sheet.
- `base-aop-reference-sheet.png` uses a clean background for direction review rather than transparency.

## Recommended Next Sprite Steps

1. Create a true layer-ready Base Aop PSD/PNG stack: body silhouette, hair, face, coat shell, inner shirt, pants, boots, and shadow separated.
2. Redraw neutral side and back base views from the approved turnaround, keeping proportions consistent without forcing a fake 360.
3. Produce transparent normalized canvases for front, three-quarter, side, and back at a shared size and foot baseline.
4. Build future gear/outfit tests as separate transparent overlays before merging them into action sprites.
