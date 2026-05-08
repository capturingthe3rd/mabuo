# Aop Hairstyle Generation Brief V2

This replaces the first rough sample prompt direction. The previous pass failed because it treated hair like a loose sticker/helmet on top of the body. For generation, design the hairstyle as a **fully integrated composited character turnaround** first. After approval, extract or redraw clean hair overlay layers.

## Diagnosis From Failed Samples

What went wrong:

- The hair looked like a cap or helmet instead of growing from Aop's scalp.
- The athletic fade lost the fade structure; side and back views became dark rounded caps.
- Hairlines did not respect temples, ears, sideburns, crown, or neck direction.
- Several views looked pasted on top of the base rather than designed around that view.
- Back views had no crown logic, taper logic, or barber shape.
- The prompt overemphasized `hair-only overlay`, which made the model ignore integrated head anatomy.

New rule: **generate composited review sheets first, production overlays second.**

## V2 Generation Strategy

### Stage 1: Composited Hairstyle Review Sheet

Generate a full character turnaround sheet using the approved Aop base body as the exact locked reference.

The body, skin tone, face, expression, shorts, scale, and baseline must remain the same. The only allowed change is the hairstyle.

This stage is for visual approval.

### Stage 2: Production Overlay Extraction

After a hairstyle direction is approved:

- redraw or extract `hair_back` and `hair_front` overlay layers;
- export exact transparent `256 x 256 px` frames;
- validate against the base body with no drift.

Do not demand perfect overlay assets from the generation prompt. Demand a perfect integrated hairstyle first.

## Master Prompt V2

```text
Create a clean chibi pixel-art mobile app companion avatar hairstyle turnaround sheet for Aop.

Use the provided approved Aop neutral body base as the exact locked model reference. Redraw the full character in the same pose, same proportions, same head size, same face, same ears, same warm light tan / peach skin tone, same dark gray boxer-brief shorts, same body scale, and same foot baseline. The only design change is the hairstyle.

This is NOT a hat, helmet, cap, sticker, or pasted overlay. The hair must be integrated naturally with the bald head shape: visible hairline, temples, sideburns, crown direction, back-of-head shape, and ear spacing must all make sense for each view.

Output a single clean 5-view turnaround review sheet in one row. Each view should sit inside a consistent 256 x 256 px frame. Keep all characters the same size with full body visible and feet on the same baseline.

View order:
1. front
2. front three-quarter right
3. right side
4. back
5. front three-quarter left

Style:
- cute chibi RPG / app companion sprite
- pixel-art inspired with modern polish
- crisp dark outline
- chunky readable hair shapes
- soft broad highlights
- clean silhouette readable at small iPhone UI sizes
- no painterly thin strands
- no realistic barber photo rendering
- no background, no text labels, no frame numbers, no props

The body must remain Aop's approved base body. Do not redesign the face, eyes, eyebrows, ears, body, skin, shorts, hands, feet, pose, or proportions. Do not add clothes, accessories, facial hair, jewelry, hats, or headgear.

Hairstyle to design:
[INSERT HAIRSTYLE SPEC]
```

## Negative Prompt V2

```text
hat, helmet, cap hair, sticker hair, pasted hair, floating hair, hair not touching scalp, hair clipping through ears, bald spots unless fade requires it, painted-on helmet shape, black oval cap, flat bowl helmet, no visible hairline, no sideburns, no temple logic, no crown direction, identical front hair warped into side view, wrong back view, no taper on back view, inconsistent hair volume between views, changed body, changed skin tone, changed face, changed eyes, changed ears, changed shorts, changed pose, changed body scale, changed baseline, different character, cropped limbs, missing feet, labels, numbers, checkerboard, background panel, props, hats, earrings, glasses, beard, moustache, noisy thin strands, painterly hair, realistic hair texture, blurry edges, low-resolution artifacts
```

## Hair Anatomy Rules For Every Style

