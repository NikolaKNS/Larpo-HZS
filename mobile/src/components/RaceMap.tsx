import { useEffect, useRef, type RefObject } from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { Marker, Polyline } from 'react-native-maps';
import type MapView from 'react-native-maps';

import { NativeMapSurface } from '@/components/NativeMapSurface';
import { useNativeMapLabels } from '@/components/useNativeMapLabels';
import { LIVE_ROUTE, type LatLng } from '@/constants/course';
import { LIVE_LABELS } from '@/constants/mapLabels';
import { mapStroke } from '@/constants/maps';
import { colors, fonts } from '@/constants/theme';
import { useTheme } from '@/context/ThemeContext';

type Props = {
  position: LatLng;
  traveled: LatLng[];
  route?: LatLng[];
  follow: boolean;
  showCourseDetails?: boolean;
  onUserMove?: () => void;
  mapRef?: RefObject<MapView | null>;
};

export function RaceMap({
  position,
  traveled,
  route = LIVE_ROUTE,
  follow,
  showCourseDetails = true,
  onUserMove,
  mapRef,
}: Props) {
  const innerRef = useRef<MapView>(null);
  const ref = mapRef ?? innerRef;
  const { scheme } = useTheme();
  const stroke = mapStroke(scheme, 'live');
  const initialRegion = { ...position, latitudeDelta: 0.0055, longitudeDelta: 0.0055 };
  const { labels, ...layout } = useNativeMapLabels(
    showCourseDetails ? LIVE_LABELS : [],
    position,
    initialRegion,
  );

  useEffect(() => {
    if (follow) ref.current?.animateCamera({ center: position }, { duration: 400 });
  }, [follow, position, ref]);

  return (
    <NativeMapSurface
      {...layout}
      ref={ref}
      initialRegion={initialRegion}
      onPanDrag={onUserMove}
      showsCompass={false}
      showsPointsOfInterests={false}
      toolbarEnabled={false}
      rotateEnabled
      pitchEnabled={false}
    >
      {showCourseDetails && (
        <>
          <Polyline
            coordinates={route}
            strokeColor={stroke.route}
            strokeWidth={6}
            lineCap="round"
            lineJoin="round"
          />
          {traveled.length > 1 && (
            <Polyline coordinates={traveled} strokeColor={stroke.traveled} strokeWidth={6} lineCap="round" />
          )}
        </>
      )}
      {labels.map((label) => (
        <Marker key={label.id} coordinate={label.coordinate} anchor={{ x: 0.5, y: 1 }}>
          <View style={[styles.label, label.id === 'cheer' && styles.cheer]}>
            <Text style={styles.labelText}>{label.title}</Text>
          </View>
        </Marker>
      ))}
      <Marker coordinate={position} anchor={{ x: 0.5, y: 0.5 }} zIndex={1}>
        <View style={styles.runnerOuter}>
          <View style={styles.runnerInner} />
        </View>
      </Marker>
    </NativeMapSurface>
  );
}

const styles = StyleSheet.create({
  label: {
    backgroundColor: colors.navy,
    borderWidth: 1,
    borderColor: colors.burgundy,
    borderRadius: 8,
    paddingHorizontal: 8,
    paddingVertical: 4,
  },
  cheer: {
    backgroundColor: colors.burgundy,
  },
  labelText: {
    ...fonts.bodySemi,
    fontSize: 11,
    color: colors.cream,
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
});
