import { Redirect, useLocalSearchParams, useRouter } from 'expo-router';
import { useEffect, useMemo, useState } from 'react';
import {
  KeyboardAvoidingView,
  Modal,
  Platform,
  Pressable,
  ScrollView,
  StyleSheet,
  Text,
  TextInput,
  useWindowDimensions,
  View,
} from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import { RaceMap } from '@/components/RaceMap';
import { START, type LatLng } from '@/constants/course';
import { mapClipStyle } from '@/constants/maps';
import { formatRunTitle } from '@/constants/runs';
import { colors, fonts } from '@/constants/theme';
import { useAuth } from '@/context/AuthContext';
import { usePalette } from '@/context/ThemeContext';
import { api, ApiError, type Run } from '@/lib/api';
import { formatDistanceKm, formatDuration, formatPace, formatSpeedKmh } from '../../../../shared/metrics';
import { RUN_TITLE_LIMIT } from '../../../../shared/runs';

export default function RunDetailScreen() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const { ready, user } = useAuth();
  if (!ready) return null;
  if (!user) return <Redirect href="/" />;
  return <RunDetail key={`${user.id}:${id}`} id={id} />;
}

function RunDetail({ id }: { id?: string }) {
  const router = useRouter();
  const ui = usePalette();
  const { refresh } = useAuth();
  const { width, height } = useWindowDimensions();
  const sideBySide = width >= 600 && width > height;
  const mapHeight = Math.min(360, Math.max(140, Math.round(height * (sideBySide ? 0.58 : 0.37))));
  const [run, setRun] = useState<Run | null>(null);
  const [points, setPoints] = useState<{ lat: number; lng: number }[]>([]);
  const [error, setError] = useState<string | null>(id ? null : 'Run not found.');
  const [titleDraft, setTitleDraft] = useState<string | null>(null);
  const [confirmDelete, setConfirmDelete] = useState(false);
  const [pending, setPending] = useState<'rename' | 'delete' | null>(null);

  useEffect(() => {
    if (!id) return;
    let current = true;
    api
      .run(id)
      .then((result) => {
        if (!current) return;
        setRun(result.run);
        setPoints(result.points);
      })
      .catch((err) => {
        if (current) setError(err instanceof Error ? err.message : 'Run failed to load.');
      });
    return () => {
      current = false;
    };
  }, [id]);

  const traveled = useMemo<LatLng[]>(
    () => points.map((point) => ({ latitude: point.lat, longitude: point.lng })),
    [points],
  );
  const position = traveled[traveled.length - 1] ?? START;

  async function rename() {
    if (!run || titleDraft === null || pending) return;
    setError(null);
    setPending('rename');
    try {
      const result = await api.renameRun(run.id, titleDraft.trim() || null);
      setRun(result.run);
      setTitleDraft(null);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'The title could not be saved.');
    } finally {
      setPending(null);
    }
  }

  async function deleteRun() {
    if (run?.status !== 'completed' || pending) return;
    setConfirmDelete(false);
    setError(null);
    setPending('delete');
    try {
      try {
        await api.deleteRun(run.id);
      } catch (err) {
        if (!(err instanceof ApiError && err.status === 404)) throw err;
      }
      router.dismissTo('/history');
      void refresh().catch(() => undefined);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'The run could not be deleted.');
    } finally {
      setPending(null);
    }
  }

  return (
    <SafeAreaView style={[styles.root, { backgroundColor: ui.bg }]}>
      <View style={styles.header}>
        <Pressable
          onPress={() => router.dismissTo('/history')}
          style={styles.back}
          accessibilityRole="button"
        >
          <Text style={[styles.actionText, { color: ui.text }]}>Back</Text>
        </Pressable>
      </View>
      <KeyboardAvoidingView style={styles.scroll} behavior={Platform.OS === 'ios' ? 'padding' : undefined}>
        <ScrollView style={styles.scroll} contentContainerStyle={styles.content} keyboardShouldPersistTaps="handled">
          {!run && !error ? <Text style={[styles.meta, { color: ui.muted }]}>Loading…</Text> : null}
          {run ? (
            <>
              <View style={styles.titleBlock}>
                <Text accessibilityRole="header" style={[styles.title, { color: ui.text }]}>{formatRunTitle(run)}</Text>
                <Text style={[styles.meta, { color: ui.muted }]}>
                  {run.isDemo ? 'Demo run · ' : ''}
                  {new Date(run.startedAt).toLocaleString()}
                </Text>
              </View>
              <View style={[styles.columns, sideBySide && styles.columnsWide]}>
                <View style={[styles.map, { height: mapHeight }, sideBySide && styles.mapWide]}>
                  <RaceMap position={position} traveled={traveled} route={traveled} follow={false} />
                </View>
                <View style={[styles.details, sideBySide && styles.detailsWide]}>
                  <View style={styles.grid}>
                    <Stat label="Distance" value={`${formatDistanceKm(run.distanceM)} km`} color={ui.text} muted={ui.muted} />
                    <Stat label="Time" value={formatDuration(run.movingTimeS)} color={ui.text} muted={ui.muted} />
                    <Stat label="Pace" value={`${formatPace(run.avgPaceSecPerKm)} /km`} color={ui.text} muted={ui.muted} />
                    <Stat label="Speed" value={`${formatSpeedKmh(run.avgSpeedMps)} km/h`} color={ui.text} muted={ui.muted} />
                  </View>

                  {titleDraft !== null ? (
                    <View style={styles.edit}>
                      <Text style={[styles.actionText, { color: ui.text }]}>Run title</Text>
                      <TextInput
                        accessibilityLabel="Run title"
                        editable={!pending}
                        maxLength={RUN_TITLE_LIMIT}
                        onChangeText={setTitleDraft}
                        onSubmitEditing={() => void rename()}
                        placeholder={formatRunTitle({ ...run, title: null })}
                        placeholderTextColor={ui.muted}
                        returnKeyType="done"
                        style={[styles.input, { backgroundColor: ui.surface, borderColor: ui.line, color: ui.text }]}
                        value={titleDraft}
                      />
                      <View style={styles.actions}>
                        <Pressable
                          accessibilityRole="button"
                          disabled={!!pending}
                          onPress={() => {
                            setTitleDraft(null);
                            setError(null);
                          }}
                          style={styles.button}
                        >
                          <Text style={[styles.actionText, { color: ui.text }]}>Cancel</Text>
                        </Pressable>
                        <Pressable
                          accessibilityRole="button"
                          disabled={!!pending}
                          onPress={() => void rename()}
                          style={[styles.button, styles.primary]}
                        >
                          <Text style={[styles.actionText, styles.primaryText]}>{pending === 'rename' ? 'Saving…' : 'Save title'}</Text>
                        </Pressable>
                      </View>
                    </View>
                  ) : (
                    <View style={styles.actions}>
                      <Pressable
                        accessibilityRole="button"
                        disabled={!!pending}
                        onPress={() => {
                          setError(null);
                          setTitleDraft(run.title ?? '');
                        }}
                        style={[styles.button, { backgroundColor: ui.surface }]}
                      >
                        <Text style={[styles.actionText, { color: ui.text }]}>Rename run</Text>
                      </Pressable>
                      {run.status === 'completed' ? (
                        <Pressable
                          accessibilityRole="button"
                          disabled={!!pending}
                          onPress={() => setConfirmDelete(true)}
                          style={styles.button}
                        >
                          <Text style={[styles.actionText, { color: ui.text }]}>{pending === 'delete' ? 'Deleting…' : 'Delete run'}</Text>
                        </Pressable>
                      ) : null}
                    </View>
                  )}
                  {error ? <Text accessibilityRole="alert" style={[styles.error, { color: ui.text }]}>{error}</Text> : null}
                </View>
              </View>
            </>
          ) : error ? <Text accessibilityRole="alert" style={[styles.error, { color: ui.text }]}>{error}</Text> : null}
        </ScrollView>
      </KeyboardAvoidingView>

      <Modal
        transparent
        animationType="fade"
        onRequestClose={() => setConfirmDelete(false)}
        supportedOrientations={['portrait', 'landscape']}
        visible={confirmDelete}
      >
        <SafeAreaView style={styles.scrim}>
          <ScrollView contentContainerStyle={styles.dialogScroll} keyboardShouldPersistTaps="handled">
            <View accessibilityViewIsModal style={[styles.dialog, { backgroundColor: ui.surface }]}>
              <Text accessibilityRole="header" style={[styles.dialogTitle, { color: ui.text }]}>Delete this run?</Text>
              <Text style={[styles.meta, { color: ui.muted }]}>This permanently removes the run and its recorded route.</Text>
              <View style={styles.actions}>
                <Pressable accessibilityRole="button" onPress={() => setConfirmDelete(false)} style={styles.button}>
                  <Text style={[styles.actionText, { color: ui.text }]}>Cancel</Text>
                </Pressable>
                <Pressable accessibilityRole="button" onPress={() => void deleteRun()} style={[styles.button, styles.primary]}>
                  <Text style={[styles.actionText, styles.primaryText]}>Delete permanently</Text>
                </Pressable>
              </View>
            </View>
          </ScrollView>
        </SafeAreaView>
      </Modal>
    </SafeAreaView>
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
  root: { flex: 1 },
  header: { width: '100%', maxWidth: 900, alignSelf: 'center', paddingHorizontal: 16, paddingTop: 4 },
  back: { minHeight: 44, justifyContent: 'center', alignSelf: 'flex-start', paddingRight: 12 },
  actionText: { ...fonts.bodySemi, fontSize: 15 },
  scroll: { flex: 1 },
  content: { width: '100%', maxWidth: 900, alignSelf: 'center', paddingHorizontal: 16, paddingBottom: 24, gap: 12 },
  titleBlock: { gap: 4 },
  title: { ...fonts.display, fontSize: 32, lineHeight: 38 },
  columns: { gap: 12 },
  columnsWide: { flexDirection: 'row', alignItems: 'flex-start' },
  map: { borderRadius: 18, ...mapClipStyle },
  mapWide: { flex: 1.25, minWidth: 0 },
  details: { gap: 12 },
  detailsWide: { flex: 1, minWidth: 0 },
  grid: { flexDirection: 'row', flexWrap: 'wrap', gap: 10 },
  stat: { width: '47%', paddingVertical: 8 },
  statLabel: { ...fonts.bodyMedium, fontSize: 11, letterSpacing: 1.1, textTransform: 'uppercase' },
  statValue: { ...fonts.display, fontSize: 22, marginTop: 2 },
  meta: { ...fonts.body, fontSize: 13, lineHeight: 18 },
  edit: { gap: 8 },
  input: { ...fonts.body, fontSize: 16, minHeight: 44, borderRadius: 10, borderWidth: 1, paddingHorizontal: 10 },
  actions: { flexDirection: 'row', flexWrap: 'wrap', gap: 8 },
  button: { minHeight: 44, paddingHorizontal: 13, justifyContent: 'center', borderRadius: 10 },
  primary: { backgroundColor: colors.burgundy },
  primaryText: { color: colors.white },
  error: { ...fonts.bodyMedium, fontSize: 14 },
  scrim: { flex: 1, backgroundColor: '#0C1628A8' },
  dialogScroll: { flexGrow: 1, justifyContent: 'center', alignItems: 'center', padding: 16 },
  dialog: { width: '100%', maxWidth: 380, padding: 20, borderRadius: 18, gap: 12 },
  dialogTitle: { ...fonts.display, fontSize: 26 },
});
