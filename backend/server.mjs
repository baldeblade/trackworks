import http from "node:http";

const PORT = Number(process.env.PORT || 8787);
const API_KEY = process.env.GROQ_API_KEY;
const MODEL = process.env.GROQ_MODEL || "openai/gpt-oss-20b";
const WINDOW_MS = 60_000;
const MAX_PER_WINDOW = 8;
const MAX_MESSAGE_CHARS = 8_000;
const clients = new Map();

function send(res, status, payload) {
  res.writeHead(status, { "content-type": "application/json; charset=utf-8", "cache-control": "no-store", "access-control-allow-origin": "*", "access-control-allow-methods": "POST, GET, OPTIONS", "access-control-allow-headers": "content-type" });
  res.end(JSON.stringify(payload));
}

function readBody(req) {
  return new Promise((resolve, reject) => {
    let raw = "";
    req.on("data", chunk => { raw += chunk; if (raw.length > 32_000) { reject(new Error("Слишком большой запрос.")); req.destroy(); } });
    req.on("end", () => { try { resolve(JSON.parse(raw || "{}")); } catch { reject(new Error("Некорректный JSON.")); } });
    req.on("error", reject);
  });
}

function allowed(ip) {
  const now = Date.now(); const entry = clients.get(ip);
  if (!entry || now - entry.startedAt >= WINDOW_MS) { clients.set(ip, { startedAt: now, count: 1 }); return true; }
  if (entry.count >= MAX_PER_WINDOW) return false;
  entry.count += 1; return true;
}

const server = http.createServer(async (req, res) => {
  if (req.method === "OPTIONS") return send(res, 204, {});
  const path = new URL(req.url, "http://localhost").pathname;
  if (req.method === "GET" && path === "/health") return send(res, 200, { status: "ok", provider: "groq", model: MODEL });
  if (req.method !== "POST" || path !== "/v1/chat") return send(res, 404, { reply: "Маршрут не найден." });
  if (!API_KEY) return send(res, 503, { reply: "AI-сервер ещё не настроен: отсутствует ключ провайдера." });
  const ip = req.headers["x-forwarded-for"]?.split(",")[0]?.trim() || req.socket.remoteAddress || "unknown";
  if (!allowed(ip)) return send(res, 429, { reply: "Слишком много запросов. Подожди минуту и попробуй снова." });
  try {
    const body = await readBody(req);
    const message = typeof body.message === "string" ? body.message.trim() : "";
    if (!message) return send(res, 400, { reply: "Напиши сообщение." });
    if (message.length > MAX_MESSAGE_CHARS) return send(res, 413, { reply: "Сообщение слишком длинное." });
    const upstream = await fetch("https://api.groq.com/openai/v1/chat/completions", {
      method: "POST", headers: { authorization: "Bearer " + API_KEY, "content-type": "application/json" },
      body: JSON.stringify({ model: MODEL, messages: [{ role: "system", content: "Ты — NOVA, полезный, честный и дружелюбный AI-помощник. Отвечай на языке пользователя. Не выдумывай факты." }, { role: "user", content: message }], temperature: 0.7, max_tokens: 1200 }),
      signal: AbortSignal.timeout(60_000)
    });
    const data = await upstream.json().catch(() => ({}));
    if (!upstream.ok) { const detail = data?.error?.message || ("Провайдер вернул ошибку " + upstream.status + "."); return send(res, upstream.status === 429 ? 429 : 502, { reply: detail }); }
    const reply = data?.choices?.[0]?.message?.content;
    if (typeof reply !== "string" || !reply.trim()) return send(res, 502, { reply: "Модель вернула пустой ответ." });
    return send(res, 200, { reply: reply.trim() });
  } catch (error) {
    const message = error?.name === "TimeoutError" ? "Модель не ответила вовремя. Попробуй ещё раз." : "Не удалось связаться с AI-провайдером.";
    return send(res, 500, { reply: message });
  }
});
server.listen(PORT, "0.0.0.0", () => console.log("NOVA API listening on " + PORT + "; model=" + MODEL));
