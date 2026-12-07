import type { Ref } from 'react';
import { StyleSheet, View } from 'react-native';
import MapView, { type MapViewProps } from 'react-native-maps';

import { mapFillStyle } from '@/constants/maps';
import { useTheme } from '@/context/ThemeContext';

export type NativeMapSurfaceProps = Omit<MapViewProps, 'provider' | 'mapType' | 'style' | 'userInterfaceStyle'> & {
  ref?: Ref<MapView>;
};

export function NativeMapSurface({ ref, ...props }: NativeMapSurfaceProps) {
  const { scheme } = useTheme();

  return (
    <View style={StyleSheet.absoluteFill} collapsable={false}>
      <MapView
        {...props}
        ref={ref}
        style={mapFillStyle}
        mapType="standard"
        userInterfaceStyle={scheme}
        loadingEnabled
      />
    </View>
  );
}
