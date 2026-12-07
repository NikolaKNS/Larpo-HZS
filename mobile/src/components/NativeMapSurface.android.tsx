import { StyleSheet, Text, View } from 'react-native';
import MapView, { PROVIDER_GOOGLE, UrlTile } from 'react-native-maps';

import { mapFillStyle } from '@/constants/maps';
import { OSM_ATTRIBUTION_TEXT, OSM_TILE_MAX_ZOOM, OSM_TILE_URL_NATIVE } from '@/constants/osm';
import { colors, fonts } from '@/constants/theme';

import type { NativeMapSurfaceProps } from './NativeMapSurface';

export function NativeMapSurface({ ref, children, ...props }: NativeMapSurfaceProps) {
  return (
    <View style={StyleSheet.absoluteFill} collapsable={false}>
      <MapView {...props} ref={ref} style={mapFillStyle} provider={PROVIDER_GOOGLE} mapType="none">
        <UrlTile
          urlTemplate={OSM_TILE_URL_NATIVE}
          maximumZ={OSM_TILE_MAX_ZOOM}
          zIndex={-1}
          shouldReplaceMapContent
        />
        {children}
      </MapView>
      <View pointerEvents="none" style={styles.attribution}>
        <Text style={styles.attributionText}>{OSM_ATTRIBUTION_TEXT}</Text>
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  attribution: {
    position: 'absolute',
    left: 8,
    bottom: 8,
    backgroundColor: 'rgba(12,22,40,0.82)',
    borderRadius: 4,
    paddingHorizontal: 6,
    paddingVertical: 2,
  },
  attributionText: {
    ...fonts.body,
    fontSize: 10,
    color: colors.cream,
  },
});
