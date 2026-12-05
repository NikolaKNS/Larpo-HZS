import { useRef, useState } from "react";
import { Pressable, ScrollView, StyleSheet, Text, TextInput, View } from "react-native";
import MapViewDirections from "react-native-maps-directions";
import { formatDistanceKm, formatDuration } from "../../../../shared/metrics";
import { RaceMap, toMap, type MapPoint, type RaceMapHandle } from "@/components/RaceMap";
import { Banner, Chip } from "@/components/ui";
import { googleMapsKey, osrmFoot } from "@/lib/api";
import { useRun } from "@/state/run";
import { colors, DEMO_SPECTATOR } from "@/theme";
import * as Location from "expo-location";

const COURSES = [
  { id: "marathon", label: "Maraton" },
  { id: "half", label: "Polumaraton" },
  { id: "10k", label: "10K" },
  { id: "5k", label: "5K" },
];

export default function RouteScreen() {
  const { routePack } = useRun();
  const mapRef = useRef<RaceMapHandle>(null);
  const [courseId, setCourseId] = useState("marathon");
  const [query, setQuery] = useState("");
  const [places, setPlaces] = useState<{ name: string; lat: number; lng: number }[]>([]);
  const [target, setTarget] = useState<{ name: string; lat: number; lng: number } | null>(null);
  const [origin, setOrigin] = useState(DEMO_SPECTATOR);
  const [useDemoOrigin, setUseDemoOrigin] = useState(true);
  const [routeLine, setRouteLine] = useState<MapPoint[]>([]);
  const [summary, setSummary] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [flying, setFlying] = useState(false);
  const [showKm, setShowKm] = useState(false);
  const [engine, setEngine] = useState<"osrm" | "google">("osrm");
  const flyToken = useRef(0);

  const course = routePack?.courses.find((item) => item.id === courseId);
  const line = toMap((course?.geojson.coordinates ?? []).map(([lng, lat]) => ({ lat, lng })));
  const pois = (routePack?.pois ?? []).filter((poi) => poi.courseId === courseId);
  const visiblePois = pois.filter((poi) => showKm || poi.kind !== "km" || (poi.km ?? 0) % 5 === 0);

  async function search() {
    setError(null);
    const local = pois
      .filter((poi) => poi.name.toLocaleLowerCase("sr").includes(query.toLocaleLowerCase("sr")))
      .map((poi) => ({ name: poi.name, lat: poi.lat, lng: poi.lng }));
    setPlaces(local);
    if (query.trim().length < 2) return;
    try {
      const { api } = await import("@/lib/api");
      const remote = await api.places(query.trim());
      const merged = [
        ...local,
        ...remote.places
          .filter((place) => place.source !== "route")
          .map((place) => ({ name: place.name, lat: place.lat, lng: place.lng })),
      ];
      setPlaces(merged.slice(0, 8));
    } catch (err) {
      setError(err instanceof Error ? err.message : "Pretraga nije uspela.");
    }
  }

  async function currentOrigin() {
    if (useDemoOrigin) return origin;
    const permission = await Location.requestForegroundPermissionsAsync();
    if (permission.status !== "granted") throw new Error("Nema dozvole za lokaciju. Uključi demo lokaciju.");
    const fix = await Location.getCurrentPositionAsync({ accuracy: Location.Accuracy.Balanced });
    return { name: "Moja lokacija", lat: fix.coords.latitude, lng: fix.coords.longitude };
  }

  async function directTo(next: { name: string; lat: number; lng: number }) {
    setTarget(next);
    setError(null);
    setSummary(null);
    if (engine === "google" && googleMapsKey) return;
    try {
      const from = await currentOrigin();
      setOrigin(from);
      const routed = await osrmFoot(from, next);
      setRouteLine(routed.coordinates);
      setSummary(`${next.name} · ${formatDistanceKm(routed.distanceM)} km · ${formatDuration(routed.durationS)} hoda`);
      mapRef.current?.animateTo(routed.coordinates[0] ?? { latitude: next.lat, longitude: next.lng });
    } catch (err) {
      setError(err instanceof Error ? err.message : "Ruta nije pronađena.");
    }
  }

  async function fly() {
    if (line.length < 2) return;
    const token = flyToken.current + 1;
    flyToken.current = token;
    setFlying(true);
    const step = Math.max(1, Math.floor(line.length / 28));
    for (let index = 0; index < line.length - 1; index += step) {
      if (flyToken.current !== token) break;
      const a = line[index];
      const b = line[Math.min(line.length - 1, index + step)];
      const heading = bearing(a, b);
      mapRef.current?.animateTo(a, 62, heading);
      await wait(780);
    }
    if (flyToken.current === token) setFlying(false);
  }

  const start = pois.find((poi) => poi.kind === "start");
  const viewing = pois.filter((poi) => poi.kind === "viewing");

  return (
    <View style={styles.screen}>
      <RaceMap
        ref={mapRef}
        coordinates={line}
        extra={routeLine.length ? [{ coordinates: routeLine, color: colors.blue }] : []}
        markers={visiblePois.map((poi) => ({
          id: String(poi.id),
          latitude: poi.lat,
          longitude: poi.lng,
          title: poi.name,
          description: poi.description,
          color: poi.kind === "water" ? colors.blue : poi.kind === "viewing" ? colors.mint : colors.gold,
        }))}
        showsUserLocation={!useDemoOrigin}
      >
        {engine === "google" && googleMapsKey && target ? (
          <MapViewDirections
            origin={{ latitude: origin.lat, longitude: origin.lng }}
            destination={{ latitude: target.lat, longitude: target.lng }}
            apikey={googleMapsKey}
            mode="WALKING"
            strokeColor={colors.blue}
            strokeWidth={5}
            onReady={(result) => setSummary(`${target.name} · Google · ${result.distance.toFixed(1)} km`)}
            onError={() => setError("Google ruta nije uspela. Ključ ili mreža.")}
          />
        ) : null}
      </RaceMap>
      <View style={styles.panel}>
        <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={styles.row}>
          {COURSES.map((item) => (
            <Chip key={item.id} label={item.label} active={courseId === item.id} onPress={() => setCourseId(item.id)} />
          ))}
        </ScrollView>
        <Text style={styles.meta}>
          {course
            ? `Izmereno ${formatDistanceKm(course.measuredDistanceM)} km · zvanično ${formatDistanceKm(course.officialDistanceM ?? 0)} km`
            : "Staza se učitava..."}
        </Text>
        <View style={styles.actions}>
          <Pressable style={styles.small} onPress={fly}>
            <Text style={styles.smallText}>{flying ? "Prelet..." : "3D prelet"}</Text>
          </Pressable>
          <Pressable style={styles.small} onPress={() => { setFlying(false); flyToken.current += 1; }}>
            <Text style={styles.smallText}>Stani</Text>
          </Pressable>
          <Pressable style={styles.small} onPress={() => setShowKm((value) => !value)}>
            <Text style={styles.smallText}>{showKm ? "Svaki km" : "Na 5 km"}</Text>
          </Pressable>
        </View>
        <View style={styles.searchRow}>
          <TextInput
            value={query}
            onChangeText={setQuery}
            placeholder="Mesto, stanica, tačka gledanja"
            placeholderTextColor={colors.muted}
            style={styles.input}
            onSubmitEditing={search}
          />
          <Pressable style={styles.go} onPress={search}>
            <Text style={styles.goText}>Traži</Text>
          </Pressable>
        </View>
        <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={styles.row}>
          <Chip label={useDemoOrigin ? "Demo: Beograd na vodi" : "Moja lokacija"} active={useDemoOrigin} onPress={() => setUseDemoOrigin((value) => !value)} />
          {googleMapsKey ? (
            <Chip label={engine === "google" ? "Google rute" : "OSRM"} active={engine === "google"} onPress={() => setEngine((value) => (value === "osrm" ? "google" : "osrm"))} />
          ) : null}
          {start ? <Chip label="Do starta" onPress={() => directTo(start)} /> : null}
          {viewing.slice(0, 4).map((poi) => (
            <Chip key={poi.id} label={poi.name} onPress={() => directTo(poi)} />
          ))}
        </ScrollView>
        {places.map((place) => (
          <Pressable key={`${place.lat}-${place.name}`} onPress={() => directTo(place)}>
            <Text style={styles.place} numberOfLines={1}>{place.name}</Text>
          </Pressable>
        ))}
        {summary ? <Text style={styles.summary}>{summary}</Text> : null}
        {error ? <Banner text={error} tone="bad" /> : null}
      </View>
    </View>
  );
}

