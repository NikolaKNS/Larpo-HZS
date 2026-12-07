import type { Pool, PoolClient } from "pg";
import { levelForXp } from "../../shared/metrics.ts";

export const BADGES = [
  { code: "first_run", name: "Prvi korak", description: "Završi prvu trku.", xpReward: 40 },
  { code: "first_5k", name: "Prvih 5K", description: "Pretrči bar 5 km u jednoj trci.", xpReward: 80 },
  { code: "first_10k", name: "Dvocifreno", description: "Pretrči bar 10 km u jednoj trci.", xpReward: 100 },
  { code: "half_hero", name: "Polumaratonac", description: "Završi polumaraton ili pretrči bar 21,1 km.", xpReward: 150 },
  { code: "marathon_finisher", name: "Maratonac", description: "Završi maratonsku trku ili pretrči 42,2 km.", xpReward: 250 },
  {
    code: "pace_pr",
    name: "Lični rekord tempa",
    description: "Završi trku od bar 1 km bržim tempom nego ikad pre.",
    xpReward: 80,
  },
  { code: "streak_3", name: "Serija", description: "Trči tri kalendarska dana zaredom.", xpReward: 70 },
  { code: "social", name: "Ekipa", description: "Dodaj bar tri prijatelja.", xpReward: 40 },
] as const;

const CHALLENGE_TEMPLATES = [
  {
    suffix: "km",
    title: "Nedeljni kilometri",
    description: "Pretrči 15 km u poslednjih 7 dana.",
    metric: "distance_m",
    target: 15000,
    xpReward: 120,
  },
  {
    suffix: "runs",
    title: "Tri treninga",
    description: "Završi tri trke u poslednjih 7 dana.",
    metric: "runs",
    target: 3,
    xpReward: 80,
  },
  {
    suffix: "long",
    title: "Duži izlazak",
    description: "Jedna trka od bar 5 km u poslednjih 7 dana.",
    metric: "long_run_m",
    target: 5000,
    xpReward: 80,
  },
] as const;

function belgradeToday(now = new Date()): Date {
  const parts = new Intl.DateTimeFormat("en-CA", {
    timeZone: "Europe/Belgrade",
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  }).format(now);
  const [year, month, day] = parts.split("-").map(Number);
  return new Date(Date.UTC(year, month - 1, day));
}

export function belgradeWeek(now = new Date()): { start: string; end: string } {
  const today = belgradeToday(now);
  const mondayOffset = (today.getUTCDay() + 6) % 7;
  const monday = new Date(today);
  monday.setUTCDate(today.getUTCDate() - mondayOffset);
  const sunday = new Date(monday);
  sunday.setUTCDate(monday.getUTCDate() + 6);
  const iso = (date: Date) => date.toISOString().slice(0, 10);
  return { start: iso(monday), end: iso(sunday) };
}

/** Rolling window so a demo on Monday still sees the previous weekend. */
export function recentWindow(now = new Date()): { start: string; end: string } {
  const today = belgradeToday(now);
  const start = new Date(today);
  start.setUTCDate(today.getUTCDate() - 6);
  const iso = (date: Date) => date.toISOString().slice(0, 10);
  return { start: iso(start), end: iso(today) };
}

export function hasThreeDayStreak(isoDates: string[]): boolean {
  const unique = [...new Set(isoDates)].sort();
  for (let i = 0; i < unique.length - 2; i++) {
    const a = Date.parse(`${unique[i]}T00:00:00Z`);
    const b = Date.parse(`${unique[i + 1]}T00:00:00Z`);
    const c = Date.parse(`${unique[i + 2]}T00:00:00Z`);
    if (b - a === 86_400_000 && c - b === 86_400_000) return true;
  }
  return false;
}

type CompletedRun = {
  id: string;
  category: string;
  distance_m: number;
  moving_time_s: number;
  avg_pace_sec_per_km: number | null;
  ended_at: Date | string | null;
  started_at: Date | string;
  day: string;
};

export async function seedBadges(pool: Pool): Promise<void> {
  for (const badge of BADGES) {
    await pool.query(
      `INSERT INTO badges (code, name, description, xp_reward)
       VALUES ($1, $2, $3, $4)
       ON CONFLICT (code) DO UPDATE
         SET name = EXCLUDED.name,
             description = EXCLUDED.description,
             xp_reward = EXCLUDED.xp_reward`,
      [badge.code, badge.name, badge.description, badge.xpReward],
    );
  }
}

