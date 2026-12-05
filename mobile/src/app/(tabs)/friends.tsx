import { useFocusEffect } from "expo-router";
import { useCallback, useState } from "react";
import { StyleSheet, Text, TextInput, View } from "react-native";
import { RaceMap } from "@/components/RaceMap";
import { Banner, Button, Screen } from "@/components/ui";
import { api, apiUrl, type LivePosition, type User } from "@/lib/api";
import { colors } from "@/theme";

export default function FriendsScreen() {
  const [bib, setBib] = useState("");
  const [name, setName] = useState("");
  const [found, setFound] = useState<(User & { isFriend: boolean })[]>([]);
  const [positions, setPositions] = useState<LivePosition[]>([]);
  const [message, setMessage] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);

  const refresh = useCallback(async () => {
    try {
      const live = await api.liveFriends();
      setPositions(live.positions);
    } catch (err) {
      setError(err instanceof Error ? err.message : "Uživo pozicije nisu učitane.");
    }
  }, []);

  useFocusEffect(
    useCallback(() => {
      refresh().catch(() => undefined);
      const poll = setInterval(() => refresh().catch(() => undefined), 4000);
      const socketBase = apiUrl.replace(/^http/, "ws");
      let socket: WebSocket | null = null;
      try {
        socket = new WebSocket(`${socketBase}/ws`);
        socket.onmessage = () => refresh().catch(() => undefined);
      } catch {
        socket = null;
      }
      return () => {
        clearInterval(poll);
        socket?.close();
      };
    }, [refresh]),
  );

  async function search() {
    setError(null);
    try {
      const result = await api.search(bib.trim(), name.trim());
      setFound(result.users);
      if (!result.users.length) setMessage("Nema takvog trkača. Probaj broj 7 i ime Marko.");
    } catch (err) {
      setError(err instanceof Error ? err.message : "Pretraga nije uspela.");
    }
  }

  async function add(friendId: string) {
    setError(null);
    try {
      const result = await api.addFriend(friendId);
      setFound((rows) => rows.map((row) => (row.id === friendId ? { ...row, isFriend: true } : row)));
      const badge = result.newBadges[0];
      setMessage(badge ? `Dodat. Značka: ${badge.name}.` : "Dodat u prijatelje. Pozicija se osvežava na 4 s.");
      await refresh();
    } catch (err) {
      setError(err instanceof Error ? err.message : "Nije sačuvano.");
    }
  }

  return (
    <View style={styles.screen}>
      <View style={styles.map}>
        <RaceMap
          markers={positions.map((position) => ({
            id: position.userId,
            latitude: position.lat,
            longitude: position.lng,
            title: `${position.bibNumber} ${position.name}`,
            description: position.speedMps ? `${(position.speedMps * 3.6).toFixed(1)} km/h` : undefined,
            color: colors.red,
          }))}
        />
      </View>
      <Screen scroll>
        <Text style={styles.title}>Prijatelji na stazi</Text>
        <Text style={styles.hint}>Nađi trkača po startnom broju i imenu. U demo snimku: broj 7, Marko.</Text>
        <View style={styles.row}>
          <TextInput value={bib} onChangeText={setBib} placeholder="Broj" placeholderTextColor={colors.muted} style={styles.bib} keyboardType="number-pad" />
          <TextInput value={name} onChangeText={setName} placeholder="Ime" placeholderTextColor={colors.muted} style={styles.name} />
        </View>
        <Button label="Traži" onPress={search} />
        {error ? <Banner text={error} tone="bad" /> : null}
        {message ? <Banner text={message} /> : null}
        {found.map((person) => (
          <View key={person.id} style={styles.person}>
            <View>
              <Text style={styles.personName}>{person.name}</Text>
              <Text style={styles.hint}>#{person.bibNumber} · nivo {person.level}</Text>
            </View>
            <Button label={person.isFriend ? "Dodat" : "Dodaj"} tone={person.isFriend ? "ghost" : "gold"} onPress={() => add(person.id)} disabled={person.isFriend} />
          </View>
        ))}
        <Text style={styles.live}>{positions.length ? `${positions.length} uživo` : "Niko od prijatelja trenutno nije na mapi."}</Text>
        {positions.map((position) => (
          <Text key={position.userId} style={styles.personName}>
            #{position.bibNumber} {position.name}
          </Text>
        ))}
      </Screen>
    </View>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1, backgroundColor: colors.bg },
  map: { height: 240 },
  title: { color: colors.text, fontSize: 28, fontWeight: "800", marginBottom: 6 },
  hint: { color: colors.muted, marginBottom: 8 },
  row: { flexDirection: "row", gap: 8, marginBottom: 8 },
  bib: { width: 90, backgroundColor: colors.card, color: colors.text, borderRadius: 12, padding: 12 },
  name: { flex: 1, backgroundColor: colors.card, color: colors.text, borderRadius: 12, padding: 12 },
  person: { flexDirection: "row", justifyContent: "space-between", alignItems: "center", marginTop: 12, gap: 8 },
  personName: { color: colors.text, fontWeight: "700" },
  live: { color: colors.mint, marginTop: 16, fontWeight: "700" },
});
