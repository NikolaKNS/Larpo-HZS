import { MaterialCommunityIcons } from '@expo/vector-icons';
import { useFocusEffect, useRouter } from 'expo-router';
import { useCallback, useEffect, useMemo, useState } from 'react';
import {
  ActivityIndicator,
  AppState,
  Keyboard,
  KeyboardAvoidingView,
  Platform,
  Pressable,
  ScrollView,
  StyleSheet,
  Text,
  TextInput,
  View,
  useWindowDimensions,
} from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import { RaceMap } from '@/components/RaceMap';
import { mapClipStyle } from '@/constants/maps';
import { colors, fonts, uiColors } from '@/constants/theme';
import { useTheme } from '@/context/ThemeContext';
import { ApiError } from '@/lib/api';
import { lookupSpectatorPosition, type SpectatorPosition, type SpectatorTarget } from '@/lib/spectator';

const POLL_INTERVAL_MS = 8_000;
const REQUEST_TIMEOUT_MS = 5_000;
const THROTTLED_INTERVAL_MS = 30_000;

const statuses = {
  connecting: { title: 'Checking for a live position…', detail: null },
  waiting: {
    title: 'Waiting for a live location',
    detail: 'Check the runner’s name and bib. The pin appears when they start a run and turn on live sharing.',
  },
  reconnecting: { title: 'Connection lost', detail: 'Trying again automatically.' },
  throttled: { title: 'Updates temporarily paused', detail: 'The tracker will retry shortly.' },
  invalid: { title: 'Check the runner details', detail: 'Enter their full name and a bib with 1 to 6 digits.' },
};

type TrackingUpdate = { state: 'live'; position: SpectatorPosition } | { state: keyof typeof statuses };

