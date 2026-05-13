# Mabuo Local Gemma Integration

Mabuo now has a local AI lane in the meal scan router, but the production app does not bundle a Gemma model yet.

## Current Router

```text
Photo
→ Mabuo lightweight local estimate
→ Food Memory match
→ optional local Gemma client
→ Anthropic cloud
→ optional OpenAI fallback
→ user confirms/edits
→ Food Memory learns baseline
```

## Why Gemma Is Not Bundled Yet

Gemma on iOS needs two pieces:

1. A supported model file, usually a quantized `.bin`, `.task`, `.litertlm`, or `.tflite` artifact.
2. An iOS runtime such as MediaPipe GenAI or LiteRT/LiteRT-LM.

The current app is a standard Xcode project. Google's older iOS LLM guide uses CocoaPods with `MediaPipeTasksGenAI` and a downloaded model file. The docs also mark that MediaPipe LLM API as deprecated in favor of LiteRT-LM, so the safest Mabuo path is to keep our local model boundary stable while the runtime choice is finalized.

## Implemented In This Pass

- `MealAIProviderPreference.local` now appears as `Local/Gemma`.
- `LocalAIModelManager` checks for a local model file in the app bundle or Application Support.
- `GemmaLocalMealEstimateClient` exists behind the same router boundary as cloud providers.
- If local Gemma is selected but no model/runtime is available, Mabuo falls back to a saveable local estimate and labels the reason.
- The Mabuo System panel shows the local model status.

## Next Runtime Step

When we choose the exact runtime:

1. Add the runtime dependency.
2. Put the model file in the app bundle or download it into:

```text
Application Support/Mabuo/LocalModels
```

3. Replace `GemmaLocalMealEstimateClient.estimateMeal` with the runtime call.
4. Parse model JSON into `MealVisualEstimate`.
5. Run on iPhone 15 Pro Max for speed, heat, memory, and battery.

## Important Meal Scan Note

Most current iOS Gemma runtime examples are text-to-text. For real photo nutrition, Mabuo still needs either:

- a local vision model that turns the image into food labels first, then Gemma reasons over those labels, or
- a multimodal on-device model/runtime that supports image input reliably on iOS.

Until then, the best working product behavior remains:

```text
Food Memory + lightweight local estimate + cloud verification for new/uncertain meals.
```
