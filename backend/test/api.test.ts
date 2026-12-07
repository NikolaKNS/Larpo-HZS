import assert from "node:assert/strict";
import { after, before, beforeEach, describe, it } from "node:test";
import pg from "pg";
import request from "supertest";
import { createApp } from "../src/app.ts";
import { resetRunnerPassword } from "../src/auth.ts";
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

const password = "test-runner-password";

async function registerRunner(name: string, bibNumber: string) {
  const response = await request(app).post("/api/auth/register").send({ name, bibNumber, password });
  assert.equal(response.status, 201, response.body.error);
  const { user, token } = response.body;
  return { ...user, token } as { id: string; name: string; bibNumber: string; token: string };
}

function auth(token: string) {
  return { Authorization: `Bearer ${token}` };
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
    const response = await request(app).post("/api/auth/login").send({ name: "Ana", bibNumber: "", password });
    assert.equal(response.status, 400);
  });

  it("gives a runner an opaque session only when credentials are valid", async () => {
    const user = await registerRunner("Test Trkač", "555");
    assert.equal(user.bibNumber, "555");
    const again = await request(app).post("/api/auth/login").send({ name: "TEST TRKAČ", bibNumber: "555", password });
    assert.equal(again.status, 200);
    assert.equal(again.body.user.id, user.id);
    assert.notEqual(again.body.token, user.id);
    assert.notEqual(again.body.token, user.token);
    assert.equal("password_hash" in again.body.user, false);
    assert.equal((await request(app).get("/api/me").set(auth(again.body.token))).status, 200);
    assert.equal((await request(app).get("/api/me").set(auth(user.id))).status, 401);

    const spectatorCredentials = await request(app).post("/api/auth/login").send({ name: "Test Trkač", bibNumber: "555" });
    assert.equal(spectatorCredentials.status, 400);
    assert.equal("token" in spectatorCredentials.body, false);
    const wrong = await request(app).post("/api/auth/login").send({ name: "Test Trkač", bibNumber: "555", password: "wrong-password" });
    assert.equal(wrong.status, 401);
    const clash = await request(app).post("/api/auth/register").send({ name: "Neko Drugi", bibNumber: "555", password });
    assert.equal(clash.status, 409);

    const logout = await request(app).delete("/api/auth/session").set(auth(again.body.token));
    assert.equal(logout.status, 204);
    assert.equal((await request(app).get("/api/me").set(auth(again.body.token))).status, 401);
  });

  it("requires an organizer to provision an existing runner and revokes sessions on reset", async () => {
    await pool.query("INSERT INTO users (name, bib_number) VALUES ($1, $2)", ["Postojeći Trkač", "313"]);
    const login = () => request(app).post("/api/auth/login").send({ name: "Postojeći Trkač", bibNumber: "313", password });
    assert.equal((await login()).status, 401);
    const claim = await request(app).post("/api/auth/register").send({ name: "Postojeći Trkač", bibNumber: "313", password });
    assert.equal(claim.status, 409);
    await resetRunnerPassword(pool, "313", password);
    const provisioned = await login();
    assert.equal(provisioned.status, 200);
    await resetRunnerPassword(pool, "313", "a-new-runner-password");
    assert.equal((await request(app).get("/api/me").set(auth(provisioned.body.token))).status, 401);
    assert.equal((await login()).status, 401);
  });
});

