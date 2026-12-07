import { createContext, useContext, useEffect, useMemo, useRef, type ReactNode } from 'react';

import {
  FULL_ROUTE,
  LIVE_ROUTE,
  POIS,
  TARGET_PACE_SEC,
  TOTAL_KM,
  pointAlong,
  routeLengthKm,
  traveledPath,
  type LatLng,
} from '@/constants/course';
import { categoryForDistance, useAuth } from '@/context/AuthContext';
import { useRun } from '@/state/run';

export type CoursePoi = {
  id: string;
  title: string;
  coordinate: LatLng;
  kind: 'start' | 'finish' | 'water' | 'cheer' | 'checkpoint';
};

type RaceContextValue = {
  elapsedSec: number;
  distanceKm: number;
  paceSec: number;
  position: LatLng;
  liveTraveled: LatLng[];
  liveRoute: LatLng[];
  fullPosition: LatLng;
  fullTraveled: LatLng[];
  fullRoute: LatLng[];
  pois: CoursePoi[];
  remainingKm: number;
  totalKm: number;
  tracking: 'demo' | 'gps';
  error: string | null;
};

const RaceContext = createContext<RaceContextValue | undefined>(undefined);

function toLatLng(point: { lat: number; lng: number }): LatLng {
  return { latitude: point.lat, longitude: point.lng };
}

function geojsonToRoute(coordinates: [number, number][]): LatLng[] {
  return coordinates.map(([lng, lat]) => ({ latitude: lat, longitude: lng }));
}

function poiKind(kind: string): CoursePoi['kind'] {
  if (kind === 'start' || kind === 'finish' || kind === 'water') return kind;
  if (kind === 'viewing') return 'cheer';
  return 'checkpoint';
}

export function RaceProvider({ children }: { children: ReactNode }) {
  const { runner, localDemo } = useAuth();
  const run = useRun();
  const { start, routePack } = run;
  const startedFor = useRef<string | null>(null);

  useEffect(() => {
    if (!runner || !localDemo) {
      startedFor.current = null;
      return;
    }
    if (startedFor.current === runner.id) return;
    if (!routePack) return;
    startedFor.current = runner.id;
    start(categoryForDistance(runner.distance), true).catch(() => undefined);
  }, [runner, localDemo, routePack, start]);

  const totalKm = TOTAL_KM[runner?.distance ?? '42K'];
  const elapsedSec = run.movingMs / 1000;
  const distanceKm = Math.min(totalKm, run.distanceM / 1000);
  const paceSec = distanceKm > 0.05 ? elapsedSec / distanceKm : TARGET_PACE_SEC;

  const value = useMemo(() => {
    const marathon = run.routePack?.courses.find((course) => course.id === 'marathon');
    const fullRoute =
      marathon && marathon.geojson.coordinates.length > 1
        ? geojsonToRoute(marathon.geojson.coordinates)
        : FULL_ROUTE;
    const liveRoute = fullRoute.length > 1 ? fullRoute : LIVE_ROUTE;
    const pois: CoursePoi[] =
      run.routePack?.pois.map((poi) => ({
        id: String(poi.id),
        title: poi.name,
        coordinate: { latitude: poi.lat, longitude: poi.lng },
        kind: poiKind(poi.kind),
      })) ?? POIS;

    const last = run.points[run.points.length - 1];
    const along = pointAlong(fullRoute, Math.min(routeLengthKm(fullRoute), Math.max(0, distanceKm)));
    const fullPosition = last ? toLatLng(last) : along;
    const fromPoints = run.points.map(toLatLng);
    const fullTraveled = fromPoints.length > 1 ? fromPoints : traveledPath(fullRoute, distanceKm);
    const liveTraveled = fullTraveled.length > 8 ? fullTraveled.slice(-48) : fullTraveled;

    return {
      elapsedSec,
      distanceKm,
      paceSec,
      position: fullPosition,
      liveTraveled,
      liveRoute,
      fullPosition,
      fullTraveled,
      fullRoute,
      pois,
      remainingKm: Math.max(0, totalKm - distanceKm),
      totalKm,
      tracking: run.demo ? ('demo' as const) : ('gps' as const),
      error: run.error,
    };
  }, [distanceKm, elapsedSec, paceSec, run.demo, run.error, run.points, run.routePack, totalKm]);

  return <RaceContext.Provider value={value}>{children}</RaceContext.Provider>;
}

export function useRace() {
  const ctx = useContext(RaceContext);
  if (!ctx) throw new Error('useRace must be used within RaceProvider');
  return ctx;
}
