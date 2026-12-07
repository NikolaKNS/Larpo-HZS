import type { CSSProperties } from 'react';
import { StyleSheet, Text, View } from 'react-native';

import { fonts } from '@/constants/theme';

export type TextLoopShape = 'wave' | 'circle' | 'infinity' | 'arch' | 'line';
export type TextLoopDirection = 'forward' | 'reverse';

export interface TextLoopProps {
  text?: string;
  shape?: TextLoopShape;
  path?: string;
  speed?: number;
  direction?: TextLoopDirection;
  separator?: string;
  curviness?: number;
  tilt?: number;
  fontSize?: number;
  fontWeight?: number | string;
  letterSpacing?: number;
  uppercase?: boolean;
  color?: string;
  ribbon?: boolean;
  ribbonColor?: string;
  ribbonWidth?: number;
  edgeFade?: number;
  pauseOnHover?: boolean;
  cross?: boolean;
  crossColor?: string;
  crossAngle?: number;
  draggable?: boolean;
  scrollBoost?: number;
  outline?: boolean;
  outlineWidth?: number;
  className?: string;
  style?: CSSProperties;
}

export default function TextLoop({
  text = 'React ✦ Bits',
  uppercase = true,
  color = '#F7F8FB',
  ribbonColor = '#8E1C32',
  fontSize = 28,
}: TextLoopProps) {
  const label = uppercase ? String(text).toUpperCase() : String(text);

  return (
    <View style={[styles.ribbon, { backgroundColor: ribbonColor }]}>
      <Text style={[styles.label, { color, fontSize }]} numberOfLines={1}>
        {label}
      </Text>
    </View>
  );
}

const styles = StyleSheet.create({
  ribbon: {
    minHeight: 56,
    paddingHorizontal: 18,
    justifyContent: 'center',
    alignItems: 'center',
    borderRadius: 28,
    alignSelf: 'stretch',
  },
  label: {
    ...fonts.display,
    letterSpacing: 1.4,
    textAlign: 'center',
  },
});
