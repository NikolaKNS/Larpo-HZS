import type { RefObject } from 'react';

import { OsmMap, osmLabel, type OsmMarker } from '@/components/OsmMap.web';
import { CHEER_ZONE, LIVE_ROUTE, SLAVIJA, type LatLng } from '@/constants/course';

type Props = {
  position: LatLng;
  traveled: LatLng[];
  route?: LatLng[];
  follow: boolean;
  onUserMove?: () => void;
  mapRef?: RefObject<unknown>;
};

const MARKERS: OsmMarker[] = [
  {
    id: 'slavija',
    coordinate: SLAVIJA,
    html: osmLabel('Slavija 18.4K', 'osm-label--slavija'),
    size: [110, 24],
    anchor: [55, 28],
  },
  {
    id: 'turn',
    coordinate: SLAVIJA,
    html: '<div class="osm-turn"></div>',
    size: [12, 12],
  },
  {
    id: 'cheer',
    coordinate: CHEER_ZONE,
    html: osmLabel('Cheer Zone', 'osm-label--cheer'),
    size: [92, 24],
    anchor: [46, 0],
  },
];

export function RaceMap({ position, traveled, route = LIVE_ROUTE, follow, onUserMove }: Props) {
  return (
    <OsmMap
      position={position}
      traveled={traveled}
      route={route}
      markers={MARKERS}
      follow={follow}
      zoom={16}
      onUserMove={onUserMove}
      variant="live"
    />
  );
}
