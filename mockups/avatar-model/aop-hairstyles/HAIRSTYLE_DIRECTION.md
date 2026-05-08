# Aop Hairstyle Direction

Research and direction for hairstyle exploration on Aop's approved neutral body base.

## Local References Reviewed

- `../aop-body-base-generated/README.md`
- `../aop-body-base-generated/aop-base-body-360-master-v1.png`
- `../aop-base-model/README.md`
- `../aop-base-model/base-aop-reference-sheet.png`
- `../aop-aurora-operator/aop-clean-360-turnaround-v1.png`
- `../aop-future-animation/aop-edge-companion-operator-v1.png`

No internet research was used for this pass; direction is based on the approved local Aop/Mabuo assets.

## Base Constraints

All hairstyle concepts should preserve the approved body-base rules:

- Keep each view inside the established `256 x 256 px` frame.
- Preserve the body height target of roughly `190-210 px`.
- Keep feet on the same baseline across all views and animation frames.
- Preserve the warm tan skin palette and dark warm outline relationship.
- Do not scale the body up or down to fit hair.
- Do not crop hair spikes, buns, tied tails, or operator pieces at frame edges.
- Treat hair as a layerable silhouette that can survive outfit, gear, and animation reuse.

## Hair Identity Anchors

Aop currently reads as a compact, friendly, determined chibi companion with dark messy hair, blue eyes, teal outerwear, and a near-future training/operator mood. Hair should support that identity rather than turning him into a different character.

The strongest silhouette cues from the approved Aop sheets are:

- dark navy/black hair mass with warm blue-gray highlights;
- broken, spiky crown shapes rather than a smooth helmet;
- bangs that frame the eyes without covering Aop's expression;
- compact side volume that keeps the head cute and readable;
- back-view hair that has a clear crown swirl or layered clumps.

## MVP Priority Key

- **P0:** Build first. Core Aop identity or essential customization baseline.
- **P1:** Strong early option. Useful for variety without much production risk.
- **P2:** Later option. Good for expansion, seasonal sets, or higher cleanup cost.

## Hairstyle Families

| Family | MVP | What it communicates | Direction notes | Chibi readability notes |
| --- | --- | --- | --- | --- |
| Classic messy Aop hair | P0 | Core Aop: energetic, approachable, slightly scrappy, ready to help. | Preserve the current dark tousled silhouette with a lifted crown spike, uneven bangs, and small side tufts. This should be the default hair layer against the new bald body base. | Keep 3-5 major clumps visible at app size. Avoid many tiny spikes; they shimmer and blur on iPhone. Bangs should frame the eyes, not slice through them. |
| Short textured crop | P0 | Practical, focused, everyday training mode. | Shorter crown, soft broken fringe, low side volume. Feels like Aop after a haircut while retaining his friendly face. | Use a simple cap-like mass plus a few chunky texture breaks. Strong outer silhouette matters more than interior strand detail. |
| Undercut / soft fade | P1 | Confident, modern, coach/operator energy. | Keep the top textured and dark; taper the sides close to the head. Avoid hyper-real barber gradients that fight pixel readability. | Side and back views need a clear separation between top mass and faded sides, but the fade should be a 2-3 tone block, not many thin bands. |
| Curly compact | P1 | Playful, warm, expressive, more youthful. | Rounded curl clusters around the crown and forehead. Keep the silhouette compact so Aop still fits under hoods/headgear. | Draw curls as larger grouped scallops or C-shapes. Tiny individual curls will turn into noisy dots at 32-64 px display sizes. |
| Wavy medium | P1 | Calm, thoughtful, emotionally intelligent companion. | Soft waves with a side-swept front and a slightly fuller back. Useful for a gentler or recovery-oriented Aop skin. | Use 2-3 broad wave ribbons. Avoid hair that forms a flat curtain over the forehead; the eye line must stay open. |
| Topknot / tied | P2 | Disciplined, martial, focused on long-term training. | Short sides or medium swept-back hair tied into a small topknot. Keep it cute and compact, not tall or severe. | The knot must read as one clear rounded shape from front/side/back. Do not let the topknot exceed the frame's safe head padding during bounce animations. |
| Buzz / fade | P1 | Minimal, disciplined, athletic, low-maintenance. | Very short dark hair with a subtle hairline and crown shadow. Good test case for face readability because the body and eyes carry more identity. | Needs a strong head outline and clean hairline. At small sizes, interior stubble texture should be almost absent; use silhouette and one shadow tone. |
| Long layered | P2 | Adventurous, dramatic, slightly older/heroic variant. | Layered dark hair reaching the neck or upper shoulders, with separated locks around ears and back. Avoid making the head too large. | Use broad outer layers and limit loose strands. Back views need a readable neck gap so hair does not merge into coats or collars. |
| Headband / training tied-back | P1 | Workout-ready, resilient, practical, challenge mode. | Short or medium hair pushed back by a slim headband; optional tiny tied-back tail for movement. This pairs well with training/react sprites. | The headband should be a thick enough color band to read at iPhone sizes. Leave bangs or side locks as Aop identity cues; a fully hidden hairline may look generic. |
| Futuristic operator variants | P2 | Mabuo system operator, tech companion, advanced mode. | Start from classic messy, crop, or undercut silhouettes and add restrained tech details: clipped side panels, small luminous streaks, headset-safe shaved line, or asymmetrical highlight lock. | Tech accents must be secondary. Use one clear accent shape or color mark per hairstyle; multiple tiny glowing lines will disappear or clutter the face. |