- **Front view:** show a real hairline or fringe structure. Hair must wrap around the forehead and temples.
- **Three-quarter view:** show overlap logic: near-side bangs/temple are larger, far-side hair is smaller, ear remains readable.
- **Side view:** show the forehead-to-crown-to-nape profile. Do not draw a front-view bang shape sideways.
- **Back view:** show crown direction, back volume, taper/neckline shape, and both ears or ear positions where appropriate.
- **Fade/taper styles:** show a darker top mass, lighter/shorter side plane, and a clean but soft transition. Use 2-3 readable tone blocks, not a smooth gradient.
- **Messy styles:** use 4-7 chunky clumps, not many tiny spikes.
- **Curly styles:** use large grouped curls/scallops, not dotted texture.
- **Tied styles:** show where hair gathers and how the knot/tail attaches in side and back view.

## Strong Athletic Fade Prompt V2

Use this to replace the failed athletic fade prompt.

```text
Modern athletic tapered fade with textured top for Aop.

Design the hair as an integrated haircut, not a cap. The top is dark navy-black with short chunky textured clumps that lean slightly upward and forward. The sides are closely tapered and visibly shorter, following the curve of the skull above and around the ears. The fade should use 2-3 clean pixel-art tone blocks: dark top mass, mid shadow at upper side, and very short darker skin-adjacent side texture near the temple and nape. The ears remain fully readable. Include a clean temple line and small sideburn point. 

Front view: compact textured top, clear forehead/temple hairline, both ears visible.
Front three-quarter views: top volume turns around the skull, near temple and sideburn are clear, far ear partly visible.
Right side view: real haircut profile with short side, textured top, clean nape taper, no round helmet silhouette.
Back view: crown and nape taper visible, top mass does not become a black oval, neckline is clean and follows the head.

The look should feel like a disciplined athlete/operator haircut: sharp, clean, modern, and still cute enough for a chibi app companion.
```

## Strong Signature Messy Aop Prompt V2

```text
Signature messy Aop hair.

Dark navy-black tousled chibi hair with chunky uneven clumps, not a smooth cap. The silhouette should feel energetic and familiar to the existing Aop character: lifted crown pieces, soft side tufts, layered bangs that frame the eyes without covering them, and blue-gray highlights that follow the clump direction.

Front view: 5-7 major clumps, uneven fringe, both eyes and eyebrows readable.
Three-quarter views: bangs rotate naturally around the forehead, near side tuft overlaps slightly near the ear, far side is smaller.
Side view: clear forehead-to-crown-to-nape shape with messy crown volume and small nape pieces.
Back view: layered back hair with crown direction and uneven clump edges, not a plain dark oval.
```

## Strong Operator Tied Prompt V2

```text
Futuristic operator tied/topknot hair for Aop.

Dark navy-black hair pulled into a compact small topknot or tied crown tuft. The hair should feel disciplined and training-ready, not severe. Keep the sides neat and close to the head, with a few soft bangs or temple pieces so Aop still feels friendly. The knot must attach naturally to the crown and be visible from side and back views.

Front view: compact top shape, small tied tuft peeking at crown, clear face and ears.
Three-quarter views: knot sits behind the crown, not floating above the head.
Side view: swept-back hair shape, visible tied tuft, clean nape.
Back view: small tied knot centered at crown/back, hair gathers into it with readable direction.
```

## First Three Styles To Regenerate

1. `signature-messy-aop-v2` - default identity anchor.
2. `athletic-tapered-fade-v2` - rebuild the failed fade with strict haircut anatomy.
3. `operator-tied-v2` - future shop/unlock direction.

## Acceptance Criteria

Accept a hairstyle only if:

- it looks like hair integrated into Aop's head, not a cap;
- each view has intentional hair anatomy for that angle;
- side and back views are not warped front views;
- the body, skin, face, shorts, scale, and baseline remain consistent;
- the face is still expressive at small UI size;
- the silhouette is clean enough to later convert into overlay layers.

Reject immediately if:

- it reads as a helmet/cap;
- the fade is just a black shell;
- the back view is a dark oval with no crown/taper logic;
- the side view ignores forehead, ear, and nape structure;
- the hair shape changes into a different style between frames.
