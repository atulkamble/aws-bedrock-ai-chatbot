# System architecture

```mermaid
flowchart TD
  U[Browser] -->|HTTP lab / HTTPS production| F[Flask application on EC2]
  F -->|Boto3 Converse API| B[Amazon Bedrock Runtime]
  F -.instance profile.-> I[IAM role]
  F -.logs and metrics.-> C[CloudWatch]
  B --> M[Selected foundation model]
```

## Request path
1. Browser sends chat messages to `POST /chat`.
2. Flask validates message count, roles and lengths; history remains in the browser only.
3. Boto3 calls Bedrock Runtime `converse` with an explicit `maxTokens` limit.
4. The server returns model text and token usage. The browser renders output with `textContent` to prevent HTML injection.

## API contract
`GET /health` returns `{"status":"ok"}`.
`POST /chat` accepts `{"messages":[{"role":"user","text":"Explain S3"}]}`.
A successful response contains `response`, `model`, `usage`, and `stopReason`.
The server requires an alternating user/assistant conversation ending in a user message; at most 11 messages and 8000 characters per message.

## Current scope
No database, S3 upload, retrieval augmentation, agent tools, authentication or persistent chat is included. See [ROADMAP.md](ROADMAP.md) for future phases.
