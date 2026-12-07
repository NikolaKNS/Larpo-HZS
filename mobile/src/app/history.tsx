import { Redirect, useFocusEffect, useRouter } from 'expo-router';
import { useCallback, useState } from 'react';
import { Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import { formatDistanceKm, formatDuration, formatPace } from '../../../shared/metrics';
import { formatRunTitle } from '@/constants/runs';
import { colors, fonts } from '@/constants/theme';
import { useAuth } from '@/context/AuthContext';
import { usePalette } from '@/context/ThemeContext';
import { api, type Run } from '@/lib/api';

export default function HistoryScreen() {
  const router = useRouter();
  const ui = usePalette();
  const { ready, user } = useAuth();
  const userId = user?.id;
  const [runs, setRuns] = useState<Run[]>([]);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);

  useFocusEffect(
    useCallback(() => {
      if (!ready || !userId) return;
      let focused = true;
      setLoading(true);
      setError(null);
      api
        .runs()
        .then((result) => {
          if (focused) setRuns(result.runs);
        })
        .catch((err) => {
          if (focused) setError(err instanceof Error ? err.message : 'History failed to load.');
        })
        .finally(() => {
          if (focused) setLoading(false);
        });
      return () => {
        focused = false;
      };
    }, [ready, userId]),
  );

  if (!ready) return null;
  if (!userId) return <Redirect href="/" />;

  return (
    <View style={[styles.root, { backgroundColor: ui.bg }]}>
      <SafeAreaView style={styles.safe}>
        <Pressable onPress={() => router.back()} style={styles.back} accessibilityRole="button">
          <Text style={[styles.backText, { color: ui.text }]}>Back</Text>
        </Pressable>
        <Text style={styles.kicker}>API</Text>
        <Text style={[styles.title, { color: ui.text }]}>History</Text>
        <ScrollView style={styles.scroll} contentContainerStyle={styles.list}>
          {loading ? <Text style={[styles.meta, { color: ui.muted }]}>Loading…</Text> : null}
          {error ? <Text style={styles.error}>{error}</Text> : null}
          {runs.map((run) => (
            <Pressable
              key={run.id}
              style={[styles.card, { backgroundColor: ui.surface, borderColor: ui.line }]}
              onPress={() => router.push(`/run/${run.id}`)}
              accessibilityRole="button"
            >
              <Text style={[styles.name, { color: ui.text }]}>
                {formatRunTitle(run)}
                {run.isDemo ? ' · demo' : ''}
              </Text>
              <Text style={[styles.meta, { color: ui.muted }]}>
                {formatDistanceKm(run.distanceM)} km · {formatDuration(run.movingTimeS)} · {formatPace(run.avgPaceSecPerKm)} /km
              </Text>
              <Text style={[styles.meta, { color: ui.muted }]}>
                {new Date(run.startedAt).toLocaleString()} · {run.steps} steps
              </Text>
            </Pressable>
          ))}
          {!loading && !runs.length ? <Text style={[styles.meta, { color: ui.muted }]}>No saved runs yet.</Text> : null}
        </ScrollView>
      </SafeAreaView>
    </View>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1 },
  safe: { flex: 1, paddingHorizontal: 22, paddingTop: 8 },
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
  scroll: { flex: 1 },
  list: { paddingTop: 20, paddingBottom: 36 },
  card: { borderRadius: 16, padding: 16, marginBottom: 10, borderWidth: 1 },
  name: { ...fonts.bodySemi, fontSize: 16 },
  meta: { ...fonts.body, marginTop: 4, fontSize: 13 },
  error: { ...fonts.bodyMedium, color: colors.red, marginBottom: 12 },
});
