import { useLocalSearchParams } from "expo-router";
import { useEffect, useState } from "react";
import { StyleSheet, Text, View } from "react-native";
import { formatDistanceKm, formatDuration, formatPace, formatSpeedKmh } from "../../../../shared/metrics";
import { RaceMap, toMap } from "@/components/RaceMap";
import { Banner, Loading, Stat } from "@/components/ui";
import { api, type Run } from "@/lib/api";
import { colors } from "@/theme";

export default function RunDetailScreen() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const [run, setRun] = useState<Run | null>(null);
  const [points, setPoints] = useState<{ lat: number; lng: number }[]>([]);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    if (!id) return;
    api.run(id)
      .then((result) => {
        setRun(result.run);
        setPoints(result.points);
      })
      .catch((err) => setError(err instanceof Error ? err.message : "Trka nije učitana."));
  }, [id]);

  if (error) {
    return <View style={styles.screen}><Banner text={error} tone="bad" /></View>;
  }
  if (!run) return <Loading />;
  return (
    <View style={styles.screen}>
      <View style={styles.map}>
        <RaceMap coordinates={toMap(points)} />
      </View>
      <View style={styles.grid}>
        <Stat label="Distanca" value={`${formatDistanceKm(run.distanceM)} km`} />
        <Stat label="Vreme" value={formatDuration(run.movingTimeS)} />
        <Stat label="Tempo" value={`${formatPace(run.avgPaceSecPerKm)} /km`} />
        <Stat label="Brzina" value={`${formatSpeedKmh(run.avgSpeedMps)} km/h`} />
        <Stat label="Koraci" value={String(run.steps)} />
      </View>
      <Text style={styles.meta}>{run.isDemo ? "Demo trka. " : ""}{new Date(run.startedAt).toLocaleString("sr-RS")}</Text>
    </View>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1, backgroundColor: colors.bg, padding: 16, gap: 12 },
  map: { height: 320, borderRadius: 18, overflow: "hidden" },
  grid: { flexDirection: "row", flexWrap: "wrap", gap: 10 },
  meta: { color: colors.muted },
});
