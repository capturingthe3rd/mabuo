# BASE MODEL Animation Prompt Pack

## Canonical Source

`BASE MODEL` means:

`mockups/avatar-model/aop-body-base-generated/aop-base-body-360-master-v1.png`

Use this exact bald 360 body sheet as the body/proportion source for every BASE MODEL animation reference. Do not substitute older hoodie/chibi sheets as the base.

## Global Character Rules

- Neutral bald chibi companion body.
- Warm light tan / peach skin with golden peach highlights.
- Soft orange-brown sprite shadows and dark warm brown outline pixels.
- Plain dark gray boxer-brief shorts.
- Friendly simple face.
- Compact athletic chibi proportions.
- Full body visible in every frame.
- Same character scale across all states.
- Feet stay on a shared baseline unless the animation intentionally jumps, floats, arrives, or exits.
- Clean transparent background for final frames.
- No hair, outfit, accessories, clothes, shoes, props, logos, text labels, or UI.
- Non-sexual production mannequin reference.

## Negative Prompt

Avoid: clothing beyond plain dark gray shorts, hair, hats, shoes, weapons, props, logos, text, frame labels, cropped limbs, extra fingers, exaggerated muscles, adult realism, nudity detail, anatomy detail, inconsistent skin tone, different character per frame, scale drift, warped views, blurry edges, noisy background, painterly smears, background scenery, shadows baked into transparent sprites.

## Clean Animation Sheet Prompt

Create a clean BASE MODEL animation reference sprite sheet for a mobile app companion.

Use the provided BASE MODEL bald 360 body as the exact body reference. Preserve the same compact athletic chibi proportions, warm peach/tan skin tone, dark gray shorts, simple friendly face, and dark warm sprite outline style.

Generate clean transparent animation frames for:

1. idle breathing - 6 frames, subtle chest/head rise and fall, feet locked to baseline.
2. walk cycle - 8 frames, side-view low-speed walk, readable foot contact and passing poses.
3. run dash - 8 frames, side-view faster movement, stronger lean and longer stride.
4. point guide - 6 frames, front 3/4 body, arm raises to point/direct attention, hold final pose.
5. think scan - 6 frames, front body, subtle head tilt and scanning/thinking posture, loopable.
6. celebrate power - 8 frames, front body, crouch, rise, fist-up reward pose, one-shot.
7. tired recovery - 6 frames, front 3/4 body, slump into seated/low-energy rest pose, hold final pose.
8. arrive exit - 8 frames, front body, squash/stretch or fade-compatible entrance/exit reference.

Frame rules:

- Each frame fits a 256 x 256 px transparent cell.
- Character height around 190-210 px.
- Keep full body visible.
- Keep feet on baseline for grounded frames.
- Keep scale consistent.
- No guide marks on clean sheet.
- Put frames in named horizontal rows with consistent spacing.

## Annotated Motion Sheet Prompt

Create an annotated version of the same BASE MODEL animation sheet.

Use the exact same animation frames, but add reference-only overlays:

- frame numbers
- foot-contact baseline
- centerline
- shoulder and hip guide lines
- key joint dots
- motion arcs for head, hands, hips, and feet
- short row labels

The annotated sheet is not for final sprites. It is for regeneration, timing, and motion review.

## Per-State Prompt Additions

### Idle Breathing

Subtle, calm companion loop. Feet locked. Tiny head bob, chest lift, shoulders soften. No arm swing.

### Walk Cycle

Readable side-view walk. Contact, down, passing, up poses. Small companion stride. Keep torso stable and cute, not realistic-athletic.

### Run Dash

Faster side-view dash. Stronger forward lean, larger stride, compact arms. Still chibi and readable at small size.

### Point Guide

Front 3/4 guide gesture. The body turns slightly, one arm raises toward screen content, final frame holds a clear direction pose.

### Think Scan

AI thinking posture. Subtle head tilt, focus, scan motion. Should feel curious and attentive, not confused.

### Celebrate Power

Reward motion. Small anticipation crouch, upward pop, fist pump, confident landing. No props or effects in clean frames.

### Tired Recovery

Recovery state. Slump from standing into a low tired pose. Gentle and readable, not defeated.

### Arrive Exit

Overlay transport reference. Squash/stretch and scale change are acceptable; keep the body recognizable and clean.

## QA Checklist

- BASE MODEL proportions preserved.
- Skin tone matches the BASE MODEL.
- Shorts remain dark gray.
- No hair, outfit, gear, or props.
- Full body visible.
- No rough background edges.
- Transparent clean frames.
- Annotated guide marks only appear on annotated sheets.
- Stable baseline for grounded frames.
- Frame count matches manifest.
- Animation can be regenerated from this prompt pack without relying on memory.
