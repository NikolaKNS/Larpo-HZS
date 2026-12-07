export type LatLng = { latitude: number; longitude: number };

export const SLAVIJA: LatLng = { latitude: 44.80285, longitude: 20.46635 };
export const TERAZIJE: LatLng = { latitude: 44.8129, longitude: 20.4606 };
export const FINISH: LatLng = { latitude: 44.81335, longitude: 20.4604 };
export const START: LatLng = { latitude: 44.80555, longitude: 20.4676 };

/** Close-up segment used on the live Run map (matches the Slavija layout). */
export const LIVE_ROUTE: LatLng[] = [
  { latitude: 44.79945, longitude: 20.46585 },
  { latitude: 44.80055, longitude: 20.46605 },
  { latitude: 44.80165, longitude: 20.4662 },
  { latitude: 44.80285, longitude: 20.46635 },
  { latitude: 44.80335, longitude: 20.46815 },
  { latitude: 44.80385, longitude: 20.4709 },
  { latitude: 44.8044, longitude: 20.4744 },
  { latitude: 44.8051, longitude: 20.4787 },
  { latitude: 44.80585, longitude: 20.4831 },
];

export const CHEER_ZONE: LatLng = { latitude: 44.80382, longitude: 20.47115 };

export const STREET_LABELS: { name: string; coordinate: LatLng; vertical?: boolean }[] = [
  { name: 'Terazije', coordinate: { latitude: 44.80295, longitude: 20.46455 } },
  { name: 'Bulevar Kralja Aleksandra', coordinate: { latitude: 44.80415, longitude: 20.4718 } },
  { name: 'Kralja Milana', coordinate: { latitude: 44.80115, longitude: 20.46685 }, vertical: true },
];

/** Simplified official 42.2 km Belgrade Marathon course. */
export const FULL_ROUTE: LatLng[] = [
  START,
  { latitude: 44.80715, longitude: 20.4661 },
  SLAVIJA,
  { latitude: 44.8051, longitude: 20.4602 },
  { latitude: 44.8086, longitude: 20.4568 },
  { latitude: 44.8121, longitude: 20.4518 },
  { latitude: 44.81485, longitude: 20.4484 },
  { latitude: 44.8191, longitude: 20.434 },
  { latitude: 44.8214, longitude: 20.4195 },
  { latitude: 44.8196, longitude: 20.4098 },
  { latitude: 44.8158, longitude: 20.4075 },
  { latitude: 44.8082, longitude: 20.4048 },
  { latitude: 44.8002, longitude: 20.4148 },
  { latitude: 44.7956, longitude: 20.4232 },
  { latitude: 44.8004, longitude: 20.416 },
  { latitude: 44.8084, longitude: 20.406 },
  { latitude: 44.8142, longitude: 20.4095 },
  { latitude: 44.8196, longitude: 20.4182 },
  { latitude: 44.8222, longitude: 20.4295 },
  { latitude: 44.8302, longitude: 20.4148 },
  { latitude: 44.843, longitude: 20.411 },
  { latitude: 44.8385, longitude: 20.398 },
  { latitude: 44.8282, longitude: 20.3855 },
  { latitude: 44.818, longitude: 20.378 },
  { latitude: 44.8052, longitude: 20.375 },
  { latitude: 44.8048, longitude: 20.3945 },
  { latitude: 44.8075, longitude: 20.4055 },
  { latitude: 44.8142, longitude: 20.41 },
  { latitude: 44.8196, longitude: 20.418 },
  { latitude: 44.81485, longitude: 20.4484 },
  { latitude: 44.8115, longitude: 20.4556 },
  { latitude: 44.8076, longitude: 20.4612 },
  { latitude: 44.8071, longitude: 20.4638 },
  TERAZIJE,
  FINISH,
];

export const POIS: {
  id: string;
  title: string;
  coordinate: LatLng;
  kind: 'start' | 'finish' | 'water' | 'cheer' | 'checkpoint';
}[] = [
  { id: 'start', title: 'Start · BKA / Resavska', coordinate: START, kind: 'start' },
  { id: 'slavija', title: 'Slavija', coordinate: SLAVIJA, kind: 'checkpoint' },
  { id: 'cheer', title: 'Cheer Zone', coordinate: CHEER_ZONE, kind: 'cheer' },
  { id: 'ada', title: 'Water · Most na Adi', coordinate: { latitude: 44.7956, longitude: 20.4232 }, kind: 'water' },
  { id: 'zemun', title: 'Water · Zemun', coordinate: { latitude: 44.843, longitude: 20.411 }, kind: 'water' },
  { id: 'finish', title: 'Finish · Hotel Moskva', coordinate: FINISH, kind: 'finish' },
];

export const TOTAL_KM: Record<'10K' | '21K' | '42K', number> = {
  '10K': 10,
  '21K': 21.097,
  '42K': 42.195,
};

export const START_DISTANCE_KM = 18.4;
export const START_ELAPSED_SEC = 1 * 3600 + 25 * 60 + 17;
export const TARGET_PACE_SEC = 4 * 60 + 38;