export default function SpectatorScreen() {
  const router = useRouter();
  const { width, height } = useWindowDimensions();
  const { scheme } = useTheme();
  const ui = uiColors(scheme);
  const textSecondary = scheme === 'dark' ? ui.muted : colors.navyMuted;
  const textAccent = scheme === 'dark' ? '#FFB3B8' : colors.burgundy;
  const [name, setName] = useState('');
  const [bib, setBib] = useState('');
  const [formError, setFormError] = useState('');
  const [target, setTarget] = useState<SpectatorTarget | null>(null);
  const [update, setUpdate] = useState<TrackingUpdate>({ state: 'connecting' });
  const [follow, setFollow] = useState(true);
  const [foreground, setForeground] = useState(() => {
    return AppState.currentState !== 'background' && AppState.currentState !== 'inactive';
  });

  useEffect(() => {
    const subscription = AppState.addEventListener('change', (state) => setForeground(state === 'active'));
    return () => subscription?.remove();
  }, []);

  useFocusEffect(
    useCallback(() => {
      if (!target || !foreground) return;
      let stopped = false;
      let timer: ReturnType<typeof setTimeout> | undefined;
      let controller: AbortController | undefined;
      setUpdate({ state: 'connecting' });

      async function poll(currentTarget: SpectatorTarget) {
        controller = new AbortController();
        const request = controller;
        const timeout = setTimeout(() => request.abort(), REQUEST_TIMEOUT_MS);
        let nextPollMs = POLL_INTERVAL_MS;
        try {
          const position = await lookupSpectatorPosition(currentTarget, request.signal);
          if (stopped) return;
          setUpdate(position ? { state: 'live', position } : { state: 'waiting' });
        } catch (error) {
          if (stopped) return;
          if (error instanceof ApiError && error.status === 400) {
            setUpdate({ state: 'invalid' });
            return;
          }
          if (error instanceof ApiError && error.status === 429) {
            setUpdate({ state: 'throttled' });
            nextPollMs = THROTTLED_INTERVAL_MS;
          } else {
            setUpdate({ state: 'reconnecting' });
          }
        } finally {
          clearTimeout(timeout);
        }
        timer = setTimeout(() => void poll(currentTarget), nextPollMs);
      }

      void poll(target);
      return () => {
        stopped = true;
        clearTimeout(timer);
        controller?.abort();
      };
    }, [foreground, target]),
  );

  const position = foreground && update.state === 'live' ? update.position : null;
  const latitude = position?.lat;
  const longitude = position?.lng;
  const coordinate = useMemo(() => {
    if (latitude === undefined || longitude === undefined) return null;
    return { latitude, longitude };
  }, [latitude, longitude]);
  const status = update.state === 'live' ? statuses.connecting : statuses[update.state];
  const inputPalette = { backgroundColor: ui.surface, borderColor: ui.line, color: ui.text };

  function startTracking() {
    const runnerName = name.trim();
    const bibNumber = bib.trim();
    if (runnerName.length < 2 || runnerName.length > 80 || !/^\d{1,6}$/.test(bibNumber)) {
      setFormError('Enter the runner’s full name and a bib with 1 to 6 digits.');
      return;
    }
    Keyboard.dismiss();
    setFormError('');
    setFollow(true);
    setUpdate({ state: 'connecting' });
    setTarget({ name: runnerName, bibNumber });
  }

  return (
    <SafeAreaView style={[styles.root, { backgroundColor: ui.bg }]}>
      <KeyboardAvoidingView style={styles.root} behavior={Platform.OS === 'ios' ? 'padding' : undefined}>
        <ScrollView keyboardShouldPersistTaps="handled" contentContainerStyle={styles.content}>
          <Pressable
            accessibilityRole="button"
            accessibilityLabel="Back to login"
            onPress={() => (router.canGoBack() ? router.back() : router.replace('/'))}
            style={styles.back}
          >
            <MaterialCommunityIcons name="arrow-left" size={20} color={ui.text} />
            <Text style={[styles.actionText, { color: ui.text }]}>Back to login</Text>
          </Pressable>
          <Text accessibilityRole="header" style={[styles.title, { color: ui.text }]}>
            Friends &amp; family
          </Text>

          {!target ? (
            <View style={styles.form}>
              <Text style={[styles.body, { color: textSecondary }]}>
                Enter a runner’s full name and bib to follow their live location.
              </Text>
              <Text style={[styles.label, { color: ui.text }]}>Runner’s full name</Text>
              <TextInput
                accessibilityLabel="Runner’s full name"
                value={name}
                onChangeText={setName}
                autoCapitalize="words"
                autoCorrect={false}
                style={[styles.input, inputPalette]}
              />
              <Text style={[styles.label, { color: ui.text }]}>Runner’s bib number</Text>
              <TextInput
                accessibilityLabel="Runner’s bib number"
                value={bib}
                onChangeText={setBib}
                inputMode="numeric"
                keyboardType="number-pad"
                returnKeyType="go"
                onSubmitEditing={startTracking}
                style={[styles.input, inputPalette]}
              />
              {formError ? (
                <Text accessibilityRole="alert" style={[styles.body, styles.formError, { color: textAccent }]}>
                  {formError}
                </Text>
              ) : null}
              <Pressable
                accessibilityRole="button"
                onPress={startTracking}
                style={({ pressed }) => [styles.primary, pressed && styles.primaryPressed]}
              >
                <Text style={[styles.actionText, styles.primaryText]}>Track runner</Text>
              </Pressable>
            </View>
          ) : (
            <>
              <View style={styles.runner}>
                <Text style={[styles.runnerName, { color: ui.text }]}>{target.name}</Text>
                <Text style={[styles.body, { color: textSecondary }]}>Bib {target.bibNumber}</Text>
              </View>
              <View style={[
                styles.map,
                { backgroundColor: ui.surface, borderColor: ui.line },
                width > height && { minHeight: Math.max(152, Math.min(280, Math.round(height * 0.56))) },
              ]}>
                {coordinate ? (
                  <RaceMap
                    position={coordinate}
                    traveled={[]}
                    showCourseDetails={false}
                    follow={follow}
                    onUserMove={() => setFollow(false)}
                  />
                ) : (
                  <View accessibilityLiveRegion="polite" style={styles.status}>
                    {status === statuses.connecting ? (
                      <ActivityIndicator color={textAccent} />
                    ) : (
                      <MaterialCommunityIcons name="map-marker-outline" size={30} color={textAccent} />
                    )}
                    <Text style={[styles.statusTitle, { color: ui.text }]}>{status.title}</Text>
                    {status.detail ? (
                      <Text style={[styles.body, styles.statusDetail, { color: textSecondary }]}>{status.detail}</Text>
                    ) : null}
                  </View>
                )}
              </View>
              {position ? (
                <View style={styles.update}>
                  <View style={styles.liveDot} />
                  <Text style={[styles.body, { color: ui.text }]}>Live position</Text>
                  <Text style={[styles.body, { color: textSecondary }]}>
                    Updated at {new Date(position.updatedAt).toLocaleTimeString()}
                  </Text>
                </View>
              ) : null}
              <View style={styles.actions}>
                <Pressable accessibilityRole="button" onPress={() => setTarget(null)} style={styles.action}>
                  <Text style={[styles.actionText, { color: textAccent }]}>Edit runner details</Text>
                </Pressable>
                {position && !follow ? (
                  <Pressable accessibilityRole="button" onPress={() => setFollow(true)} style={styles.action}>
                    <Text style={[styles.actionText, { color: textAccent }]}>Center map</Text>
                  </Pressable>
                ) : null}
              </View>
            </>
          )}
        </ScrollView>
      </KeyboardAvoidingView>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1 },
  content: { flexGrow: 1, paddingHorizontal: 22, paddingTop: 8, paddingBottom: 20 },
  back: { minHeight: 44, alignSelf: 'flex-start', flexDirection: 'row', alignItems: 'center', gap: 8 },
  title: { ...fonts.display, fontSize: 36, lineHeight: 42, marginTop: 8 },
  form: { marginTop: 10, width: '100%', maxWidth: 480 },
  body: { ...fonts.body, fontSize: 14, lineHeight: 20 },
  label: { ...fonts.bodySemi, fontSize: 14, marginTop: 18, marginBottom: 6 },
  input: { ...fonts.bodyMedium, fontSize: 16, minHeight: 50, borderWidth: 1, borderRadius: 12, paddingHorizontal: 14 },
  formError: { marginTop: 12 },
  primary: {
    minHeight: 52,
    justifyContent: 'center',
    alignItems: 'center',
    borderRadius: 14,
    backgroundColor: colors.burgundy,
    marginTop: 24,
    paddingHorizontal: 14,
  },
  primaryPressed: { opacity: 0.8 },
  primaryText: { color: colors.white },
  runner: { marginTop: 18, marginBottom: 12, gap: 3 },
  runnerName: { ...fonts.displaySemi, fontSize: 20 },
  map: { flex: 1, minHeight: 280, borderRadius: 16, borderWidth: 1, ...mapClipStyle },
  status: { flex: 1, alignItems: 'center', justifyContent: 'center', padding: 20, gap: 8 },
  statusTitle: { ...fonts.bodySemi, fontSize: 16, textAlign: 'center' },
  statusDetail: { textAlign: 'center' },
  update: { marginTop: 12, flexDirection: 'row', alignItems: 'center', flexWrap: 'wrap', gap: 8 },
  liveDot: { width: 8, height: 8, borderRadius: 4, backgroundColor: colors.live },
  actions: { flexDirection: 'row', justifyContent: 'space-between', flexWrap: 'wrap', marginTop: 3, columnGap: 12 },
  action: { minHeight: 44, justifyContent: 'center' },
  actionText: { ...fonts.bodySemi, fontSize: 15 },
});
