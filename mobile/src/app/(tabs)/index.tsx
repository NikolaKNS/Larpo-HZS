import { useRouter } from "expo-router";
import { useState } from "react";
import { Modal, Pressable, StyleSheet, Switch, Text, View } from "react-native";
import { formatDistanceKm, formatDuration, formatPace, formatSpeedKmh, paceSecPerKm } from "../../../../shared/metrics";
import { RaceMap, toMap } from "@/components/RaceMap";
import { Banner, Button, Chip, Screen, Stat, Wordmark } from "@/components/ui";
import { useOffline } from "@/data/offline";
import { useAuth } from "@/state/auth";
import { useRun } from "@/state/run";
import { colors } from "@/theme";

const CATEGORIES = [
  { id: "5k", label: "5K" },
  { id: "10k", label: "10K" },
  { id: "half", label: "21.1" },
  { id: "marathon", label: "42.2" },
  { id: "custom", label: "Slobodno" },
];

export default function TrackScreen() {
  const { user } = useAuth();
  const run = useRun();
  const offline = useOffline();
  const router = useRouter();
  const [badges, setBadges] = useState<{ name: string; description: string }[]>([]);
  const [savedId, setSavedId] = useState<string | null>(null);
  const pace = paceSecPerKm(run.distanceM, run.movingMs / 1000);
  const active = run.phase !== "idle";

  async function finish() {
    const result = await run.stop();
    if (!result) return;
    setSavedId(result.run.id);
    if (result.newBadges.length) setBadges(result.newBadges);
    else router.push(`/run/${result.run.id}`);
  }

  return (
    <Screen scroll>
      <View style={styles.top}>
        <Wordmark />
        <View style={styles.level}>
          <Text style={styles.levelText}>Nv {user?.level ?? 1}</Text>
        </View>
      </View>
      <Text style={styles.hello}>Zdravo, {user?.name.split(" ")[0]}</Text>
      {offline ? (
        <Banner text="Offline demo. API nije dostupan, pa su staza, trkači i rang učitani iz aplikacije." />
      ) : null}
      {run.error ? <Banner text={run.error} tone="bad" /> : null}
      <Text style={styles.timer}>{formatDuration(run.movingMs / 1000)}</Text>
      <View style={styles.grid}>
        <Stat label="Distanca" value={`${formatDistanceKm(run.distanceM)} km`} />
        <Stat label="Tempo" value={`${formatPace(pace)} /km`} />
        <Stat label="Brzina" value={`${formatSpeedKmh(run.speedMps)} km/h`} />
        <Stat label="Koraci" value={String(run.steps)} />
      </View>
      <View style={styles.map}>
        <RaceMap coordinates={toMap(run.points)} showsUserLocation={!run.demo && active} />
      </View>
      {!active ? (
        <>
          <View style={styles.chips}>
            {CATEGORIES.map((item) => (
              <Chip key={item.id} label={item.label} active={run.category === item.id} onPress={() => run.setCategory(item.id)} />
            ))}
          </View>
          <View style={styles.demoRow}>
            <View style={{ flex: 1 }}>
              <Text style={styles.demoTitle}>Demo režim · 20×</Text>
              <Text style={styles.demoBody}>Simulira trku po stazi i korake, bez GPS-a. Za snimanje.</Text>
            </View>
            <Switch
              value={run.demo}
              onValueChange={run.setDemo}
              trackColor={{ true: colors.gold, false: colors.line }}
              thumbColor={colors.text}
            />
          </View>
          <Pressable style={styles.start} onPress={run.start}>
            <Text style={styles.startText}>START</Text>
          </Pressable>
        </>
      ) : (
        <View style={styles.actions}>
          {run.phase === "running" ? (
            <Button label="Pauza" tone="ghost" onPress={run.pause} />
          ) : (
            <Button label="Nastavi" tone="ghost" onPress={run.resume} />
          )}
          <Button label="Završi" tone="red" onPress={finish} />
        </View>
      )}
      <Modal visible={badges.length > 0} transparent animationType="fade">
        <View style={styles.modal}>
          <View style={styles.modalCard}>
            <Text style={styles.modalTitle}>Nova značka</Text>
            {badges.map((badge) => (
              <View key={badge.name} style={{ marginTop: 10 }}>
                <Text style={styles.badgeName}>{badge.name}</Text>
                <Text style={styles.demoBody}>{badge.description}</Text>
              </View>
            ))}
            <Button
              label="Vidi trku"
              onPress={() => {
                const id = savedId;
                setBadges([]);
                if (id) router.push(`/run/${id}`);
              }}
            />
          </View>
        </View>
      </Modal>
    </Screen>
  );
}

const styles = StyleSheet.create({
  top: { flexDirection: "row", justifyContent: "space-between", alignItems: "center" },
  level: { backgroundColor: colors.cardAlt, borderRadius: 999, paddingHorizontal: 12, paddingVertical: 6 },
  levelText: { color: colors.gold, fontWeight: "800" },
  hello: { color: colors.muted, marginTop: 14, marginBottom: 8 },
  timer: {
    color: colors.text,
    fontSize: 56,
    fontWeight: "800",
    fontVariant: ["tabular-nums"],
    marginVertical: 8,
  },
  grid: { flexDirection: "row", flexWrap: "wrap", gap: 10 },
  map: { height: 210, borderRadius: 18, overflow: "hidden", marginTop: 14, borderWidth: 1, borderColor: colors.line },
  chips: { flexDirection: "row", flexWrap: "wrap", gap: 8, marginTop: 16 },
  demoRow: { flexDirection: "row", alignItems: "center", gap: 12, marginTop: 16 },
  demoTitle: { color: colors.text, fontWeight: "700" },
  demoBody: { color: colors.muted, marginTop: 2, lineHeight: 18 },
  start: {
    marginTop: 18,
    height: 92,
    borderRadius: 46,
    backgroundColor: colors.red,
    alignItems: "center",
    justifyContent: "center",
  },
  startText: { color: "white", fontWeight: "900", letterSpacing: 2, fontSize: 22 },
  actions: { flexDirection: "row", gap: 10, marginTop: 16 },
  modal: { flex: 1, backgroundColor: "rgba(0,0,0,0.72)", justifyContent: "center", padding: 24 },
  modalCard: { backgroundColor: colors.card, borderRadius: 20, padding: 20, gap: 12 },
  modalTitle: { color: colors.gold, fontSize: 22, fontWeight: "800" },
  badgeName: { color: colors.text, fontSize: 18, fontWeight: "700" },
});
