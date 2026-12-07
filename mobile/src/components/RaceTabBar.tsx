import { MaterialCommunityIcons } from '@expo/vector-icons';
import type { ComponentProps } from 'react';
import { Platform, Pressable, StyleSheet, Text, View, useWindowDimensions } from 'react-native';

import { colors, fonts } from '@/constants/theme';

const ICONS: Record<string, ComponentProps<typeof MaterialCommunityIcons>['name']> = {
  run: 'run',
  leaderboard: 'podium',
  route: 'map-marker',
};

type TabBarProps = {
  state: {
    index: number;
    routes: { key: string; name: string }[];
  };
  descriptors: Record<string, { options: { title?: string } }>;
  navigateToTab: (routeKey: string) => void;
  insets: { bottom: number; left: number; right: number };
};

export function RaceTabBar({ state, descriptors, navigateToTab, insets }: TabBarProps) {
  const { width, height } = useWindowDimensions();
  const landscape = width > height;
  return (
    <View
      style={[
        styles.bar,
        landscape && styles.barLandscape,
        {
          paddingBottom: Math.max(insets.bottom, landscape ? 6 : Platform.OS === 'web' ? 12 : 10),
          paddingLeft: Math.max(insets.left, 12),
          paddingRight: Math.max(insets.right, 12),
        },
      ]}
    >
      {state.routes.map((route, index) => {
        const { options } = descriptors[route.key];
        const label = options.title ?? route.name;
        const focused = state.index === index;
        const icon = ICONS[route.name] ?? 'circle-outline';

        return (
          <Pressable
            key={route.key}
            accessibilityRole="button"
            accessibilityState={{ selected: focused }}
            accessibilityLabel={label}
            onPress={() => navigateToTab(route.key)}
            style={[styles.item, landscape && styles.itemLandscape, focused && styles.itemActive]}
          >
            <MaterialCommunityIcons
              name={icon}
              size={22}
              color={focused ? colors.white : 'rgba(255,255,255,0.55)'}
            />
            <Text style={[styles.label, focused && styles.labelActive]}>{label}</Text>
          </Pressable>
        );
      })}
    </View>
  );
}

const styles = StyleSheet.create({
  bar: {
    flexDirection: 'row',
    backgroundColor: colors.navyTab,
    paddingTop: 10,
    gap: 8,
  },
  barLandscape: { paddingTop: 6 },
  item: {
    flex: 1,
    minHeight: 48,
    borderRadius: 12,
    alignItems: 'center',
    justifyContent: 'center',
    gap: 2,
    paddingVertical: 8,
  },
  itemLandscape: { flexDirection: 'row', minHeight: 44, gap: 6 },
  itemActive: {
    backgroundColor: colors.navyMuted,
  },
  label: {
    ...fonts.bodyMedium,
    fontSize: 13,
    color: 'rgba(255,255,255,0.55)',
  },
  labelActive: {
    color: colors.white,
  },
});
