export type LatLng = { lat: number; lng: number };

const EARTH_RADIUS_M = 6_371_000;

export function haversineMeters(a: LatLng, b: LatLng): number {
  const φ1 = (a.lat * Math.PI) / 180;
  const φ2 = (b.lat * Math.PI) / 180;
  const Δφ = ((b.lat - a.lat) * Math.PI) / 180;
  const Δλ = ((b.lng - a.lng) * Math.PI) / 180;
  const sinΔφ = Math.sin(Δφ / 2);
  const sinΔλ = Math.sin(Δλ / 2);
  const h = sinΔφ * sinΔφ + Math.cos(φ1) * Math.cos(φ2) * sinΔλ * sinΔλ;
  return 2 * EARTH_RADIUS_M * Math.asin(Math.min(1, Math.sqrt(h)));
}

export function pathDistanceMeters(points: LatLng[]): number {
  let total = 0;
  for (let i = 1; i < points.length; i++) {
    total += haversineMeters(points[i - 1], points[i]);
  }
  return total;
}

/** Seconds per kilometre. Null when the distance is too small to be a pace. */
export function paceSecPerKm(distanceM: number, durationS: number): number | null {
  if (!Number.isFinite(distanceM) || !Number.isFinite(durationS)) return null;
  if (distanceM < 1 || durationS < 0) return null;
  return durationS / (distanceM / 1000);
}

/** Metres per second over the whole effort. */
export function speedMps(distanceM: number, durationS: number): number | null {
  if (!Number.isFinite(distanceM) || !Number.isFinite(durationS)) return null;
  if (durationS <= 0 || distanceM < 0) return null;
  return distanceM / durationS;
}

export function formatPace(secPerKm: number | null | undefined): string {
  if (secPerKm == null || !Number.isFinite(secPerKm) || secPerKm <= 0 || secPerKm > 60 * 40) {
    return "—";
  }
  const total = Math.round(secPerKm);
  const min = Math.floor(total / 60);
  const sec = total % 60;
  return `${min}:${sec.toString().padStart(2, "0")}`;
}

export function formatDuration(totalSeconds: number): string {
  const safe = Math.max(0, Math.floor(totalSeconds));
  const hours = Math.floor(safe / 3600);
  const minutes = Math.floor((safe % 3600) / 60);
  const seconds = safe % 60;
  const mm = minutes.toString().padStart(2, "0");
  const ss = seconds.toString().padStart(2, "0");
  if (hours > 0) return `${hours}:${mm}:${ss}`;
  return `${minutes}:${ss}`;
}

export function formatDistanceKm(meters: number): string {
  if (!Number.isFinite(meters) || meters < 0) return "0.00";
  return (meters / 1000).toFixed(2);
}

export function formatSpeedKmh(mps: number | null | undefined): string {
  if (mps == null || !Number.isFinite(mps) || mps < 0) return "—";
  return (mps * 3.6).toFixed(1);
}

/** Level 1 from 0 XP, then one level per 200 XP. */
export function levelForXp(xp: number): number {
  const safe = Math.max(0, Math.floor(xp));
  return 1 + Math.floor(safe / 200);
}

export function xpFloorForLevel(level: number): number {
  return Math.max(0, level - 1) * 200;
}

export function bearingDegrees(a: LatLng, b: LatLng): number {
  const φ1 = (a.lat * Math.PI) / 180;
  const φ2 = (b.lat * Math.PI) / 180;
  const Δλ = ((b.lng - a.lng) * Math.PI) / 180;
  const y = Math.sin(Δλ) * Math.cos(φ2);
  const x = Math.cos(φ1) * Math.sin(φ2) - Math.sin(φ1) * Math.cos(φ2) * Math.cos(Δλ);
  return (Math.atan2(y, x) * 180) / Math.PI + (Math.atan2(y, x) < 0 ? 360 : 0);
}

export function pointAlong(
  points: LatLng[],
  distanceM: number,
): { lat: number; lng: number; heading: number } {
  if (points.length === 0) {
    throw new Error("pointAlong requires at least one point");
  }
  const first = points[0];
  if (points.length === 1 || distanceM <= 0) {
    const next = points[1] ?? first;
    return { lat: first.lat, lng: first.lng, heading: bearingDegrees(first, next) };
  }
  let remaining = distanceM;
  for (let i = 1; i < points.length; i++) {
    const seg = haversineMeters(points[i - 1], points[i]);
    if (remaining <= seg || i === points.length - 1) {
      const t = seg === 0 ? 0 : Math.min(1, remaining / seg);
      const lat = points[i - 1].lat + (points[i].lat - points[i - 1].lat) * t;
      const lng = points[i - 1].lng + (points[i].lng - points[i - 1].lng) * t;
      return { lat, lng, heading: bearingDegrees(points[i - 1], points[i]) };
    }
    remaining -= seg;
  }
  const last = points[points.length - 1];
  return { lat: last.lat, lng: last.lng, heading: 0 };
}

export function sliceToDistance(points: LatLng[], distanceM: number): LatLng[] {
  if (points.length === 0 || distanceM <= 0) return points.slice(0, 1);
  const out: LatLng[] = [points[0]];
  let remaining = distanceM;
  for (let i = 1; i < points.length; i++) {
    const seg = haversineMeters(points[i - 1], points[i]);
    if (remaining <= seg) {
      const t = seg === 0 ? 0 : remaining / seg;
      out.push({
        lat: points[i - 1].lat + (points[i].lat - points[i - 1].lat) * t,
        lng: points[i - 1].lng + (points[i].lng - points[i - 1].lng) * t,
      });
      return out;
    }
    out.push(points[i]);
    remaining -= seg;
  }
  return out;
}

export function sampleEvery(points: LatLng[], spacingM: number): LatLng[] {
  if (points.length === 0) return [];
  const out: LatLng[] = [points[0]];
  let since = 0;
  for (let i = 1; i < points.length; i++) {
    const seg = haversineMeters(points[i - 1], points[i]);
    since += seg;
    if (since >= spacingM) {
      out.push(points[i]);
      since = 0;
    }
  }
  const last = points[points.length - 1];
  const prev = out[out.length - 1];
  if (haversineMeters(prev, last) > 1) out.push(last);
  return out;
}
