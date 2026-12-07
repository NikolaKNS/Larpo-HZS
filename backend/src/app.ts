import cors from "cors";
import express, { type NextFunction, type Request, type Response } from "express";
import type { Pool } from "pg";
import { paceSecPerKm, pathDistanceMeters, speedMps, type LatLng } from "../../shared/metrics.ts";
import { normalizeRunTitle, RUN_TITLE_LIMIT } from "../../shared/runs.ts";
import { requireRunner, runnerAuthRoutes } from "./auth.ts";
import { feedbackRouter } from "./feedback.ts";
import { gamificationView, syncGamification, syncGamificationInTransaction } from "./gamification.ts";
import { osrmRouteUrl, routeBetween, type OsrmRoute } from "./osrm.ts";
import { routePackPath } from "./seed.ts";
import { spectatorRouter } from "./spectator.ts";
import { CATEGORIES, runJson, userJson, type RunRow, type UserRow } from "./types.ts";
import { readFileSync } from "node:fs";

type Deps = {
  osrmUrl?: string;
  routeBetween?: (from: LatLng, to: LatLng) => Promise<OsrmRoute>;
};

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;

function likePattern(value: string): string {
  return `%${value.replace(/[\\%_]/g, (char) => `\\${char}`)}%`;
}

function readRouteMeta(): Record<string, unknown> {
  try {
    const pack = JSON.parse(readFileSync(routePackPath(), "utf8")) as { meta?: Record<string, unknown> };
    return pack.meta ?? {};
  } catch {
    return {
      approximation:
        "Staza nije učitana. Pokreni node scripts/build-routes.mjs pa ponovo seeduj bazu.",
    };
  }
}

async function recompute(pool: Pool, runId: string, movingTimeS: number) {
  const points = await pool.query<{ lat: number; lng: number }>(
    "SELECT lat, lng FROM run_points WHERE run_id = $1 ORDER BY seq",
    [runId],
  );
  const distanceM = pathDistanceMeters(points.rows.map((point) => ({ lat: point.lat, lng: point.lng })));
  const avgPace = paceSecPerKm(distanceM, movingTimeS);
  const avgSpeed = speedMps(distanceM, movingTimeS);
  await pool.query(
    `UPDATE runs
     SET distance_m = $2, moving_time_s = $3, avg_pace_sec_per_km = $4, avg_speed_mps = $5
     WHERE id = $1`,
    [runId, distanceM, movingTimeS, avgPace, avgSpeed],
  );
  return { distanceM, avgPace, avgSpeed };
}