async function ensureChallenges(pool: PoolClient, week: { start: string; end: string }) {
  for (const template of CHALLENGE_TEMPLATES) {
    const code = `rolling_${template.suffix}`;
    await pool.query(
      `INSERT INTO challenges (code, title, description, metric, target_value, xp_reward, week_start, week_end)
       VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
       ON CONFLICT (code) DO UPDATE
         SET title = EXCLUDED.title,
             description = EXCLUDED.description,
             target_value = EXCLUDED.target_value,
             xp_reward = EXCLUDED.xp_reward,
             week_start = EXCLUDED.week_start,
             week_end = EXCLUDED.week_end`,
      [code, template.title, template.description, template.metric, template.target, template.xpReward, week.start, week.end],
    );
  }
}

function earnedBadgeCodes(runs: CompletedRun[], friendCount: number): Map<string, string> {
  const earned = new Map<string, string>();
  const stamp = (code: string, when: string | null | undefined) => {
    if (!earned.has(code) && when) earned.set(code, when);
  };
  let bestPace: number | null = null;
  for (const run of runs) {
    const when = new Date(run.ended_at ?? run.started_at).toISOString();
    if (!earned.has("first_run")) stamp("first_run", when);
    if (run.distance_m >= 5000) stamp("first_5k", when);
    if (run.distance_m >= 10000) stamp("first_10k", when);
    if (run.distance_m >= 21097 || (run.category === "half" && run.distance_m >= 18000)) stamp("half_hero", when);
    if (run.distance_m >= 42195 || (run.category === "marathon" && run.distance_m >= 30000)) {
      stamp("marathon_finisher", when);
    }
    if (run.distance_m >= 1000 && run.avg_pace_sec_per_km && run.avg_pace_sec_per_km > 0) {
      if (bestPace != null && run.avg_pace_sec_per_km < bestPace) stamp("pace_pr", when);
      bestPace = bestPace == null ? run.avg_pace_sec_per_km : Math.min(bestPace, run.avg_pace_sec_per_km);
    }
  }
  if (hasThreeDayStreak(runs.map((run) => run.day))) {
    const days = [...new Set(runs.map((run) => run.day))].sort();
    for (let i = 0; i < days.length - 2; i++) {
      const a = Date.parse(`${days[i]}T00:00:00Z`);
      const b = Date.parse(`${days[i + 1]}T00:00:00Z`);
      const c = Date.parse(`${days[i + 2]}T00:00:00Z`);
      if (b - a === 86_400_000 && c - b === 86_400_000) {
        const third = runs.find((run) => run.day === days[i + 2]);
        stamp("streak_3", third ? new Date(third.ended_at ?? third.started_at).toISOString() : new Date().toISOString());
        break;
      }
    }
  }
  if (friendCount >= 3) stamp("social", new Date().toISOString());
  return earned;
}

export async function syncGamification(pool: Pool, userId: string) {
  const client = await pool.connect();
  try {
    await client.query("BEGIN");
    const rewards = await syncGamificationInTransaction(client, userId);
    await client.query("COMMIT");
    return rewards;
  } catch (error) {
    await client.query("ROLLBACK");
    throw error;
  } finally {
    client.release();
  }
}

