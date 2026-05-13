# Aop BASE MODEL Animation Reference Library

This folder contains the reusable animation reference library for Aop's **BASE MODEL**.

`BASE MODEL` means:

`mockups/avatar-model/aop-body-base-generated/aop-base-body-360-master-v1.png`

This package is for motion, timing, proportions, baseline, and regeneration discipline. It is not a final dressed Aop app skin.

## Folder Map

- `prompts/` - reusable prompt pack and regeneration recipes.
- `manifests/` - animation names, frame counts, timings, and source views.
- `scripts/` - deterministic generator and QA checks.
- `generated/clean/` - transparent clean reference frames.
- `generated/annotated/` - annotated contact sheets with frame numbers, baselines, and notes.
- `generated/sheets/` - clean contact sheets.
- `generated/gifs/` - quick animated previews for motion review.
- `previews/` - browser-reviewable HTML preview.
- `qa/` - validation output.

## First Pack

- `idleBreathing`
- `walkCycle`
- `runDash`
- `pointGuide`
- `thinkScan`
- `celebratePower`
- `tiredRecovery`
- `arriveExit`

## Production Rules

- Preserve BASE MODEL proportions and skin tone.
- Keep feet on a stable baseline unless the animation intentionally jumps or exits.
- Keep full body visible.
- Keep clean frames transparent with no guide marks.
- Keep annotated sheets separate from clean frames.
- Make prompt packs for every future Aop design package.
