import { Pedometer } from "expo-sensors";
import * as Location from "expo-location";
import { createContext, useContext, useEffect, useMemo, useRef, useState, type ReactNode } from "react";
import { haversineMeters, pathDistanceMeters, pointAlong, type LatLng } from "../../../shared/metrics";
import { api, type Course, type Poi, type Run } from "@/lib/api";
import { useAuth } from "@/context/AuthContext";

const DEMO_SCALE = 20;
const DEMO_SPEED = 1000 / 300;

export type TrackPoint = LatLng & { speedMps?: number | null; recordedAt: string; heading?: number };

type StopResult = {
  run: Run;
  newBadges: { code: string; name: string; description: string }[];
  xp: number;
  level: number;
};

type RunValue = {
  phase: "idle" | "running" | "paused";
  category: string;
  setCategory: (value: string) => void;
  demo: boolean;
  setDemo: (value: boolean) => void;
  movingMs: number;
  distanceM: number;
  steps: number;
  speedMps: number | null;
  points: TrackPoint[];
  error: string | null;
  routePack: { courses: Course[]; pois: Poi[]; note: string } | null;
  start: () => Promise<void>;
  pause: () => Promise<void>;
  resume: () => Promise<void>;
  stop: () => Promise<StopResult | null>;
};

const RunContext = createContext<RunValue | null>(null);

