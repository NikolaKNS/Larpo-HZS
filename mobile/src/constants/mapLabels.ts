import { CHEER_ZONE, POIS, SLAVIJA, type LatLng } from './course';

export const COURSE_LABELS = [
  ...POIS.filter((point) => point.kind === 'start' || point.kind === 'finish'),
  ...POIS.filter((point) => point.kind !== 'start' && point.kind !== 'finish'),
];

export const LIVE_LABELS = [
  { id: 'slavija', title: 'Slavija 18.4K', coordinate: SLAVIJA },
  { id: 'cheer', title: 'Cheer Zone', coordinate: CHEER_ZONE },
];

type Project = (coordinate: LatLng) => { x: number; y: number };

export function selectMapLabels<T extends { coordinate: LatLng }>(
  labels: T[],
  project: Project | undefined,
  runner: LatLng,
): T[] {
  if (!project) return [];

  // Reserve room for the runner and for the full width of the label chips.
  const runnerPoint = project(runner);
  const placed: ReturnType<Project>[] = [];
  return labels.filter(({ coordinate }) => {
    const point = project(coordinate);
    if (distance(point, runnerPoint) < 90 || placed.some((other) => distance(point, other) < 150)) {
      return false;
    }
    placed.push(point);
    return true;
  });
}

function distance(a: ReturnType<Project>, b: ReturnType<Project>) {
  return Math.hypot(a.x - b.x, a.y - b.y);
}

export function nativeLabelProjection(
  region: LatLng & { latitudeDelta: number; longitudeDelta: number },
  width: number,
  height: number,
): Project | undefined {
  const longitudeScale = Math.cos(region.latitude * Math.PI / 180);
  // Use the smaller scale on both axes to leave room when the map is rotated.
  const scale = Math.min(
    height / region.latitudeDelta,
    width / (region.longitudeDelta * longitudeScale),
  );
  if (!Number.isFinite(scale) || scale < 16_000) return undefined;
  return ({ latitude, longitude }) => ({
    x: (longitude - region.longitude) * longitudeScale * scale,
    y: (latitude - region.latitude) * scale,
  });
}
