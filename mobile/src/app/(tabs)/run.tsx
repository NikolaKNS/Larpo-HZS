import { useRef, useState } from 'react';
import { StyleSheet, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { KmCelebration } from '@/components/KmCelebration';
import { StatsBar, TopHud } from '@/components/LiveHud';
import { RaceMap } from '@/components/RaceMap';
import { usePalette } from '@/context/ThemeContext';
import { useRace } from '@/context/RaceContext';

export default function RunScreen() {
  const insets = useSafeAreaInsets();
  const { position, liveTraveled, liveRoute } = useRace();
  const ui = usePalette();
  const [follow, setFollow] = useState(true);
  const mapRef = useRef(null);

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
        <View style={{ paddingBottom: insets.bottom }} pointerEvents="box-none">
          <StatsBar onRecenter={() => setFollow(true)} />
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
});
