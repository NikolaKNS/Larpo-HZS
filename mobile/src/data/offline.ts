import { useSyncExternalStore } from "react";
import {
  levelForXp,
  paceSecPerKm,
  pathDistanceMeters,
  pointAlong,
  sampleEvery,
  sliceToDistance,
  speedMps,
  type LatLng,
} from "../../../shared/metrics";
import routePack from "../../../shared/route.json";
import type { Badge, BoardRow, Challenge, LivePosition, Poi, Run, User } from "@/lib/api";

type CourseFile = {
  id: string;
  name: string;
  officialDistanceM: number;
  measuredDistanceM: number;
  geojson: { type: "LineString"; coordinates: [number, number][] };
};

const file = routePack as unknown as {
  meta: { approximation?: string; measuredMeters?: Record<string, number>; officialMeters?: Record<string, number> };
  courses: CourseFile[];
  pois: {
    courseId: string;
    name: string;
    kind: Poi["kind"];
    lat: number;
    lng: number;
    km: number | null;
    description: string;
  }[];
};

const listeners = new Set<() => void>();
let offline = false;

export function isOffline() {
  return offline;
}

export function useOffline() {
  return useSyncExternalStore(
    (listener) => {
      listeners.add(listener);
      return () => listeners.delete(listener);
    },
    isOffline,
    isOffline,
  );
}

export function latchOffline() {
  if (offline) return;
  offline = true;
  for (const listener of listeners) listener();
}

function lineOf(id: string): LatLng[] {
  const course = file.courses.find((item) => item.id === id);
  return (course?.geojson.coordinates ?? []).map(([lng, lat]) => ({ lat, lng }));
}

function track(courseId: string, meters: number | null) {
  const source = lineOf(courseId);
  const sliced = meters == null || source.length < 2 ? source : sliceToDistance(source, meters);
  const sampled = sampleEvery(sliced.length ? sliced : source, 180);
  return sampled.length ? sampled : source.slice(0, 1);
}

function isoDaysAgo(days: number, hour: number) {
  const date = new Date();
  date.setDate(date.getDate() - days);
  date.setHours(hour, 15, 0, 0);
  return date.toISOString();
}

function idFor(bib: string) {
  return `11111111-1111-4111-8111-${bib.padStart(12, "0")}`;
}

type SeedRunner = {
  name: string;
  bib: string;
  simulated?: { speedMps: number; distanceM: number };
  runs: { category: Run["category"]; courseId: string; meters: number | null; pace: number; daysAgo: number; hour: number }[];
};

const SEED: SeedRunner[] = [
  {
    name: "Ana Petrović",
    bib: "1042",
    runs: [
      { category: "custom", courseId: "marathon", meters: 3200, pace: 360, daysAgo: 2, hour: 18 },
      { category: "custom", courseId: "marathon", meters: 4400, pace: 360, daysAgo: 1, hour: 19 },
    ],
  },
  {
    name: "Marko Jović",
    bib: "7",
    simulated: { speedMps: 4.9, distanceM: 28000 },
    runs: [{ category: "marathon", courseId: "marathon", meters: null, pace: 253, daysAgo: 20, hour: 8 }],
  },
  {
    name: "Jelena Ilić",
    bib: "221",
    simulated: { speedMps: 3.9, distanceM: 15000 },
    runs: [{ category: "half", courseId: "half", meters: null, pace: 262, daysAgo: 18, hour: 9 }],
  },
  {
    name: "Stefan Nikolić",
    bib: "88",
    runs: [{ category: "5k", courseId: "5k", meters: null, pace: 238, daysAgo: 6, hour: 17 }],
  },
  {
    name: "Mia Kovač",
    bib: "315",
    runs: [{ category: "10k", courseId: "10k", meters: null, pace: 290, daysAgo: 8, hour: 18 }],
  },
  {
    name: "Luka Stojanović",
    bib: "1001",
    simulated: { speedMps: 3.3, distanceM: 8000 },
    runs: [{ category: "marathon", courseId: "marathon", meters: null, pace: 315, daysAgo: 30, hour: 8 }],
  },
  {
    name: "Sara Novak",
    bib: "77",
    simulated: { speedMps: 3.5, distanceM: 21000 },
    runs: [{ category: "half", courseId: "half", meters: null, pace: 308, daysAgo: 12, hour: 9 }],
  },
  {
    name: "Nikola Đorđević",
    bib: "256",
    simulated: { speedMps: 3.7, distanceM: 4500 },
    runs: [{ category: "5k", courseId: "5k", meters: null, pace: 266, daysAgo: 4, hour: 7 }],
  },
  {
    name: "Petar Ilić",
    bib: "512",
    runs: [{ category: "marathon", courseId: "marathon", meters: null, pace: 278, daysAgo: 40, hour: 8 }],
  },
  {
    name: "Ivana Marković",
    bib: "640",
    simulated: { speedMps: 3.4, distanceM: 11000 },
    runs: [{ category: "10k", courseId: "10k", meters: null, pace: 330, daysAgo: 9, hour: 18 }],
  },
];

