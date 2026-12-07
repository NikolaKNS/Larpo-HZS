export type UserRow = {
  id: string;
  name: string;
  bib_number: string;
  xp: number;
  level: number;
  total_distance_m: number;
  is_simulated: boolean;
  created_at: Date | string;
};

export type RunRow = {
  id: string;
  user_id: string;
  title: string | null;
  status: "active" | "paused" | "completed";
  category: "5k" | "10k" | "half" | "marathon" | "custom";
  started_at: Date | string;
  ended_at: Date | string | null;
  moving_time_s: number;
  distance_m: number;
  steps: number;
  avg_pace_sec_per_km: number | null;
  avg_speed_mps: number | null;
  is_demo: boolean;
  spectator_sharing_since: Date | string | null;
};

declare global {
  namespace Express {
    interface Request {
      user?: UserRow;
    }
  }
}

export const CATEGORIES = ["5k", "10k", "half", "marathon", "custom"] as const;

export function userJson(user: UserRow) {
  return {
    id: user.id,
    name: user.name,
    bibNumber: user.bib_number,
    xp: user.xp,
    level: user.level,
    totalDistanceM: user.total_distance_m,
    isSimulated: user.is_simulated,
  };
}

export function runJson(run: RunRow) {
  return {
    id: run.id,
    userId: run.user_id,
    title: run.title,
    status: run.status,
    category: run.category,
    startedAt: run.started_at,
    endedAt: run.ended_at,
    movingTimeS: run.moving_time_s,
    distanceM: run.distance_m,
    steps: run.steps,
    avgPaceSecPerKm: run.avg_pace_sec_per_km,
    avgSpeedMps: run.avg_speed_mps,
    isDemo: run.is_demo,
    spectatorSharing: run.spectator_sharing_since != null,
  };
}