## Recommended MVP Set

For the first production hairstyle pass, build these in order:

1. **Classic messy Aop hair:** default identity and comparison anchor.
2. **Short textured crop:** easiest alternate that still feels like Aop.
3. **Buzz / fade:** stress-tests whether the face and body stay readable without the iconic hair mass.
4. **Headband / training tied-back:** directly supports Mabuo's fitness/training behaviors.
5. **Undercut / soft fade:** adds modern operator confidence without needing full sci-fi pieces.

This set gives one canonical hair, two practical everyday variants, one training-specific variant, and one sharper operator-adjacent variant before moving into higher-risk silhouettes.

## Small-Size Readability Rules

At iPhone companion sizes, hairstyle success depends on silhouette more than strand detail.

- Test every hairstyle at approximate `64 px`, `48 px`, and `32 px` character display heights.
- Preserve a clean face window: eyebrows and blue eyes must remain unobstructed.
- Keep the top silhouette distinct from the head shape on front, three-quarter, side, and back views.
- Use fewer, larger clumps instead of many fine spikes or strands.
- Keep highlights broad and directional; avoid thin single-pixel sparkle lines unless manually tuned.
- Make side-view hair depth obvious without protruding so far that the head reads oversized.
- In back view, include a crown direction cue so the hairstyle does not become a plain dark oval.
- Keep hair edges clear against teal coats, dark collars, and future headgear.
- Avoid styles whose only distinction is interior texture; if the outer contour is identical, users will not notice the difference at app scale.

## Palette Direction

The main Aop hair family should stay near dark navy/black with cool blue-gray highlights. This preserves continuity with the approved identity sheets and keeps contrast high against warm skin.

Suggested art-direction anchors:

- base mass: near-black navy or charcoal;
- shadow: deep blue-black;
- highlight: muted blue-gray, not bright cyan;
- outline: dark warm/cool neutral that holds up against both skin and teal clothing;
- optional operator accent: restrained teal, white, or soft electric blue, used sparingly.

Avoid saturated rainbow hair in the MVP unless it is explicitly positioned as a later cosmetic set. Early work should prove the hair system, silhouette language, and layer fit before color novelty.

## Production Notes

- Design hair over the approved bald body base first, then validate against clothed Aop references.
- Keep hair separate from face, ears, clothing collars, hoods, headphones, and headbands.
- Draw front, three-quarter, side, back three-quarter, and back views intentionally; do not warp the front hair into side/back views.
- Check bounce, run, lift, sit, sleep, and coach poses for hair-frame collisions.
- Keep the approved body scale locked; hair should adapt to the base, not the other way around.
- Save source work with clear layer names for `hair_back`, `hair_front`, `bangs`, `sideburns`, `accessory`, and `operator_accent` where applicable.
