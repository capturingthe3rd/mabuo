# Final Overlay Layer Notes After Approval

Only produce final overlays after a composited V2 review sheet is approved. The generation target is visual approval first; production overlays come second.

## Extraction Approach

- Use the approved Aop body base as the registration authority.
- Redraw or extract hair only; do not copy skin, face, shorts, limbs, shadows, labels, or background.
- Keep each final frame exactly `256 x 256 px` with transparent background.
- Preserve the approved view order for 5-view sets: `front`, `front_three_quarter_right`, `right_side`, `back`, `front_three_quarter_left`.
- Keep body alignment fixed during preview checks. The face, ears, shoulders, shorts, legs, and feet must not jump by even one pixel.

## Layer Split

Preferred production split:

1. `back` layer: hair mass that sits behind the head, neck, or shoulders.
2. approved base body: unchanged.
3. `front` layer: bangs, fringe, sideburns, loose tufts, top hair, and visible front-facing hair details.

Use `combined` only for mockup previews or very simple short hairstyles that do not pass behind the head, neck, or shoulders.

## Naming

Use lowercase kebab case for style IDs and snake case for views.

```text
aop-hair-{style_id}-{view}-{layer}-v{version}.png
```

Examples:

```text
aop-hair-athletic-tapered-fade-v2-front-front-v1.png
aop-hair-athletic-tapered-fade-v2-back-back-v1.png
aop-hair-signature-messy-aop-v2-front_three_quarter_right-front-v1.png
```

## Required Checks

- [ ] Canvas is exactly `256 x 256 px` per frame.
- [ ] Background is transparent alpha.
- [ ] No body, skin, face, or shorts pixels are baked into hair overlays.
- [ ] Hair aligns to scalp, temples, ears, crown, and nape in each view.
- [ ] Preview composite shows no baseline, scale, or registration drift.
- [ ] Small mobile-size preview remains readable.
- [ ] For fades, side and back taper logic survives the overlay extraction.
