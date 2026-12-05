import assert from "node:assert/strict";
import { after, before, beforeEach, describe, it } from "node:test";
import pg from "pg";
import request from "supertest";
import { createApp } from "../src/app.ts";
import { seedBadges } from "../src/gamification.ts";
import { migrate } from "../src/migrate.ts";
import { osrmRouteUrl } from "../src/osrm.ts";

const pool = new pg.Pool({
  connectionString: process.env.DATABASE_URL ?? "postgres://larpo:larpo@127.0.0.1:5432/larpo_test",
});
const app = createApp(pool, {
  osrmUrl: "https://router.example.test",
  routeBetween: async () => ({
    distanceM: 1250,
    durationS: 900,
    coordinates: [
      { lat: 44.81, lng: 20.45 },
      { lat: 44.82, lng: 20.46 },
    ],
  }),
}).app;

async function login(name: string, bibNumber: string) {
  const response = await request(app).post("/api/auth/login").send({ name, bibNumber });
  assert.ok(response.status === 200 || response.status === 201, response.body.error);
  return response.body.user as { id: string; name: string; bibNumber: string };
}

function auth(id: string) {
  return { Authorization: `Bearer ${id}` };
}

before(async () => {
  await migrate(pool);
  await seedBadges(pool);
});

beforeEach(async () => {
  await pool.query("TRUNCATE users CASCADE");
});

after(async () => {
  await pool.end();
});

describe("auth and health", () => {
  it("answers health checks", async () => {
    const response = await request(app).get("/api/health");
    assert.equal(response.status, 200);
    assert.equal(response.body.ok, true);
  });

  it("rejects a login without a bib", async () => {
    const response = await request(app).post("/api/auth/login").send({ name: "Ana", bibNumber: "" });
    assert.equal(response.status, 400);
  });

  it("creates a runner and refuses the same bib under another name", async () => {
    const user = await login("Test Trkač", "555");
    assert.equal(user.bibNumber, "555");
    const again = await request(app).post("/api/auth/login").send({ name: "Test Trkač", bibNumber: "555" });
    assert.equal(again.status, 200);
    assert.equal(again.body.user.id, user.id);
    const clash = await request(app).post("/api/auth/login").send({ name: "Neko Drugi", bibNumber: "555" });
    assert.equal(clash.status, 409);
  });
});

describe("runs, pace and friends", () => {
  it("records a 5K, computes pace, and awards the badge", async () => {
    const user = await login("Mila Test", "42");
    const started = await request(app).post("/api/runs").set(auth(user.id)).send({ category: "5k", isDemo: true });
    assert.equal(started.status, 201);
    const runId = started.body.run.id as string;
    const points = await request(app)
      .post(`/api/runs/${runId}/points`)
      .set(auth(user.id))
      .send({
        movingTimeS: 1500,
        points: [
          { lat: 44.8, lng: 20.46, recordedAt: "2026-12-05T10:00:00Z" },
          { lat: 44.8454, lng: 20.46, recordedAt: "2026-12-05T10:25:00Z" },
        ],
      });
    assert.equal(points.status, 200);
    assert.ok(points.body.distanceM > 4900 && points.body.distanceM < 5100);
    assert.ok(points.body.avgPace > 290 && points.body.avgPace < 310);

    const paused = await request(app).post(`/api/runs/${runId}/pause`).set(auth(user.id));
    assert.equal(paused.body.run.status, "paused");
    const resumed = await request(app).post(`/api/runs/${runId}/resume`).set(auth(user.id));
    assert.equal(resumed.body.run.status, "active");

    const stopped = await request(app).post(`/api/runs/${runId}/stop`).set(auth(user.id)).send({ movingTimeS: 1500, steps: 7800 });
    assert.equal(stopped.status, 200);
    assert.equal(stopped.body.run.status, "completed");
    assert.equal(stopped.body.run.steps, 7800);
    assert.ok(stopped.body.newBadges.some((badge: { code: string }) => badge.code === "first_5k"));
    assert.ok(stopped.body.newBadges.some((badge: { code: string }) => badge.code === "first_run"));
    const xp = stopped.body.xp as number;

    const again = await request(app).post(`/api/runs/${runId}/stop`).set(auth(user.id)).send({ movingTimeS: 1500, steps: 7800 });
    assert.deepEqual(again.body.newBadges, []);
    assert.equal(again.body.xp, xp);
    const me = await request(app).get("/api/me").set(auth(user.id));
    assert.equal(me.body.user.xp, xp);

    const detail = await request(app).get(`/api/runs/${runId}`).set(auth(user.id));
    assert.equal(detail.body.points.length, 2);
    assert.ok(detail.body.run.avgPaceSecPerKm > 290 && detail.body.run.avgPaceSecPerKm < 310);

    const faster = await request(app).post("/api/runs").set(auth(user.id)).send({ category: "custom" });
    const fasterId = faster.body.run.id as string;
    await request(app)
      .post(`/api/runs/${fasterId}/points`)
      .set(auth(user.id))
      .send({
        movingTimeS: 260,
        points: [
          { lat: 44.8, lng: 20.46 },
          { lat: 44.8096, lng: 20.46 },
        ],
      });
    const pr = await request(app).post(`/api/runs/${fasterId}/stop`).set(auth(user.id)).send({ movingTimeS: 260, steps: 700 });
    assert.ok(pr.body.newBadges.some((badge: { code: string }) => badge.code === "pace_pr"));

    const board = await request(app).get("/api/leaderboard").set(auth(user.id)).query({ category: "5k" });
    assert.equal(board.status, 200);
    assert.equal(board.body.rows[0].bibNumber, "42");
    assert.equal(board.body.ranking, "time");
  });

  it("finds a runner by bib and name and shows their live position", async () => {
    const ana = await login("Ana Petrović", "1042");
    const marko = await login("Marko Jović", "7");
    const search = await request(app).get("/api/users/search").set(auth(ana.id)).query({ bib: "7", name: "Marko" });
    assert.equal(search.status, 200);
    assert.equal(search.body.users.length, 1);
    assert.equal(search.body.users[0].isFriend, false);

    const added = await request(app).post("/api/friends").set(auth(ana.id)).send({ friendId: marko.id });
    assert.equal(added.status, 201);
    await request(app).post("/api/live").set(auth(marko.id)).send({ lat: 44.816, lng: 20.46, speedMps: 3.2, heading: 90 });
    const live = await request(app).get("/api/friends/live").set(auth(ana.id));
    assert.equal(live.body.positions.length, 1);
    assert.equal(live.body.positions[0].bibNumber, "7");
    assert.ok(Math.abs(live.body.positions[0].lat - 44.816) < 0.0001);
  });
});

describe("directions", () => {
  it("builds an OSRM url and returns the injected route", async () => {
    const url = osrmRouteUrl("https://router.project-osrm.org/", { lat: 44.8, lng: 20.4 }, { lat: 44.81, lng: 20.5 });
    assert.equal(
      url,
      "https://router.project-osrm.org/route/v1/foot/20.4,44.8;20.5,44.81?overview=full&geometries=geojson",
    );
    const response = await request(app).get("/api/directions").query({
      fromLat: 44.81,
      fromLng: 20.45,
      toLat: 44.82,
      toLng: 20.46,
    });
    assert.equal(response.status, 200);
    assert.equal(response.body.distanceM, 1250);
    assert.equal(response.body.coordinates.length, 2);
    const missing = await request(app).get("/api/directions").query({ fromLat: 1 });
    assert.equal(missing.status, 400);
  });
});
