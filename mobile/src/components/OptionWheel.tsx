import { useState } from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';

import { fonts } from '@/constants/theme';

export type OptionWheelSide = 'left' | 'right';

export interface OptionWheelProps {
  items?: string[];
  defaultSelected?: number;
  onChange?: (index: number, item: string) => void;
  onPick?: (index: number, item: string) => void;
  textColor?: string;
  activeColor?: string;
  side?: OptionWheelSide;
  fontSize?: number;
  spacing?: number;
  curve?: number;
  tilt?: number;
  blur?: number;
  fade?: number;
  minOpacity?: number;
  smoothing?: number;
  inset?: number;
  radius?: number;
  startAngle?: number;
  sweep?: number;
  loop?: boolean;
  draggable?: boolean;
  soundUrl?: string;
  soundVolume?: number;
  className?: string;
}

const DEFAULT_ITEMS = ['Account', 'Settings', 'Log out'];
const ITEM_H = 44;

function orbitAngle(index: number, count: number, startAngle: number, sweep: number) {
  if (count <= 1) return startAngle + sweep / 2;
  return startAngle + (index / (count - 1)) * sweep;
}

export default function OptionWheel({
  items = DEFAULT_ITEMS,
  defaultSelected = 0,
  onPick,
  activeColor = '#FFFFFF',
  textColor = 'rgba(247,248,251,0.92)',
  inset = 50,
  radius,
  startAngle = 0,
  sweep = 90,
}: OptionWheelProps) {
  const [box, setBox] = useState({ w: 0, h: 0 });
  const orbit = radius ?? inset;

  return (
    <View
      style={styles.wheel}
      onLayout={(event) => {
        const { width, height } = event.nativeEvent.layout;
        setBox({ w: width, h: height });
      }}
      pointerEvents="box-none"
    >
      {items.map((item, index) => {
        const angle = orbitAngle(index, items.length, startAngle, sweep);
        return (
          <Pressable
            key={`${item}-${index}`}
            onPress={() => onPick?.(index, item)}
            style={[
              styles.item,
              {
                left: box.w / 2,
                top: box.h / 2 - ITEM_H / 2,
                transformOrigin: 'left center',
                transform: [{ rotate: `${angle}deg` }, { translateX: orbit }],
              },
            ]}
            accessibilityRole="button"
            accessibilityState={{ selected: index === defaultSelected }}
          >
            <Text style={[styles.label, { color: index === defaultSelected ? activeColor : textColor }]}>
              {item}
            </Text>
          </Pressable>
        );
      })}
    </View>
  );
}

const styles = StyleSheet.create({
  wheel: {
    flex: 1,
    overflow: 'visible',
  },
  item: {
    position: 'absolute',
    height: ITEM_H,
    paddingHorizontal: 10,
    justifyContent: 'center',
  },
  label: {
    ...fonts.bodySemi,
    fontSize: 18,
    color: '#F7F8FB',
    textAlign: 'left',
  },
});
