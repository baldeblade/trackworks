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

Health check: `GET /health`. Chat: `POST /v1/chat` with a JSON body containing a `messages` array. Each item has `role` (`user` or `assistant`) and `content`. The app sends up to the latest 20 messages so NOVA can use the current conversation context.

## Deploy on Render

The repository root contains `render.yaml`. In Render, choose **New → Blueprint**, connect `baldeblade/trackworks`, and deploy the `nova-api` service on the Free plan. During setup, add your Groq API key as the secret value for `GROQ_API_KEY`. Never commit the key to GitHub or send it in chat.

After Render deploys, copy the service's HTTPS URL and add it in GitHub:
**Settings → Secrets and variables → Actions → Variables → New repository variable**
- Name: `NOVA_API_BASE_URL`
- Value: the Render service origin, for example `https://nova-api-xxxx.onrender.com` (no trailing slash).

Then run the **Build NOVA** workflow again so the URL is included in the iOS app.

Render's free service sleeps after 15 minutes without traffic and can take about a minute to wake up. This is suitable for testing, not guaranteed always-on production hosting.

## Production notes

The included in-memory IP limiter is a basic MVP guard, not a durable anti-abuse system: it resets on restart and does not coordinate across instances. Before a public launch, add persistent per-user quotas, abuse monitoring, privacy disclosures, and durable rate limiting. A shared provider account means all users share its quotas; the app owner is responsible for paid usage if the provider account is upgraded.