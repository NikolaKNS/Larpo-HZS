import { MaterialCommunityIcons } from '@expo/vector-icons';
import { useRouter } from 'expo-router';
import { useEffect, useState } from 'react';
import { Animated, Platform, Pressable, StyleSheet, Text, View, useWindowDimensions, type ViewStyle } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { BibAvatar } from '@/components/BibAvatar';
import GlassSurface from '@/components/GlassSurface';
import OptionWheel from '@/components/OptionWheel';
import { formatClock, formatPace } from '@/constants/course';
import { colors, fonts } from '@/constants/theme';
import { useAuth } from '@/context/AuthContext';
import { useRace } from '@/context/RaceContext';

const MENU_ITEMS = ['Account', 'Settings', 'Log out'];
const BIB_SIZE = 44;
const BIB_LEFT = 16;
const WHEEL_SIZE = 260;

const webScrim = Platform.OS === 'web'
  ? ({
      backdropFilter: 'blur(8px)',
      WebkitBackdropFilter: 'blur(8px)',
    } as unknown as ViewStyle)
  : null;

export function TopHud() {
  const router = useRouter();
  const insets = useSafeAreaInsets();
  const { width, height } = useWindowDimensions();
  const { runner, logout } = useAuth();
  const { elapsedSec } = useRace();
  const [pulse] = useState(() => new Animated.Value(1));
  const [menuOpen, setMenuOpen] = useState(false);

  useEffect(() => {
    const loop = Animated.loop(
      Animated.sequence([
        Animated.timing(pulse, { toValue: 0.25, duration: 700, useNativeDriver: true }),
        Animated.timing(pulse, { toValue: 1, duration: 700, useNativeDriver: true }),
      ]),
    );
    loop.start();
    return () => loop.stop();
  }, [pulse]);

  const bibTop = insets.top + 8;
  const bibLeft = insets.left + BIB_LEFT;
  const bibCenterX = bibLeft + BIB_SIZE / 2;
  const bibCenterY = bibTop + BIB_SIZE / 2;

  const closeMenu = () => setMenuOpen(false);
  const toggleMenu = () => setMenuOpen((open) => !open);

  const pickItem = (item: string) => {
    closeMenu();
    if (item === 'Account') {
      router.push('/account');
      return;
    }
    if (item === 'Settings') {
      router.push('/settings');
      return;
    }
    if (item === 'Log out') {
      logout();
      router.replace('/');
    }
  };

  return (
    <View style={styles.hudRoot} pointerEvents="box-none">
      <View
        style={[
          styles.topRow,
          { paddingTop: bibTop, paddingLeft: bibLeft, paddingRight: insets.right + BIB_LEFT },
          width > height && styles.topRowLandscape,
        ]}
        pointerEvents="box-none"
      >
        <View style={styles.bibSlot} pointerEvents="none" />

        <View style={styles.timerWrap}>
          <GlassSurface
            width="100%"
            height={44}
            borderRadius={22}
            distortionScale={-180}
            displace={0.5}
            blur={18}
            backgroundOpacity={0.52}
            className="glass-surface--hud"
          >
            <Animated.View style={[styles.liveDot, { opacity: pulse }]} />
            <Text style={styles.timerText}>{formatClock(elapsedSec)}</Text>
          </GlassSurface>
        </View>

        <View style={styles.badge}>
          <Text style={styles.badgeText}>{runner?.distance ?? '42K'}</Text>
        </View>
      </View>

      {menuOpen ? (
        <Pressable
          style={[styles.menuScrim, webScrim]}
          onPress={closeMenu}
          accessibilityLabel="Close menu"
        />
      ) : null}

      {menuOpen ? (
        <View
          style={[
            styles.wheelWrap,
            {
              width: WHEEL_SIZE,
              height: WHEEL_SIZE,
              left: bibCenterX - WHEEL_SIZE / 2,
              top: bibCenterY - WHEEL_SIZE / 2,
            },
          ]}
          pointerEvents="box-none"
        >
          <OptionWheel
            items={MENU_ITEMS}
            defaultSelected={0}
            fontSize={1.15}
            radius={50}
            startAngle={0}
            sweep={90}
            className="option-wheel--hud"
            textColor="rgba(247,248,251,0.92)"
            activeColor={colors.cream}
            onPick={(_index, item) => pickItem(item)}
          />
        </View>
      ) : null}

      <Pressable
        onPress={toggleMenu}
        accessibilityRole="button"
        accessibilityLabel={`Bib ${runner?.bib ?? '69'}, open menu`}
        style={[styles.bibHit, { top: bibTop, left: bibLeft }]}
      >
        <BibAvatar bib={runner?.bib ?? '69'} avatar={runner?.avatar} size={BIB_SIZE} />
      </Pressable>
    </View>
  );
}

