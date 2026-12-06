import { Redirect, useRouter } from 'expo-router';
import { useRef, useState } from 'react';
import { Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import { BibAvatar } from '@/components/BibAvatar';
import { AVATAR_COLORS, AVATAR_FONTS, DEFAULT_AVATAR, type AvatarStyle } from '@/constants/avatar';
import { colors, fonts } from '@/constants/theme';
import { useAuth } from '@/context/AuthContext';

export default function AvatarScreen() {
  const { draft, runner, saveAvatar } = useAuth();
  const router = useRouter();
  const [style, setStyle] = useState<AvatarStyle>(DEFAULT_AVATAR);

  const lastDraft = useRef(draft);
  if (draft) lastDraft.current = draft;
  const profile = draft ?? (runner ? lastDraft.current : null);

  if (!profile) return <Redirect href="/" />;

  const finish = async () => {
    await saveAvatar(style);
    router.replace('/(tabs)/run');
  };

  return (
    <View style={styles.root}>
      <SafeAreaView style={styles.safe}>
        <ScrollView contentContainerStyle={styles.content}>
          <Text style={styles.kicker}>BIB {profile.bib}</Text>
          <Text style={styles.title}>Make your pfp</Text>
          <Text style={styles.lede}>
            Pick a number font and a background. This is how other runners will see you on the course.
          </Text>

          <View style={styles.preview}>
            <BibAvatar bib={profile.bib} avatar={style} size={168} />
            <Text style={styles.previewName}>{profile.name}</Text>
            <Text style={styles.previewMeta}>{profile.distance} · Belgrade Marathon</Text>
          </View>

          <Text style={styles.label}>Number font</Text>
          <View style={styles.fontRow}>
            {AVATAR_FONTS.map((font) => {
              const active = style.fontId === font.id;
              return (
                <Pressable
                  key={font.id}
                  onPress={() => setStyle((current) => ({ ...current, fontId: font.id }))}
                  style={[styles.fontChip, active && styles.fontChipActive]}
                  accessibilityRole="button"
                  accessibilityState={{ selected: active }}
                  accessibilityLabel={font.label}
                >
                  <Text
                    style={[
                      styles.fontSample,
                      { fontFamily: font.family, color: active ? colors.white : colors.navy },
                    ]}
                  >
                    {profile.bib}
                  </Text>
                  <Text style={[styles.fontLabel, active && styles.fontLabelActive]}>{font.label}</Text>
                </Pressable>
              );
            })}
          </View>

          <Text style={styles.label}>Background</Text>
          <View style={styles.colorRow}>
            {AVATAR_COLORS.map((swatch) => {
              const active = style.background === swatch.background;
              return (
                <Pressable
                  key={swatch.id}
                  onPress={() =>
                    setStyle((current) => ({
                      ...current,
                      background: swatch.background,
                      textColor: swatch.textColor,
                    }))
                  }
                  style={[
                    styles.swatch,
                    { backgroundColor: swatch.background },
                    swatch.background === '#FFFFFF' && styles.swatchLight,
                    active && styles.swatchActive,
                  ]}
                  accessibilityRole="button"
                  accessibilityState={{ selected: active }}
                  accessibilityLabel={`${swatch.id} background`}
                />
              );
            })}
          </View>

          <Pressable onPress={finish} style={styles.cta} accessibilityRole="button">
            <Text style={styles.ctaText}>Save and enter race</Text>
          </Pressable>
        </ScrollView>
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
  content: {
    paddingHorizontal: 22,
    paddingTop: 18,
    paddingBottom: 36,
  },
  kicker: {
    ...fonts.bodySemi,
    fontSize: 12,
    letterSpacing: 1.6,
    color: colors.burgundy,
  },
  title: {
    ...fonts.display,
    fontSize: 40,
    color: colors.navy,
    marginTop: 4,
  },
  lede: {
    ...fonts.body,
    fontSize: 15,
    lineHeight: 22,
    color: colors.muted,
    marginTop: 6,
    marginBottom: 8,
  },
  preview: {
    alignItems: 'center',
    paddingVertical: 28,
    gap: 10,
  },
  previewName: {
    ...fonts.bodySemi,
    fontSize: 18,
    color: colors.navy,
    marginTop: 8,
  },
  previewMeta: {
    ...fonts.body,
    fontSize: 13,
    color: colors.muted,
  },
  label: {
    ...fonts.bodyMedium,
    fontSize: 12,
    color: colors.muted,
    letterSpacing: 1.1,
    textTransform: 'uppercase',
    marginBottom: 10,
    marginTop: 8,
  },
  fontRow: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: 8,
    marginBottom: 8,
  },
  fontChip: {
    minWidth: 96,
    minHeight: 72,
    paddingHorizontal: 10,
    paddingVertical: 10,
    borderRadius: 14,
    backgroundColor: colors.white,
    borderWidth: 1,
    borderColor: colors.line,
    alignItems: 'center',
    justifyContent: 'center',
    gap: 4,
  },
  fontChipActive: {
    backgroundColor: colors.navy,
    borderColor: colors.navy,
  },
  fontSample: {
    fontSize: 22,
  },
  fontLabel: {
    ...fonts.body,
    fontSize: 11,
    color: colors.muted,
  },
  fontLabelActive: {
    color: 'rgba(255,255,255,0.8)',
  },
  colorRow: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: 12,
    marginBottom: 12,
  },
  swatch: {
    width: 44,
    height: 44,
    borderRadius: 22,
  },
  swatchLight: {
    borderWidth: 1,
    borderColor: colors.line,
  },
  swatchActive: {
    borderWidth: 3,
    borderColor: colors.navy,
  },
  cta: {
    marginTop: 20,
    minHeight: 52,
    borderRadius: 14,
    backgroundColor: colors.burgundy,
    alignItems: 'center',
    justifyContent: 'center',
  },
  ctaText: {
    ...fonts.bodySemi,
    fontSize: 16,
    color: colors.white,
  },
});