type StoredRun = Run & { userId: string; points: { lat: number; lng: number; seq: number }[] };

const users = new Map<string, User>();
const runs: StoredRun[] = [];
const friends = new Set<string>();
const simStarted = Date.now();

const BADGES: Badge[] = [
  { code: "first_run", name: "Prvi korak", description: "Završi prvu trku.", xpReward: 40, earned: false, earnedAt: null },
  { code: "first_5k", name: "Prvih 5K", description: "Pretrči bar 5 km u jednoj trci.", xpReward: 80, earned: false, earnedAt: null },
  { code: "first_10k", name: "Dvocifreno", description: "Pretrči bar 10 km u jednoj trci.", xpReward: 100, earned: false, earnedAt: null },
  { code: "half_hero", name: "Polumaratonac", description: "Završi polumaraton ili pretrči bar 21,1 km.", xpReward: 150, earned: false, earnedAt: null },
  { code: "marathon_finisher", name: "Maratonac", description: "Završi maratonsku trku ili pretrči 42,2 km.", xpReward: 250, earned: false, earnedAt: null },
  { code: "pace_pr", name: "Lični rekord tempa", description: "Završi trku od bar 1 km bržim tempom nego ikad pre.", xpReward: 80, earned: false, earnedAt: null },
  { code: "streak_3", name: "Serija", description: "Trči tri kalendarska dana zaredom.", xpReward: 70, earned: false, earnedAt: null },
  { code: "social", name: "Ekipa", description: "Dodaj bar tri prijatelja.", xpReward: 40, earned: false, earnedAt: null },
];

for (const person of SEED) {
  const userId = idFor(person.bib);
  let distanceXp = 0;
  for (const plan of person.runs) {
    const points = track(plan.courseId, plan.meters);
    const distanceM = pathDistanceMeters(points);
    const movingTimeS = Math.round((distanceM / 1000) * plan.pace);
    distanceXp += Math.round(distanceM / 100);
    const startedAt = isoDaysAgo(plan.daysAgo, plan.hour);
    runs.push({
      id: `offline-${person.bib}-${plan.daysAgo}`,
      userId,
      status: "completed",
      category: plan.category,
      startedAt,
      endedAt: new Date(new Date(startedAt).getTime() + movingTimeS * 1000).toISOString(),
      movingTimeS,
      distanceM,
      steps: Math.round((172 / 60) * movingTimeS),
      avgPaceSecPerKm: plan.pace,
      avgSpeedMps: speedMps(distanceM, movingTimeS),
      isDemo: false,
      points: points.map((point, seq) => ({ ...point, seq })),
    });
  }
  const earned = earnedCodes(userId);
  const badgeXp = earned.reduce((sum, code) => sum + (BADGES.find((badge) => badge.code === code)?.xpReward ?? 0), 0);
  const xp = distanceXp + badgeXp;
  users.set(userId, {
    id: userId,
    name: person.name,
    bibNumber: person.bib,
    xp,
    level: levelForXp(xp),
    totalDistanceM: runs.filter((run) => run.userId === userId).reduce((sum, run) => sum + run.distanceM, 0),
    isSimulated: Boolean(person.simulated),
  });
}

friends.add(idFor("88"));
friends.add(idFor("315"));