function HudStat({
  label,
  value,
  unit,
  accessibilityLabel,
  compact,
}: {
  label: string;
  value: string;
  unit: string;
  accessibilityLabel: string;
  compact: boolean;
}) {
  return (
    <View style={styles.statCol} accessible accessibilityLabel={accessibilityLabel}>
      <Text style={styles.statLabel}>{label}</Text>
      <Text style={[styles.statValue, compact && styles.statValueCompact]}>{value}</Text>
      <Text style={styles.statUnit}>{unit}</Text>
    </View>
  );
}

export function StatsBar({ onRecenter, compact = false }: { onRecenter: () => void; compact?: boolean }) {
  const { paceSec, distanceKm } = useRace();
  const pace = formatPace(paceSec);
  const distance = distanceKm.toFixed(1);

  return (
    <View style={[styles.bottomWrap, compact && styles.bottomWrapCompact]} pointerEvents="box-none">
      <Pressable
        onPress={onRecenter}
        style={[styles.recenter, compact && styles.recenterCompact]}
        accessibilityLabel="Recenter map"
      >
        <MaterialCommunityIcons name="target" size={22} color={colors.navy} />
      </Pressable>

      <View style={[styles.statsRow, compact && styles.statsRowCompact]} pointerEvents="none">
        <HudStat
          label="PACE"
          value={pace}
          unit="/km"
          accessibilityLabel={`Pace ${pace} per kilometer`}
          compact={compact}
        />
        <HudStat
          label="DISTANCE"
          value={distance}
          unit="km"
          accessibilityLabel={`Distance ${distance} kilometers`}
          compact={compact}
        />
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  hudRoot: {
    ...StyleSheet.absoluteFill,
    zIndex: 20,
  },
  topRow: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    gap: 10,
    zIndex: 1,
  },
  topRowLandscape: { maxWidth: 420 },
  bibSlot: {
    width: BIB_SIZE,
    height: BIB_SIZE,
  },
  bibHit: {
    position: 'absolute',
    zIndex: 6,
  },
  timerWrap: {
    flex: 1,
    height: 44,
    minWidth: 0,
  },
  liveDot: {
    width: 8,
    height: 8,
    borderRadius: 4,
    backgroundColor: colors.live,
  },
  timerText: {
    ...fonts.timer,
    fontSize: 26,
    color: colors.white,
    letterSpacing: 0.8,
    fontVariant: ['tabular-nums'],
  },
  badge: {
    minHeight: 28,
    minWidth: 44,
    paddingHorizontal: 10,
    borderRadius: 14,
    backgroundColor: colors.burgundy,
    alignItems: 'center',
    justifyContent: 'center',
  },
  badgeText: {
    ...fonts.bodySemi,
    fontSize: 12,
    color: colors.white,
    letterSpacing: 0.6,
  },
  bottomWrap: {
    paddingHorizontal: 16,
    paddingBottom: 8,
  },
  bottomWrapCompact: { flexDirection: 'row-reverse', alignItems: 'flex-end', gap: 12, paddingHorizontal: 0 },
  recenter: {
    alignSelf: 'flex-end',
    width: 44,
    height: 44,
    borderRadius: 12,
    backgroundColor: colors.white,
    borderWidth: 1,
    borderColor: colors.line,
    alignItems: 'center',
    justifyContent: 'center',
    marginBottom: 12,
    shadowColor: colors.navy,
    shadowOpacity: 0.08,
    shadowRadius: 8,
    shadowOffset: { width: 0, height: 2 },
    elevation: 2,
  },
  recenterCompact: { marginBottom: 0 },
  statsRow: {
    flexDirection: 'row',
    alignItems: 'flex-start',
    justifyContent: 'space-between',
  },
  statsRowCompact: { gap: 14 },
  statCol: {
    alignItems: 'center',
    gap: 2,
  },
  statLabel: {
    ...fonts.timer,
    fontSize: 12,
    lineHeight: 16,
    color: colors.white,
    letterSpacing: 1.8,
    textAlign: 'center',
    textTransform: 'uppercase',
    textShadowColor: 'rgba(0,0,0,0.45)',
    textShadowOffset: { width: 0, height: 1 },
    textShadowRadius: 4,
  },
  statValue: {
    ...fonts.timer,
    fontSize: 42,
    lineHeight: 46,
    color: colors.white,
    letterSpacing: 0.6,
    textAlign: 'center',
    fontVariant: ['tabular-nums'],
    textShadowColor: 'rgba(0,0,0,0.45)',
    textShadowOffset: { width: 0, height: 1 },
    textShadowRadius: 6,
  },
  statValueCompact: { fontSize: 30, lineHeight: 34 },
  statUnit: {
    ...fonts.timer,
    fontSize: 13,
    lineHeight: 16,
    color: colors.white,
    letterSpacing: 0.8,
    textAlign: 'center',
    textShadowColor: 'rgba(0,0,0,0.45)',
    textShadowOffset: { width: 0, height: 1 },
    textShadowRadius: 4,
  },
  menuScrim: {
    ...StyleSheet.absoluteFill,
    backgroundColor: 'rgba(21, 35, 59, 0.34)',
    zIndex: 2,
  },
  wheelWrap: {
    position: 'absolute',
    zIndex: 4,
    overflow: 'visible',
  },
});
