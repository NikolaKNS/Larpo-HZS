import { useFocusEffect, useRouter } from "expo-router";
import { useCallback, useState } from "react";
import { StyleSheet, Text, View } from "react-native";
import { formatDistanceKm } from "../../../../shared/metrics";
import { Banner, Button, Card, Loading, Screen } from "@/components/ui";
import { api, type Badge, type Challenge } from "@/lib/api";
import { useAuth } from "@/state/auth";
import { colors } from "@/theme";

export default function ProfileScreen() {
  const { user, logout, refresh } = useAuth();
  const router = useRouter();
  const [badges, setBadges] = useState<Badge[]>([]);
  const [challenges, setChallenges] = useState<Challenge[]>([]);
  const [xp, setXp] = useState(user?.xp ?? 0);
  const [floor, setFloor] = useState(0);
  const [next, setNext] = useState(200);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);

  useFocusEffect(useCallback(() => {
    let alive = true;
    api.gamification()
      .then(async (data) => {
        if (!alive) return;
        setBadges(data.badges);
        setChallenges(data.challenges);
        setXp(data.xp);
        setFloor(data.levelFloorXp);
        setNext(data.nextLevelXp);
        await refresh();
      })
      .catch((err) => setError(err instanceof Error ? err.message : "Profil nije učitan."))
      .finally(() => setLoading(false));
    return () => { alive = false; };
  }, [refresh]));

  const span = Math.max(1, next - floor);
  const progress = Math.min(1, Math.max(0, (xp - floor) / span));

  return (
    <Screen scroll>
      <Text style={styles.title}>{user?.name}</Text>
      <Text style={styles.meta}>Startni broj {user?.bibNumber} · {formatDistanceKm(user?.totalDistanceM ?? 0)} km ukupno</Text>
      <Card>
        <Text style={styles.level}>Nivo {user?.level ?? 1}</Text>
        <View style={styles.track}><View style={[styles.fill, { width: `${progress * 100}%` }]} /></View>
        <Text style={styles.meta}>{xp - floor} / {span} XP do sledećeg nivoa</Text>
      </Card>
      {error ? <Banner text={error} tone="bad" /> : null}
      {loading ? <Loading /> : null}
      <Text style={styles.section}>Značke</Text>
      <View style={styles.badges}>
        {badges.map((badge) => (
          <View key={badge.code} style={[styles.badge, !badge.earned && styles.locked]}>
            <Text style={styles.badgeName}>{badge.name}</Text>
            <Text style={styles.meta}>{badge.description}</Text>
          </View>
        ))}
      </View>
      <Text style={styles.section}>Izazovi · 7 dana</Text>
      {challenges.map((challenge) => {
        const ratio = Math.min(1, challenge.progress / Math.max(1, challenge.target));
        return (
          <Card key={challenge.code} style={{ marginBottom: 10 }}>
            <Text style={styles.badgeName}>{challenge.title}</Text>
            <Text style={styles.meta}>{challenge.description}</Text>
            <View style={styles.track}><View style={[styles.fill, { width: `${ratio * 100}%`, backgroundColor: colors.mint }]} /></View>
            <Text style={styles.meta}>
              {Math.round(challenge.progress)} / {Math.round(challenge.target)} · {challenge.xpReward} XP
              {challenge.completedAt ? " · gotovo" : ""}
            </Text>
          </Card>
        );
      })}
      <Button label="Istorija trka" tone="ghost" onPress={() => router.push("/history")} />
      <View style={{ height: 10 }} />
      <Button label="Odjavi se" tone="red" onPress={logout} />
    </Screen>
  );
}

const styles = StyleSheet.create({
  title: { color: colors.text, fontSize: 30, fontWeight: "800" },
  meta: { color: colors.muted, marginTop: 4, marginBottom: 8, lineHeight: 18 },
  level: { color: colors.gold, fontWeight: "800", fontSize: 18 },
  track: { height: 8, backgroundColor: colors.line, borderRadius: 99, marginVertical: 8, overflow: "hidden" },
  fill: { height: 8, backgroundColor: colors.gold },
  section: { color: colors.text, fontSize: 18, fontWeight: "800", marginTop: 18, marginBottom: 8 },
  badges: { flexDirection: "row", flexWrap: "wrap", gap: 8 },
  badge: { width: "48%", backgroundColor: colors.card, borderRadius: 14, padding: 12, borderWidth: 1, borderColor: colors.gold },
  locked: { opacity: 0.45, borderColor: colors.line },
  badgeName: { color: colors.text, fontWeight: "700" },
});