function earnedCodes(userId: string) {
  const mine = runs.filter((run) => run.userId === userId && run.status === "completed").sort((a, b) => a.startedAt.localeCompare(b.startedAt));
  const codes = new Set<string>();
  let best: number | null = null;
  const days: string[] = [];
  for (const run of mine) {
    codes.add("first_run");
    if (run.distanceM >= 5000) codes.add("first_5k");
    if (run.distanceM >= 10000) codes.add("first_10k");
    if (run.distanceM >= 21097 || (run.category === "half" && run.distanceM >= 18000)) codes.add("half_hero");
    if (run.distanceM >= 42195 || (run.category === "marathon" && run.distanceM >= 30000)) codes.add("marathon_finisher");
    if (run.distanceM >= 1000 && run.avgPaceSecPerKm) {
      if (best != null && run.avgPaceSecPerKm < best) codes.add("pace_pr");
      best = best == null ? run.avgPaceSecPerKm : Math.min(best, run.avgPaceSecPerKm);
    }
    days.push(run.startedAt.slice(0, 10));
  }
  const unique = [...new Set(days)].sort();
  for (let i = 0; i < unique.length - 2; i++) {
    const a = Date.parse(`${unique[i]}T00:00:00Z`);
    const b = Date.parse(`${unique[i + 1]}T00:00:00Z`);
    const c = Date.parse(`${unique[i + 2]}T00:00:00Z`);
    if (b - a === 86_400_000 && c - b === 86_400_000) codes.add("streak_3");
  }
  if (friends.size >= 3 && userId === idFor("1042")) codes.add("social");
  return [...codes];
}

function refreshUser(userId: string) {
  const user = users.get(userId);
  if (!user) return;
  const mine = runs.filter((run) => run.userId === userId && run.status === "completed");
  const distanceXp = mine.reduce((sum, run) => sum + Math.round(run.distanceM / 100), 0);
  const badgeXp = earnedCodes(userId).reduce((sum, code) => sum + (BADGES.find((badge) => badge.code === code)?.xpReward ?? 0), 0);
  user.totalDistanceM = mine.reduce((sum, run) => sum + run.distanceM, 0);
  user.xp = distanceXp + badgeXp;
  user.level = levelForXp(user.xp);
}

function publicRun(run: StoredRun): Run {
  const { points: _points, userId: _userId, ...rest } = run;
  return rest;
}

function sessionUser(token: string | null): User {
  return users.get(token ?? "") ?? users.get(idFor("1042"))!;
}

function livePositions(): LivePosition[] {
  const course = lineOf("marathon");
  const length = Math.max(1, pathDistanceMeters(course));
  const elapsed = (Date.now() - simStarted) / 1000;
  const positions: LivePosition[] = [];
  for (const person of SEED) {
    if (!person.simulated || !friends.has(idFor(person.bib))) continue;
    const distance = (person.simulated.distanceM + person.simulated.speedMps * elapsed) % length;
    const point = pointAlong(course, distance);
    positions.push({
      userId: idFor(person.bib),
      name: person.name,
      bibNumber: person.bib,
      lat: point.lat,
      lng: point.lng,
      speedMps: person.simulated.speedMps,
      heading: point.heading,
      distanceM: distance,
      updatedAt: new Date().toISOString(),
    });
  }
  return positions;
}

function challengesFor(userId: string): Challenge[] {
  const cutoff = Date.now() - 7 * 86_400_000;
  const recent = runs.filter((run) => run.userId === userId && run.status === "completed" && new Date(run.startedAt).getTime() >= cutoff);
  const distance = recent.reduce((sum, run) => sum + run.distanceM, 0);
  const longest = recent.reduce((max, run) => Math.max(max, run.distanceM), 0);
  const specs = [
    { code: "rolling_km", title: "Nedeljni kilometri", description: "Pretrči 15 km u poslednjih 7 dana.", target: 15000, progress: distance, xpReward: 120 },
    { code: "rolling_runs", title: "Tri treninga", description: "Završi tri trke u poslednjih 7 dana.", target: 3, progress: recent.length, xpReward: 80 },
    { code: "rolling_long", title: "Duži izlazak", description: "Jedna trka od bar 5 km u poslednjih 7 dana.", target: 5000, progress: longest, xpReward: 80 },
  ];
  return specs.map((item) => ({
    ...item,
    metric: item.code,
    completedAt: item.progress >= item.target ? new Date().toISOString() : null,
  }));
}

