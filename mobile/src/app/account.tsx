import { Redirect, useFocusEffect, useRouter } from 'expo-router';
import { useCallback, useRef, useState } from 'react';
import { Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import { BibAvatar } from '@/components/BibAvatar';
import { colors, fonts } from '@/constants/theme';
import { useAuth } from '@/context/AuthContext';
import { api, type Badge } from '@/lib/api';

export default function AccountScreen() {
  const router = useRouter();
  const { runner, user, logout, refresh } = useAuth();
  const lastRunner = useRef(runner);
  if (runner) lastRunner.current = runner;
  const profile = runner ?? lastRunner.current;
  const [badges, setBadges] = useState<Badge[]>([]);
  const [xp, setXp] = useState(user?.xp ?? 0);
  const [level, setLevel] = useState(user?.level ?? 1);

  useFocusEffect(
    useCallback(() => {
      let alive = true;
      api
        .gamification()
        .then(async (data) => {
          if (!alive) return;
          setBadges(data.badges);
          setXp(data.xp);
          setLevel(data.level ?? user?.level ?? 1);
          await refresh().catch(() => undefined);
        })
        .catch(() => undefined);
      return () => {
        alive = false;
      };
    }, [refresh, user?.level]),
  );

  if (!profile) return <Redirect href="/" />;

  const earned = badges.filter((badge) => badge.earned);

  return (
    <View style={styles.root}>
      <SafeAreaView style={styles.safe}>
        <Pressable onPress={() => router.back()} style={styles.back} accessibilityRole="button">
          <Text style={styles.backText}>Back</Text>
        </Pressable>

        <ScrollView contentContainerStyle={styles.content}>
          <Text style={styles.kicker}>RUNNER</Text>
          <Text style={styles.title}>Account</Text>

          <View style={styles.card}>
            <BibAvatar bib={profile.bib} avatar={profile.avatar} size={88} />
            <Text style={styles.name}>{profile.name}</Text>
            <Text style={styles.meta}>
              Bib {profile.bib} · {profile.distance}
            </Text>
            <Text style={styles.email}>
              Level {level} · {xp} XP
            </Text>
          </View>

          {earned.length ? (
            <View style={styles.badgeWrap}>
              {earned.slice(0, 6).map((badge) => (
                <View key={badge.code} style={styles.badge}>
                  <Text style={styles.badgeText}>{badge.name}</Text>
                </View>
              ))}
            </View>
          ) : null}

          <Pressable onPress={() => router.push('/friends')} style={styles.link} accessibilityRole="button">
            <Text style={styles.linkTitle}>Friends on course</Text>
            <Text style={styles.linkMeta}>Search bib 7 / Marko for the live demo runner</Text>
          </Pressable>
          <Pressable onPress={() => router.push('/history')} style={styles.link} accessibilityRole="button">
            <Text style={styles.linkTitle}>Run history</Text>
            <Text style={styles.linkMeta}>Past trainings saved on the Larpo API</Text>
          </Pressable>

          <Pressable
            onPress={() => {
              logout();
              router.replace('/');
            }}
            style={styles.logout}
            accessibilityRole="button"
          >
            <Text style={styles.logoutText}>Log out</Text>
          </Pressable>
        </ScrollView>
      </SafeAreaView>
    </View>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, backgroundColor: colors.cream },
  safe: { flex: 1, paddingHorizontal: 22, paddingTop: 8 },
  content: { paddingBottom: 36 },
  back: { minHeight: 44, justifyContent: 'center', alignSelf: 'flex-start' },
  backText: { ...fonts.bodySemi, fontSize: 16, color: colors.blue },
  kicker: {
    marginTop: 12,
    ...fonts.bodyMedium,
    fontSize: 12,
    letterSpacing: 1.4,
    color: colors.burgundy,
  },
  title: { ...fonts.display, fontSize: 40, color: colors.navy, marginTop: 2 },
  card: {
    marginTop: 28,
    backgroundColor: colors.white,
    borderRadius: 20,
    padding: 24,
    alignItems: 'center',
    gap: 8,
    borderWidth: 1,
    borderColor: colors.line,
  },
  name: { ...fonts.display, fontSize: 28, color: colors.navy, marginTop: 8 },
  meta: { ...fonts.bodySemi, fontSize: 15, color: colors.muted },
  email: { ...fonts.body, fontSize: 14, color: colors.muted },
  badgeWrap: { flexDirection: 'row', flexWrap: 'wrap', gap: 8, marginTop: 16 },
  badge: {
    backgroundColor: colors.white,
    borderRadius: 999,
    paddingHorizontal: 12,
    paddingVertical: 8,
    borderWidth: 1,
    borderColor: colors.line,
  },
  badgeText: { ...fonts.bodySemi, fontSize: 12, color: colors.navy },
  link: {
    marginTop: 12,
    backgroundColor: colors.white,
    borderRadius: 16,
    padding: 16,
    borderWidth: 1,
    borderColor: colors.line,
  },
  linkTitle: { ...fonts.bodySemi, fontSize: 16, color: colors.navy },
  linkMeta: { ...fonts.body, fontSize: 13, color: colors.muted, marginTop: 4 },
  logout: {
    marginTop: 24,
    minHeight: 52,
    borderRadius: 14,
    backgroundColor: colors.burgundy,
    alignItems: 'center',
    justifyContent: 'center',
  },
  logoutText: { ...fonts.bodySemi, fontSize: 16, color: colors.white },
});
