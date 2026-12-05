import { useFocusEffect } from "expo-router";
import { useCallback, useState } from "react";
import { ScrollView, StyleSheet, Text, View } from "react-native";
import { formatDistanceKm, formatDuration, formatPace } from "../../../../shared/metrics";
import { Banner, Chip, Loading, Screen } from "@/components/ui";
import { api, type BoardRow } from "@/lib/api";
import { colors } from "@/theme";

const FILTERS = [
  { scope: "overall", category: "all", label: "Svi" },
  { scope: "overall", category: "marathon", label: "Maraton" },
  { scope: "overall", category: "half", label: "Polumaraton" },
  { scope: "overall", category: "10k", label: "10K" },
  { scope: "overall", category: "5k", label: "5K" },
  { scope: "friends", category: "all", label: "Prijatelji" },
];

export default function BoardScreen() {
  const [filter, setFilter] = useState(FILTERS[0]);
  const [rows, setRows] = useState<BoardRow[]>([]);
  const [ranking, setRanking] = useState<"distance" | "time">("distance");
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);

  const load = useCallback(async (next = filter) => {
    setLoading(true);
    setError(null);
    try {
      const result = await api.leaderboard(next.scope, next.category);
      setRows(result.rows);
      setRanking(result.ranking);
    } catch (err) {
      setError(err instanceof Error ? err.message : "Rang lista nije učitana.");
    } finally {
      setLoading(false);
    }
  }, [filter]);

  useFocusEffect(useCallback(() => { load().catch(() => undefined); }, [load]));

  return (
    <Screen>
      <Text style={styles.title}>Rang lista</Text>
      <Text style={styles.hint}>
        {ranking === "time" ? "Najbrže vreme u izabranoj trci." : "Ukupna pretrčana distanca."}
      </Text>
      <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={styles.filters}>
        {FILTERS.map((item) => (
          <Chip
            key={item.label}
            label={item.label}
            active={item.label === filter.label}
            onPress={() => {
              setFilter(item);
              load(item).catch(() => undefined);
            }}
          />
        ))}
      </ScrollView>
      {error ? <Banner text={error} tone="bad" /> : null}
      {loading ? <Loading /> : (
        <ScrollView contentContainerStyle={{ paddingBottom: 24 }}>
          {rows.map((row) => (
            <View key={row.userId} style={[styles.row, row.me && styles.me]}>
              <Text style={styles.rank}>{row.rank}</Text>
              <View style={{ flex: 1 }}>
                <Text style={styles.name}>{row.name}</Text>
                <Text style={styles.hint}>#{row.bibNumber} · nivo {row.level}</Text>
              </View>
              <Text style={styles.value}>
                {ranking === "time" && row.movingTimeS != null
                  ? formatDuration(row.movingTimeS)
                  : `${formatDistanceKm(row.distanceM)} km`}
              </Text>
              <Text style={styles.pace}>{formatPace(row.bestPaceSecPerKm)}</Text>
            </View>
          ))}
          {!rows.length ? <Text style={styles.hint}>Još nema završenih trka u ovom preseku.</Text> : null}
        </ScrollView>
      )}
    </Screen>
  );
}

const styles = StyleSheet.create({
  title: { color: colors.text, fontSize: 28, fontWeight: "800" },
  hint: { color: colors.muted, marginTop: 2, marginBottom: 8 },
  filters: { gap: 8, paddingVertical: 8 },
  row: {
    flexDirection: "row",
    alignItems: "center",
    gap: 10,
    paddingVertical: 12,
    borderBottomWidth: 1,
    borderBottomColor: colors.line,
  },
  me: { backgroundColor: colors.card, borderRadius: 12, paddingHorizontal: 8 },
  rank: { color: colors.gold, fontWeight: "800", width: 28, fontSize: 18 },
  name: { color: colors.text, fontWeight: "700" },
  value: { color: colors.text, fontVariant: ["tabular-nums"], fontWeight: "700" },
  pace: { color: colors.muted, width: 48, textAlign: "right" },
});
