import { MaterialCommunityIcons } from '@expo/vector-icons';
import { LinearGradient } from 'expo-linear-gradient';
import { useRouter } from 'expo-router';
import { useEffect, useState, type ReactNode } from 'react';
import {
  KeyboardAvoidingView,
  Platform,
  Pressable,
  ScrollView,
  StyleSheet,
  Text,
  TextInput,
  View,
  type ViewStyle,
} from 'react-native';
import Animated, {
  Easing,
  type SharedValue,
  useAnimatedStyle,
  useSharedValue,
  withTiming,
} from 'react-native-reanimated';
import { SafeAreaView } from 'react-native-safe-area-context';

import GradientWaves from '@/components/GradientWaves';
import { MarathonLogo } from '@/components/MarathonLogo';
import { colors, fonts } from '@/constants/theme';
import { useAuth, type RaceDistance } from '@/context/AuthContext';

const DISTANCES: RaceDistance[] = ['42K', '21K', '10K'];
const WAVE_HEIGHT = 250;
const MOTION = {
  duration: 480,
  easing: Easing.inOut(Easing.cubic),
};
const WEB_EASE = 'cubic-bezier(0.65, 0, 0.35, 1)';

function AccordionSlot({
  open,
  progress,
  expanded,
  children,
  pointerEvents,
}: {
  open: boolean;
  progress: SharedValue<number>;
  expanded: number;
  children: ReactNode;
  pointerEvents: 'auto' | 'none';
}) {
  const nativeStyle = useAnimatedStyle(() => ({
    height: progress.value * expanded,
    opacity: progress.value,
    transform: [{ translateY: (1 - progress.value) * -8 }],
  }));

  if (Platform.OS === 'web') {
    return (
      <View
        pointerEvents={pointerEvents}
        style={
          {
            display: 'grid',
            gridTemplateRows: open ? '1fr' : '0fr',
            opacity: open ? 1 : 0,
            overflow: 'hidden',
            transitionProperty: 'grid-template-rows, opacity',
            transitionDuration: '480ms',
            transitionTimingFunction: WEB_EASE,
          } as unknown as ViewStyle
        }
      >
        <View style={styles.accordionInner}>{children}</View>
      </View>
    );
  }

  return (
    <Animated.View style={[styles.clip, nativeStyle]} pointerEvents={pointerEvents}>
      {children}
    </Animated.View>
  );
}

