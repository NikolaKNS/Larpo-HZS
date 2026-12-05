import { useFocusEffect, useRouter } from "expo-router";
import { useCallback, useState } from "react";
import { Pressable, ScrollView, StyleSheet, Text, View } from "react-native";
import { formatDistanceKm, formatDuration, formatPace } from "../../../shared/metrics";
import { Banner, Loading } from "@/components/ui";
import { api, type Run } from "@/lib/api";
import { colors } from "@/theme";

const NAMES: Record<string, string> = {
  "5k": "5K",
  "10k": "10K",
  half: "Polumaraton",
  marathon: "Maraton",
  custom: "Slobodno",
};

export default function HistoryScreen() {
  const router = useRouter();
  const [runs, setRuns] = useState<Run[]>([]);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);

  useFocusEffect(useCallback(() => {
    api.runs()
      .then((result) => setRuns(result.runs))
      .catch((err) => setError(err instanceof Error ? err.message : "Istorija nije učitana."))
      .finally(() => setLoading(false));
  }, []));

  if (loading) return <Loading />;
  return (
    <ScrollView style={styles.screen} contentContainerStyle={{ padding: 20 }}>
      {error ? <Banner text={error} tone="bad" /> : null}
      {runs.map((run) => (
        <Pressable key={run.id} style={styles.card} onPress={() => router.push(`/run/${run.id}`)}>
          <Text style={styles.name}>{NAMES[run.category] ?? run.category}{run.isDemo ? " · demo" : ""}</Text>
          <Text style={styles.meta}>
            {formatDistanceKm(run.distanceM)} km · {formatDuration(run.movingTimeS)} · {formatPace(run.avgPaceSecPerKm)} /km
          </Text>
          <Text style={styles.meta}>{new Date(run.startedAt).toLocaleString("sr-RS")} · {run.steps} koraka</Text>
        </Pressable>
      ))}
      {!runs.length ? <Text style={styles.meta}>Još nema sačuvanih trka.</Text> : null}
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1, backgroundColor: colors.bg },
  card: { backgroundColor: colors.card, borderRadius: 16, padding: 16, marginBottom: 10, borderWidth: 1, borderColor: colors.line },
  name: { color: colors.text, fontWeight: "800", fontSize: 16 },
  meta: { color: colors.muted, marginTop: 4 },
});
