import "dotenv/config";
import pg from "pg";
import { migrate } from "./migrate.ts";
import { seedBadges } from "./gamification.ts";
import { seedCourses, seedDemo } from "./seed.ts";

const databaseUrl = process.env.DATABASE_URL ?? "postgres://larpo:larpo@127.0.0.1:5432/larpo";
const pool = new pg.Pool({ connectionString: databaseUrl });
const command = process.argv[2] ?? "migrate";

try {
  if (command === "migrate") {
    await migrate(pool);
    console.log("Migrations applied.");
  } else if (command === "seed") {
    await migrate(pool);
    await seedBadges(pool);
    await seedCourses(pool);
    await seedDemo(pool);
    console.log("Seed finished.");
  } else {
    console.error("Usage: tsx src/cli.ts migrate|seed");
    process.exitCode = 1;
  }
} finally {
  await pool.end();
}
