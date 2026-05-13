# Aop BASE MODEL Animation Reference Library Design

## Source Of Truth

`BASE MODEL` means `mockups/avatar-model/aop-body-base-generated/aop-base-body-360-master-v1.png`.

This library builds animation reference sprites from that bald 360 body model. The output is not a dressed final Aop skin; it is the motion/proportion reference that future Aop bodies, outfits, hairstyles, and app sprites should inherit.

## Deliverables

- A dedicated folder: `mockups/avatar-model/aop-base-model-animation-reference/`.
- A prompt pack that can regenerate the same animation library with consistent branding and body rules.
- A manifest that names every animation, frame count, timing, playback mode, source view, and QA expectation.
- Clean generated reference frames and contact sheets.
- Annotated motion sheets with baseline, frame numbers, and motion notes.
- A browser-previewable HTML contact sheet for quick review.
- QA output that checks frame sizes, counts, transparency, and manifest consistency.

## Animation Set

The first BASE MODEL pack includes eight reusable states:

- `idleBreathing`
- `walkCycle`
- `runDash`
- `pointGuide`
- `thinkScan`
- `celebratePower`
- `tiredRecovery`
- `arriveExit`

Each state uses the BASE MODEL body proportions, a stable foot baseline, transparent output, and readable iPhone-scale silhouettes.

## Clean And Annotated Split

Clean frames are the canonical visual references. Annotated sheets are replication aids only and may include frame numbers, baselines, motion arcs, center guides, and joint dots. Prompt packs must always distinguish between clean output and annotated review output.

## Regeneration Rule

Every future Aop character design that depends on this library should ship with its own prompt pack, manifest, preview, and QA notes. The BASE MODEL prompt pack is the template.
