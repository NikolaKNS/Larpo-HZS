import { StyleSheet, Text, View } from 'react-native';
import { Marker, Polyline } from 'react-native-maps';

import { NativeMapSurface } from '@/components/NativeMapSurface';
import { useNativeMapLabels } from '@/components/useNativeMapLabels';
import { FULL_ROUTE, type LatLng } from '@/constants/course';
import { COURSE_LABELS } from '@/constants/mapLabels';
import { mapStroke } from '@/constants/maps';
import { colors, fonts } from '@/constants/theme';
import { useTheme } from '@/context/ThemeContext';

type Props = {
  position: LatLng;
  traveled: LatLng[];
  route?: LatLng[];
};

const INITIAL_REGION = {
  latitude: 44.818,
  longitude: 20.42,
  latitudeDelta: 0.09,
  longitudeDelta: 0.09,
};

export function RouteMap({ position, traveled, route = FULL_ROUTE }: Props) {
  const { scheme } = useTheme();
  const stroke = mapStroke(scheme, 'course');
  const { labels, ...layout } = useNativeMapLabels(COURSE_LABELS, position, INITIAL_REGION);

  return (
    <NativeMapSurface {...layout} initialRegion={INITIAL_REGION} showsCompass={false} toolbarEnabled={false}>
      <Polyline coordinates={route} strokeColor={stroke.route} strokeWidth={5} />
      {traveled.length > 1 && (
        <Polyline coordinates={traveled} strokeColor={stroke.traveled} strokeWidth={5} />
      )}
      {labels.map((point) => (
        <Marker key={point.id} coordinate={point.coordinate} anchor={{ x: 0.5, y: 1 }}>
          <View style={[styles.poi, point.kind === 'cheer' && styles.poiCheer, point.kind === 'finish' && styles.poiFinish]}>
            <Text style={[styles.poiText, point.kind === 'cheer' && styles.poiCheerText]}>{point.title}</Text>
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
});
