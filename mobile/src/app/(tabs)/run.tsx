import { useRef, useState } from 'react';
import { Pressable, StyleSheet, Switch, Text, View, useWindowDimensions } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { KmCelebration } from '@/components/KmCelebration';
import { StatsBar, TopHud } from '@/components/LiveHud';
import { RaceMap } from '@/components/RaceMap';
import { colors, fonts } from '@/constants/theme';
import { categoryForDistance, useAuth } from '@/context/AuthContext';
import { usePalette } from '@/context/ThemeContext';
import { useRace } from '@/context/RaceContext';
import { useRun } from '@/state/run';

function RunControls({ width }: { width?: number }) {
  const { runner, localDemo } = useAuth();
  const { phase, spectatorSharing, error, start, stop, shareSpectatorLocation } = useRun();
  const ui = usePalette();
  const [busy, setBusy] = useState(false);

  if (!runner || localDemo) return null;

  const active = phase !== 'idle';
  const act = async (action: () => Promise<unknown>) => {
    setBusy(true);
    try {
      await action();
    } finally {
      setBusy(false);
    }
  };

  return (
    <View style={[
      styles.controls,
      width === undefined ? undefined : { width, marginHorizontal: 0, marginBottom: 0 },
      { backgroundColor: ui.surface, borderColor: ui.line },
    ]}>
      {active ? (
        <View style={styles.sharing}>
          <View style={styles.sharingCopy}>
            <Text style={[styles.sharingLabel, { color: ui.text }]}>Share live location</Text>
            <Text style={[styles.sharingHint, { color: ui.muted }]}>
              Anyone with your name and bib can follow this run.
            </Text>
          </View>
          <Switch
            value={spectatorSharing}
            onValueChange={(enabled) => void act(() => shareSpectatorLocation(enabled))}
            disabled={busy || phase !== 'running'}
            trackColor={{ false: ui.line, true: colors.burgundy }}
            accessibilityLabel="Share live location"
            accessibilityHint="Anyone with your name and bib can follow this run."
          />
        </View>
      ) : null}
      {error ? <Text accessibilityLiveRegion="polite" style={[styles.sharingHint, { color: ui.text }]}>{error}</Text> : null}
      <Pressable
        accessibilityRole="button"
        disabled={busy}
        onPress={() => void act(active ? stop : () => start(categoryForDistance(runner.distance), false))}
        style={[styles.runAction, busy && styles.runActionBusy]}
      >
        <Text style={styles.runActionText}>{busy ? 'Updating…' : active ? 'Stop run' : 'Start GPS run'}</Text>
      </Pressable>
    </View>
  );
}

export default function RunScreen() {
  const insets = useSafeAreaInsets();
  const { width, height } = useWindowDimensions();
  const { position, liveTraveled, liveRoute } = useRace();
  const ui = usePalette();
  const [follow, setFollow] = useState(true);
  const mapRef = useRef(null);
  const compact = width > height;
  const controlWidth = compact ? Math.min(320, (width - insets.left - insets.right - 32) * 0.52) : undefined;

  return (
    <View style={[styles.root, { backgroundColor: ui.bg }]}>
      <RaceMap
        position={position}
        traveled={liveTraveled}
        route={liveRoute}
        follow={follow}
        onUserMove={() => setFollow(false)}
        mapRef={mapRef}
      />

      <View style={styles.overlay} pointerEvents="box-none">
        <TopHud />
        <View style={styles.spacer} pointerEvents="none" />
        <KmCelebration />
        <View
          style={compact
            ? [styles.landscapeControls, { paddingLeft: insets.left + 16, paddingRight: insets.right + 16 }]
            : { paddingBottom: insets.bottom }}
          pointerEvents="box-none"
        >
          <RunControls width={controlWidth} />
          <StatsBar compact={compact} onRecenter={() => setFollow(true)} />
        </View>
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  root: {
    flex: 1,
  },
  overlay: {
    ...StyleSheet.absoluteFill,
  },
  spacer: {
    flex: 1,
  },
  landscapeControls: {
    flexDirection: 'row-reverse',
    alignItems: 'flex-end',
    justifyContent: 'space-between',
    gap: 10,
    paddingBottom: 8,
  },
  controls: {
    marginHorizontal: 16,
    marginBottom: 8,
    padding: 12,
    borderWidth: 1,
    borderRadius: 16,
    gap: 8,
  },
  sharing: { flexDirection: 'row', alignItems: 'center', gap: 12 },
  sharingCopy: { flex: 1 },
  sharingLabel: { ...fonts.bodySemi, fontSize: 15 },
  sharingHint: { ...fonts.body, fontSize: 13, lineHeight: 18 },
  runAction: {
    minHeight: 44,
    backgroundColor: colors.burgundy,
    borderRadius: 10,
    alignItems: 'center',
    justifyContent: 'center',
  },
  runActionBusy: { opacity: 0.65 },
  runActionText: { ...fonts.bodySemi, fontSize: 15, color: colors.white },
});
