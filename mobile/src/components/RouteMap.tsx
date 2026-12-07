import { StyleSheet, Text, View } from 'react-native';
import MapView, { Marker, Polyline, UrlTile } from 'react-native-maps';

import { FULL_ROUTE, POIS, type LatLng } from '@/constants/course';
import { mapFillStyle, nativeMapViewProps, usesAppleMaps } from '@/constants/maps';
import { OSM_ATTRIBUTION_TEXT, OSM_TILE_MAX_ZOOM, OSM_TILE_URL_NATIVE, mapStroke } from '@/constants/osm';
import { colors, fonts } from '@/constants/theme';
import { useTheme } from '@/context/ThemeContext';

type Props = {
  position: LatLng;
  traveled: LatLng[];
  route?: LatLng[];
};

export function RouteMap({ position, traveled, route = FULL_ROUTE }: Props) {
  const { scheme } = useTheme();
  const stroke = mapStroke(scheme, 'course');

  return (
    <View style={styles.wrap} collapsable={false}>
      <MapView
        style={mapFillStyle}
        {...nativeMapViewProps(scheme)}
        initialRegion={{
          latitude: 44.818,
          longitude: 20.42,
          latitudeDelta: 0.09,
          longitudeDelta: 0.09,
        }}
        showsCompass={false}
        toolbarEnabled={false}
      >
        {usesAppleMaps ? null : (
          <UrlTile
            urlTemplate={OSM_TILE_URL_NATIVE}
            maximumZ={OSM_TILE_MAX_ZOOM}
            zIndex={-1}
            shouldReplaceMapContent
          />
        )}
        <Polyline coordinates={route} strokeColor={stroke.route} strokeWidth={5} />
        {traveled.length > 1 ? (
          <Polyline coordinates={traveled} strokeColor={stroke.traveled} strokeWidth={5} />
        ) : null}

        {POIS.map((poi) => (
          <Marker key={poi.id} coordinate={poi.coordinate} anchor={{ x: 0.5, y: 1 }}>
            <View style={[styles.poi, poi.kind === 'cheer' && styles.poiCheer, poi.kind === 'finish' && styles.poiFinish]}>
              <Text style={[styles.poiText, poi.kind === 'cheer' && styles.poiCheerText]}>{poi.title}</Text>
            </View>
          </Marker>
        ))}

        <Marker coordinate={position} anchor={{ x: 0.5, y: 0.5 }}>
          <View style={styles.runnerOuter}>
            <View style={styles.runnerInner} />
          </View>
        </Marker>
      </MapView>
      {usesAppleMaps ? null : (
        <View pointerEvents="none" style={styles.osmAttr}>
          <Text style={styles.osmAttrText}>{OSM_ATTRIBUTION_TEXT}</Text>
        </View>
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  wrap: {
    ...StyleSheet.absoluteFill,
  },
  poi: {
    backgroundColor: colors.navy,
    borderRadius: 8,
    paddingHorizontal: 8,
    paddingVertical: 4,
    borderWidth: 1,
    borderColor: colors.cream,
  },
  poiCheer: {
    backgroundColor: colors.burgundy,
    borderColor: colors.burgundy,
  },
  poiFinish: {
    borderColor: colors.red,
  },
  poiText: {
    ...fonts.bodySemi,
    fontSize: 10,
    color: colors.cream,
  },
  poiCheerText: {
    color: colors.white,
  },
  runnerOuter: {
    width: 22,
    height: 22,
    borderRadius: 11,
    backgroundColor: colors.cream,
    alignItems: 'center',
    justifyContent: 'center',
  },
  runnerInner: {
    width: 12,
    height: 12,
    borderRadius: 6,
    backgroundColor: colors.burgundy,
  },
  osmAttr: {
    position: 'absolute',
    left: 8,
    bottom: 8,
    backgroundColor: 'rgba(12,22,40,0.82)',
    borderRadius: 4,
    paddingHorizontal: 6,
    paddingVertical: 2,
  },
  osmAttrText: {
    ...fonts.body,
    fontSize: 10,
    color: colors.cream,
  },
});