export async function syncGamificationInTransaction(pool: PoolClient, userId: string) {
  // Serialize recalculation for the same runner so concurrent edits cannot overwrite fresh totals.
  await pool.query("SELECT id FROM users WHERE id = $1 FOR NO KEY UPDATE", [userId]);
  const week = recentWindow();
  await ensureChallenges(pool, week);

  const runsResult = await pool.query<CompletedRun>(
    `SELECT id, category, distance_m, moving_time_s, avg_pace_sec_per_km, ended_at, started_at,
            (started_at AT TIME ZONE 'Europe/Belgrade')::date::text AS day
     FROM runs
     WHERE user_id = $1 AND status = 'completed'
     ORDER BY started_at ASC, id ASC`,
    [userId],
  );
  const friends = await pool.query<{ n: number }>(
    "SELECT COUNT(*)::int AS n FROM friendships WHERE user_id = $1",
    [userId],
  );
  const wanted = earnedBadgeCodes(runsResult.rows, friends.rows[0]?.n ?? 0);
  const badgeRows = await pool.query<{ id: number; code: string; name: string; description: string; xp_reward: number }>(
    "SELECT id, code, name, description, xp_reward FROM badges",
  );
  const byCode = new Map(badgeRows.rows.map((row) => [row.code, row]));
  const inserted = [];
  for (const [code, earnedAt] of wanted) {
    const badge = byCode.get(code);
    if (!badge) continue;
    const result = await pool.query(
      `INSERT INTO user_badges (user_id, badge_id, earned_at)
       VALUES ($1, $2, $3)
       ON CONFLICT DO NOTHING
       RETURNING badge_id`,
      [userId, badge.id, earnedAt],
    );
    if (result.rowCount) {
      inserted.push({
        code: badge.code,
        name: badge.name,
        description: badge.description,
        xpReward: badge.xp_reward,
        earnedAt,
      });
    }
  }

  const totals = await pool.query<{ distance_m: number; runs: number; long_run_m: number }>(
    `SELECT COALESCE(SUM(distance_m), 0) AS distance_m,
            COUNT(*)::int AS runs,
            COALESCE(MAX(distance_m), 0) AS long_run_m
     FROM runs
     WHERE user_id = $1 AND status = 'completed'
       AND (started_at AT TIME ZONE 'Europe/Belgrade')::date BETWEEN $2::date AND $3::date`,
    [userId, week.start, week.end],
  );
  const weekStats = totals.rows[0] ?? { distance_m: 0, runs: 0, long_run_m: 0 };
  const challenges = await pool.query<{
    id: number;
    code: string;
    metric: string;
    target_value: number;
    xp_reward: number;
    title: string;
    description: string;
  }>(
    `SELECT id, code, metric, target_value, xp_reward, title, description
     FROM challenges
     WHERE week_start = $1::date AND week_end = $2::date`,
    [week.start, week.end],
  );
  for (const challenge of challenges.rows) {
    const progress =
      challenge.metric === "runs"
        ? weekStats.runs
        : challenge.metric === "long_run_m"
          ? weekStats.long_run_m
          : weekStats.distance_m;
    const done = progress >= Number(challenge.target_value);
    await pool.query(
      `INSERT INTO user_challenges (user_id, challenge_id, progress, completed_at)
       VALUES ($1, $2, $3, CASE WHEN $4 THEN NOW() ELSE NULL END)
       ON CONFLICT (user_id, challenge_id) DO UPDATE
         SET progress = EXCLUDED.progress,
             completed_at = COALESCE(user_challenges.completed_at, EXCLUDED.completed_at)`,
      [userId, challenge.id, progress, done],
    );
  }

  const distanceXp = runsResult.rows.reduce((sum, run) => sum + Math.round(Number(run.distance_m) / 100), 0);
  const badgeXp = await pool.query<{ xp: number }>(
    `SELECT COALESCE(SUM(b.xp_reward), 0)::int AS xp
     FROM user_badges ub JOIN badges b ON b.id = ub.badge_id
     WHERE ub.user_id = $1`,
    [userId],
  );
  const challengeXp = await pool.query<{ xp: number }>(
    `SELECT COALESCE(SUM(c.xp_reward), 0)::int AS xp
     FROM user_challenges uc JOIN challenges c ON c.id = uc.challenge_id
     WHERE uc.user_id = $1 AND uc.completed_at IS NOT NULL`,
    [userId],
  );
  const xp = distanceXp + (badgeXp.rows[0]?.xp ?? 0) + (challengeXp.rows[0]?.xp ?? 0);
  const level = levelForXp(xp);
  const totalDistance = runsResult.rows.reduce((sum, run) => sum + Number(run.distance_m), 0);
  await pool.query("UPDATE users SET xp = $2, level = $3, total_distance_m = $4 WHERE id = $1", [
    userId,
    xp,
    level,
    totalDistance,
  ]);

  return { xp, level, totalDistanceM: totalDistance, newBadges: inserted };
}

export async function gamificationView(pool: Pool, userId: string) {
  await syncGamification(pool, userId);
  const user = await pool.query("SELECT xp, level, total_distance_m FROM users WHERE id = $1", [userId]);
  const badges = await pool.query(
    `SELECT b.code, b.name, b.description, b.xp_reward, ub.earned_at
     FROM badges b
     LEFT JOIN user_badges ub ON ub.badge_id = b.id AND ub.user_id = $1
     ORDER BY b.id`,
    [userId],
  );
  const week = recentWindow();
  const challenges = await pool.query(
    `SELECT c.code, c.title, c.description, c.metric, c.target_value, c.xp_reward,
            COALESCE(uc.progress, 0) AS progress, uc.completed_at
     FROM challenges c
     LEFT JOIN user_challenges uc ON uc.challenge_id = c.id AND uc.user_id = $1
     WHERE c.week_start = $2::date AND c.week_end = $3::date
     ORDER BY c.id`,
    [userId, week.start, week.end],
  );
  const xp = user.rows[0]?.xp ?? 0;
  const level = user.rows[0]?.level ?? 1;
  return {
    xp,
    level,
    totalDistanceM: user.rows[0]?.total_distance_m ?? 0,
    levelFloorXp: (level - 1) * 200,
    nextLevelXp: level * 200,
    week,
    badges: badges.rows.map((row) => ({
      code: row.code,
      name: row.name,
      description: row.description,
      xpReward: row.xp_reward,
      earnedAt: row.earned_at,
      earned: row.earned_at != null,
    })),
    challenges: challenges.rows.map((row) => ({
      code: row.code,
      title: row.title,
      description: row.description,
      metric: row.metric,
      target: Number(row.target_value),
      progress: Number(row.progress),
      xpReward: row.xp_reward,
      completedAt: row.completed_at,
    })),
  };
}
