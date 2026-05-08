# Aop Hairstyle Sprite Overlay Production Rules

These rules define how to produce hairstyle overlay sprites for Aop based on the approved neutral body master.

## Approved Body Reference

Use `mockups/avatar-model/aop-body-base-generated/aop-base-body-360-master-v1.png` as the visual authority for Aop's head shape, face placement, skin tone, body scale, foot baseline, and turnaround proportions.

Inspected master file metadata:

- File: `aop-base-body-360-master-v1.png`
- Pixel dimensions: `2172 x 724 px`
- Format: `PNG`
- Color data: `8-bit/color RGB`
- Interlace: `non-interlaced`
- DPI: `72 x 72`

The master sheet is the approved proportion and style reference, not the final hairstyle export format. Hairstyle deliverables must be normalized into transparent per-view overlay frames.

## Canvas And Export Requirements

Every exported hairstyle overlay frame must use:

- Canvas: `256 x 256 px`
- Background: transparent
- Export format: PNG with alpha
- Frame origin: top-left at `0,0`
- Body alignment: match the approved body frame position exactly
- Character target height reference: body remains about `190-210 px` tall inside the 256 px frame
- Padding: keep the full hairstyle visible with no cropped tips, bangs, ponytails, buns, or flyaways
- Scale: do not resize the body or face to make a hairstyle fit

Single-frame overlays must still be authored on the same `256 x 256 px` frame. Sheet exports may be provided for review, but final slicable assets must preserve one `256 x 256 px` cell per view.

## Turnaround Coverage

Minimum production set is 5 views:

1. `front`
2. `front_three_quarter_right`
3. `right_side`
4. `back`
5. `left_side`

The preferred future-ready set is 8 directions, matching the approved body master order:

1. `front`
2. `front_three_quarter_right`
3. `right_side`
4. `back_three_quarter_right`
5. `back`
6. `back_three_quarter_left`
7. `left_side`
8. `front_three_quarter_left`

Do not warp a front hairstyle into side or back views. Mirroring is allowed only as a cleanup shortcut when the silhouette, part direction, highlights, and hair volume are manually corrected for the view.

## Scale, Baseline, And Registration

Hairstyles must register to the approved base body without drift:

- Keep the skull cap aligned to the master head in every view.
- Preserve the same neck, ear, brow, and face anchor positions as the body reference.
- Keep the body feet on the same baseline in previews; hairstyle work must not move the base body.
- Keep head volume consistent across views, allowing only perspective-appropriate silhouette changes.
- Keep strand thickness, highlight size, outline weight, and pixel density consistent across the set.
- Keep the hairstyle's lowest visible points consistent with the view: front bangs may overlap the forehead, but may not cover the eyes unless intentionally approved as a style variant.
- Leave enough transparent padding for motion, but do not shift the artwork inside the frame to create padding.

The fastest registration check: toggle each hairstyle overlay on top of the base body. The face, ears, shoulders, torso, shorts, legs, and feet must not jump by even one pixel.

## Overlay Layering Rules

Hairstyles are overlays, not replacement bodies.

Default layer order:

1. Base body
2. Back hair mass that sits behind the head, neck, or shoulders
3. Face and skin from the approved base body
4. Front hair, bangs, sideburns, loose strands, and accessories that belong to the hairstyle

If an export pipeline cannot split back and front hair into separate files yet, a single combined hairstyle overlay is acceptable for mockups only. Production-ready complex hairstyles should support separate `back` and `front` overlays so hair can pass behind the neck and shoulders without covering skin incorrectly.

Overlay files must not include:

- Skin pixels copied from the body
- Face pixels, eyes, brows, mouth, blush, or nose marks
- Shorts, torso, arms, legs, or feet
- Background color
- Shadow blobs that do not belong to the hair shape
- Cropped remnants from neighboring sheet cells

## Skin Tone And Face Preservation

The approved body skin tone and face must remain unchanged. Do not recolor, soften, redraw, upscale, or repaint the face or exposed skin while producing hair.

Use the README skin-tone anchors only for review context:

- Highlight: `#F8C58D`
- Midtone: `#E6A66E`
- Soft shadow: `#C97B45`
- Outline/shadow accent: `#6B3A22`

Hair shadows may touch nearby skin, but they must be separated into hair pixels and must not bake new shadow color into the face or body. Hairlines should frame the face while preserving Aop's friendly expression and readable chibi features at small mobile sizes.

## Naming Convention

Use lowercase kebab case for hairstyle IDs and snake case for view names.

Per-view overlay:

```text
aop-hair-{style_id}-{view}-{layer}-v{version}.png
```

Examples:

```text
aop-hair-soft-crop-front-front-v1.png
aop-hair-soft-crop-back-back-v1.png
aop-hair-side-swept-front_three_quarter_right-front-v1.png
```

Allowed layer values:

- `front`
- `back`
- `combined` for mockup-only single overlay exports

Review sheets:

```text
aop-hair-{style_id}-turnaround-5view-v{version}.png
aop-hair-{style_id}-turnaround-8view-v{version}.png
```

Optional manifest:

```text
aop-hair-{style_id}-manifest-v{version}.json
```

## No-Drift Gates

A hairstyle set is not production-ready unless it passes these gates:

- Canvas gate: every final frame is exactly `256 x 256 px`.
- Transparency gate: overlays export with alpha and no solid background.
- Registration gate: all views align to the approved base body without moving the body.
- Baseline gate: base feet remain on the same baseline in every preview.
- Scale gate: body height remains about `190-210 px`; no view appears enlarged or shrunken.
- Face gate: eyes, brows, mouth, skin tone, and face silhouette remain unchanged.
- Silhouette gate: hair volume is consistent across all views for the same style.
- Coverage gate: minimum 5-view turnaround exists before a hairstyle is considered usable.
- Future gate: 8-direction expansion must follow the master order and keep the same registration anchors.

Any failed gate requires cleanup before the style can move into app slicing or animation tests.

## Preview Requirements

Each hairstyle style must include review previews before production acceptance:

- 5-view preview sheet with the hairstyle composited over the approved base body.
- Transparent overlay-only preview sheet using the same 5-view order.
- At least one small-size preview around expected mobile UI scale to confirm readability.
- For complex long hair, buns, ponytails, hats, or accessories: include a layer-order preview showing back hair, body, and front hair composited separately.
- If an 8-direction set exists, include both the 8-view composited sheet and overlay-only sheet.

Preview sheets are for review only. They do not replace the required per-view `256 x 256 px` overlay exports.

## QA Checklist

Before approval, verify:

- [ ] All required files use the naming convention.
- [ ] Each final overlay frame is exactly `256 x 256 px`.
- [ ] Each final overlay has a transparent background.
- [ ] The hairstyle aligns to the approved master body in every view.
- [ ] The base body was not scaled, shifted, recolored, blurred, sharpened, or repainted.
- [ ] Feet stay on the same preview baseline across views.
- [ ] Skin tone and face pixels are preserved from the approved base.
- [ ] Hair does not unintentionally cover eyes, mouth, ears, neck, or shoulders.
- [ ] Back hair appears behind the body where required.
- [ ] Front hair appears above the face/head where required.
- [ ] No neighboring-frame artifacts, labels, text, or background pixels remain.
- [ ] The hairstyle reads clearly at small mobile UI size.
- [ ] The 5-view set is complete before production use.
- [ ] Any 8-direction set follows the approved master order exactly.
- [ ] Review previews include composited and overlay-only sheets.