describe("runs, pace and friends", () => {
  it("records a 5K, computes pace, and awards the badge", async () => {
    const user = await registerRunner("Mila Test", "42");
    const started = await request(app).post("/api/runs").set(auth(user.token)).send({ category: "5k", isDemo: true });
    assert.equal(started.status, 201);
    const runId = started.body.run.id as string;
    const points = await request(app)
      .post(`/api/runs/${runId}/points`)
      .set(auth(user.token))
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

    const paused = await request(app).post(`/api/runs/${runId}/pause`).set(auth(user.token));
    assert.equal(paused.body.run.status, "paused");
    const resumed = await request(app).post(`/api/runs/${runId}/resume`).set(auth(user.token));
    assert.equal(resumed.body.run.status, "active");

    const stopped = await request(app).post(`/api/runs/${runId}/stop`).set(auth(user.token)).send({ movingTimeS: 1500, steps: 7800 });
    assert.equal(stopped.status, 200);
    assert.equal(stopped.body.run.status, "completed");
    assert.equal(stopped.body.run.steps, 7800);
    assert.ok(stopped.body.newBadges.some((badge: { code: string }) => badge.code === "first_5k"));
    assert.ok(stopped.body.newBadges.some((badge: { code: string }) => badge.code === "first_run"));
    const xp = stopped.body.xp as number;

    const again = await request(app).post(`/api/runs/${runId}/stop`).set(auth(user.token)).send({ movingTimeS: 1500, steps: 7800 });
    assert.deepEqual(again.body.newBadges, []);
    assert.equal(again.body.xp, xp);
    const me = await request(app).get("/api/me").set(auth(user.token));
    assert.equal(me.body.user.xp, xp);

    const detail = await request(app).get(`/api/runs/${runId}`).set(auth(user.token));
    assert.equal(detail.body.points.length, 2);
    assert.ok(detail.body.run.avgPaceSecPerKm > 290 && detail.body.run.avgPaceSecPerKm < 310);

    const faster = await request(app).post("/api/runs").set(auth(user.token)).send({ category: "custom" });
    const fasterId = faster.body.run.id as string;
    await request(app)
      .post(`/api/runs/${fasterId}/points`)
      .set(auth(user.token))
      .send({
        movingTimeS: 260,
        points: [
          { lat: 44.8, lng: 20.46 },
          { lat: 44.8096, lng: 20.46 },
        ],
      });
    const pr = await request(app).post(`/api/runs/${fasterId}/stop`).set(auth(user.token)).send({ movingTimeS: 260, steps: 700 });
    assert.ok(pr.body.newBadges.some((badge: { code: string }) => badge.code === "pace_pr"));

    const board = await request(app).get("/api/leaderboard").set(auth(user.token)).query({ category: "5k" });
    assert.equal(board.status, 200);
    assert.equal(board.body.rows[0].bibNumber, "42");
    assert.equal(board.body.ranking, "time");
  });

  it("lets only the owner rename and delete a saved run and updates their totals", async () => {
    const runner = await registerRunner("Run Owner", "3761");
    const other = await registerRunner("Other Runner", "3762");
    const started = await request(app).post("/api/runs").set(auth(runner.token)).send({ category: "5k" });
    assert.equal(started.status, 201);
    assert.equal(started.body.run.title, null);
    const id = started.body.run.id as string;
    const path = `/api/runs/${id}`;
    const rename = (title: unknown, token = runner.token) => request(app).patch(path).set(auth(token)).send({ title });

    assert.equal((await request(app).patch(path).send({ title: "Training" })).status, 401);
    assert.equal((await rename("Someone else's run", other.token)).status, 404);
    assert.equal((await rename("a".repeat(81))).status, 400);
    assert.equal((await rename(42)).status, 400);
    assert.equal((await rename("A\0B")).status, 400);
    assert.equal((await rename(null)).body.run.title, null);
    const renamed = await rename("  Riverside training  ");
    assert.equal(renamed.status, 200);
    assert.equal(renamed.body.run.title, "Riverside training");
    const detail = await request(app).get(path).set(auth(runner.token));
    assert.equal(detail.body.run.title, "Riverside training");
    assert.equal((await rename("  ")).body.run.title, null);

    assert.equal((await request(app).delete(path).set(auth(runner.token))).status, 409);
    const recorded = await request(app).post(`${path}/points`).set(auth(runner.token)).send({
      movingTimeS: 420,
      points: [{ lat: 44.8, lng: 20.46 }, { lat: 44.82, lng: 20.46 }],
    });
    assert.equal(recorded.status, 200);
    assert.equal((await request(app).post(`${path}/stop`).set(auth(runner.token)).send({ movingTimeS: 420 })).status, 200);
    const before = await request(app).get("/api/me").set(auth(runner.token));
    assert.ok(before.body.user.totalDistanceM > 2000);

    assert.equal((await request(app).delete(path)).status, 401);
    assert.equal((await request(app).delete(path).set(auth(other.token))).status, 404);
    assert.equal((await request(app).delete(path).set(auth(runner.token))).status, 204);
    assert.equal((await request(app).get(path).set(auth(runner.token))).status, 404);
    const history = await request(app).get("/api/runs").set(auth(runner.token));
    assert.deepEqual(history.body.runs, []);
    const after = await request(app).get("/api/me").set(auth(runner.token));
    assert.equal(after.body.user.totalDistanceM, 0);
    assert.equal(after.body.user.xp, before.body.user.xp - Math.round(before.body.user.totalDistanceM / 100));
    const points = await pool.query("SELECT 1 FROM run_points WHERE run_id = $1", [id]);
    assert.equal(points.rowCount, 0);
  });

  it("finds a runner by bib and name and shows their live position", async () => {
    const ana = await registerRunner("Ana Petrović", "1042");
    const marko = await registerRunner("Marko Jović", "7");
    const search = await request(app).get("/api/users/search").set(auth(ana.token)).query({ bib: "7", name: "Marko" });
    assert.equal(search.status, 200);
    assert.equal(search.body.users.length, 1);
    assert.equal(search.body.users[0].isFriend, false);

    const added = await request(app).post("/api/friends").set(auth(ana.token)).send({ friendId: marko.id });
    assert.equal(added.status, 201);
    await request(app).post("/api/live").set(auth(marko.token)).send({ lat: 44.816, lng: 20.46, speedMps: 3.2, heading: 90 });
    const live = await request(app).get("/api/friends/live").set(auth(ana.token));
    assert.equal(live.body.positions.length, 1);
    assert.equal(live.body.positions[0].bibNumber, "7");
    assert.ok(Math.abs(live.body.positions[0].lat - 44.816) < 0.0001);
  });
});