export default function AuthScreen() {
  const router = useRouter();
  const { ready, runner, draft, login, register, startDemo } = useAuth();
  const [mode, setMode] = useState<'login' | 'signup'>('login');
  const [name, setName] = useState('');
  const [bib, setBib] = useState('');
  const [password, setPassword] = useState('');
  const [distance, setDistance] = useState<RaceDistance>('42K');
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');
  const isSignup = mode === 'signup';
  const signup = useSharedValue(0);

  useEffect(() => {
    signup.set(withTiming(isSignup ? 1 : 0, MOTION));
  }, [isSignup, signup]);

  useEffect(() => {
    if (!ready) return;
    if (runner) {
      router.replace('/(tabs)/run');
      return;
    }
    if (draft) {
      router.replace('/avatar');
    }
  }, [draft, ready, router, runner]);

  const switchMode = (next: 'login' | 'signup') => {
    setMode(next);
    setPassword('');
    setError('');
  };

  const submitLogin = async () => {
    setBusy(true);
    setError('');
    const message = await login(name, bib, password);
    setBusy(false);
    if (message) setError(message);
    else setPassword('');
  };

  const submitSignup = async () => {
    setBusy(true);
    setError('');
    const message = await register({ name, bib, distance }, password);
    setBusy(false);
    if (message) setError(message);
    else setPassword('');
  };

  const fillDemo = async () => {
    setBusy(true);
    setError('');
    const message = await startDemo();
    setBusy(false);
    if (message) setError(message);
  };

  return (
    <View style={styles.root}>
      <SafeAreaView style={styles.safe} edges={['top']}>
        <KeyboardAvoidingView behavior={Platform.OS === 'ios' ? 'padding' : undefined} style={styles.flex}>
          <ScrollView
            style={styles.flex}
            contentContainerStyle={styles.content}
            keyboardShouldPersistTaps="handled"
          >
            <View style={styles.hero}>
              <MarathonLogo width={220} variant="dark" />
              <Text style={styles.subtitle}>Live race tracker</Text>
            </View>

            <Pressable
              onPress={() => router.push('/spectator')}
              accessibilityRole="link"
              style={({ pressed }) => [styles.spectatorLink, pressed && styles.spectatorLinkPressed]}
            >
              <MaterialCommunityIcons name="map-marker-outline" size={23} color={colors.burgundy} />
              <View style={styles.spectatorLabel}>
                <Text style={styles.spectatorTitle}>Friends &amp; family</Text>
                <Text style={styles.spectatorHint}>Track a runner</Text>
              </View>
              <MaterialCommunityIcons name="chevron-right" size={22} color={colors.burgundy} />
            </Pressable>

            <View style={styles.switcher}>
              <Pressable
                onPress={() => switchMode('login')}
                style={[styles.switchItem, mode === 'login' && styles.switchItemActive]}
                accessibilityRole="button"
                accessibilityState={{ selected: mode === 'login' }}
              >
                <Text style={[styles.switchText, mode === 'login' && styles.switchTextActive]}>Log in</Text>
              </Pressable>
              <Pressable
                onPress={() => switchMode('signup')}
                style={[styles.switchItem, mode === 'signup' && styles.switchItemActive]}
                accessibilityRole="button"
                accessibilityState={{ selected: mode === 'signup' }}
              >
                <Text style={[styles.switchText, mode === 'signup' && styles.switchTextActive]}>Create account</Text>
              </Pressable>
            </View>

            <Text style={styles.label}>Full name</Text>
            <TextInput
              value={name}
              onChangeText={setName}
              placeholder="Ana Petrović"
              placeholderTextColor={colors.muted}
              style={styles.input}
              autoCapitalize="words"
              accessibilityLabel="Full name"
            />

            <Text style={styles.label}>Bib number</Text>
            <TextInput
              value={bib}
              onChangeText={setBib}
              placeholder="1042"
              placeholderTextColor={colors.muted}
              style={styles.input}
              keyboardType="number-pad"
              accessibilityLabel="Bib number"
            />

            <Text style={styles.label}>Runner password</Text>
            <TextInput
              value={password}
              onChangeText={setPassword}
              style={styles.input}
              secureTextEntry
              autoCapitalize="none"
              autoComplete={isSignup ? 'new-password' : 'current-password'}
              maxLength={128}
              accessibilityLabel="Runner password"
            />

            <AccordionSlot
              open={isSignup}
              progress={signup}
              expanded={120}
              pointerEvents={isSignup ? 'auto' : 'none'}
            >
              <Text style={styles.label}>Distance</Text>
              <View style={styles.segment}>
                {DISTANCES.map((item) => {
                  const active = item === distance;
                  return (
                    <Pressable
                      key={item}
                      onPress={() => setDistance(item)}
                      style={[styles.segmentItem, active && styles.segmentItemActive]}
                      accessibilityRole="button"
                      accessibilityState={{ selected: active }}
                    >
                      <Text style={[styles.segmentText, active && styles.segmentTextActive]}>{item}</Text>
                    </Pressable>
                  );
                })}
              </View>
            </AccordionSlot>

            {error ? <Text style={styles.error}>{error}</Text> : null}

            <Pressable
              onPress={mode === 'login' ? submitLogin : submitSignup}
              style={[styles.cta, busy && styles.ctaDisabled]}
              accessibilityRole="button"
              disabled={busy}
            >
              <Text style={styles.ctaText}>{busy ? 'Connecting…' : mode === 'login' ? 'Log in' : 'Create account'}</Text>
            </Pressable>
            <Pressable
              onPress={fillDemo}
              style={styles.demoCode}
              accessibilityRole="button"
              disabled={busy}
            >
              <Text style={styles.demoCodeText}>Try the demo</Text>
            </Pressable>
          </ScrollView>

          <View style={styles.waves}>
            <GradientWaves
              horizonColor="#8E1C32"
              waveColor="#C6363C"
              crestColor="#FFFFFF"
              backgroundColor="transparent"
              speed={0.4}
              amplitude={2.5}
              relief={1}
              lightAngle={120}
              grain={0.18}
              quality="medium"
              mouseInteraction
              swellOnClick
              intro={false}
            />
            <LinearGradient
              colors={[colors.cream, 'rgba(247,248,251,0)']}
              style={styles.waveFade}
              pointerEvents="none"
            />
          </View>
        </KeyboardAvoidingView>
      </SafeAreaView>
    </View>
  );
}

