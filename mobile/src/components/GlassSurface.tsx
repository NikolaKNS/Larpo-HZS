import type { CSSProperties, ReactNode, RefObject } from 'react';
import { StyleSheet, View, type ViewStyle } from 'react-native';

export type GlassSurfaceChannel = 'R' | 'G' | 'B';
export type GlassSurfaceRenderer = 'auto' | 'svg' | 'webgl';
export type GlassSurfaceBackdrop = HTMLImageElement | HTMLVideoElement | HTMLCanvasElement;

export interface GlassSurfaceProps {
  children?: ReactNode;
  width?: number | string;
  height?: number | string;
  borderRadius?: number;
  borderWidth?: number;
  brightness?: number;
  opacity?: number;
  blur?: number;
  displace?: number;
  backgroundOpacity?: number;
  saturation?: number;
  distortionScale?: number;
  redOffset?: number;
  greenOffset?: number;
  blueOffset?: number;
  xChannel?: GlassSurfaceChannel;
  yChannel?: GlassSurfaceChannel;
  mixBlendMode?: CSSProperties['mixBlendMode'];
  refraction?: boolean;
  renderer?: GlassSurfaceRenderer;
  backdrop?: RefObject<GlassSurfaceBackdrop | null> | GlassSurfaceBackdrop | null;
  shape?: string;
  className?: string;
  style?: CSSProperties;
}

export default function GlassSurface({
  children,
  width = 200,
  height = 80,
  borderRadius = 20,
  backgroundOpacity = 0,
  className,
  style,
}: GlassSurfaceProps) {
  const isHud = className?.includes('glass-surface--hud');
  return (
    <View
      style={[
        styles.wrap,
        isHud ? styles.hud : null,
        {
          width,
          height,
          borderRadius,
          backgroundColor: isHud
            ? `rgba(12, 22, 40, ${0.56 + backgroundOpacity * 0.22})`
            : `rgba(255,255,255,${0.22 + backgroundOpacity * 0.5})`,
        },
        style as ViewStyle,
      ]}
    >
      {children}
    </View>
  );
}

const styles = StyleSheet.create({
  wrap: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    overflow: 'hidden',
    gap: 8,
    borderWidth: StyleSheet.hairlineWidth,
    borderColor: 'rgba(255,255,255,0.7)',
  },
  hud: {
    borderColor: 'rgba(255,255,255,0.22)',
  },
});
