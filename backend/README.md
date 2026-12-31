# NOVA AI backend

Node 20 server-side proxy between the iOS app and Groq. The Groq secret is read only from the server environment and is never shipped in the iOS app.

## Environment

- `GROQ_API_KEY`: required secret from your GroqCloud account.
- `GROQ_MODEL`: optional; defaults to `openai/gpt-oss-20b`.
- `PORT`: optional; defaults to `8787`.

## Run locally

```sh
npm start
```

Health check: `GET /health`. Chat: `POST /v1/chat` with JSON `{"message":"Привет"}`.

## Deploy

Deploy this folder as a Node 20 web service. Set `GROQ_API_KEY` as a secret environment variable in the hosting dashboard. Set the GitHub Actions repository variable `NOVA_API_BASE_URL` to the public HTTPS origin of the deployed service (no trailing slash), then run the iOS build workflow again.

## Production notes

The included in-memory IP limiter is a basic MVP guard, not a durable anti-abuse system: it resets on restart and does not coordinate across instances. Before a public launch, add persistent per-user quotas, abuse monitoring, privacy disclosures, and durable rate limiting. A shared provider account means all users share its quotas; the app owner is responsible for paid usage if the provider account is upgraded.
