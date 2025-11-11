# Backend generation request (FastAPI + Vercel) — instructions for the assistant

Goal

- Create a small stateless Python backend (FastAPI) to proxy prompts to the Gemini model API and return a single final response to the Flutter app.
- Deployable to Vercel Serverless Functions (python runtime) or similar platform.
- Keep secrets (GEMINI API key) in environment variables — do NOT embed secrets in code.

High-level requirements

- Language & framework: Python 3.9+ with FastAPI.
- Endpoint: POST /api/v1/ai/reply
  - Request JSON: { "prompt": string, "max_tokens": int (optional), "metadata": { ... } (optional) }
  - Response JSON (200): { "id": string, "reply": string, "model": "gemini/\*", "usage": { "prompt_tokens": int?, "completion_tokens": int? } }
  - Error responses: standard HTTP status codes with JSON { "error": "message" }.
- Stateless, single‑prompt calls (no server-side conversation storage).
- No streaming — return the full final response.
- CORS enabled so Flutter web can call the API.
- Read GEMINI API key from env var GEMINI_API_KEY.
- Basic input validation and size limits.
- Minimal in-memory rate limiting per IP (simple token bucket or fixed window, e.g., 60 req/min).
- Logging of requests (request id, latency); do not log secrets.

Security & deployment

- Provide .env.example listing required env vars:
  - GEMINI_API_KEY=your_key_here
  - OPTIONAL: RATE_LIMIT_PER_MIN=60
- Provide vercel.json configured to run Python serverless function (e.g. functions/api/\*.py runtime python3.9).
- Use environment variables on Vercel for GEMINI_API_KEY (do not commit actual keys).
- Recommend regenerating any keys you exposed earlier.

Integration with Gemini

- Use Gemini API endpoint you will provide (if you don't provide, use placeholder and document where to substitute).
- Typical call (placeholder example — replace with your provider's actual endpoint and payload):
  - POST https://api.gemini.example/v1/respond
  - Headers: Authorization: Bearer <GEMINI_API_KEY>, Content-Type: application/json
  - Body: { "model": "gemini-1", "prompt": "<prompt>", "max_tokens": 512 }
- Backend should forward prompt and return the model's text result as reply.

Deliverables (files to create)

- requirements.txt (fastapi, uvicorn, httpx, python-dotenv, any rate-limit lib optional)
- vercel.json (function route config)
- api/**init**.py
- api/main.py (FastAPI app, mounts routes)
- api/handlers.py (POST /api/v1/ai/reply implementation)
- api/gemini_client.py (small wrapper for calling Gemini API; abstracts URL and headers)
- .env.example
- README.md (usage + deploy instructions + sample curl)
- tests/test_handlers.py (basic unit test for the reply route using TestClient and mocking Gemini client)

Behavior details

- Input validation:
  - prompt: required, non-empty, max length 8000 chars
  - max_tokens: optional, <= 2048
- Rate limiting:
  - Respect RATE_LIMIT_PER_MIN env var (default 60)
  - On limit hit, return 429 with JSON { "error": "rate_limit_exceeded" }
- Timeouts:
  - Call Gemini with a reasonable timeout (e.g., 20s) and return 504 on upstream timeout.
- Errors:
  - Map Gemini API errors to 502/503 appropriately; include minimal error message in JSON.

Example request & response

- Request:
  POST /api/v1/ai/reply
  Body:
  {
  "prompt": "Write a short haiku about autumn.",
  "max_tokens": 60
  }
- Successful response:
  {
  "id": "req-20251015-abc123",
  "reply": "Crisp leaves on the ground\nAmber winds whisper softly\nAutumn breathes in gold",
  "model": "gemini-1",
  "usage": { "prompt_tokens": 8, "completion_tokens": 18 }
  }

Testing & local run

- `pip install -r requirements.txt`
- `uvicorn api.main:app --host 0.0.0.0 --port 8000`
- Use `curl` or Postman to test endpoint.
- Unit tests using pytest should mock `api.gemini_client.GeminiClient.call()`.

What I expect you to push here (in the backend repo) before I generate code

- Confirm the Gemini API base URL and model name (or say "use placeholder").
- Confirm you will set GEMINI_API_KEY in Vercel environment when deploying.
- Confirm Vercel is the target (I will produce vercel.json for python runtime).
- Decide if you want IP-based rate limiting only or also API-key auth for clients (optional).

If you want me to proceed now

- Reply "GENERATE BACKEND (FastAPI, Vercel)" and paste the Gemini API details (endpoint URL and model name).
- I will then produce the full backend file tree and code tailored to those details.

Notes & security reminder

- Do NOT paste real API keys in this repo or chat. If you already posted a key, revoke/regenerate it immediately and replace it with a new secret stored only in Vercel environment variables.
- This backend stores no user credentials — Flutter auth remains client-side for now; you can extend the backend later to handle accounts or token-based auth.
