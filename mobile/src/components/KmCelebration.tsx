import { useEffect, useRef, useState } from 'react';
import { StyleSheet, View } from 'react-native';

import TextLoop from '@/components/TextLoop';
import { colors } from '@/constants/theme';
import { useRace } from '@/context/RaceContext';

const HOLD_MS = 5200;
const MARKS = [1, 3, 5, 10, 15, 20, 21.1, 25, 30, 35, 40, 42.2];

function marksForRace(totalKm: number) {
  const next = MARKS.filter((km) => km < totalKm - 0.05);
  next.push(Number(totalKm.toFixed(1)));
  return next;
}

function phrasesFor(km: number, totalKm: number) {
  const finish = km >= totalKm - 0.2;
  if (finish) {
    if (totalKm <= 10.5) return ['FINISH', '10K', 'BGD MARATHON'];
    if (totalKm <= 22) return ['FINISH', 'HALF MARATHON', 'BGD MARATHON'];
    return ['FINISH', '42.2 KM', 'BGD MARATHON'];
  }

  if (Math.abs(km - 21.1) < 0.15) return ['HALFWAY', '21.1 KM', 'BGD MARATHON'];

  const copy: Record<string, string[]> = {
    '1': ['1 KM', 'OFF THE LINE', 'BGD MARATHON'],
    '3': ['3 KM', 'SETTLE IN', 'BGD MARATHON'],
    '5': ['5 KM DONE', 'KEEP GOING', 'BGD MARATHON'],
    '10': ['10K', '10 KILOMETERS', 'KEEP GOING'],
    '15': ['15 KM', 'FIND YOUR RHYTHM', 'BGD MARATHON'],
    '20': ['20 KM', 'KEEP GOING', 'BGD MARATHON'],
    '25': ['25 KM', 'STAY STRONG', 'BGD MARATHON'],
    '30': ['30K', 'TEN TO GO', 'KEEP GOING'],
    '35': ['35 KM', 'STAY WITH IT', 'BGD MARATHON'],
    '40': ['40 KM', 'ALMOST THERE', 'BGD MARATHON'],
  };

  return copy[String(km)] ?? [`${km} KM`, 'KEEP GOING', 'BGD MARATHON'];
}

export function KmCelebration() {
  const { distanceKm, totalKm } = useRace();
  const lastAnnouncedKm = useRef<number | null>(null);
  const [phrases, setPhrases] = useState<string[] | null>(null);
  const [loopKey, setLoopKey] = useState(0);

  useEffect(() => {
    if (lastAnnouncedKm.current === null) {
      lastAnnouncedKm.current = distanceKm;
      return;
    }

    if (distanceKm + 0.01 < lastAnnouncedKm.current) {
      lastAnnouncedKm.current = distanceKm;
      return;
    }

    const crossed = marksForRace(totalKm).find(
      (mark) => lastAnnouncedKm.current != null && lastAnnouncedKm.current < mark && distanceKm >= mark,
    );
    if (crossed == null) return;

    lastAnnouncedKm.current = crossed;
    setPhrases(phrasesFor(crossed, totalKm));
    setLoopKey((value) => value + 1);
  }, [distanceKm, totalKm]);

  useEffect(() => {
    if (!phrases) return undefined;
    const timer = setTimeout(() => setPhrases(null), HOLD_MS);
    return () => clearTimeout(timer);
  }, [phrases, loopKey]);

  if (!phrases) return null;

  return (
    <View style={styles.wrap} pointerEvents="none" accessibilityLiveRegion="polite">
      <TextLoop
        key={loopKey}
        text={phrases.join(' ● ')}
        separator="●"
        shape="wave"
        speed={88}
        curviness={42}
        fontSize={38}
        fontWeight={700}
        letterSpacing={2.2}
        uppercase
        color={colors.cream}
        ribbon
        ribbonColor={colors.burgundy}
        ribbonWidth={64}
        edgeFade={0.22}
        pauseOnHover={false}
        className="text-loop--hud"
      />
    </View>
  );
}

const styles = StyleSheet.create({
  wrap: {
    position: 'absolute',
    left: -28,
    right: -28,
    top: '30%',
    zIndex: 8,
  },
});
