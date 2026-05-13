import type { VercelRequest, VercelResponse } from "@vercel/node";

type ProviderPreference = "auto" | "local" | "anthropic" | "openAI";
type ProviderSource = "localFallback" | "anthropic" | "openAI";

type MealMemoryHint = {
  title: string;
  detectedFoods: string[];
  calories: number;
  protein: number;
  carbs: number;
  fat: number;
};

type MealEstimateRequest = {
  imageBase64: string;
  mealSlot: string;
  preferredProvider?: ProviderPreference;
  memoryHints?: MealMemoryHint[];
};

type MealEstimateResponse = {
  title: string;
  detectedFoods: string[];
  calories: number;
  protein: number;
  carbs: number;
  fat: number;
  confidence: number;
  assumptions: string[];
  provider: ProviderSource;
  providerModel: string;
};

const estimateSchema = {
  type: "object",
  additionalProperties: false,
  properties: {
    title: { type: "string" },
    detectedFoods: { type: "array", items: { type: "string" } },
    calories: { type: "integer" },
    protein: { type: "integer" },
    carbs: { type: "integer" },
    fat: { type: "integer" },
    confidence: { type: "number" },
    assumptions: { type: "array", items: { type: "string" } }
  },
  required: ["title", "detectedFoods", "calories", "protein", "carbs", "fat", "confidence", "assumptions"]
};

export default async function handler(req: VercelRequest, res: VercelResponse) {
  setCors(res);

  if (req.method === "OPTIONS") {
    return res.status(204).end();
  }

  if (req.method !== "POST") {
    return res.status(405).json({ error: "Use POST /api/meal-estimate" });
  }

  try {
    const body = parseBody(req.body);
    const imageBase64 = stripDataUrl(body.imageBase64 ?? "");

    if (!imageBase64) {
      return res.status(400).json({ error: "imageBase64 is required" });
    }

    const providerOrder = providerOrderFor(body.preferredProvider ?? "auto");
    if (providerOrder.length === 0) {
      return res.status(400).json({ error: "Local estimates run on-device, not on this backend." });
    }

    const prompt = buildPrompt(body.mealSlot, body.memoryHints ?? []);
    const errors: string[] = [];

    for (const provider of providerOrder) {
      try {
        if (provider === "anthropic" && process.env.ANTHROPIC_API_KEY) {
          const providerModel = process.env.ANTHROPIC_MODEL ?? "claude-sonnet-4-5-20250929";
          const estimate = await estimateWithAnthropic({ imageBase64, prompt, model: providerModel });
          return res.status(200).json(normalizeEstimate(estimate, "anthropic", providerModel));
        }

        if (provider === "openAI" && process.env.OPENAI_API_KEY) {
          const providerModel = process.env.OPENAI_MODEL ?? "gpt-4.1-mini";
          const estimate = await estimateWithOpenAI({ imageBase64, prompt, model: providerModel });
          return res.status(200).json(normalizeEstimate(estimate, "openAI", providerModel));
        }
      } catch (error) {
        errors.push(`${provider}: ${error instanceof Error ? error.message : "unknown provider error"}`);
      }
    }

    return res.status(503).json({
      error: "No configured meal AI provider could complete the estimate.",
      details: errors
    });
  } catch (error) {
    return res.status(500).json({
      error: error instanceof Error ? error.message : "Meal estimate failed"
    });
  }
}

function setCors(res: VercelResponse) {
  res.setHeader("Access-Control-Allow-Origin", "*");
  res.setHeader("Access-Control-Allow-Methods", "POST, OPTIONS");
  res.setHeader("Access-Control-Allow-Headers", "Content-Type");
}

function parseBody(body: unknown): MealEstimateRequest {
  if (typeof body === "string") {
    return JSON.parse(body) as MealEstimateRequest;
  }
  return (body ?? {}) as MealEstimateRequest;
}

function stripDataUrl(value: string) {
  return value.replace(/^data:image\/[a-zA-Z0-9.+-]+;base64,/, "").trim();
}

function providerOrderFor(preference: ProviderPreference): Array<"anthropic" | "openAI"> {
  switch (preference) {
    case "anthropic":
      return ["anthropic"];
    case "openAI":
      return ["openAI"];
    case "local":
      return [];
    case "auto":
    default:
      return ["anthropic", "openAI"];
  }
}

