# Aop Hairstyle Sprite Prompt Pack

First-batch prompt pack for generating hairstyle overlays for Aop's approved neutral body base.

## Important V2 Update

Use `HAIRSTYLE_GENERATION_BRIEF_V2.md` for the next generation pass.

The first rough samples showed that asking the model for `hair-only overlay` too early makes the result look like a cap, helmet, or pasted sticker. The corrected workflow is:

1. Generate a fully integrated composited hairstyle turnaround while locking the Aop body.
2. Pick the best hairstyle direction.
3. Extract/redraw clean `hair_front` and `hair_back` transparent overlay layers after approval.

Keep this original prompt pack as reference for asset naming and production targets, but do not use the old master prompt for new visual generation.

Primary body reference:

- `../aop-body-base-generated/aop-base-body-360-master-v1.png`

Style references:

- `../aop-action-library/aop-base-turnaround-sheet.png`
- `../aop-base-model/base-aop-reference-sheet.png`

## Non-Negotiable Production Rules

- Use the exact approved Aop body base from `aop-base-body-360-master-v1.png`.
- Preserve the same body proportions, head size, skin tone, face, ears, pose, scale, and foot baseline.
- Do not redesign the face, eyes, eyebrows, body, shorts, hands, feet, or anatomy.
- Do not change Aop's warm light tan / peach skin tone, golden highlights, orange-brown shadows, or dark warm brown outline shading.
- Produce hair-only overlay art aligned to the approved bald head in every view.
- Use transparent background only. No checkerboard, labels, props, shadows, colored panels, or UI frames.
- Use clean chibi pixel-art / app pet sprite styling with crisp warm outlines and soft modern polish.
- Generate a 5-view turnaround sheet with one row of `256 x 256 px` frames.
- Keep each frame exactly the same size, with the body in the same position and feet on the same baseline.
- Keep full body visible with clean padding and no neighboring-frame overlap.
- Hair must sit naturally on the scalp and around the ears without covering the whole face.
- Keep the hair silhouette readable at small iPhone companion-avatar size.

## 5-View Frame Order

1. Front
2. Front three-quarter right
3. Right side
4. Back
5. Front three-quarter left

Use the same frame order for every hairstyle so generated sheets can be compared, sliced, and layered consistently.

## Master Prompt

```text
Create a hair-only overlay sprite sheet for Aop, a clean chibi pixel-art mobile app companion avatar.

Use the provided approved Aop neutral bald body base as the exact locked reference. Keep the exact same body, head shape, face, ears, skin tone, proportions, pose, scale, canvas size, and foot baseline in every frame. Do not redesign or redraw the body, face, eyes, eyebrows, ears, shorts, hands, feet, or anatomy. Do not change the warm light tan / peach skin tone, golden peach highlights, soft orange-brown shadow pixels, or dark warm brown sprite outlines.

Output a single transparent PNG turnaround sheet with 5 frames in one row. Each frame is exactly 256 x 256 px. Keep Aop's body in the same position within every frame, with feet on the same baseline and full body visible. The sheet frame order is:
1. front
2. front three-quarter right
3. right side
4. back
5. front three-quarter left

The artwork should be hair-only overlay design placed accurately on top of the approved bald head. The body should remain unchanged only as an alignment reference. If possible, make the hair layer separable from the body; no background, no props, no labels, no frame numbers, no shadows, no UI panels.

Style: clean chibi pixel-art / app pet sprite style, readable at small iPhone UI sizes, crisp dark warm outlines, chunky simple hair shapes, soft internal shading, subtle highlights, polished but not painterly, no realistic hair strands, no anime complexity beyond simple sprite readability.

Hairstyle: [INSERT HAIRSTYLE SPEC HERE]
```

## Negative Prompt

```text
different body, different skin tone, different face, different eyes, facial redesign, body redesign, outfit redesign, new clothes, accessories, props, hats, glasses, earrings, facial hair, cropped body, missing limbs, changed pose, changed baseline, changed scale, inconsistent frame sizes, warped side view, fake mirrored perspective errors, overlapping frames, text labels, numbers, checkerboard background, colored background, drop shadow, painterly rendering, realistic hair, thin noisy strands, muddy outlines, blurry anti-aliased edges, low-resolution artifacts, oversized hair hiding face, hair clipping through ears, hair floating above scalp
```

## Individual Hairstyle Prompts

### 1. Approved Aop Messy Dark Hair

```text
Use the master prompt with this hairstyle:

Aop's current approved signature hairstyle: dark navy-black messy chibi hair with chunky tousled spikes, soft blue-gray highlights, dark warm outline, slightly uneven fringe over the forehead, small crown tufts, rounded side volume, and a friendly energetic silhouette. Match the existing Aop sprite identity from the style references, but redraw it cleanly over the approved bald body base in the required 5-view overlay sheet.
```

### 2. Soft Side-Part Crop

```text
Use the master prompt with this hairstyle:

Short soft side-part haircut, dark charcoal brown-black color, clean rounded chibi silhouette, one side-swept bang cluster crossing the forehead without covering the eyes, tidy sideburn shape, modest volume at the crown, simple soft highlights, friendly everyday app companion look.
```

### 3. Fluffy Curly Mop

```text
Use the master prompt with this hairstyle:

Fluffy short curly mop hairstyle, deep espresso-black color, rounded cloud-like chibi hair mass, chunky curl clumps instead of thin strands, soft uneven curl silhouette around the forehead and sides, visible ears where possible, gentle crown volume, playful but still clean and readable.
```

### 4. Tapered Fade With Textured Top

