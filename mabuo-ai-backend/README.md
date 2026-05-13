# Mabuo AI Backend

Tiny Vercel backend for private meal photo estimates. The iPhone app sends a base64 meal photo here; provider keys stay in Vercel environment variables and never ship inside the app.

## Environment

Set at least Anthropic:

```bash
vercel env add ANTHROPIC_API_KEY
```

Optional OpenAI fallback:

```bash
vercel env add OPENAI_API_KEY
```

Optional model overrides:

```bash
vercel env add ANTHROPIC_MODEL
vercel env add ANTHROPIC_OPUS_MODEL
vercel env add OPENAI_MODEL
```

## Run

```bash
npm install
npm run typecheck
npx vercel dev
```

## Deploy

```bash
npx vercel
npx vercel --prod
```

Endpoint:

```text
POST /api/meal-estimate
```
