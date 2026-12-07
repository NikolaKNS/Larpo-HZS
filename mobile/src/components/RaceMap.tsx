import { useEffect, useRef, useState, type RefObject } from 'react';
import { StyleSheet, Text, View } from 'react-native';
import MapView, { Marker, Polyline, UrlTile } from 'react-native-maps';

import {
  CHEER_ZONE,
  LIVE_ROUTE,
  SLAVIJA,
  STREET_LABELS,
  type LatLng,
} from '@/constants/course';
import { mapFillStyle, nativeMapViewProps, usesAppleMaps } from '@/constants/maps';
import { OSM_ATTRIBUTION_TEXT, OSM_TILE_MAX_ZOOM, OSM_TILE_URL_NATIVE, mapStroke } from '@/constants/osm';
import { colors, fonts } from '@/constants/theme';
import { useTheme } from '@/context/ThemeContext';

type Props = {
  position: LatLng;
  traveled: LatLng[];
  route?: LatLng[];
  follow: boolean;
  onUserMove?: () => void;
  mapRef?: RefObject<MapView | null>;
};

export function RaceMap({ position, traveled, route = LIVE_ROUTE, follow, onUserMove, mapRef }: Props) {
  const innerRef = useRef<MapView>(null);
  const ref = mapRef ?? innerRef;
  const [tracks, setTracks] = useState(true);
  const { scheme } = useTheme();
  const stroke = mapStroke(scheme, 'live');

  useEffect(() => {
    const timer = setTimeout(() => setTracks(false), 800);
    return () => clearTimeout(timer);
  }, []);

  useEffect(() => {
    if (!follow) return;
    ref.current?.animateToRegion(
      {
        latitude: position.latitude,
        longitude: position.longitude,
        latitudeDelta: 0.0055,
        longitudeDelta: 0.0055,
      },
      400,
    );
  }, [follow, position, ref]);

  return (
    <View style={styles.wrap} collapsable={false}>
      <MapView
        ref={ref}
        style={mapFillStyle}
        {...nativeMapViewProps(scheme)}
        initialRegion={{
          latitude: position.latitude,
          longitude: position.longitude,
          latitudeDelta: 0.0055,
          longitudeDelta: 0.0055,
        }}
        onPanDrag={onUserMove}
        showsCompass={false}
        showsPointsOfInterests={false}
        toolbarEnabled={false}
        rotateEnabled
        pitchEnabled={false}
      >
        {usesAppleMaps ? null : (
          <UrlTile
            urlTemplate={OSM_TILE_URL_NATIVE}
            maximumZ={OSM_TILE_MAX_ZOOM}
            zIndex={-1}
            shouldReplaceMapContent
          />
        )}
        <Polyline
          coordinates={route}
          strokeColor={stroke.route}
          strokeWidth={6}
          lineCap="round"
          lineJoin="round"
        />
        {traveled.length > 1 ? (
          <Polyline coordinates={traveled} strokeColor={stroke.traveled} strokeWidth={6} lineCap="round" />
        ) : null}

        <Marker coordinate={SLAVIJA} anchor={{ x: 0.5, y: 1 }} tracksViewChanges={tracks}>
          <View style={styles.slavija}>
            <Text style={styles.slavijaText}>Slavija 18.4K</Text>
          </View>
        </Marker>

        <Marker coordinate={CHEER_ZONE} anchor={{ x: 0.5, y: 0 }} tracksViewChanges={tracks}>
          <View style={styles.cheer}>
            <Text style={styles.cheerText}>Cheer Zone</Text>
          </View>
        </Marker>

        {STREET_LABELS.map((street) => (
          <Marker
            key={street.name}
            coordinate={street.coordinate}
            anchor={{ x: 0.5, y: 0.5 }}
            tracksViewChanges={tracks}
          >
            <Text style={[styles.street, street.vertical && styles.streetVertical]}>{street.name}</Text>
          </Marker>
        ))}

        <Marker coordinate={SLAVIJA} anchor={{ x: 0.5, y: 0.5 }} tracksViewChanges={tracks}>
          <View style={styles.turnDot} />
        </Marker>

        <Marker coordinate={position} anchor={{ x: 0.5, y: 0.5 }} tracksViewChanges>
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
  slavija: {
    backgroundColor: colors.navy,
    borderWidth: 1,
    borderColor: colors.burgundy,
    borderRadius: 8,
    paddingHorizontal: 8,
    paddingVertical: 4,
  },
  slavijaText: {
    ...fonts.bodySemi,
    fontSize: 11,
    color: colors.cream,
  },
  cheer: {
    backgroundColor: colors.burgundy,
    borderRadius: 8,
    paddingHorizontal: 10,
    paddingVertical: 5,
  },
  cheerText: {
    ...fonts.bodySemi,
    fontSize: 11,
    color: colors.white,
  },
  street: {
    ...fonts.body,
    fontSize: 11,
    color: colors.cream,
  },
  streetVertical: {
    width: 14,
    lineHeight: 13,
  },
  turnDot: {
    width: 12,
    height: 12,
    borderRadius: 6,
    backgroundColor: colors.burgundy,
    borderWidth: 2,
    borderColor: colors.white,
  },
  runnerOuter: {
    width: 26,
    height: 26,
    borderRadius: 13,
    backgroundColor: colors.cream,
    alignItems: 'center',
    justifyContent: 'center',
    shadowColor: colors.navyDeep,
    shadowOpacity: 0.45,
    shadowRadius: 6,
    shadowOffset: { width: 0, height: 2 },
    elevation: 4,
  },
  runnerInner: {
    width: 16,
    height: 16,
    borderRadius: 8,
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
