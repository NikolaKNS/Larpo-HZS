import { useLocalSearchParams, useRouter } from 'expo-router';
import { useEffect, useMemo, useState } from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import { RaceMap } from '@/components/RaceMap';
import { START, type LatLng } from '@/constants/course';
import { mapClipStyle } from '@/constants/maps';
import { colors, fonts } from '@/constants/theme';
import { usePalette } from '@/context/ThemeContext';
import { api, type Run } from '@/lib/api';
import { formatDistanceKm, formatDuration, formatPace, formatSpeedKmh } from '../../../../shared/metrics';

export default function RunDetailScreen() {
  const router = useRouter();
  const ui = usePalette();
  const { id } = useLocalSearchParams<{ id: string }>();
  const [run, setRun] = useState<Run | null>(null);
  const [points, setPoints] = useState<{ lat: number; lng: number }[]>([]);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    if (!id) return;
    api
      .run(id)
      .then((result) => {
        setRun(result.run);
        setPoints(result.points);
      })
      .catch((err) => setError(err instanceof Error ? err.message : 'Run failed to load.'));
  }, [id]);

  const traveled = useMemo<LatLng[]>(
    () => points.map((point) => ({ latitude: point.lat, longitude: point.lng })),
    [points],
  );
  const position = traveled[traveled.length - 1] ?? START;

  return (
    <View style={[styles.root, { backgroundColor: ui.bg }]}>
      <SafeAreaView style={styles.safe} edges={['top']}>
        <Pressable onPress={() => router.back()} style={styles.back} accessibilityRole="button">
          <Text style={[styles.backText, { color: ui.text }]}>Back</Text>
        </Pressable>
      </SafeAreaView>
      {error ? <Text style={styles.error}>{error}</Text> : null}
      {!run && !error ? <Text style={[styles.meta, { color: ui.muted }]}>Loading…</Text> : null}
      {run ? (
        <>
          <View style={styles.map}>
            <RaceMap position={position} traveled={traveled} route={traveled} follow={false} />
          </View>
          <View style={styles.grid}>
            <Stat label="Distance" value={`${formatDistanceKm(run.distanceM)} km`} color={ui.text} muted={ui.muted} />
            <Stat label="Time" value={formatDuration(run.movingTimeS)} color={ui.text} muted={ui.muted} />
            <Stat label="Pace" value={`${formatPace(run.avgPaceSecPerKm)} /km`} color={ui.text} muted={ui.muted} />
            <Stat label="Speed" value={`${formatSpeedKmh(run.avgSpeedMps)} km/h`} color={ui.text} muted={ui.muted} />
          </View>
          <Text style={[styles.meta, { color: ui.muted }]}>
            {run.isDemo ? 'Demo run. ' : ''}
            {new Date(run.startedAt).toLocaleString()}
          </Text>
        </>
      ) : null}
    </View>
  );
}

function Stat({
  label,
  value,
  color,
  muted,
}: {
  label: string;
  value: string;
  color: string;
  muted: string;
}) {
  return (
    <View style={styles.stat}>
      <Text style={[styles.statLabel, { color: muted }]}>{label}</Text>
      <Text style={[styles.statValue, { color }]}>{value}</Text>
    </View>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, paddingHorizontal: 16, paddingBottom: 16, gap: 12 },
  safe: { paddingTop: 8 },
  back: { minHeight: 44, justifyContent: 'center', alignSelf: 'flex-start' },
  backText: { ...fonts.bodySemi, fontSize: 16 },
  map: { height: 280, borderRadius: 18, ...mapClipStyle },
  grid: { flexDirection: 'row', flexWrap: 'wrap', gap: 10 },
  stat: { width: '47%', borderRadius: 14, paddingVertical: 8 },
  statLabel: { ...fonts.bodyMedium, fontSize: 11, letterSpacing: 1.1, textTransform: 'uppercase' },
  statValue: { ...fonts.display, fontSize: 22, marginTop: 2 },
  meta: { ...fonts.body, fontSize: 13 },
  error: { ...fonts.bodyMedium, color: colors.red },
});