describe("friends and family tracking", () => {
  it("returns only fresh fixes from a shared GPS run to a matching guest", async () => {
    const runner = await registerRunner("Ana Petrović", "0412");
    const other = await registerRunner("Other Runner", "321");
    const identity = { name: runner.name, bibNumber: runner.bibNumber };
    const track = (details = identity) => request(app).post("/api/spectator/live").send(details);
    assert.equal((await track({ ...identity, bibNumber: "" })).status, 400);

    const demo = await request(app).post("/api/runs").set(auth(runner.token)).send({ isDemo: true });
    const started = await request(app).post("/api/runs").set(auth(runner.token)).send({ isDemo: false });
    const id = started.body.run.id as string;
    assert.equal(started.status, 201);
    assert.notEqual(id, demo.body.run.id);
    assert.equal(started.body.run.spectatorSharing, false);

    const sharing = (enabled: boolean, token?: string, runId = id) => {
      const change = request(app).put(`/api/runs/${runId}/spectator-sharing`).send({ enabled });
      return token ? change.set(auth(token)) : change;
    };
    const addFix = (lat: number, recordedAt?: string) => request(app)
      .post(`/api/runs/${id}/points`).set(auth(runner.token))
      .send({ points: [{ lat, lng: 20.46, recordedAt, speedMps: 3.2 }], heading: 90, movingTimeS: 10 });

    assert.equal((await sharing(true)).status, 401);
    assert.equal((await sharing(true, other.token)).status, 404);
    assert.equal((await sharing(true, runner.token, demo.body.run.id)).status, 404);
    assert.equal((await addFix(44.81, new Date(Date.now() - 5000).toISOString())).status, 200);
    assert.deepEqual((await track()).body, { position: null });
    assert.equal((await sharing(true, runner.token)).body.run.spectatorSharing, true);
    assert.deepEqual((await track()).body, { position: null });

    assert.equal((await addFix(44.82)).status, 200);
    const matching = await track({ ...identity, name: "  ANA  PETROVIC\u0301 " });
    assert.equal(matching.status, 200);
    assert.equal(matching.headers["cache-control"], "no-store");
    assert.ok(Number.isFinite(Date.parse(matching.body.position.updatedAt)));
    assert.deepEqual(matching.body, { position: { lat: 44.82, lng: 20.46, updatedAt: matching.body.position.updatedAt } });
    assert.deepEqual((await track({ ...identity, name: "Ana" })).body, { position: null });
    assert.deepEqual((await track({ ...identity, bibNumber: "412" })).body, { position: null });

    assert.equal((await request(app).post(`/api/runs/${id}/pause`).set(auth(runner.token))).status, 200);
    assert.deepEqual((await track()).body, { position: null });
    assert.equal((await request(app).post(`/api/runs/${id}/resume`).set(auth(runner.token))).status, 200);
    assert.deepEqual((await track()).body, { position: null });
    assert.equal((await addFix(44.83)).status, 200);
    assert.equal((await track()).body.position.lat, 44.83);

    assert.equal((await sharing(false, runner.token)).body.run.spectatorSharing, false);
    assert.deepEqual((await track()).body, { position: null });
    assert.equal((await sharing(true, runner.token)).status, 200);
    await pool.query("UPDATE runs SET spectator_sharing_since = NOW() - INTERVAL '3 minutes' WHERE id = $1", [id]);
    await pool.query("UPDATE run_points SET recorded_at = NOW() - INTERVAL '2 minutes' WHERE run_id = $1", [id]);
    assert.equal((await addFix(44.85, new Date(Date.now() - 100_000).toISOString())).status, 200);
    assert.deepEqual((await track()).body, { position: null });
    assert.equal((await addFix(44.84)).status, 200);
    assert.equal((await track()).body.position.lat, 44.84);
    assert.equal((await addFix(44.85, new Date(Date.now() - 100_000).toISOString())).status, 200);
    assert.equal((await track()).body.position.lat, 44.84);
    assert.equal((await request(app).post(`/api/runs/${id}/stop`).set(auth(runner.token))).status, 200);
    assert.deepEqual((await track()).body, { position: null });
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

describe("feedback", () => {
  it("requires a runner and validates feedback before storing it", async () => {
    const runner = await registerRunner("Feedback Runner", "812");
    const input = { category: "bug", message: "Map freezes after rotating", submissionId: "d7dc8944-1bcd-48ff-93f9-55c1c649eefa" };

    assert.equal((await request(app).post("/api/feedback").send(input)).status, 401);

    for (const invalid of [
      { ...input, category: "other" },
      { ...input, message: "\n \t" },
      { ...input, message: "a".repeat(1001) },
      { ...input, submissionId: "invalid" },
    ]) {
      const result = await request(app).post("/api/feedback").set(auth(runner.token)).send(invalid);
      assert.equal(result.status, 400);
    }
    assert.equal((await pool.query("SELECT 1 FROM feedback_submissions")).rowCount, 0);
  });

  it("persists a suggestion and safely accepts an identical retry", async () => {
    const runner = await registerRunner("Feedback Runner", "812");
    const input = { category: "suggestion", message: "  Show the finish time.\n", submissionId: "d7dc8944-1bcd-48ff-93f9-55c1c649eefa" };

    const sent = await request(app).post("/api/feedback").set(auth(runner.token)).send(input);
    assert.equal(sent.status, 201);
    assert.deepEqual(sent.body, { id: input.submissionId });

    const retry = await request(app).post("/api/feedback").set(auth(runner.token)).send(input);
    assert.equal(retry.status, 200);
    assert.deepEqual(retry.body, sent.body);

    const conflict = await request(app).post("/api/feedback").set(auth(runner.token)).send({ ...input, message: "Different message" });
    assert.equal(conflict.status, 409);

    const stored = await pool.query("SELECT runner_id, category, message FROM feedback_submissions");
    assert.deepEqual(stored.rows, [{ runner_id: runner.id, category: "suggestion", message: "Show the finish time." }]);
  });
});