```text
Use the master prompt with this hairstyle:

Modern tapered fade with textured top, dark blue-black hair, close-cropped sides that follow the head shape, slightly taller messy textured top with chunky pixel-art clumps, clean temple line, readable side and back fade shape, sporty compact silhouette, no shaved patterns.
```

### 5. Medium Shag

```text
Use the master prompt with this hairstyle:

Medium-length shag haircut, dark ash-brown black color, soft layered chibi chunks, relaxed bangs parted enough to keep both eyes visible, slightly longer side pieces near the ears, rounded back volume, casual friendly silhouette, not long enough to cover the shoulders.
```

### 6. Mini Topknot

```text
Use the master prompt with this hairstyle:

Short sides with a small mini topknot, dark black hair with subtle cool highlights, compact tied tuft at the crown, clean hair band implied only by shape and shadow pixels, tidy sides following the head, back view clearly shows the small tied knot, playful but not exaggerated.
```

### 7. Short Wavy Curtains

```text
Use the master prompt with this hairstyle:

Short wavy curtain hairstyle, dark chestnut-black color, center-parted soft bangs that frame the forehead while keeping eyes and eyebrows visible, chunky wave clusters, rounded side volume, gentle highlights, clean balanced silhouette from front, side, and back.
```

### 8. Spiky Athletic Crew

```text
Use the master prompt with this hairstyle:

Spiky athletic crew cut, dark navy-black color, compact upward spikes on top, short sides and back, energetic but controlled silhouette, chunky pixel-art spike groups, crisp outline, small soft highlights on spike tips, readable sporty shape without becoming too tall or sharp.
```

### 9. Low Ponytail

```text
Use the master prompt with this hairstyle:

Low short ponytail hairstyle, dark charcoal-black color, smooth hair gathered at the back with a small tied tail visible in side and back views, simple side pieces near the ears, forehead mostly clear with a few soft bangs, compact silhouette that does not extend beyond the 256 px frame padding.
```

### 10. Rounded Bowl Crop

```text
Use the master prompt with this hairstyle:

Rounded bowl crop, dark warm black hair, soft curved fringe above the eyebrows, rounded helmet-like chibi silhouette broken by a few chunky pixel notches so it does not look flat, clean sides, simple back curve, cute app-pet readability, no harsh straight ruler edge.
```

## Recommended First Generation Order

1. Approved Aop Messy Dark Hair
2. Soft Side-Part Crop
3. Tapered Fade With Textured Top
4. Spiky Athletic Crew
5. Fluffy Curly Mop
6. Short Wavy Curtains
7. Medium Shag
8. Mini Topknot
9. Low Ponytail
10. Rounded Bowl Crop

Rationale: start with the signature hair to validate identity, scale, outline weight, and alignment against the approved base. Then generate simpler short silhouettes before moving into curls, parted shapes, tied hair, and rounder crops that are more likely to drift or hide the face.

## First-Batch Asset Spec

Target output folder:

- `mockups/avatar-model/aop-hairstyles/generated/`

Recommended filenames:

- `aop-hair-01-signature-messy-dark-5view-v1.png`
- `aop-hair-02-soft-side-part-crop-5view-v1.png`
- `aop-hair-03-tapered-fade-textured-top-5view-v1.png`
- `aop-hair-04-spiky-athletic-crew-5view-v1.png`
- `aop-hair-05-fluffy-curly-mop-5view-v1.png`
- `aop-hair-06-short-wavy-curtains-5view-v1.png`
- `aop-hair-07-medium-shag-5view-v1.png`
- `aop-hair-08-mini-topknot-5view-v1.png`

Sheet requirements:

- Format: transparent PNG.
- Layout: one row, 5 frames.
- Frame size: `256 x 256 px`.
- Total sheet size: `1280 x 256 px`.
- Frame order: front, front three-quarter right, right side, back, front three-quarter left.
- Body reference: exact approved Aop neutral bald body base, unchanged.
- Hair: separate overlay behavior, aligned to scalp in every view.
- Background: fully transparent.
- Pixel style: clean chibi pixel-art/app pet, crisp outline, soft highlights.

Review each generated sheet at both full size and small UI size before accepting it.

## Acceptance Checklist

- The body is the same approved Aop body in all 5 frames.
- Skin tone matches the approved warm peach/tan base.
- Feet stay on the same baseline in every frame.
- Each frame is exactly `256 x 256 px`; full sheet is `1280 x 256 px`.
- Hair touches the scalp naturally and rotates convincingly between views.
- Eyes, eyebrows, ears, and face remain recognizable and mostly unobstructed.
- The silhouette is readable at small app-avatar size.
- The style matches existing Aop sprites: chunky chibi forms, dark warm outlines, soft highlights, clean polish.
- Transparent background contains no labels, panels, shadows, or artifacts.

## Rejection Criteria

Reject and regenerate if any of these appear:

- Body, face, eyes, ears, pose, shorts, or skin tone changed.
- The generator redraws Aop as a different character.
- Any frame has a different body scale, body position, foot baseline, or canvas size.
- Hair does not align to the scalp, floats above the head, clips through ears unnaturally, or changes head size.
- Hair hides the eyes or most of the face.
- Side or back views are warped front views instead of real rotated hairstyle views.
- Frame order is wrong, missing, duplicated, cropped, or overlapping.
- Background is not transparent.
- The output includes labels, text, props, accessories, shadows, UI panels, or checkerboard pixels.
- Hair is painterly, blurry, too realistic, too noisy, or made of thin unreadable strands.
- Color palette drifts far away from the existing Aop sprite family without an intentional variant note.