export function offlineRequest<T>(path: string, init: RequestInit = {}, token: string | null = null): T {
  const url = new URL(path, "http://offline.local");
  const method = (init.method ?? "GET").toUpperCase();
  const body = init.body ? (JSON.parse(String(init.body)) as Record<string, unknown>) : {};
  const me = sessionUser(token);

  if (url.pathname === "/api/auth/login" && method === "POST") {
    const name = String(body.name ?? "").trim();
    const bib = String(body.bibNumber ?? "").trim();
    const existing = [...users.values()].find((user) => user.bibNumber === bib);
    if (existing) {
      if (existing.name.toLocaleLowerCase("sr") !== name.toLocaleLowerCase("sr")) {
        throw Object.assign(new Error("Ovaj startni broj je već registrovan na drugo ime."), { status: 409 });
      }
      return { user: existing } as T;
    }
    const created: User = {
      id: idFor(bib || "1"),
      name,
      bibNumber: bib,
      xp: 0,
      level: 1,
      totalDistanceM: 0,
      isSimulated: false,
    };
    users.set(created.id, created);
    return { user: created } as T;
  }

  if (url.pathname === "/api/me") return { user: me } as T;

  if (url.pathname === "/api/users/search") {
    const bib = url.searchParams.get("bib") ?? "";
    const name = (url.searchParams.get("name") ?? "").toLocaleLowerCase("sr");
    const found = [...users.values()].filter((user) => {
      if (user.id === me.id) return false;
      if (bib && user.bibNumber !== bib) return false;
      if (name && !user.name.toLocaleLowerCase("sr").includes(name)) return false;
      return Boolean(bib || name);
    });
    return { users: found.map((user) => ({ ...user, isFriend: friends.has(user.id) })) } as T;
  }

  if (url.pathname === "/api/friends" && method === "GET") {
    return {
      friends: [...friends].map((id) => users.get(id)).filter((user): user is User => Boolean(user)).map((user) => ({
        ...user,
        lat: null,
        lng: null,
        updatedAt: null,
      })),
    } as T;
  }

  if (url.pathname === "/api/friends" && method === "POST") {
    const friendId = String(body.friendId ?? "");
    const before = new Set(earnedCodes(me.id));
    if (users.has(friendId) && friendId !== me.id) friends.add(friendId);
    refreshUser(me.id);
    const gained = earnedCodes(me.id).filter((code) => !before.has(code));
    return {
      newBadges: gained.map((code) => BADGES.find((badge) => badge.code === code)).filter(Boolean),
    } as T;
  }

  if (url.pathname === "/api/friends/live") return { positions: livePositions() } as T;
  if (url.pathname === "/api/live") return { ok: true } as T;

  if (url.pathname === "/api/runs" && method === "POST") {
    const open = runs.find((run) => run.userId === me.id && run.status !== "completed");
    if (open) return { run: publicRun(open), resumed: true } as T;
    const created: StoredRun = {
      id: `offline-live-${Date.now()}`,
      userId: me.id,
      status: "active",
      category: (String(body.category ?? "custom") as Run["category"]),
      startedAt: new Date().toISOString(),
      endedAt: null,
      movingTimeS: 0,
      distanceM: 0,
      steps: 0,
      avgPaceSecPerKm: null,
      avgSpeedMps: null,
      isDemo: Boolean(body.isDemo),
      points: [],
    };
    runs.push(created);
    return { run: publicRun(created), resumed: false } as T;
  }

  if (url.pathname === "/api/runs" && method === "GET") {
    return { runs: runs.filter((run) => run.userId === me.id).map(publicRun).reverse() } as T;
  }

  const runMatch = url.pathname.match(/^\/api\/runs\/([^/]+)(?:\/(points|pause|resume|stop))?$/);
  if (runMatch) {
    const run = runs.find((item) => item.id === decodeURIComponent(runMatch[1]) && item.userId === me.id);
    if (!run) throw Object.assign(new Error("Trka nije pronađena."), { status: 404 });
    const action = runMatch[2];
    if (!action && method === "GET") return { run: publicRun(run), points: run.points } as T;
    if (action === "points") {
      const incoming = Array.isArray(body.points) ? body.points : [];
      for (const point of incoming as { lat: number; lng: number }[]) {
        run.points.push({ lat: Number(point.lat), lng: Number(point.lng), seq: run.points.length });
      }
      run.distanceM = pathDistanceMeters(run.points);
      run.movingTimeS = Number(body.movingTimeS) || run.movingTimeS;
      run.avgPaceSecPerKm = paceSecPerKm(run.distanceM, run.movingTimeS);
      run.avgSpeedMps = speedMps(run.distanceM, run.movingTimeS);
      return { ok: true, distanceM: run.distanceM, avgPace: run.avgPaceSecPerKm } as T;
    }
    if (action === "pause") {
      run.status = "paused";
      return { run: publicRun(run) } as T;
    }
    if (action === "resume") {
      run.status = "active";
      return { run: publicRun(run) } as T;
    }
    if (action === "stop") {
      if (run.status === "completed") return { run: publicRun(run), newBadges: [], xp: me.xp, level: me.level } as T;
      const before = new Set(earnedCodes(me.id));
      run.status = "completed";
      run.endedAt = new Date().toISOString();
      run.steps = Number(body.steps) || run.steps;
      run.movingTimeS = Number(body.movingTimeS) || run.movingTimeS;
      run.distanceM = pathDistanceMeters(run.points);
      run.avgPaceSecPerKm = paceSecPerKm(run.distanceM, run.movingTimeS);
      run.avgSpeedMps = speedMps(run.distanceM, run.movingTimeS);
      refreshUser(me.id);
      const gained = earnedCodes(me.id).filter((code) => !before.has(code));
      return {
        run: publicRun(run),
        newBadges: gained.map((code) => BADGES.find((badge) => badge.code === code)).filter(Boolean),
        xp: me.xp,
        level: me.level,
      } as T;
    }
  }

  if (url.pathname === "/api/leaderboard") {
    const scope = url.searchParams.get("scope") ?? "overall";
    const category = url.searchParams.get("category") ?? "all";
    const allowed = new Set<string>([me.id, ...friends]);
    const pool = [...users.values()].filter((user) => scope !== "friends" || allowed.has(user.id));
    let rows: BoardRow[];
    if (category === "all") {
      rows = pool
        .map((user) => {
          const mine = runs.filter((run) => run.userId === user.id && run.status === "completed");
          const distanceM = mine.reduce((sum, run) => sum + run.distanceM, 0);
          const best = mine.filter((run) => run.distanceM >= 1000 && run.avgPaceSecPerKm).map((run) => run.avgPaceSecPerKm as number);
          return {
            rank: 0,
            userId: user.id,
            name: user.name,
            bibNumber: user.bibNumber,
            level: user.level,
            distanceM,
            movingTimeS: null,
            bestPaceSecPerKm: best.length ? Math.min(...best) : null,
            runs: mine.length,
            me: user.id === me.id,
          };
        })
        .filter((row) => row.distanceM > 0)
        .sort((a, b) => b.distanceM - a.distanceM);
    } else {
      rows = [];
      for (const user of pool) {
        const best = runs
          .filter((run) => run.userId === user.id && run.status === "completed" && run.category === category)
          .sort((a, b) => a.movingTimeS - b.movingTimeS)[0];
        if (!best) continue;
        rows.push({
          rank: 0,
          userId: user.id,
          name: user.name,
          bibNumber: user.bibNumber,
          level: user.level,
          distanceM: best.distanceM,
          movingTimeS: best.movingTimeS,
          bestPaceSecPerKm: best.avgPaceSecPerKm,
          me: user.id === me.id,
        });
      }
      rows.sort((a, b) => (a.movingTimeS ?? 0) - (b.movingTimeS ?? 0));
    }
    rows.forEach((row, index) => {
      row.rank = index + 1;
    });
    return { ranking: category === "all" ? "distance" : "time", rows } as T;
  }

  if (url.pathname === "/api/gamification") {
    const codes = new Set(earnedCodes(me.id));
    refreshUser(me.id);
    const level = me.level;
    return {
      xp: me.xp,
      level,
      totalDistanceM: me.totalDistanceM,
      levelFloorXp: (level - 1) * 200,
      nextLevelXp: level * 200,
      badges: BADGES.map((badge) => ({ ...badge, earned: codes.has(badge.code), earnedAt: codes.has(badge.code) ? new Date().toISOString() : null })),
      challenges: challengesFor(me.id),
    } as T;
  }

  if (url.pathname === "/api/route") {
    return {
      meta: file.meta,
      courses: file.courses,
      pois: file.pois.map((poi, index) => ({ ...poi, id: index + 1 })),
    } as T;
  }

  if (url.pathname === "/api/places") {
    const q = (url.searchParams.get("q") ?? "").toLocaleLowerCase("sr");
    const places = file.pois
      .filter((poi) => poi.name.toLocaleLowerCase("sr").includes(q) || poi.description.toLocaleLowerCase("sr").includes(q))
      .slice(0, 12)
      .map((poi) => ({ ...poi, source: "route" }));
    return { places } as T;
  }

  return {} as T;
}
