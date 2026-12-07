import type { LatLng } from "../../../shared/metrics";
import type { FeedbackCategory } from "../../../shared/feedback";
import { offlineRequest } from "@/data/offline";

export const apiUrl = process.env.EXPO_PUBLIC_API_URL ?? "http://localhost:4000";
export const osrmUrl = (process.env.EXPO_PUBLIC_OSRM_URL ?? "https://router.project-osrm.org").replace(/\/$/, "");
export const googleMapsKey = process.env.EXPO_PUBLIC_GOOGLE_MAPS_API_KEY ?? "";

let token: string | null = null;
let localDemo = false;

export function setToken(value: string | null, demo = false) {
  token = value;
  localDemo = demo;
}

export class ApiError extends Error {
  status: number;
  constructor(status: number, message: string) {
    super(message);
    this.status = status;
  }
}

async function request<T>(path: string, init: RequestInit = {}): Promise<T> {
  if (localDemo) return offlineRequest<T>(path, init);
  const headers = new Headers(init.headers);
  headers.set("Content-Type", "application/json");
  if (token) headers.set("Authorization", `Bearer ${token}`);
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), 4000);
  try {
    const response = await fetch(`${apiUrl}${path}`, { ...init, headers, signal: controller.signal });
    const text = await response.text();
    const body = text ? JSON.parse(text) : null;
    if (!response.ok) throw new ApiError(response.status, body?.error ?? `Greška ${response.status}`);
    return body as T;
  } finally {
    clearTimeout(timer);
  }
}

export type User = {
  id: string;
  name: string;
  bibNumber: string;
  xp: number;
  level: number;
  totalDistanceM: number;
  isSimulated: boolean;
};

export type Run = {
  id: string;
  title: string | null;
  status: "active" | "paused" | "completed";
  category: string;
  startedAt: string;
  endedAt: string | null;
  movingTimeS: number;
  distanceM: number;
  steps: number;
  avgPaceSecPerKm: number | null;
  avgSpeedMps: number | null;
  isDemo: boolean;
  spectatorSharing: boolean;
};

type LoginResult = { user: User; token: string };

export type Badge = {
  code: string;
  name: string;
  description: string;
  xpReward: number;
  earned: boolean;
  earnedAt: string | null;
};

export type Challenge = {
  code: string;
  title: string;
  description: string;
  metric: string;
  target: number;
  progress: number;
  xpReward: number;
  completedAt: string | null;
};

export type Course = {
  id: string;
  name: string;
  officialDistanceM: number | null;
  measuredDistanceM: number;
  geojson: { type: "LineString"; coordinates: [number, number][] };
};

export type Poi = {
  id: number;
  courseId: string;
  name: string;
  kind: "start" | "finish" | "km" | "water" | "viewing";
  lat: number;
  lng: number;
  km: number | null;
  description: string;
};

export type LivePosition = {
  userId: string;
  name: string;
  bibNumber: string;
  lat: number;
  lng: number;
  speedMps: number | null;
  heading: number | null;
  distanceM: number;
  updatedAt: string;
};

export type BoardRow = {
  rank: number;
  userId: string;
  name: string;
  bibNumber: string;
  level: number;
  distanceM: number;
  movingTimeS: number | null;
  bestPaceSecPerKm: number | null;
  runs?: number;
  me: boolean;
};

