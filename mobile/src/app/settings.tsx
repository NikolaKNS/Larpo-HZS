import { Redirect, useRouter } from 'expo-router';
import { useRef } from 'react';
import { Platform, Pressable, StyleSheet, Text, View } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import { fonts } from '@/constants/theme';
import { useAuth } from '@/context/AuthContext';
import { usePalette, useTheme, type ColorSchemeName } from '@/context/ThemeContext';
import { apiUrl } from '@/lib/api';

const ROWS = [
  { label: 'Units', value: 'Kilometers' },
  { label: 'Tracking', value: 'Demo run → Larpo API' },
  { label: 'Map', value: Platform.OS === 'ios' ? 'Apple Maps' : 'OpenStreetMap' },
  { label: 'API', value: apiUrl.replace(/^https?:\/\//, '') },
];

export default function SettingsScreen() {
  const router = useRouter();
  const { runner, logout } = useAuth();
  const { scheme, setScheme } = useTheme();
  const ui = usePalette();
  const lastRunner = useRef(runner);
  if (runner) lastRunner.current = runner;
  const profile = runner ?? lastRunner.current;

  if (!profile) return <Redirect href="/" />;

  return (
    <View style={[styles.root, { backgroundColor: ui.bg }]}>
      <SafeAreaView style={styles.safe}>
        <Pressable onPress={() => router.back()} style={styles.back} accessibilityRole="button">
          <Text style={[styles.backText, { color: ui.text }]}>Back</Text>
        </Pressable>

        <Text style={styles.kicker}>APP</Text>
        <Text style={[styles.title, { color: ui.text }]}>Settings</Text>

        <View style={[styles.list, { backgroundColor: ui.surface, borderColor: ui.line }]}>
          <View style={[styles.row, { borderBottomColor: ui.line }]}>
            <Text style={[styles.rowLabel, { color: ui.text }]}>Appearance</Text>
            <View style={[styles.segment, { backgroundColor: ui.bg, borderColor: ui.line }]}>
              {(['light', 'dark'] as ColorSchemeName[]).map((option) => {
                const selected = scheme === option;
                return (
                  <Pressable
                    key={option}
                    onPress={() => setScheme(option)}
                    style={[
                      styles.segmentBtn,
                      selected && { backgroundColor: ui.text },
                    ]}
                    accessibilityRole="button"
                    accessibilityState={{ selected }}
                    accessibilityLabel={`${option} mode`}
                  >
                    <Text
                      style={[
                        styles.segmentText,
                        { color: selected ? ui.bg : ui.muted },
                      ]}
                    >
                      {option === 'light' ? 'Light' : 'Dark'}
                    </Text>
                  </Pressable>
                );
              })}
            </View>
          </View>
          {ROWS.map((row) => (
            <View key={row.label} style={[styles.row, { borderBottomColor: ui.line }]}>
              <Text style={[styles.rowLabel, { color: ui.text }]}>{row.label}</Text>
              <Text style={[styles.rowValue, { color: ui.muted }]}>{row.value}</Text>
            </View>
          ))}
        </View>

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
    color: '#8E1C32',
  },
  title: { ...fonts.display, fontSize: 40, marginTop: 2 },
  list: {
    marginTop: 28,
    borderRadius: 20,
    borderWidth: 1,
    overflow: 'hidden',
  },
  row: {
    minHeight: 56,
    paddingHorizontal: 16,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    gap: 12,
    borderBottomWidth: StyleSheet.hairlineWidth,
  },
  rowLabel: { ...fonts.bodySemi, fontSize: 16 },
  rowValue: { ...fonts.body, fontSize: 15 },
  segment: {
    flexDirection: 'row',
    borderRadius: 10,
    borderWidth: 1,
    padding: 3,
    gap: 2,
  },
  segmentBtn: {
    minHeight: 32,
    minWidth: 64,
    paddingHorizontal: 12,
    borderRadius: 8,
    alignItems: 'center',
    justifyContent: 'center',
  },
  segmentText: { ...fonts.bodySemi, fontSize: 13 },
  logout: {
    marginTop: 24,
    minHeight: 52,
    borderRadius: 14,
    backgroundColor: '#8E1C32',
    alignItems: 'center',
    justifyContent: 'center',
  },
  logoutText: { ...fonts.bodySemi, fontSize: 16, color: '#FFFFFF' },
});
