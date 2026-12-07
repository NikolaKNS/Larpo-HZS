import { useFocusEffect, useRouter } from 'expo-router';
import { useCallback, useState } from 'react';
import { Pressable, ScrollView, StyleSheet, Text, TextInput, View } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import { colors, fonts } from '@/constants/theme';
import { useAuth } from '@/context/AuthContext';
import { usePalette } from '@/context/ThemeContext';
import { api, apiUrl, type LivePosition, type User } from '@/lib/api';

export default function FriendsScreen() {
  const router = useRouter();
  const { localDemo } = useAuth();
  const ui = usePalette();
  const [bib, setBib] = useState('');
  const [name, setName] = useState('');
  const [found, setFound] = useState<(User & { isFriend: boolean })[]>([]);
  const [positions, setPositions] = useState<LivePosition[]>([]);
  const [message, setMessage] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);

  const refresh = useCallback(async () => {
    try {
      const live = await api.liveFriends();
      setPositions(live.positions);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Live positions failed to load.');
    }
  }, []);

  useFocusEffect(
    useCallback(() => {
      refresh().catch(() => undefined);
      const poll = setInterval(() => refresh().catch(() => undefined), 4000);
      const socketBase = apiUrl.replace(/^http/, 'ws');
      let socket: WebSocket | null = null;
      if (!localDemo) {
        try {
          socket = new WebSocket(`${socketBase}/ws`);
          socket.onmessage = () => refresh().catch(() => undefined);
        } catch {
          socket = null;
        }
      }
      return () => {
        clearInterval(poll);
        socket?.close();
      };
    }, [localDemo, refresh]),
  );

  async function search() {
    setError(null);
    try {
      const result = await api.search(bib.trim(), name.trim());
      setFound(result.users);
      if (!result.users.length) setMessage('No runner found. Try bib 7 and name Marko.');
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Search failed.');
    }
  }

  async function add(friendId: string) {
    setError(null);
    try {
      const result = await api.addFriend(friendId);
      setFound((rows) => rows.map((row) => (row.id === friendId ? { ...row, isFriend: true } : row)));
      const badge = result.newBadges[0];
      setMessage(badge ? `Added. Badge: ${badge.name}.` : 'Added. Live position refreshes every 4s.');
      await refresh();
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Could not add friend.');
    }
  }

  return (
    <View style={[styles.root, { backgroundColor: ui.bg }]}>
      <SafeAreaView style={styles.safe}>
        <Pressable onPress={() => router.back()} style={styles.back} accessibilityRole="button">
          <Text style={[styles.backText, { color: ui.text }]}>Back</Text>
        </Pressable>
        <ScrollView contentContainerStyle={styles.content}>
          <Text style={styles.kicker}>LIVE</Text>
          <Text style={[styles.title, { color: ui.text }]}>Friends</Text>
          <Text style={[styles.hint, { color: ui.muted }]}>
            Find a runner by bib and name. Demo: bib 7, Marko. Positions come from GET /api/friends/live and ws://…/ws.
          </Text>
          <View style={styles.row}>
            <TextInput
              value={bib}
              onChangeText={setBib}
              placeholder="Bib"
              placeholderTextColor={colors.muted}
              style={[styles.input, styles.bib, { backgroundColor: ui.surface, color: ui.text, borderColor: ui.line }]}
              keyboardType="number-pad"
            />
            <TextInput
              value={name}
              onChangeText={setName}
              placeholder="Name"
              placeholderTextColor={colors.muted}
              style={[styles.input, styles.name, { backgroundColor: ui.surface, color: ui.text, borderColor: ui.line }]}
            />
          </View>
          <Pressable onPress={search} style={styles.cta} accessibilityRole="button">
            <Text style={styles.ctaText}>Search</Text>
          </Pressable>
          {error ? <Text style={styles.error}>{error}</Text> : null}
          {message ? <Text style={[styles.hint, { color: ui.muted }]}>{message}</Text> : null}
          {found.map((person) => (
            <View key={person.id} style={[styles.person, { backgroundColor: ui.surface, borderColor: ui.line }]}>
              <View>
                <Text style={[styles.personName, { color: ui.text }]}>{person.name}</Text>
                <Text style={[styles.hint, { color: ui.muted, marginBottom: 0 }]}>
                  #{person.bibNumber} · level {person.level}
                </Text>
              </View>
              <Pressable
                onPress={() => add(person.id)}
                disabled={person.isFriend}
                style={[styles.add, person.isFriend && styles.addDone]}
              >
                <Text style={[styles.addText, person.isFriend && styles.addTextDone]}>
                  {person.isFriend ? 'Added' : 'Add'}
                </Text>
              </Pressable>
            </View>
          ))}
          <Text style={styles.live}>{positions.length ? `${positions.length} live` : 'No friends on the map yet.'}</Text>
          {positions.map((position) => (
            <Text key={position.userId} style={[styles.personName, { color: ui.text, marginTop: 8 }]}>
              #{position.bibNumber} {position.name}
            </Text>
          ))}
        </ScrollView>
      </SafeAreaView>
    </View>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1 },
  safe: { flex: 1, paddingHorizontal: 22, paddingTop: 8 },
  content: { paddingBottom: 36 },
  back: { minHeight: 44, justifyContent: 'center', alignSelf: 'flex-start' },
  backText: { ...fonts.bodySemi, fontSize: 16 },
  kicker: {
    marginTop: 12,
    ...fonts.bodyMedium,
    fontSize: 12,
    letterSpacing: 1.4,
    color: colors.burgundy,
  },
  title: { ...fonts.display, fontSize: 40, marginTop: 2 },
  hint: { ...fonts.body, fontSize: 14, lineHeight: 20, marginTop: 8, marginBottom: 12 },
  row: { flexDirection: 'row', gap: 8, marginBottom: 12 },
  input: { minHeight: 50, borderRadius: 12, paddingHorizontal: 14, borderWidth: 1, ...fonts.bodyMedium, fontSize: 16 },
  bib: { width: 90 },
  name: { flex: 1 },
  cta: {
    minHeight: 48,
    borderRadius: 14,
    backgroundColor: colors.burgundy,
    alignItems: 'center',
    justifyContent: 'center',
  },
  ctaText: { ...fonts.bodySemi, fontSize: 16, color: colors.white },
  error: { ...fonts.bodyMedium, color: colors.red, marginTop: 12 },
  person: {
    marginTop: 12,
    borderRadius: 16,
    borderWidth: 1,
    padding: 14,
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    gap: 8,
  },
  personName: { ...fonts.bodySemi, fontSize: 16 },
  add: {
    minHeight: 40,
    paddingHorizontal: 14,
    borderRadius: 12,
    backgroundColor: colors.navy,
    alignItems: 'center',
    justifyContent: 'center',
  },
  addDone: { backgroundColor: 'transparent', borderWidth: 1, borderColor: colors.line },
  addText: { ...fonts.bodySemi, color: colors.white },
  addTextDone: { color: colors.muted },
  live: { ...fonts.bodySemi, color: colors.burgundy, marginTop: 20 },
});
