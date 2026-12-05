import { readFile } from "node:fs/promises";
import path from "node:path";
import { fileURLToPath } from "node:url";
import type { Pool } from "pg";
import { pathDistanceMeters, sampleEvery, sliceToDistance, type LatLng } from "../../shared/metrics.ts";
import { seedBadges, syncGamification } from "./gamification.ts";

type Pack = {
  courses: {
    id: string;
    name: string;
    officialDistanceM: number;
    measuredDistanceM: number;
    geojson: { coordinates: [number, number][] };
  }[];
  pois: {
    courseId: string;
    name: string;
    kind: string;
    lat: number;
    lng: number;
    km: number | null;
    description: string;
  }[];
};

export function routePackPath(): string {
  return path.join(path.dirname(fileURLToPath(import.meta.url)), "../../shared/route.json");
}

async function readPack(): Promise<Pack | null> {
  try {
    return JSON.parse(await readFile(routePackPath(), "utf8")) as Pack;
  } catch {
    return null;
  }
}

function lineOf(pack: Pack, id: string): LatLng[] {
  const course = pack.courses.find((item) => item.id === id);
  if (!course) return [];
  return course.geojson.coordinates.map(([lng, lat]) => ({ lat, lng }));
}

export async function seedCourses(pool: Pool): Promise<void> {
  const pack = await readPack();
  if (!pack) {
    console.warn("shared/route.json is missing. Run: node scripts/build-routes.mjs");
    return;
  }
  for (const course of pack.courses) {
    await pool.query(
      `INSERT INTO courses (id, name, official_distance_m, measured_distance_m, geojson)
       VALUES ($1, $2, $3, $4, $5::jsonb)
       ON CONFLICT (id) DO UPDATE
         SET name = EXCLUDED.name,
             official_distance_m = EXCLUDED.official_distance_m,
             measured_distance_m = EXCLUDED.measured_distance_m,
             geojson = EXCLUDED.geojson`,
      [course.id, course.name, course.officialDistanceM, course.measuredDistanceM, JSON.stringify(course.geojson)],
    );
  }
  await pool.query("DELETE FROM pois");
  for (const poi of pack.pois) {
    await pool.query(
      `INSERT INTO pois (course_id, name, kind, lat, lng, km, description)
       VALUES ($1, $2, $3, $4, $5, $6, $7)`,
      [poi.courseId, poi.name, poi.kind, poi.lat, poi.lng, poi.km, poi.description],
    );
  }
}

type PlannedRun = {
  category: "5k" | "10k" | "half" | "marathon" | "custom";
  courseId: string;
  meters: number | null;
  paceSecPerKm: number;
  daysAgo: number;
  hour: number;
};

type Athlete = {
  name: string;
  bib: string;
  simulated?: { speedMps: number; distanceM: number };
  runs: PlannedRun[];
};

const ATHLETES: Athlete[] = [
  {
    name: "Ana Petrović",
    bib: "1042",
    runs: [
      { category: "custom", courseId: "marathon", meters: 3200, paceSecPerKm: 360, daysAgo: 2, hour: 18 },
      { category: "custom", courseId: "marathon", meters: 4400, paceSecPerKm: 360, daysAgo: 1, hour: 19 },
    ],
  },
  {
    name: "Marko Jović",
    bib: "7",
    simulated: { speedMps: 4.9, distanceM: 28000 },
    runs: [{ category: "marathon", courseId: "marathon", meters: null, paceSecPerKm: 253, daysAgo: 20, hour: 8 }],
  },
  {
    name: "Jelena Ilić",
    bib: "221",
    simulated: { speedMps: 3.9, distanceM: 15000 },
    runs: [{ category: "half", courseId: "half", meters: null, paceSecPerKm: 262, daysAgo: 18, hour: 9 }],
  },
  {
    name: "Stefan Nikolić",
    bib: "88",
    runs: [{ category: "5k", courseId: "5k", meters: null, paceSecPerKm: 238, daysAgo: 6, hour: 17 }],
  },
  {
    name: "Mia Kovač",
    bib: "315",
    runs: [{ category: "10k", courseId: "10k", meters: null, paceSecPerKm: 290, daysAgo: 8, hour: 18 }],
  },
  {
    name: "Luka Stojanović",
    bib: "1001",
    simulated: { speedMps: 3.3, distanceM: 8000 },
    runs: [{ category: "marathon", courseId: "marathon", meters: null, paceSecPerKm: 315, daysAgo: 30, hour: 8 }],
  },
  {
    name: "Sara Novak",
    bib: "77",
    simulated: { speedMps: 3.5, distanceM: 21000 },
    runs: [{ category: "half", courseId: "half", meters: null, paceSecPerKm: 308, daysAgo: 12, hour: 9 }],
  },
  {
    name: "Nikola Đorđević",
    bib: "256",
    simulated: { speedMps: 3.7, distanceM: 4500 },
    runs: [{ category: "5k", courseId: "5k", meters: null, paceSecPerKm: 266, daysAgo: 4, hour: 7 }],
  },
  {
    name: "Petar Ilić",
    bib: "512",
    runs: [{ category: "marathon", courseId: "marathon", meters: null, paceSecPerKm: 278, daysAgo: 40, hour: 8 }],
  },
  {
    name: "Ivana Marković",
    bib: "640",
    simulated: { speedMps: 3.4, distanceM: 11000 },
    runs: [{ category: "10k", courseId: "10k", meters: null, paceSecPerKm: 330, daysAgo: 9, hour: 18 }],
  },
];

