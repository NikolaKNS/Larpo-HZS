import "dotenv/config";
import { createServer } from "node:http";
import pg from "pg";
import { WebSocketServer } from "ws";
import { createApp } from "./app.ts";
import { migrate } from "./migrate.ts";
import { seedBadges } from "./gamification.ts";
import { seedCourses, seedDemo } from "./seed.ts";
import { startSimulation } from "./simulate.ts";

const port = Number(process.env.PORT ?? 4000);
const databaseUrl = process.env.DATABASE_URL ?? "postgres://larpo:larpo@127.0.0.1:5432/larpo";
const pool = new pg.Pool({ connectionString: databaseUrl });
const api = createApp(pool, { osrmUrl: process.env.OSRM_URL });
const server = createServer(api.app);
const sockets = new WebSocketServer({ server, path: "/ws" });

api.addListener((payload) => {
  const data = JSON.stringify(payload);
  for (const client of sockets.clients) {
    if (client.readyState === 1) client.send(data);
  }
});

async function main() {
  await migrate(pool);
  await seedBadges(pool);
  await seedCourses(pool);
  if (process.env.SEED_ON_BOOT !== "false") {
    const count = await pool.query<{ n: number }>("SELECT COUNT(*)::int AS n FROM users");
    if ((count.rows[0]?.n ?? 0) === 0) await seedDemo(pool);
  }
  if (process.env.DEMO_SIMULATION !== "false") {
    startSimulation(pool, (positions) => api.broadcast({ type: "live", positions }));
  }
  server.listen(port, () => {
    console.log(`Larpo API on http://localhost:${port}`);
  });
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});
