# Gemma 4 iOS Feasibility for Mabuo MVP

Date: 2026-05-07

## Recommendation

Do not block the Mabuo MVP on in-app Gemma 4 inference on iOS. Treat Gemma 4 as a promising post-MVP research spike, while the MVP ships with deterministic coaching logic, lightweight remote/mock AI seams, and user-owned data flows that can later feed an on-device model.

## Current Read

- Google AI Edge Gallery's App Store listing advertises "Now Featuring: Gemma 4," which is useful evidence that Google is validating Gemma 4 experiences on iPhone in a first-party demo app.
- The public MediaPipe LLM Inference guide still documents iOS usage for older MediaPipe task APIs, but its surfaced model guidance is not a clean Gemma 4 iOS production path. Google AI Edge's current direction appears to be LiteRT-LM for new Gemma 4 work.
- Public LiteRT-LM / Gallery signals are not yet clear enough for Mabuo to depend on Gemma 4 inside a standalone iOS app. A recent public Gallery issue reports Gemma 4 LiteRT-LM initialization failure on iOS and notes that the public iOS allowlist did not list Gemma 4 at that time.

## MVP Direction

- Keep Coach, Today, meal analysis, quest, and reward behavior independent of any local LLM runtime.
- Preserve protocol boundaries so Health, Music, video, cue cards, and AI coaching can be replaced later without UI rewrites.
- Revisit Gemma 4 when Google publishes a stable iOS LiteRT-LM integration path, iOS allowlists/documentation explicitly include Gemma 4, and a real-device spike proves cold start, memory, latency, and battery are acceptable.

## Useful Links

- Google AI Edge Gallery App Store listing: https://apps.apple.com/us/app/google-ai-edge-gallery/id6749645337
- MediaPipe LLM Inference guide: https://ai.google.dev/edge/mediapipe/solutions/genai/llm_inference
- LiteRT-LM repository: https://github.com/google-ai-edge/LiteRT-LM
- Public Gallery issue on Gemma 4 LiteRT-LM iOS ambiguity: https://github.com/google-ai-edge/gallery/issues/692