function bearing(a: MapPoint, b: MapPoint) {
  const φ1 = (a.latitude * Math.PI) / 180;
  const φ2 = (b.latitude * Math.PI) / 180;
  const Δλ = ((b.longitude - a.longitude) * Math.PI) / 180;
  const y = Math.sin(Δλ) * Math.cos(φ2);
  const x = Math.cos(φ1) * Math.sin(φ2) - Math.sin(φ1) * Math.cos(φ2) * Math.cos(Δλ);
  return ((Math.atan2(y, x) * 180) / Math.PI + 360) % 360;
}

function wait(ms: number) {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

const styles = StyleSheet.create({
  screen: { flex: 1, backgroundColor: colors.bg },
  panel: {
    position: "absolute",
    left: 12,
    right: 12,
    bottom: 12,
    backgroundColor: "rgba(7,8,13,0.92)",
    borderRadius: 18,
    padding: 12,
    gap: 8,
    borderWidth: 1,
    borderColor: colors.line,
    maxHeight: "52%",
  },
  row: { gap: 8, paddingVertical: 2 },
  meta: { color: colors.muted, fontSize: 12 },
  actions: { flexDirection: "row", gap: 8 },
  small: { backgroundColor: colors.cardAlt, borderRadius: 999, paddingHorizontal: 12, paddingVertical: 8 },
  smallText: { color: colors.text, fontWeight: "700", fontSize: 12 },
  searchRow: { flexDirection: "row", gap: 8 },
  input: {
    flex: 1,
    backgroundColor: colors.card,
    color: colors.text,
    borderRadius: 12,
    paddingHorizontal: 12,
    paddingVertical: 10,
  },
  go: { backgroundColor: colors.gold, borderRadius: 12, justifyContent: "center", paddingHorizontal: 14 },
  goText: { fontWeight: "800", color: "#1A1203" },
  place: { color: colors.text, paddingVertical: 6 },
  summary: { color: colors.mint, fontWeight: "700" },
});
