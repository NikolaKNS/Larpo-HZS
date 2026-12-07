import type { RequestHandler } from "express";

const WINDOW_MS = 60_000;

export function requestsPerMinute(maximum: number): RequestHandler {
  const counts = new Map<string, number>();
  let resetAt = 0;

  return (req, res, next) => {
    const now = Date.now();
    if (now >= resetAt) {
      counts.clear();
      resetAt = now + WINDOW_MS;
    }

    const address = req.ip ?? "unknown";
    const count = counts.get(address) ?? 0;
    if (count >= maximum) {
      res.set("Retry-After", String(Math.ceil((resetAt - now) / 1000)));
      res.status(429).json({ error: "Too many requests. Try again shortly." });
      return;
    }

    counts.set(address, count + 1);
    next();
  };
}
