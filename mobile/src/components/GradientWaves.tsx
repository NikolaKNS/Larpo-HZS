import { LinearGradient } from 'expo-linear-gradient';
import type { CSSProperties } from 'react';
import { StyleSheet, View } from 'react-native';

export interface GradientWavesProps {
  horizonColor?: string;
  waveColor?: string;
  crestColor?: string;
  backgroundColor?: string;
  lightMode?: boolean;
  speed?: number;
  amplitude?: number;
  waveScale?: number;
  waveRatio?: number;
  swell?: number;
  turbulence?: number;
  tilt?: number;
  zoom?: number;
  height?: number;
  fogDepth?: number;
  relief?: number;
  lightAngle?: number;
  sheen?: number;
  brightness?: number;
  opacity?: number;
  grain?: number;
  quality?: 'low' | 'medium' | 'high';
  intro?: boolean;
  mouseInteraction?: boolean;
  parallaxStrength?: number;
  mouseStrength?: number;
  swellOnClick?: boolean;
  paused?: boolean;
  dpr?: number;
  className?: string;
  style?: CSSProperties;
}

export default function GradientWaves({
  horizonColor = '#8E1C32',
  waveColor = '#C6363C',
  crestColor = '#FFFFFF',
}: GradientWavesProps) {
  return (
    <View style={styles.fill} pointerEvents="none">
      <LinearGradient colors={[crestColor, waveColor, horizonColor]} style={styles.gradient} />
    </View>
  );
}

const styles = StyleSheet.create({
  fill: {
    flex: 1,
  },
  gradient: {
    ...StyleSheet.absoluteFill,
  },
});
