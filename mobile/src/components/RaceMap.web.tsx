import type { RefObject } from 'react';

import { OsmMap, osmLabel, type OsmMarker } from '@/components/OsmMap.web';
import { LIVE_ROUTE, type LatLng } from '@/constants/course';
import { LIVE_LABELS } from '@/constants/mapLabels';

type Props = {
  position: LatLng;
  traveled: LatLng[];
  route?: LatLng[];
  follow: boolean;
  showCourseDetails?: boolean;
  onUserMove?: () => void;
  mapRef?: RefObject<unknown>;
};

const MARKERS: OsmMarker[] = LIVE_LABELS.map((label) => ({
  ...label,
  html: osmLabel(label.title, label.id === 'cheer' ? 'osm-label--cheer' : 'osm-label--slavija'),
  size: [110, 24],
  anchor: [55, 28],
}));

export function RaceMap({ position, traveled, route = LIVE_ROUTE, follow, showCourseDetails = true, onUserMove }: Props) {
  return (
    <OsmMap
      position={position}
      traveled={showCourseDetails ? traveled : []}
      route={showCourseDetails ? route : []}
      markers={showCourseDetails ? MARKERS : []}
      follow={follow}
      zoom={16}
      onUserMove={onUserMove}
      variant={showCourseDetails ? 'live' : 'course'}
    />
  );
}
