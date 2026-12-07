import { Router } from "express";
import type { Pool } from "pg";
import { requestsPerMinute } from "./rateLimit.ts";

function normalizedName(name: string) {
  return name.trim().replace(/\s+/g, " ").normalize("NFC").toLocaleLowerCase("sr");
}

export function spectatorRouter(pool: Pool) {
  const router = Router();

  router.use((_req, res, next) => {
    res.set("Cache-Control", "no-store");
    next();
  });

  router.post("/live", requestsPerMinute(300), async (req, res, next) => {
    const name = typeof req.body?.name === "string" ? req.body.name.trim() : "";
    const bib = typeof req.body?.bibNumber === "string" ? req.body.bibNumber.trim() : "";
    if (name.length < 2 || name.length > 80 || !/^\d{1,6}$/.test(bib)) {
      res.status(400).json({ error: "Enter the runner's full name and a 1–6 digit bib number." });
      return;
    }

    try {
      const { rows: [row] } = await pool.query<{ name: string; lat: number; lng: number; updated_at: Date }>(
        `SELECT u.name, point.lat, point.lng, point.recorded_at AS updated_at
         FROM users u
         JOIN runs r ON r.user_id = u.id
         JOIN LATERAL (
           SELECT lat, lng, recorded_at FROM run_points
           WHERE run_id = r.id
             AND recorded_at >= r.spectator_sharing_since
             AND recorded_at > NOW() - INTERVAL '90 seconds'
             AND recorded_at <= NOW() + INTERVAL '15 seconds'
           ORDER BY recorded_at DESC
           LIMIT 1
         ) point ON TRUE
         WHERE u.bib_number = $1
           AND r.status = 'active' AND NOT r.is_demo
         ORDER BY point.recorded_at DESC
         LIMIT 1`,
        [bib],
      );
      const position = row && normalizedName(row.name) === normalizedName(name)
        ? { lat: row.lat, lng: row.lng, updatedAt: row.updated_at }
        : null;
      res.json({ position });
    } catch (error) {
      next(error);
    }
  });

  return router;
}