const styles = StyleSheet.create({
  root: {
    flex: 1,
    backgroundColor: colors.cream,
  },
  safe: { flex: 1 },
  flex: { flex: 1 },
  content: {
    width: '100%',
    maxWidth: 480,
    alignSelf: 'center',
    paddingHorizontal: 22,
    paddingBottom: 16,
    paddingTop: 12,
  },
  hero: {
    alignItems: 'center',
    marginBottom: 22,
    gap: 8,
  },
  subtitle: {
    ...fonts.bodyMedium,
    fontSize: 14,
    color: colors.muted,
    letterSpacing: 1.2,
    textTransform: 'uppercase',
  },
  spectatorLink: {
    minHeight: 60,
    flexDirection: 'row',
    alignItems: 'center',
    gap: 10,
    backgroundColor: colors.white,
    borderWidth: 1,
    borderColor: colors.line,
    borderRadius: 14,
    paddingHorizontal: 14,
    paddingVertical: 8,
    marginBottom: 14,
  },
  spectatorLinkPressed: { backgroundColor: colors.block },
  spectatorLabel: { flex: 1 },
  spectatorTitle: { ...fonts.bodySemi, fontSize: 15, color: colors.navy },
  spectatorHint: { ...fonts.body, fontSize: 13, color: colors.navyMuted },
  switcher: {
    flexDirection: 'row',
    backgroundColor: colors.white,
    borderRadius: 14,
    padding: 4,
    marginBottom: 10,
    borderWidth: 1,
    borderColor: colors.line,
  },
  switchItem: {
    flex: 1,
    minHeight: 44,
    borderRadius: 11,
    alignItems: 'center',
    justifyContent: 'center',
  },
  switchItemActive: {
    backgroundColor: colors.navy,
  },
  switchText: {
    ...fonts.bodySemi,
    fontSize: 15,
    color: colors.muted,
  },
  switchTextActive: {
    color: colors.white,
  },
  label: {
    ...fonts.bodyMedium,
    fontSize: 12,
    color: colors.muted,
    letterSpacing: 1.1,
    textTransform: 'uppercase',
    marginBottom: 6,
    marginTop: 12,
  },
  input: {
    minHeight: 50,
    borderWidth: 1,
    borderColor: colors.line,
    borderRadius: 12,
    paddingHorizontal: 14,
    ...fonts.bodyMedium,
    fontSize: 16,
    color: colors.navy,
    backgroundColor: colors.white,
  },
  segment: {
    flexDirection: 'row',
    backgroundColor: colors.white,
    borderRadius: 12,
    padding: 4,
    gap: 4,
    borderWidth: 1,
    borderColor: colors.line,
  },
  segmentItem: {
    flex: 1,
    minHeight: 44,
    borderRadius: 10,
    alignItems: 'center',
    justifyContent: 'center',
  },
  segmentItemActive: {
    backgroundColor: colors.navy,
  },
  segmentText: {
    ...fonts.bodySemi,
    fontSize: 15,
    color: colors.muted,
  },
  segmentTextActive: {
    color: colors.white,
  },
  demoCode: {
    minHeight: 44,
    justifyContent: 'center',
    alignSelf: 'center',
    marginTop: 8,
  },
  demoCodeText: {
    ...fonts.bodySemi,
    fontSize: 13,
    color: colors.blue,
  },
  error: {
    ...fonts.bodyMedium,
    color: colors.red,
    fontSize: 13,
    marginTop: 12,
  },
  cta: {
    marginTop: 20,
    minHeight: 52,
    borderRadius: 14,
    backgroundColor: colors.burgundy,
    alignItems: 'center',
    justifyContent: 'center',
  },
  ctaDisabled: {
    opacity: 0.7,
  },
  ctaText: {
    ...fonts.bodySemi,
    fontSize: 16,
    color: colors.white,
  },
  clip: {
    overflow: 'hidden',
  },
  accordionInner: {
    overflow: 'hidden',
    minHeight: 0,
  },
  waves: {
    width: '100%',
    height: WAVE_HEIGHT,
    overflow: 'hidden',
  },
  waveFade: {
    position: 'absolute',
    top: 0,
    left: 0,
    right: 0,
    height: 48,
  },
});
