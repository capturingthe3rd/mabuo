# Aop BASE MODEL Animation Reference Library Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a reusable BASE MODEL animation reference library for future Aop body generations.

**Architecture:** Keep all source, prompts, manifests, generated frames, previews, and QA inside `mockups/avatar-model/aop-base-model-animation-reference/`. Use the approved BASE MODEL sheet as the only body source and generate clean plus annotated reference outputs from a deterministic manifest.

**Tech Stack:** PNG assets, JSON manifests, Python/Pillow generation and QA scripts, static HTML preview.

---

### Task 1: Create Library Structure And Prompt Pack

**Files:**
- Create: `mockups/avatar-model/aop-base-model-animation-reference/README.md`
- Create: `mockups/avatar-model/aop-base-model-animation-reference/prompts/BASE_MODEL_ANIMATION_PROMPT_PACK.md`
- Create: `mockups/avatar-model/aop-base-model-animation-reference/manifests/base-model-animation-manifest.json`

- [ ] Add the folder structure and document that `BASE MODEL` means `mockups/avatar-model/aop-body-base-generated/aop-base-body-360-master-v1.png`.
- [ ] Define the first animation set: `idleBreathing`, `walkCycle`, `runDash`, `pointGuide`, `thinkScan`, `celebratePower`, `tiredRecovery`, `arriveExit`.
- [ ] Include generation prompts, negative prompts, frame layout specs, QA rules, and regeneration recipes.

### Task 2: Add Deterministic Reference Generator

**Files:**
- Create: `mockups/avatar-model/aop-base-model-animation-reference/scripts/generate_base_model_animation_reference.py`

- [ ] Slice the BASE MODEL front and side views from the 8-view sheet.
- [ ] Produce clean transparent PNG frames for every animation listed in the manifest.
- [ ] Produce annotated contact sheets with baseline and frame numbers.
- [ ] Produce a static preview HTML file that references local relative paths.

### Task 3: Add QA Script And Run It

**Files:**
- Create: `mockups/avatar-model/aop-base-model-animation-reference/scripts/qa_base_model_animation_reference.py`
- Create: `mockups/avatar-model/aop-base-model-animation-reference/qa/base-model-animation-qa.json`

- [ ] Validate that every manifest animation has the expected frames.
- [ ] Validate PNG mode, dimensions, transparency, and non-empty artwork.
- [ ] Write QA JSON with pass/fail status and per-animation summaries.

### Task 4: Verify And Commit

**Files:**
- Modify generated library files only.

- [ ] Run generation.
- [ ] Run QA.
- [ ] Open preview locally or in browser.
- [ ] Commit the complete BASE MODEL animation reference package.
