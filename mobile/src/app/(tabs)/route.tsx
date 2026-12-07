import { StyleSheet, Text, View, useWindowDimensions } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { RouteMap } from '@/components/RouteMap';
import { colors, fonts } from '@/constants/theme';
import { usePalette } from '@/context/ThemeContext';
import { useRace } from '@/context/RaceContext';

export default function RouteScreen() {
  const insets = useSafeAreaInsets();
  const { width, height } = useWindowDimensions();
  const ui = usePalette();
  const { fullPosition, fullTraveled, fullRoute, remainingKm, totalKm, distanceKm } = useRace();
  const landscape = width > height;

  return (
    <View style={[styles.root, { backgroundColor: ui.bg }]}>
      <RouteMap position={fullPosition} traveled={fullTraveled} route={fullRoute} />
      <View
        style={[
          styles.card,
          { top: insets.top + 12, left: insets.left + 16, backgroundColor: ui.surface },
          landscape ? styles.cardLandscape : { right: insets.right + 16 },
        ]}
      >
        <Text style={styles.kicker}>OFFICIAL COURSE</Text>
        <Text style={[styles.title, { color: ui.text }]}>Belgrade Marathon</Text>
        <Text style={[styles.body, { color: ui.muted }]}>
          Start at Bulevar kralja Aleksandra / Resavska. Finish in front of Hotel Moskva on Terazije.
        </Text>
        <View style={styles.meta}>
          <View style={styles.metaRow}>
            <Text style={[styles.metaValue, { color: ui.text }]}>{distanceKm.toFixed(1)}</Text>
            <Text style={[styles.metaLabel, { color: ui.muted }]}> / {totalKm.toFixed(1)} km</Text>
          </View>
          <Text style={styles.remaining}>{remainingKm.toFixed(1)} km to go</Text>
        </View>
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  root: {
    flex: 1,
  },
  card: {
    position: 'absolute',
    borderRadius: 18,
    padding: 16,
    shadowColor: colors.navy,
    shadowOpacity: 0.1,
    shadowRadius: 12,
    shadowOffset: { width: 0, height: 4 },
    elevation: 4,
  },
  cardLandscape: { width: '44%', maxWidth: 330, padding: 12 },
  kicker: {
    ...fonts.bodyMedium,
    fontSize: 11,
    letterSpacing: 1.5,
    color: colors.burgundy,
  },
  title: {
    ...fonts.display,
    fontSize: 28,
    marginTop: 2,
  },
  body: {
    ...fonts.body,
    fontSize: 14,
    lineHeight: 20,
    marginTop: 6,
  },
  meta: {
    marginTop: 12,
    gap: 2,
  },
  metaRow: {
    flexDirection: 'row',
    alignItems: 'baseline',
    gap: 4,
  },
  metaValue: {
    ...fonts.display,
    fontSize: 28,
  },
  metaLabel: {
    ...fonts.body,
    fontSize: 14,
  },
  remaining: {
    ...fonts.bodySemi,
    fontSize: 13,
    color: colors.burgundy,
  },
});
