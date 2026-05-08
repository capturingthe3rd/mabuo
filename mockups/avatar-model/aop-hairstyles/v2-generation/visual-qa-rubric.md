# Visual QA Rubric For V2 Hairstyle Review Sheets

Use this rubric after generation and before any overlay extraction. Score each category from 0-2.

## Scoring

- `2` = approve for direction review
- `1` = promising but needs regeneration or paintover notes
- `0` = reject

## Rubric

| Category | 2 | 1 | 0 |
| --- | --- | --- | --- |
| Aop lock | Body, face, ears, shorts, skin tone, scale, and baseline match the approved base. | Minor style drift but Aop is still recognizable. | Character, body, face, skin, outfit, scale, or baseline changed. |
| Hair integration | Hair grows from scalp with clear hairline, temples, sideburns/tufts, crown, and nape logic. | Mostly integrated, with one weak anatomy area. | Reads as helmet, cap, sticker, or floating overlay. |
| Turnaround logic | Each view has view-specific hair anatomy and consistent volume. | One view feels underdesigned or partly warped. | Side/back views are copied, warped, or anatomically wrong. |
| Fade/taper logic | For fade styles, top, side plane, transition, around-ear shape, and nape taper are readable in 2-3 sprite tone blocks. | Fade idea is visible but side or back needs clearer barber structure. | Fade collapses into a black shell, oval, cap, or smooth realistic gradient. |
| Face readability | Eyes, eyebrows, expression, ears, and friendly Aop identity remain readable at small size. | Slight obstruction or visual noise, still usable for review. | Hair hides key face/ear features or changes Aop's expression. |
| Sprite quality | Chunky shapes, crisp outline, broad highlights, clean silhouette, no noisy strands. | Some noise or softness, but direction can be judged. | Painterly, blurry, realistic, over-detailed, or low-resolution artifacted. |
| Sheet usability | 5 views in correct order, full body visible, consistent 256 x 256 px cells, no labels or background. | Minor padding or spacing issue. | Wrong order, missing views, cropped body, text, panels, props, or background. |

## Decision Gate

- `12-14`: direction can move to approval discussion.
- `9-11`: regenerate with targeted notes before approval.
- `0-8`: reject and return to the clean prompt.

Any score of `0` in Aop lock, hair integration, turnaround logic, or sheet usability is an automatic rejection.