export function createApp(pool: Pool, deps: Deps = {}) {
  const app = express();
  const listeners = new Set<(payload: unknown) => void>();
  const osrmUrl = deps.osrmUrl ?? process.env.OSRM_URL ?? "https://router.project-osrm.org";
  const directRoute = deps.routeBetween ?? ((from: LatLng, to: LatLng) => routeBetween(osrmUrl, from, to));
  const placeCache = new Map<string, { at: number; rows: { name: string; lat: number; lng: number; source: string }[] }>();

  function broadcast(payload: unknown) {
    for (const listener of listeners) listener(payload);
  }

  app.use(cors());
  app.use(express.json({ limit: "2mb" }));
  app.use("/api/spectator", spectatorRouter(pool));

  app.use("/api/auth", runnerAuthRoutes(pool));
  const requireUser = requireRunner(pool);
  app.use("/api/feedback", feedbackRouter(pool, requireUser));

  async function ownRun(userId: string, runId: string): Promise<RunRow | undefined> {
    if (!UUID.test(runId)) return undefined;
    const result = await pool.query<RunRow>("SELECT * FROM runs WHERE id = $1 AND user_id = $2", [runId, userId]);
    return result.rows[0];
  }

  app.get("/", (_req, res) => {
    res.json({ name: "Larpo", health: "/api/health" });
  });

  app.get("/api/health", async (_req, res, next) => {
    try {
      await pool.query("SELECT 1");
      res.json({ ok: true, service: "larpo" });
    } catch (error) {
      next(error);
    }
  });

  app.get("/api/me", requireUser, (req, res) => {
    res.set("Cache-Control", "no-store").json({ user: userJson(req.user!) });
  });

  app.get("/api/users/search", requireUser, async (req, res, next) => {
    try {
      const bib = String(req.query.bib ?? "").trim();
      const name = String(req.query.name ?? "").trim();
      if (!bib && !name) {
        res.status(400).json({ error: "Unesi startni broj ili ime." });
        return;
      }
      const result = await pool.query<UserRow>(
        `SELECT * FROM users
         WHERE id <> $1
           AND ($2 = '' OR bib_number = $2)
           AND ($3 = '' OR name ILIKE $3 ESCAPE '\\')
         ORDER BY bib_number
         LIMIT 20`,
        [req.user!.id, bib, name ? likePattern(name) : ""],
      );
      const friendRows = await pool.query<{ friend_id: string }>(
        "SELECT friend_id FROM friendships WHERE user_id = $1",
        [req.user!.id],
      );
      const friends = new Set(friendRows.rows.map((row) => row.friend_id));
      res.json({
        users: result.rows.map((user) => ({ ...userJson(user), isFriend: friends.has(user.id) })),
      });
    } catch (error) {
      next(error);
    }
  });

  app.get("/api/friends", requireUser, async (req, res, next) => {
    try {
      const result = await pool.query<UserRow & { updated_at: Date | null; lat: number | null; lng: number | null }>(
        `SELECT u.*, lp.updated_at, lp.lat, lp.lng
         FROM friendships f
         JOIN users u ON u.id = f.friend_id
         LEFT JOIN live_positions lp ON lp.user_id = u.id
         WHERE f.user_id = $1
         ORDER BY u.name`,
        [req.user!.id],
      );
      res.json({
        friends: result.rows.map((row) => ({
          ...userJson(row),
          lat: row.lat,
          lng: row.lng,
          updatedAt: row.updated_at,
        })),
      });
    } catch (error) {
      next(error);
    }
  });

  app.post("/api/friends", requireUser, async (req, res, next) => {
    try {
      const friendId = String(req.body?.friendId ?? "");
      if (!UUID.test(friendId) || friendId === req.user!.id) {
        res.status(400).json({ error: "Izaberi drugog trkača." });
        return;
      }
      const found = await pool.query("SELECT 1 FROM users WHERE id = $1", [friendId]);
      if (!found.rowCount) {
        res.status(404).json({ error: "Trkač nije pronađen." });
        return;
      }
      await pool.query(
        `INSERT INTO friendships (user_id, friend_id) VALUES ($1, $2), ($2, $1) ON CONFLICT DO NOTHING`,
        [req.user!.id, friendId],
      );
      const rewards = await syncGamification(pool, req.user!.id);
      res.status(201).json({ ok: true, newBadges: rewards.newBadges });
    } catch (error) {
      next(error);
    }
  });

  app.delete("/api/friends/:friendId", requireUser, async (req, res, next) => {
    try {
      await pool.query("DELETE FROM friendships WHERE (user_id = $1 AND friend_id = $2) OR (user_id = $2 AND friend_id = $1)", [
        req.user!.id,
        req.params.friendId,
      ]);
      res.json({ ok: true });
    } catch (error) {
      next(error);
    }
  });

  app.get("/api/friends/live", requireUser, async (req, res, next) => {
    try {
      const result = await pool.query(
        `SELECT u.id, u.name, u.bib_number, lp.lat, lp.lng, lp.speed_mps, lp.heading, lp.distance_m, lp.updated_at
         FROM friendships f
         JOIN users u ON u.id = f.friend_id
         JOIN live_positions lp ON lp.user_id = u.id
         WHERE f.user_id = $1
           AND lp.updated_at > NOW() - INTERVAL '6 hours'
         ORDER BY u.name`,
        [req.user!.id],
      );
      res.json({
        positions: result.rows.map((row) => ({
          userId: row.id,
          name: row.name,
          bibNumber: row.bib_number,
          lat: row.lat,
          lng: row.lng,
          speedMps: row.speed_mps,
          heading: row.heading,
          distanceM: row.distance_m,
          updatedAt: row.updated_at,
        })),
      });
    } catch (error) {
      next(error);
    }
  });

  app.post("/api/live", requireUser, async (req, res, next) => {
    try {
      const lat = Number(req.body?.lat);
      const lng = Number(req.body?.lng);
      if (!Number.isFinite(lat) || !Number.isFinite(lng) || Math.abs(lat) > 90 || Math.abs(lng) > 180) {
        res.status(400).json({ error: "Lokacija nije ispravna." });
        return;
      }
      const speed = Number.isFinite(Number(req.body?.speedMps)) ? Number(req.body.speedMps) : null;
      const heading = Number.isFinite(Number(req.body?.heading)) ? Number(req.body.heading) : null;
      await pool.query(
        `INSERT INTO live_positions (user_id, lat, lng, speed_mps, heading, updated_at)
         VALUES ($1, $2, $3, $4, $5, NOW())
         ON CONFLICT (user_id) DO UPDATE
           SET lat = EXCLUDED.lat, lng = EXCLUDED.lng, speed_mps = EXCLUDED.speed_mps,
               heading = EXCLUDED.heading, updated_at = NOW()`,
        [req.user!.id, lat, lng, speed, heading],
      );
      broadcast({ type: "tick" });
      res.json({ ok: true });
    } catch (error) {
      next(error);
    }
  });

  app.post("/api/runs", requireUser, async (req, res, next) => {
    try {
      const category = String(req.body?.category ?? "custom");
      const isDemo = typeof req.body?.isDemo === "boolean" ? req.body.isDemo : null;
      if (!CATEGORIES.includes(category as (typeof CATEGORIES)[number])) {
        res.status(400).json({ error: "Nepoznata distanca." });
        return;
      }
      const open = await pool.query<RunRow>(
        `SELECT * FROM runs
         WHERE user_id = $1 AND status IN ('active', 'paused')
           AND ($2::boolean IS NULL OR is_demo = $2)
         ORDER BY started_at DESC LIMIT 1`,
        [req.user!.id, isDemo],
      );
      if (open.rows[0]) {
        res.json({ run: runJson(open.rows[0]), resumed: true });
        return;
      }
      const created = await pool.query<RunRow>(
        `INSERT INTO runs (user_id, status, category, is_demo) VALUES ($1, 'active', $2, $3) RETURNING *`,
        [req.user!.id, category, Boolean(req.body?.isDemo)],
      );
      res.status(201).json({ run: runJson(created.rows[0]), resumed: false });
    } catch (error) {
      next(error);
    }
  });

  app.get("/api/runs", requireUser, async (req, res, next) => {
    try {
      const result = await pool.query<RunRow>(
        `SELECT * FROM runs WHERE user_id = $1 ORDER BY started_at DESC LIMIT 50`,
        [req.user!.id],
      );
      res.json({ runs: result.rows.map(runJson) });
    } catch (error) {
      next(error);
    }
  });

  app.get("/api/runs/:id", requireUser, async (req, res, next) => {
    try {
      const run = await ownRun(req.user!.id, req.params.id);
      if (!run) {
        res.status(404).json({ error: "Trka nije pronađena." });
        return;
      }
      const points = await pool.query(
        `SELECT seq, lat, lng, altitude_m, speed_mps, recorded_at
         FROM run_points WHERE run_id = $1 ORDER BY seq`,
        [run.id],
      );
      res.json({
        run: runJson(run),
        points: points.rows.map((point) => ({
          seq: point.seq,
          lat: point.lat,
          lng: point.lng,
          altitudeM: point.altitude_m,
          speedMps: point.speed_mps,
          recordedAt: point.recorded_at,
        })),
      });
    } catch (error) {
      next(error);
    }
  });

  app.patch("/api/runs/:id", requireUser, async (req, res, next) => {
    try {
      const title = normalizeRunTitle(req.body?.title);
      if (title === undefined) {
        res.status(400).json({ error: `Enter a run title up to ${RUN_TITLE_LIMIT} characters long.` });
        return;
      }
      if (!UUID.test(req.params.id)) {
        res.status(404).json({ error: "Run not found." });
        return;
      }
      const { rows: [run] } = await pool.query<RunRow>(
        "UPDATE runs SET title = $3 WHERE id = $1 AND user_id = $2 RETURNING *",
        [req.params.id, req.user!.id, title],
      );
      if (!run) {
        res.status(404).json({ error: "Run not found." });
        return;
      }
      res.json({ run: runJson(run) });
    } catch (error) {
      next(error);
    }
  });

  app.delete("/api/runs/:id", requireUser, async (req, res, next) => {
    try {
      const userId = req.user!.id;
      const run = await ownRun(userId, req.params.id);
      if (!run) {
        res.status(404).json({ error: "Run not found." });
        return;
      }
      if (run.status !== "completed") {
        res.status(409).json({ error: "Stop this run before deleting it." });
        return;
      }

      const client = await pool.connect();
      try {
        await client.query("BEGIN");
        const result = await client.query(
          "DELETE FROM runs WHERE id = $1 AND user_id = $2 AND status = 'completed'",
          [run.id, userId],
        );
        if (result.rowCount) await syncGamificationInTransaction(client, userId);
        await client.query("COMMIT");
      } catch (error) {
        await client.query("ROLLBACK");
        throw error;
      } finally {
        client.release();
      }
      res.sendStatus(204);
    } catch (error) {
      next(error);
    }
  });

  app.post("/api/runs/:id/points", requireUser, async (req, res, next) => {
    try {
      const run = await ownRun(req.user!.id, req.params.id);
      if (!run || run.status === "completed") {
        res.status(404).json({ error: "Nema aktivne trke." });
        return;
      }
      const incoming = Array.isArray(req.body?.points) ? req.body.points : [];
      if (incoming.length > 400) {
        res.status(400).json({ error: "Previše tačaka u jednom zahtevu." });
        return;
      }
      const clean = incoming
        .map((point: { lat?: unknown; lng?: unknown; altitudeM?: unknown; speedMps?: unknown; recordedAt?: unknown }) => ({
          lat: Number(point.lat),
          lng: Number(point.lng),
          altitudeM: Number.isFinite(Number(point.altitudeM)) ? Number(point.altitudeM) : null,
          speedMps: Number.isFinite(Number(point.speedMps)) ? Number(point.speedMps) : null,
          recordedAt: typeof point.recordedAt === "string" ? point.recordedAt : new Date().toISOString(),
        }))
        .filter((point: { lat: number; lng: number }) => Number.isFinite(point.lat) && Number.isFinite(point.lng) && Math.abs(point.lat) <= 90 && Math.abs(point.lng) <= 180);
      if (clean.length) {
        const maxSeq = await pool.query<{ max: number }>("SELECT COALESCE(MAX(seq), -1)::int AS max FROM run_points WHERE run_id = $1", [
          run.id,
        ]);
        let seq = maxSeq.rows[0].max;
        const params: unknown[] = [];
        const values = clean.map((point: { lat: number; lng: number; altitudeM: number | null; speedMps: number | null; recordedAt: string }) => {
          seq += 1;
          const base = params.length;
          params.push(run.id, seq, point.lat, point.lng, point.altitudeM, point.speedMps, point.recordedAt);
          return `($${base + 1}, $${base + 2}, $${base + 3}, $${base + 4}, $${base + 5}, $${base + 6}, $${base + 7})`;
        });
        await pool.query(
          `INSERT INTO run_points (run_id, seq, lat, lng, altitude_m, speed_mps, recorded_at) VALUES ${values.join(",")}`,
          params,
        );
        const last = clean[clean.length - 1];
        await pool.query(
          `INSERT INTO live_positions (user_id, lat, lng, speed_mps, heading, updated_at)
           VALUES ($1, $2, $3, $4, $5, NOW())
           ON CONFLICT (user_id) DO UPDATE
             SET lat = EXCLUDED.lat, lng = EXCLUDED.lng, speed_mps = EXCLUDED.speed_mps,
                 heading = EXCLUDED.heading, updated_at = NOW()`,
          [req.user!.id, last.lat, last.lng, last.speedMps, Number.isFinite(Number(req.body?.heading)) ? Number(req.body.heading) : null],
        );
        broadcast({ type: "tick" });
      }
      const moving = Number(req.body?.movingTimeS);
      const movingTimeS = Number.isFinite(moving) ? Math.max(0, Math.min(48 * 3600, Math.round(moving))) : run.moving_time_s;
      const metrics = await recompute(pool, run.id, movingTimeS);
      res.json({ ok: true, ...metrics });
    } catch (error) {
      next(error);
    }
  });

  app.post("/api/runs/:id/pause", requireUser, async (req, res, next) => {
    try {
      const run = await ownRun(req.user!.id, req.params.id);
      if (!run || run.status === "completed") {
        res.status(404).json({ error: "Nema aktivne trke." });
        return;
      }
      const updated = await pool.query<RunRow>("UPDATE runs SET status = 'paused' WHERE id = $1 RETURNING *", [run.id]);
      res.json({ run: runJson(updated.rows[0]) });
    } catch (error) {
      next(error);
    }
  });

  app.post("/api/runs/:id/resume", requireUser, async (req, res, next) => {
    try {
      const run = await ownRun(req.user!.id, req.params.id);
      if (!run || run.status === "completed") {
        res.status(404).json({ error: "Nema aktivne trke." });
        return;
      }
      const updated = await pool.query<RunRow>(
        `UPDATE runs SET status = 'active', spectator_sharing_since = CASE
           WHEN status = 'paused' AND spectator_sharing_since IS NOT NULL THEN NOW()
           ELSE spectator_sharing_since END
         WHERE id = $1 RETURNING *`,
        [run.id],
      );
      res.json({ run: runJson(updated.rows[0]) });
    } catch (error) {
      next(error);
    }
  });

  app.put("/api/runs/:id/spectator-sharing", requireUser, async (req, res, next) => {
    try {
      const { enabled } = req.body ?? {};
      if (!UUID.test(req.params.id) || typeof enabled !== "boolean") {
        res.status(400).json({ error: "Choose whether to share this run's live location." });
        return;
      }

      const { rows: [run] } = await pool.query<RunRow>(
        `UPDATE runs SET spectator_sharing_since = CASE
           WHEN $3 THEN COALESCE(spectator_sharing_since, NOW()) ELSE NULL END
         WHERE id = $1 AND user_id = $2 AND NOT is_demo
           AND (status = 'active' OR (status = 'paused' AND NOT $3))
         RETURNING *`,
        [req.params.id, req.user!.id, enabled],
      );
      if (!run) {
        res.status(404).json({ error: "Start a GPS run to share your live location." });
        return;
      }
      res.json({ run: runJson(run) });
    } catch (error) {
      next(error);
    }
  });

  app.post("/api/runs/:id/stop", requireUser, async (req, res, next) => {
    try {
      const run = await ownRun(req.user!.id, req.params.id);
      if (!run) {
        res.status(404).json({ error: "Trka nije pronađena." });
        return;
      }
      if (run.status === "completed") {
        res.json({ run: runJson(run), newBadges: [], xp: req.user!.xp });
        return;
      }
      const before = await pool.query<{ xp: number }>("SELECT xp FROM users WHERE id = $1", [req.user!.id]);
      const moving = Number(req.body?.movingTimeS);
      const movingTimeS = Number.isFinite(moving) ? Math.max(0, Math.min(48 * 3600, Math.round(moving))) : run.moving_time_s;
      const steps = Number.isFinite(Number(req.body?.steps)) ? Math.max(0, Math.round(Number(req.body.steps))) : run.steps;
      await recompute(pool, run.id, movingTimeS);
      const updated = await pool.query<RunRow>(
        `UPDATE runs SET status = 'completed', ended_at = NOW(), steps = $2,
           spectator_sharing_since = NULL WHERE id = $1 RETURNING *`,
        [run.id, steps],
      );
      const rewards = await syncGamification(pool, req.user!.id);
      res.json({
        run: runJson(updated.rows[0]),
        newBadges: rewards.newBadges,
        xp: rewards.xp,
        xpGained: rewards.xp - (before.rows[0]?.xp ?? 0),
        level: rewards.level,
      });
    } catch (error) {
      next(error);
    }
  });

  app.get("/api/leaderboard", requireUser, async (req, res, next) => {
    try {
      const scope = String(req.query.scope ?? "overall");
      const category = String(req.query.category ?? "all");
      const params: unknown[] = [];
      let friendFilter = "";
      if (scope === "friends") {
        params.push(req.user!.id);
        friendFilter = `AND (u.id = $1 OR u.id IN (SELECT friend_id FROM friendships WHERE user_id = $1))`;
      }
      if (category === "all") {
        const result = await pool.query(
          `SELECT u.id, u.name, u.bib_number, u.level,
                  COALESCE(SUM(r.distance_m), 0) AS distance_m,
                  COUNT(r.id)::int AS runs,
                  MIN(r.avg_pace_sec_per_km) FILTER (WHERE r.distance_m >= 1000) AS best_pace
           FROM users u
           JOIN runs r ON r.user_id = u.id AND r.status = 'completed'
           WHERE TRUE ${friendFilter}
           GROUP BY u.id
           ORDER BY distance_m DESC
           LIMIT 50`,
          params,
        );
        res.json({
          scope,
          category,
          ranking: "distance",
          rows: result.rows.map((row, index) => ({
            rank: index + 1,
            userId: row.id,
            name: row.name,
            bibNumber: row.bib_number,
            level: row.level,
            distanceM: Number(row.distance_m),
            runs: row.runs,
            bestPaceSecPerKm: row.best_pace == null ? null : Number(row.best_pace),
            movingTimeS: null,
            me: row.id === req.user!.id,
          })),
        });
        return;
      }
      if (!CATEGORIES.includes(category as (typeof CATEGORIES)[number])) {
        res.status(400).json({ error: "Nepoznata distanca." });
        return;
      }
      params.push(category);
      const categoryParam = `$${params.length}`;
      const result = await pool.query(
        `SELECT u.id, u.name, u.bib_number, u.level, r.distance_m, r.moving_time_s, r.avg_pace_sec_per_km
         FROM users u
         JOIN LATERAL (
           SELECT distance_m, moving_time_s, avg_pace_sec_per_km
           FROM runs
           WHERE user_id = u.id AND status = 'completed' AND category = ${categoryParam}
           ORDER BY moving_time_s ASC, distance_m DESC
           LIMIT 1
         ) r ON TRUE
         WHERE TRUE ${friendFilter}
         ORDER BY r.moving_time_s ASC
         LIMIT 50`,
        params,
      );
      res.json({
        scope,
        category,
        ranking: "time",
        rows: result.rows.map((row, index) => ({
          rank: index + 1,
          userId: row.id,
          name: row.name,
          bibNumber: row.bib_number,
          level: row.level,
          distanceM: Number(row.distance_m),
          movingTimeS: row.moving_time_s,
          bestPaceSecPerKm: row.avg_pace_sec_per_km == null ? null : Number(row.avg_pace_sec_per_km),
          me: row.id === req.user!.id,
        })),
      });
    } catch (error) {
      next(error);
    }
  });

  app.get("/api/gamification", requireUser, async (req, res, next) => {
    try {
      res.json(await gamificationView(pool, req.user!.id));
    } catch (error) {
      next(error);
    }
  });

  app.get("/api/route", async (_req, res, next) => {
    try {
      const courses = await pool.query(
        `SELECT id, name, official_distance_m, measured_distance_m, geojson FROM courses ORDER BY id`,
      );
      const pois = await pool.query(
        `SELECT id, course_id, name, kind, lat, lng, km, description
         FROM pois ORDER BY course_id, kind, km NULLS LAST, id`,
      );
      res.json({
        meta: readRouteMeta(),
        courses: courses.rows.map((row) => ({
          id: row.id,
          name: row.name,
          officialDistanceM: row.official_distance_m,
          measuredDistanceM: row.measured_distance_m,
          geojson: row.geojson,
        })),
        pois: pois.rows.map((row) => ({
          id: row.id,
          courseId: row.course_id,
          name: row.name,
          kind: row.kind,
          lat: row.lat,
          lng: row.lng,
          km: row.km,
          description: row.description,
        })),
      });
    } catch (error) {
      next(error);
    }
  });

  app.get("/api/places", async (req, res, next) => {
    try {
      const q = String(req.query.q ?? "").trim();
      if (q.length < 2) {
        res.status(400).json({ error: "Unesi bar dva slova." });
        return;
      }
      const local = await pool.query(
        `SELECT name, kind, lat, lng, km, description, course_id
         FROM pois
         WHERE name ILIKE $1 ESCAPE '\\' OR description ILIKE $1 ESCAPE '\\'
         ORDER BY kind, km NULLS LAST
         LIMIT 12`,
        [likePattern(q)],
      );
      const key = q.toLocaleLowerCase("sr");
      const cached = placeCache.get(key);
      let remote: { name: string; lat: number; lng: number; source: string }[] = [];
      if (cached && Date.now() - cached.at < 10 * 60 * 1000) {
        remote = cached.rows;
      } else {
        try {
          const url = `https://nominatim.openstreetmap.org/search?format=jsonv2&limit=5&countrycodes=rs&q=${encodeURIComponent(`${q}, Beograd`)}`;
          const response = await fetch(url, {
            headers: { "User-Agent": "Larpo/1.0 (Belgrade marathon app)" },
            signal: AbortSignal.timeout(8000),
          });
          if (response.ok) {
            const body = (await response.json()) as { display_name: string; lat: string; lon: string }[];
            remote = body.map((item) => ({
              name: item.display_name,
              lat: Number(item.lat),
              lng: Number(item.lon),
              source: "nominatim",
            }));
            placeCache.set(key, { at: Date.now(), rows: remote });
          }
        } catch {
          remote = [];
        }
      }
      res.json({
        places: [
          ...local.rows.map((row) => ({
            name: row.name,
            lat: row.lat,
            lng: row.lng,
            kind: row.kind,
            km: row.km,
            courseId: row.course_id,
            description: row.description,
            source: "route",
          })),
          ...remote.map((row) => ({ ...row, kind: "place", km: null, courseId: null, description: "" })),
        ],
      });
    } catch (error) {
      next(error);
    }
  });

  app.get("/api/directions", async (req, res, next) => {
    try {
      const from = { lat: Number(req.query.fromLat), lng: Number(req.query.fromLng) };
      const to = { lat: Number(req.query.toLat), lng: Number(req.query.toLng) };
      for (const point of [from, to]) {
        if (!Number.isFinite(point.lat) || !Number.isFinite(point.lng)) {
          res.status(400).json({ error: "Nedostaju koordinate." });
          return;
        }
      }
      const route = await directRoute(from, to);
      res.json({ ...route, url: osrmRouteUrl(osrmUrl, from, to) });
    } catch (error) {
      const message = error instanceof Error ? error.message : "Ruta nije dostupna.";
      res.status(502).json({ error: message });
    }
  });

  app.use((error: unknown, _req: Request, res: Response, _next: NextFunction) => {
    console.error(error);
    if (!res.headersSent) res.status(500).json({ error: "Neočekivana greška na serveru." });
  });

  return {
    app,
    broadcast,
    addListener(listener: (payload: unknown) => void) {
      listeners.add(listener);
      return () => listeners.delete(listener);
    },
  };
}
