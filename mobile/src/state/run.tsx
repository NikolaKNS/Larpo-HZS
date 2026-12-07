import { Pedometer } from "expo-sensors";
import * as Location from "expo-location";
import { createContext, useCallback, useContext, useEffect, useMemo, useRef, useState, type ReactNode } from "react";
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
  demo: boolean;
  spectatorSharing: boolean;
  movingMs: number;
  distanceM: number;
  steps: number;
  speedMps: number | null;
  points: TrackPoint[];
  error: string | null;
  routePack: { courses: Course[]; pois: Poi[]; note: string } | null;
  start: (category: string, isDemo: boolean) => Promise<void>;
  shareSpectatorLocation: (enabled: boolean) => Promise<void>;
  pause: () => Promise<void>;
  resume: () => Promise<void>;
  stop: () => Promise<StopResult | null>;
};

const RunContext = createContext<RunValue | null>(null);

export function RunProvider({ children }: { children: ReactNode }) {
  const { user } = useAuth();
  const userId = user?.id;
  const [phase, setPhase] = useState<RunValue["phase"]>("idle");
  const [demo, setDemo] = useState(false);
  const [spectatorSharing, setSpectatorSharing] = useState(false);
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
  const owner = useRef(userId);
  const watchRef = useRef<Location.LocationSubscription | null>(null);
  const pedoRef = useRef<{ remove: () => void } | null>(null);
  const flushing = useRef(false);

  useEffect(() => {
    phaseRef.current = phase;
  }, [phase]);
  useEffect(() => {
    owner.current = userId;
    if (!userId) return;
    api.route()
      .then((pack) => {
        if (owner.current !== userId) return;
        const marathon = pack.courses.find((course) => course.id === "marathon");
        courseRef.current = (marathon?.geojson.coordinates ?? []).map(([lng, lat]) => ({ lat, lng }));
        setRoutePack({
          courses: pack.courses,
          pois: pack.pois,
          note: String(pack.meta.approximation ?? ""),
        });
      })
      .catch(() => {
        if (owner.current === userId) setError("The course could not load. Check your connection.");
      });
    return () => {
      owner.current = undefined;
      stopSensors();
      runIdRef.current = null;
      phaseRef.current = "idle";
      setPhase("idle");
      setSpectatorSharing(false);
      setError(null);
      courseRef.current = [];
      setRoutePack(null);
      resetCounters();
    };
  }, [userId]);

  const pushPoint = useCallback((point: TrackPoint) => {
    pointsRef.current = [...pointsRef.current, point];
    queueRef.current.push(point);
    setPoints(pointsRef.current);
  }, []);

  async function flush() {
    const id = runIdRef.current;
    if (flushing.current || !id || !owner.current || queueRef.current.length === 0) return;
    const batch = queueRef.current.splice(0, 400);
    flushing.current = true;
    try {
      const heading = batch[batch.length - 1]?.heading;
      await api.addPoints(
        id,
        batch.map((point) => ({
          lat: point.lat,
          lng: point.lng,
          speedMps: point.speedMps,
          recordedAt: point.recordedAt,
        })),
        Math.round(movingRef.current / 1000),
        heading,
      );
    } catch (err) {
      if (id === runIdRef.current) {
        queueRef.current.unshift(...batch);
        setError(err instanceof Error ? err.message : "Location updates could not be saved.");
      }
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
  }, [pushPoint]);

  function stopSensors() {
    watchRef.current?.remove();
    watchRef.current = null;
    pedoRef.current?.remove();
    pedoRef.current = null;
  }

  const startSensors = useCallback(async () => {
    const id = runIdRef.current;
    const watchingRun = () => runIdRef.current === id && phaseRef.current === "running";
    const watch = await Location.watchPositionAsync(
      { accuracy: Location.Accuracy.BestForNavigation, timeInterval: 2000 },
      (fix) => {
        if (!watchingRun()) return;
        const point = { lat: fix.coords.latitude, lng: fix.coords.longitude };
        const accuracy = fix.coords.accuracy ?? 0;
        if (accuracy > 40) return;
        const previous = pointsRef.current[pointsRef.current.length - 1];
        const now = Date.now();
        if (previous) {
          const moved = haversineMeters(previous, point);
          const dt = (now - lastFix.current) / 1000;
          if (moved < 4) {
            if (now - Date.parse(previous.recordedAt) >= 20_000) {
              pushPoint({ lat: previous.lat, lng: previous.lng, recordedAt: new Date(fix.timestamp).toISOString() });
            }
            return;
          }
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
    if (!watchingRun()) {
      watch.remove();
      return;
    }
    watchRef.current = watch;
    const available = await Pedometer.isAvailableAsync();
    if (!available) return;
    const permission = await Pedometer.requestPermissionsAsync();
    if (permission.status !== "granted" || !watchingRun()) return;
    const base = stepsRef.current;
    pedoRef.current = Pedometer.watchStepCount((update) => {
      if (!watchingRun()) return;
      stepsRef.current = base + update.steps;
      setSteps(Math.round(stepsRef.current));
    });
  }, [pushPoint]);

  function resetCounters() {
    movingRef.current = 0;
    distanceRef.current = 0;
    stepsRef.current = 0;
    pointsRef.current = [];
    queueRef.current = [];
    lastPointAt.current = 0;
    lastFix.current = 0;
    setMovingMs(0);
    setDistanceM(0);
    setSteps(0);
    setSpeedMps(null);
    setPoints([]);
  }

  const value = useMemo<RunValue>(
    () => ({
      phase,
      demo,
      spectatorSharing,
      movingMs,
      distanceM,
      steps,
      speedMps,
      points,
      error,
      routePack,
      async start(category, isDemo) {
        const current = owner.current;
        if (!current || phaseRef.current === "running") return;
        setError(null);
        try {
          if (!isDemo) {
            const permission = await Location.requestForegroundPermissionsAsync();
            if (permission.status !== "granted") {
              throw new Error("Allow location access to record a GPS run.");
            }
          } else if (courseRef.current.length < 2) {
            throw new Error("Demo traži stazu sa servera. Sačekaj trenutak ili proveri API.");
          }
          if (owner.current !== current) return;
          const created = await api.startRun(category, isDemo);
          if (owner.current !== current) return;
          if (created.run.status === "paused") await api.resume(created.run.id);
          if (owner.current !== current) return;
          if (runIdRef.current !== created.run.id || !created.resumed) {
            resetCounters();
            movingRef.current = created.run.movingTimeS * 1000;
            distanceRef.current = created.run.distanceM;
            stepsRef.current = created.run.steps;
            setMovingMs(movingRef.current);
            setDistanceM(distanceRef.current);
            setSteps(stepsRef.current);
          }
          runIdRef.current = created.run.id;
          demoRef.current = isDemo;
          setDemo(isDemo);
          setSpectatorSharing(Boolean(created.run.spectatorSharing));
          lastWall.current = Date.now();
          phaseRef.current = "running";
          setPhase("running");
          if (!isDemo) await startSensors();
        } catch (err) {
          if (owner.current === current) setError(err instanceof Error ? err.message : "The run could not start.");
        }
      },
      async shareSpectatorLocation(enabled) {
        const id = runIdRef.current;
        if (!id || demoRef.current || phaseRef.current !== "running") return;
        setError(null);
        try {
          const { run } = await api.shareSpectatorLocation(id, enabled);
          if (runIdRef.current === id) setSpectatorSharing(run.spectatorSharing);
        } catch (err) {
          if (runIdRef.current === id) {
            setError(err instanceof Error ? err.message : "Live sharing could not be updated.");
          }
        }
      },
      async pause() {
        if (!runIdRef.current) return;
        stopSensors();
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
        const previousPhase = phaseRef.current;
        phaseRef.current = "paused";
        setError(null);
        try {
          await flush();
          if (runIdRef.current !== id) return null;
          const result = await api.stop(id, Math.round(movingRef.current / 1000), Math.round(stepsRef.current));
          if (runIdRef.current === id) {
            stopSensors();
            runIdRef.current = null;
            phaseRef.current = "idle";
            setPhase("idle");
            setSpectatorSharing(false);
          }
          return result;
        } catch (err) {
          if (runIdRef.current === id) {
            lastWall.current = Date.now();
            phaseRef.current = previousPhase;
            setError(err instanceof Error ? err.message : "The run could not stop.");
          }
          return null;
        }
      },
    }),
    [phase, demo, spectatorSharing, movingMs, distanceM, steps, speedMps, points, error, routePack, startSensors],
  );

  return <RunContext.Provider value={value}>{children}</RunContext.Provider>;
}

export function useRun() {
  const value = useContext(RunContext);
  if (!value) throw new Error("useRun outside provider");
  return value;
}
