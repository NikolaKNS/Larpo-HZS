import { Platform, type ViewStyle } from 'react-native';
import { PROVIDER_GOOGLE, type MapViewProps } from 'react-native-maps';

import type { ColorSchemeName } from '@/constants/theme';

/** iOS always uses MapKit. OSM raster tiles stay on Android (and web). */
export const usesAppleMaps = Platform.OS === 'ios';

export const mapFillStyle: ViewStyle = {
  width: '100%',
  height: '100%',
};

/**
 * Apple Maps blanks when a parent clips with overflow:hidden + borderRadius.
 * Keep the radius; only clip on Android where OSM tiles still need it.
 */
export const mapClipStyle: ViewStyle =
  Platform.OS === 'ios' ? { overflow: 'visible' } : { overflow: 'hidden' };

export function nativeMapViewProps(scheme: ColorSchemeName): Partial<MapViewProps> {
  if (usesAppleMaps) {
    return {
      mapType: 'standard',
      userInterfaceStyle: scheme,
      loadingEnabled: true,
    };
  }
  return {
    provider: PROVIDER_GOOGLE,
    mapType: 'none',
  };
}
