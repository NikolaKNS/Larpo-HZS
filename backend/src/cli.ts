import "dotenv/config";
import { readFileSync } from "node:fs";
import pg from "pg";
import { resetRunnerPassword } from "./auth.ts";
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
  } else if (command === "runner-password") {
    if (!process.argv[3] || process.stdin.isTTY) {
      throw new Error("Pass the bib number as an argument and pipe the new password into stdin.");
    }
    const password = readFileSync(0, "utf8").replace(/\r?\n$/, "");
    await migrate(pool);
    await resetRunnerPassword(pool, process.argv[3], password);
    console.log("Runner password updated and existing sessions revoked.");
  } else {
    console.error("Usage: tsx src/cli.ts migrate|seed|runner-password <bib>");
    process.exitCode = 1;
  }
} catch (error) {
  console.error(error instanceof Error ? error.message : error);
  process.exitCode = 1;
} finally {
  await pool.end();
}
