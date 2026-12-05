import type { Pool } from "pg";
import { pathDistanceMeters, pointAlong, type LatLng } from "../../shared/metrics.ts";

export type LiveUpdate = {
  userId: string;
  name: string;
  bibNumber: string;
  lat: number;
  lng: number;
  speedMps: number;
  heading: number;
  distanceM: number;
};

export function startSimulation(pool: Pool, onTick: (positions: LiveUpdate[]) => void): () => void {
  let course: LatLng[] = [];
  let length = 0;
  let stopped = false;

  async function loadCourse() {
    const result = await pool.query<{ geojson: { coordinates: [number, number][] } }>(
      "SELECT geojson FROM courses WHERE id = 'marathon'",
    );
    const coordinates = result.rows[0]?.geojson?.coordinates ?? [];
    course = coordinates.map(([lng, lat]) => ({ lat, lng }));
    length = pathDistanceMeters(course);
  }

  async function tick() {
    if (stopped) return;
    if (length < 1000) await loadCourse();
    if (length < 1000 || course.length < 2) return;
    const runners = await pool.query<{
      id: string;
      name: string;
      bib_number: string;
      distance_m: number;
      speed_mps: number;
    }>(
      `SELECT u.id, u.name, u.bib_number,
              COALESCE(lp.distance_m, 0) AS distance_m,
              COALESCE(lp.speed_mps, 3.4) AS speed_mps
       FROM users u
       JOIN live_positions lp ON lp.user_id = u.id
       WHERE u.is_simulated`,
    );
    const positions: LiveUpdate[] = [];
    for (const runner of runners.rows) {
      const speed = Number(runner.speed_mps) > 0 ? Number(runner.speed_mps) : 3.4;
      const distance = (Number(runner.distance_m) + speed * 3) % length;
      const point = pointAlong(course, distance);
      await pool.query(
        `UPDATE live_positions
         SET lat = $2, lng = $3, speed_mps = $4, heading = $5, distance_m = $6, updated_at = NOW()
         WHERE user_id = $1`,
        [runner.id, point.lat, point.lng, speed, point.heading, distance],
      );
      positions.push({
        userId: runner.id,
        name: runner.name,
        bibNumber: runner.bib_number,
        lat: point.lat,
        lng: point.lng,
        speedMps: speed,
        heading: point.heading,
        distanceM: distance,
      });
    }
    if (positions.length) onTick(positions);
  }

  const timer = setInterval(() => {
    tick().catch((error) => console.error("simulation", error));
  }, 3000);
  tick().catch((error) => console.error("simulation", error));
  return () => {
    stopped = true;
    clearInterval(timer);
  };
}