export const api = {
  login: (name: string, bibNumber: string, password: string) =>
    request<LoginResult>("/api/auth/login", { method: "POST", body: JSON.stringify({ name, bibNumber, password }) }),
  register: (name: string, bibNumber: string, password: string) =>
    request<LoginResult>("/api/auth/register", { method: "POST", body: JSON.stringify({ name, bibNumber, password }) }),
  demo: () => offlineRequest<{ user: User }>("/api/me"),
  logout: () => request<void>("/api/auth/session", { method: "DELETE" }),
  me: () => request<{ user: User }>("/api/me"),
  submitFeedback: (category: FeedbackCategory, message: string, submissionId: string) =>
    request<{ id: string }>("/api/feedback", { method: "POST", body: JSON.stringify({ category, message, submissionId }) }),
  search: (bib: string, name: string) =>
    request<{ users: (User & { isFriend: boolean })[] }>(
      `/api/users/search?bib=${encodeURIComponent(bib)}&name=${encodeURIComponent(name)}`,
    ),
  friends: () =>
    request<{ friends: (User & { lat: number | null; lng: number | null; updatedAt: string | null })[] }>("/api/friends"),
  addFriend: (friendId: string) =>
    request<{ newBadges: { code: string; name: string; description: string }[] }>("/api/friends", {
      method: "POST",
      body: JSON.stringify({ friendId }),
    }),
  liveFriends: () => request<{ positions: LivePosition[] }>("/api/friends/live"),
  live: (body: { lat: number; lng: number; speedMps?: number | null; heading?: number | null }) =>
    request("/api/live", { method: "POST", body: JSON.stringify(body) }),
  startRun: (category: string, isDemo: boolean) =>
    request<{ run: Run; resumed: boolean }>("/api/runs", { method: "POST", body: JSON.stringify({ category, isDemo }) }),
  shareSpectatorLocation: (id: string, enabled: boolean) =>
    request<{ run: Run }>(`/api/runs/${id}/spectator-sharing`, { method: "PUT", body: JSON.stringify({ enabled }) }),
  runs: () => request<{ runs: Run[] }>("/api/runs"),
  run: (id: string) => request<{ run: Run; points: { lat: number; lng: number; seq: number }[] }>(`/api/runs/${encodeURIComponent(id)}`),
  renameRun: (id: string, title: string | null) =>
    request<{ run: Run }>(`/api/runs/${encodeURIComponent(id)}`, { method: "PATCH", body: JSON.stringify({ title }) }),
  deleteRun: (id: string) => request<void>(`/api/runs/${encodeURIComponent(id)}`, { method: "DELETE" }),
  addPoints: (
    id: string,
    points: { lat: number; lng: number; speedMps?: number | null; recordedAt: string }[],
    movingTimeS: number,
    heading?: number,
  ) =>
    request<{ distanceM: number; avgPace: number | null }>(`/api/runs/${id}/points`, {
      method: "POST",
      body: JSON.stringify({ points, movingTimeS, heading }),
    }),
  pause: (id: string) => request<{ run: Run }>(`/api/runs/${id}/pause`, { method: "POST" }),
  resume: (id: string) => request<{ run: Run }>(`/api/runs/${id}/resume`, { method: "POST" }),
  stop: (id: string, movingTimeS: number, steps: number) =>
    request<{ run: Run; newBadges: { code: string; name: string; description: string }[]; xp: number; xpGained?: number; level: number }>(
      `/api/runs/${id}/stop`,
      { method: "POST", body: JSON.stringify({ movingTimeS, steps }) },
    ),
  leaderboard: (scope: string, category: string) =>
    request<{ ranking: "distance" | "time"; rows: BoardRow[] }>(
      `/api/leaderboard?scope=${scope}&category=${category}`,
    ),
  gamification: () =>
    request<{
      xp: number;
      level: number;
      totalDistanceM: number;
      levelFloorXp: number;
      nextLevelXp: number;
      badges: Badge[];
      challenges: Challenge[];
    }>("/api/gamification"),
  route: () =>
    request<{
      meta: { approximation?: string; measuredMeters?: Record<string, number>; officialMeters?: Record<string, number> };
      courses: Course[];
      pois: Poi[];
    }>("/api/route"),
  places: (q: string) =>
    request<{ places: { name: string; lat: number; lng: number; kind: string; description: string; source: string }[] }>(
      `/api/places?q=${encodeURIComponent(q)}`,
    ),
};

export async function osrmFoot(from: LatLng, to: LatLng) {
  const url = `${osrmUrl}/route/v1/foot/${from.lng},${from.lat};${to.lng},${to.lat}?overview=full&geometries=geojson`;
  const response = await fetch(url);
  if (!response.ok) throw new Error("OSRM nije dostupan.");
  const body = await response.json();
  const route = body.routes?.[0];
  if (!route) throw new Error("Nema pešačke rute do te tačke.");
  return {
    distanceM: route.distance as number,
    durationS: route.duration as number,
    coordinates: (route.geometry.coordinates as [number, number][]).map(([lng, lat]) => ({
      latitude: lat,
      longitude: lng,
    })),
  };
}