function buildPrompt(mealSlot: string, memoryHints: MealMemoryHint[]) {
  const memoryText = memoryHints.length
    ? `Known meals for this user:\n${memoryHints.map((hint) => `- ${hint.title}: ${hint.calories} cal, ${hint.protein}g protein, ${hint.carbs}g carbs, ${hint.fat}g fat. Foods: ${hint.detectedFoods.join(", ")}`).join("\n")}`
    : "No known meal memory hints were provided.";

  return [
    "You are Mabuo's nutrition estimation layer for a body recomposition app.",
    "Estimate visible food only. Be useful, conservative, and honest about uncertainty.",
    "Return strict JSON only with this shape: title, detectedFoods, calories, protein, carbs, fat, confidence, assumptions.",
    "Use integer grams for macros and integer calories. Confidence must be 0 to 1.",
    `Meal slot: ${mealSlot}.`,
    memoryText
  ].join("\n\n");
}

async function estimateWithAnthropic(input: { imageBase64: string; prompt: string; model: string }) {
  const response = await fetch("https://api.anthropic.com/v1/messages", {
    method: "POST",
    headers: {
      "content-type": "application/json",
      "x-api-key": process.env.ANTHROPIC_API_KEY ?? "",
      "anthropic-version": "2023-06-01"
    },
    body: JSON.stringify({
      model: input.model,
      max_tokens: 900,
      temperature: 0.1,
      messages: [
        {
          role: "user",
          content: [
            { type: "text", text: input.prompt },
            {
              type: "image",
              source: {
                type: "base64",
                media_type: "image/jpeg",
                data: input.imageBase64
              }
            }
          ]
        }
      ]
    })
  });

  if (!response.ok) {
    throw new Error(await response.text());
  }

  const payload = await response.json() as { content?: Array<{ type: string; text?: string }> };
  const text = payload.content?.find((item) => item.type === "text")?.text ?? "";
  return parseEstimateJSON(text);
}

async function estimateWithOpenAI(input: { imageBase64: string; prompt: string; model: string }) {
  const response = await fetch("https://api.openai.com/v1/responses", {
    method: "POST",
    headers: {
      "content-type": "application/json",
      authorization: `Bearer ${process.env.OPENAI_API_KEY ?? ""}`
    },
    body: JSON.stringify({
      model: input.model,
      input: [
        {
          role: "user",
          content: [
            { type: "input_text", text: input.prompt },
            { type: "input_image", image_url: `data:image/jpeg;base64,${input.imageBase64}` }
          ]
        }
      ],
      text: {
        format: {
          type: "json_schema",
          name: "meal_visual_estimate",
          schema: estimateSchema,
          strict: true
        }
      }
    })
  });

  if (!response.ok) {
    throw new Error(await response.text());
  }

  const payload = await response.json() as {
    output_text?: string;
    output?: Array<{ content?: Array<{ text?: string }> }>;
  };
  const text = payload.output_text ?? payload.output?.flatMap((item) => item.content ?? []).find((item) => item.text)?.text ?? "";
  return parseEstimateJSON(text);
}

function parseEstimateJSON(text: string) {
  const trimmed = text.trim();
  const jsonText = trimmed.startsWith("{")
    ? trimmed
    : trimmed.slice(trimmed.indexOf("{"), trimmed.lastIndexOf("}") + 1);

  if (!jsonText) {
    throw new Error("Provider did not return JSON.");
  }

  return JSON.parse(jsonText) as Partial<MealEstimateResponse>;
}

function normalizeEstimate(
  estimate: Partial<MealEstimateResponse>,
  provider: ProviderSource,
  providerModel: string
): MealEstimateResponse {
  return {
    title: safeString(estimate.title, "AI Meal Estimate"),
    detectedFoods: safeStringArray(estimate.detectedFoods).slice(0, 8),
    calories: clampInt(estimate.calories, 0, 5000),
    protein: clampInt(estimate.protein, 0, 400),
    carbs: clampInt(estimate.carbs, 0, 800),
    fat: clampInt(estimate.fat, 0, 300),
    confidence: clampNumber(estimate.confidence, 0, 1),
    assumptions: safeStringArray(estimate.assumptions).slice(0, 6),
    provider,
    providerModel
  };
}

function safeString(value: unknown, fallback: string) {
  return typeof value === "string" && value.trim() ? value.trim() : fallback;
}

function safeStringArray(value: unknown) {
  if (!Array.isArray(value)) {
    return [];
  }
  return value.filter((item): item is string => typeof item === "string" && item.trim().length > 0).map((item) => item.trim());
}

function clampInt(value: unknown, min: number, max: number) {
  const number = Number(value);
  if (!Number.isFinite(number)) {
    return min;
  }
  return Math.round(Math.min(max, Math.max(min, number)));
}

function clampNumber(value: unknown, min: number, max: number) {
  const number = Number(value);
  if (!Number.isFinite(number)) {
    return min;
  }
  return Math.min(max, Math.max(min, number));
}