export const MAP_STYLE = [
  { elementType: 'geometry', stylers: [{ color: '#f4f5f8' }] },
  { elementType: 'labels.icon', stylers: [{ visibility: 'off' }] },
  { elementType: 'labels.text.fill', stylers: [{ color: '#9aa3b5' }] },
  { elementType: 'labels.text.stroke', stylers: [{ color: '#ffffff' }] },
  { featureType: 'administrative', stylers: [{ visibility: 'off' }] },
  { featureType: 'poi', stylers: [{ visibility: 'off' }] },
  { featureType: 'road', elementType: 'geometry', stylers: [{ color: '#ffffff' }] },
  { featureType: 'road.arterial', elementType: 'geometry', stylers: [{ color: '#ffffff' }] },
  { featureType: 'road.highway', elementType: 'geometry', stylers: [{ color: '#ffffff' }] },
  { featureType: 'road', elementType: 'geometry.stroke', stylers: [{ color: '#e4e7ef' }] },
  { featureType: 'transit', stylers: [{ visibility: 'off' }] },
  { featureType: 'water', elementType: 'geometry', stylers: [{ color: '#d5e4f7' }] },
  { featureType: 'landscape.man_made', elementType: 'geometry', stylers: [{ color: '#eceef3' }] },
  { featureType: 'landscape.natural', elementType: 'geometry', stylers: [{ color: '#eef1f6' }] },
];

function toRad(value: number) {
  return (value * Math.PI) / 180;
}

export function haversineKm(a: LatLng, b: LatLng) {
  const R = 6371;
  const dLat = toRad(b.latitude - a.latitude);
  const dLon = toRad(b.longitude - a.longitude);
  const lat1 = toRad(a.latitude);
  const lat2 = toRad(b.latitude);
  const h =
    Math.sin(dLat / 2) ** 2 + Math.cos(lat1) * Math.cos(lat2) * Math.sin(dLon / 2) ** 2;
  return 2 * R * Math.asin(Math.min(1, Math.sqrt(h)));
}

export function routeLengthKm(points: LatLng[]) {
  let total = 0;
  for (let i = 1; i < points.length; i += 1) {
    total += haversineKm(points[i - 1], points[i]);
  }
  return total;
}

export function pointAlong(points: LatLng[], km: number): LatLng {
  if (points.length === 0) return SLAVIJA;
  if (km <= 0) return points[0];
  let remaining = km;
  for (let i = 0; i < points.length - 1; i += 1) {
    const seg = haversineKm(points[i], points[i + 1]);
    if (remaining <= seg) {
      const t = seg === 0 ? 0 : remaining / seg;
      return {
        latitude: points[i].latitude + t * (points[i + 1].latitude - points[i].latitude),
        longitude: points[i].longitude + t * (points[i + 1].longitude - points[i].longitude),
      };
    }
    remaining -= seg;
  }
  return points[points.length - 1];
}

export function traveledPath(points: LatLng[], km: number): LatLng[] {
  if (points.length === 0) return [];
  if (km <= 0) return [points[0]];
  const path: LatLng[] = [points[0]];
  let remaining = km;
  for (let i = 0; i < points.length - 1; i += 1) {
    const seg = haversineKm(points[i], points[i + 1]);
    if (remaining <= seg) {
      path.push(pointAlong([points[i], points[i + 1]], remaining));
      return path;
    }
    path.push(points[i + 1]);
    remaining -= seg;
  }
  return path;
}

export function formatClock(totalSeconds: number) {
  const safe = Math.max(0, Math.floor(totalSeconds));
  const h = Math.floor(safe / 3600);
  const m = Math.floor((safe % 3600) / 60);
  const s = safe % 60;
  return `${h}:${String(m).padStart(2, '0')}:${String(s).padStart(2, '0')}`;
}

export function formatPace(secPerKm: number) {
  if (!Number.isFinite(secPerKm) || secPerKm <= 0) return '--:--';
  const total = Math.round(secPerKm);
  const m = Math.floor(total / 60);
  const s = total % 60;
  return `${m}:${String(s).padStart(2, '0')}`;
}

export type Split = {
  km: number;
  label: string;
  paceSec: number;
  elapsedSec: number;
  done: boolean;
};

export function buildSplits(distanceKm: number, elapsedSec: number, totalKm: number): Split[] {
  const completed = Math.min(Math.floor(distanceKm), Math.floor(totalKm));
  const lastWholeKm = Math.floor(totalKm);
  const items: Split[] = [];
  let acc = 0;
  for (let km = 1; km <= lastWholeKm; km += 1) {
    const jitter = ((km * 17) % 7) - 3;
    const pace = TARGET_PACE_SEC + jitter;
    acc += pace;
    items.push({
      km,
      label: `${km} km`,
      paceSec: pace,
      elapsedSec: acc,
      done: km <= completed,
    });
  }
  if (totalKm - lastWholeKm > 0.05) {
    const fraction = totalKm - lastWholeKm;
    acc += TARGET_PACE_SEC * fraction;
    items.push({
      km: totalKm,
      label: `${totalKm.toFixed(1)} km`,
      paceSec: TARGET_PACE_SEC,
      elapsedSec: acc,
      done: distanceKm >= totalKm - 0.05,
    });
  }
  if (items.length && elapsedSec > 0) {
    const currentIndex = Math.min(Math.max(completed, 0), items.length - 1);
    items[currentIndex].elapsedSec = Math.min(items[currentIndex].elapsedSec, elapsedSec);
  }
  return items;
}
