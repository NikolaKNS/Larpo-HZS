import type { LatLng } from "../../shared/metrics.ts";

export type OsrmRoute = {
  distanceM: number;
  durationS: number;
  coordinates: LatLng[];
};

export function osrmRouteUrl(base: string, from: LatLng, to: LatLng, profile = "foot"): string {
  const root = base.replace(/\/$/, "");
  return `${root}/route/v1/${profile}/${from.lng},${from.lat};${to.lng},${to.lat}?overview=full&geometries=geojson`;
}

export async function routeBetween(base: string, from: LatLng, to: LatLng): Promise<OsrmRoute> {
  const url = osrmRouteUrl(base, from, to, "foot");
  const response = await fetch(url, {
    headers: { "User-Agent": "Larpo/1.0 (Belgrade marathon app)" },
    signal: AbortSignal.timeout(15000),
  });
  if (!response.ok) {
    throw new Error(`OSRM je vratio status ${response.status}`);
  }
  const body = (await response.json()) as {
    code?: string;
    routes?: { distance: number; duration: number; geometry: { coordinates: [number, number][] } }[];
  };
  const route = body.routes?.[0];
  if (body.code !== "Ok" || !route) {
    throw new Error("OSRM nije pronašao pešačku rutu.");
  }
  return {
    distanceM: route.distance,
    durationS: route.duration,
    coordinates: route.geometry.coordinates.map(([lng, lat]) => ({ lat, lng })),
  };
}