export function RunProvider({ children }: { children: ReactNode }) {
  const { user } = useAuth();
  const [phase, setPhase] = useState<RunValue["phase"]>("idle");
  const [category, setCategory] = useState("5k");
  const [demo, setDemo] = useState(true);
  const [movingMs, setMovingMs] = useState(0);
  const [distanceM, setDistanceM] = useState(0);
  const [steps, setSteps] = useState(0);
  const [speedMps, setSpeedMps] = useState<number | null>(null);
  const [points, setPoints] = useState<TrackPoint[]>([]);
  const [error, setError] = useState<string | null>(null);
  const [routePack, setRoutePack] = useState<RunValue["routePack"]>(null);

  const phaseRef = useRef(phase);
  const demoRef = useRef(demo);
  const runIdRef = useRef<string | null>(null);
  const movingRef = useRef(0);
  const distanceRef = useRef(0);
  const stepsRef = useRef(0);
  const pointsRef = useRef<TrackPoint[]>([]);
  const queueRef = useRef<TrackPoint[]>([]);
  const courseRef = useRef<LatLng[]>([]);
  const lastWall = useRef(Date.now());
  const lastPointAt = useRef(0);
  const lastFix = useRef(0);
  const watchRef = useRef<Location.LocationSubscription | null>(null);
  const pedoRef = useRef<{ remove: () => void } | null>(null);
  const flushing = useRef(false);

  useEffect(() => {
    phaseRef.current = phase;
  }, [phase]);
  useEffect(() => {
    demoRef.current = demo;
  }, [demo]);

  useEffect(() => {
    if (!user) return;
    api.route()
      .then((pack) => {
        const marathon = pack.courses.find((course) => course.id === "marathon");
        courseRef.current = (marathon?.geojson.coordinates ?? []).map(([lng, lat]) => ({ lat, lng }));
        setRoutePack({
          courses: pack.courses,
          pois: pack.pois,
          note: String(pack.meta.approximation ?? ""),
        });
      })
      .catch(() => setError("Staza nije učitana. Proveri da li API radi."));
  }, [user]);

  function pushPoint(point: TrackPoint) {
    pointsRef.current = [...pointsRef.current, point];
    queueRef.current.push(point);
    setPoints(pointsRef.current);
  }

  async function flush() {
    if (flushing.current || !runIdRef.current || queueRef.current.length === 0) return;
    const batch = queueRef.current.splice(0, queueRef.current.length);
    flushing.current = true;
    try {
      const heading = batch[batch.length - 1]?.heading;
      await api.addPoints(
        runIdRef.current,
        batch.map((point) => ({
          lat: point.lat,
          lng: point.lng,
          speedMps: point.speedMps,
          recordedAt: point.recordedAt,
        })),
        Math.round(movingRef.current / 1000),
        heading,
      );
      const last = batch[batch.length - 1];
      await api.live({ lat: last.lat, lng: last.lng, speedMps: last.speedMps, heading: last.heading });
    } catch (err) {
      queueRef.current.unshift(...batch);
      setError(err instanceof Error ? err.message : "Tačke nisu sačuvane.");
    } finally {
      flushing.current = false;
    }
  }

  useEffect(() => {
    const timer = setInterval(() => {
      if (phaseRef.current !== "running") return;
      const now = Date.now();
      const delta = now - lastWall.current;
      lastWall.current = now;
      if (!demoRef.current) {
        movingRef.current += delta;
        setMovingMs(movingRef.current);
        return;
      }
      const raceMs = delta * DEMO_SCALE;
      movingRef.current += raceMs;
      distanceRef.current += DEMO_SPEED * (raceMs / 1000);
      stepsRef.current += (172 / 60) * (raceMs / 1000);
      setMovingMs(movingRef.current);
      setDistanceM(distanceRef.current);
      setSteps(Math.round(stepsRef.current));
      setSpeedMps(DEMO_SPEED);
      const course = courseRef.current;
      if (course.length > 1 && distanceRef.current - lastPointAt.current >= 35) {
        const length = pathDistanceMeters(course);
        const spot = pointAlong(course, distanceRef.current % length);
        pushPoint({
          lat: spot.lat,
          lng: spot.lng,
          speedMps: DEMO_SPEED,
          heading: spot.heading,
          recordedAt: new Date().toISOString(),
        });
        lastPointAt.current = distanceRef.current;
      }
    }, 200);
    const sync = setInterval(() => {
      if (phaseRef.current === "running") flush().catch(() => undefined);
    }, 4000);
    return () => {
      clearInterval(timer);
      clearInterval(sync);
    };
  }, []);

  async function stopSensors() {
    watchRef.current?.remove();
    watchRef.current = null;
    pedoRef.current?.remove();
    pedoRef.current = null;
  }

  async function startSensors() {
    watchRef.current = await Location.watchPositionAsync(
      { accuracy: Location.Accuracy.BestForNavigation, timeInterval: 2000, distanceInterval: 5 },
      (fix) => {
        if (phaseRef.current !== "running") return;
        const point = { lat: fix.coords.latitude, lng: fix.coords.longitude };
        const accuracy = fix.coords.accuracy ?? 0;
        if (accuracy > 40) return;
        const previous = pointsRef.current[pointsRef.current.length - 1];
        const now = Date.now();
        if (previous) {
          const moved = haversineMeters(previous, point);
          const dt = (now - lastFix.current) / 1000;
          if (moved < 4) return;
          if (dt > 0 && moved / dt > 8) return;
          distanceRef.current += moved;
          setDistanceM(distanceRef.current);
        }
        lastFix.current = now;
        const speed = fix.coords.speed != null && fix.coords.speed > 0 ? fix.coords.speed : null;
        if (speed) setSpeedMps(speed);
        pushPoint({ ...point, speedMps: speed, recordedAt: new Date(fix.timestamp).toISOString() });
      },
    );
    const available = await Pedometer.isAvailableAsync();
    if (!available) return;
    const permission = await Pedometer.requestPermissionsAsync();
    if (permission.status !== "granted") return;
    const base = stepsRef.current;
    pedoRef.current = Pedometer.watchStepCount((update) => {
      if (phaseRef.current !== "running") return;
      stepsRef.current = base + update.steps;
      setSteps(Math.round(stepsRef.current));
    });
  }

  function resetCounters() {
    movingRef.current = 0;
    distanceRef.current = 0;
    stepsRef.current = 0;
    pointsRef.current = [];
    queueRef.current = [];
    lastPointAt.current = 0;
    setMovingMs(0);
    setDistanceM(0);
    setSteps(0);
    setSpeedMps(null);
    setPoints([]);
  }

  const value = useMemo<RunValue>(
    () => ({
      phase,
      category,
      setCategory,
      demo,
      setDemo,
      movingMs,
      distanceM,
      steps,
      speedMps,
      points,
      error,
      routePack,
      async start() {
        setError(null);
        try {
          if (!demoRef.current) {
            const permission = await Location.requestForegroundPermissionsAsync();
            if (permission.status !== "granted") {
              throw new Error("Larpo nema dozvolu za lokaciju. Uključi je ili ostavi demo režim.");
            }
          } else if (courseRef.current.length < 2) {
            throw new Error("Demo traži stazu sa servera. Sačekaj trenutak ili proveri API.");
          }
          const created = await api.startRun(category, demoRef.current);
          runIdRef.current = created.run.id;
          if (!created.resumed) resetCounters();
          lastWall.current = Date.now();
          phaseRef.current = "running";
          setPhase("running");
          if (!demoRef.current) await startSensors();
        } catch (err) {
          setError(err instanceof Error ? err.message : "Trka nije pokrenuta.");
        }
      },
      async pause() {
        if (!runIdRef.current) return;
        await stopSensors();
        phaseRef.current = "paused";
        setPhase("paused");
        await api.pause(runIdRef.current);
        await flush();
      },
      async resume() {
        if (!runIdRef.current) return;
        await api.resume(runIdRef.current);
        lastWall.current = Date.now();
        phaseRef.current = "running";
        setPhase("running");
        if (!demoRef.current) await startSensors();
      },
      async stop() {
        const id = runIdRef.current;
        if (!id) return null;
        phaseRef.current = "idle";
        setPhase("idle");
        await stopSensors();
        await flush();
        const result = await api.stop(id, Math.round(movingRef.current / 1000), Math.round(stepsRef.current));
        runIdRef.current = null;
        return result;
      },
    }),
    [phase, category, demo, movingMs, distanceM, steps, speedMps, points, error, routePack],
  );

  return <RunContext.Provider value={value}>{children}</RunContext.Provider>;
}

export function useRun() {
  const value = useContext(RunContext);
  if (!value) throw new Error("useRun outside provider");
  return value;
}