async function insertTrack(pool: Pool, runId: string, points: LatLng[], startedAt: Date, movingS: number) {
  const speed = movingS > 0 ? pathDistanceMeters(points) / movingS : 0;
  const chunkSize = 150;
  for (let offset = 0; offset < points.length; offset += chunkSize) {
    const chunk = points.slice(offset, offset + chunkSize);
    const params: unknown[] = [];
    const values = chunk.map((point, index) => {
      const seq = offset + index;
      const fraction = points.length === 1 ? 1 : seq / (points.length - 1);
      const recorded = new Date(startedAt.getTime() + fraction * movingS * 1000);
      const base = params.length;
      params.push(runId, seq, point.lat, point.lng, speed, recorded.toISOString());
      return `($${base + 1}, $${base + 2}, $${base + 3}, $${base + 4}, $${base + 5}, $${base + 6})`;
    });
    await pool.query(
      `INSERT INTO run_points (run_id, seq, lat, lng, speed_mps, recorded_at) VALUES ${values.join(",")}`,
      params,
    );
  }
}

export async function seedDemo(pool: Pool): Promise<void> {
  await seedBadges(pool);
  const pack = await readPack();
  if (!pack) return;

  for (const athlete of ATHLETES) {
    const existing = await pool.query<{ id: string }>("SELECT id FROM users WHERE bib_number = $1", [athlete.bib]);
    let userId = existing.rows[0]?.id;
    if (!userId) {
      const inserted = await pool.query<{ id: string }>(
        `INSERT INTO users (name, bib_number, is_simulated) VALUES ($1, $2, $3) RETURNING id`,
        [athlete.name, athlete.bib, Boolean(athlete.simulated)],
      );
      userId = inserted.rows[0].id;
    }
    const runCount = await pool.query<{ n: number }>("SELECT COUNT(*)::int AS n FROM runs WHERE user_id = $1", [userId]);
    if ((runCount.rows[0]?.n ?? 0) === 0) {
      for (const plan of athlete.runs) {
        const source = lineOf(pack, plan.courseId);
        if (source.length < 2) continue;
        const sliced = plan.meters == null ? source : sliceToDistance(source, plan.meters);
        const sampled = sampleEvery(sliced, 140);
        const distance = pathDistanceMeters(sampled);
        if (distance < 50) continue;
        const movingS = Math.round((distance / 1000) * plan.paceSecPerKm);
        const steps = Math.round((172 / 60) * movingS);
        const pace = plan.paceSecPerKm;
        const speed = distance / movingS;
        const started = await pool.query<{ started_at: Date }>(
          `SELECT (((NOW() AT TIME ZONE 'Europe/Belgrade')::date - make_interval(days => $1::int))
                   + make_time($2::int, 15, 0)) AT TIME ZONE 'Europe/Belgrade' AS started_at`,
          [plan.daysAgo, plan.hour],
        );
        const startedAt = new Date(started.rows[0].started_at);
        const endedAt = new Date(startedAt.getTime() + movingS * 1000);
        const run = await pool.query<{ id: string }>(
          `INSERT INTO runs (
             user_id, status, category, started_at, ended_at, moving_time_s, distance_m, steps,
             avg_pace_sec_per_km, avg_speed_mps, is_demo
           ) VALUES ($1, 'completed', $2, $3, $4, $5, $6, $7, $8, $9, FALSE)
           RETURNING id`,
          [userId, plan.category, startedAt.toISOString(), endedAt.toISOString(), movingS, distance, steps, pace, speed],
        );
        await insertTrack(pool, run.rows[0].id, sampled, startedAt, movingS);
      }
    }
    if (athlete.simulated) {
      const course = lineOf(pack, "marathon");
      const length = pathDistanceMeters(course);
      const distance = length > 0 ? athlete.simulated.distanceM % length : 0;
      const point = course.length
        ? course[Math.min(course.length - 1, Math.floor((distance / Math.max(length, 1)) * (course.length - 1)))]
        : { lat: 44.8164, lng: 20.4603 };
      await pool.query(
        `INSERT INTO live_positions (user_id, lat, lng, speed_mps, heading, distance_m, updated_at)
         VALUES ($1, $2, $3, $4, 0, $5, NOW())
         ON CONFLICT (user_id) DO UPDATE
           SET speed_mps = EXCLUDED.speed_mps`,
        [userId, point.lat, point.lng, athlete.simulated.speedMps, distance],
      );
    }
  }

  const ids = new Map<string, string>();
  const users = await pool.query<{ id: string; bib_number: string }>("SELECT id, bib_number FROM users");
  for (const user of users.rows) ids.set(user.bib_number, user.id);
  const ana = ids.get("1042");
  for (const bib of ["88", "315"]) {
    const friend = ids.get(bib);
    if (!ana || !friend) continue;
    await pool.query(
      `INSERT INTO friendships (user_id, friend_id) VALUES ($1, $2), ($2, $1) ON CONFLICT DO NOTHING`,
      [ana, friend],
    );
  }
  for (const id of ids.values()) {
    await syncGamification(pool, id);
  }
}
