import { useState } from 'react';
import type { LayoutChangeEvent } from 'react-native';
import type { Region } from 'react-native-maps';

import type { LatLng } from '@/constants/course';
import { nativeLabelProjection, selectMapLabels } from '@/constants/mapLabels';

export function useNativeMapLabels<T extends { coordinate: LatLng }>(
  labels: T[],
  position: LatLng,
  initialRegion: Region,
) {
  const [size, setSize] = useState({ width: 0, height: 0 });
  const [region, setRegion] = useState(initialRegion);
  const project = nativeLabelProjection(region, size.width, size.height);

  function onLayout(event: LayoutChangeEvent) {
    const { width, height } = event.nativeEvent.layout;
    setSize({ width, height });
  }

  return {
    labels: selectMapLabels(labels, project, position),
    onLayout,
    onRegionChangeComplete: setRegion,
  };
}
