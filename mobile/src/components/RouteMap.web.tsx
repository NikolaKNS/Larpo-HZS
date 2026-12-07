import { OsmMap, osmLabel, type OsmMarker } from '@/components/OsmMap.web';
import { FULL_ROUTE, POIS, type LatLng } from '@/constants/course';

type Props = {
  position: LatLng;
  traveled: LatLng[];
  route?: LatLng[];
};

const MARKERS: OsmMarker[] = POIS.map((poi) => ({
  id: poi.id,
  coordinate: poi.coordinate,
  html: osmLabel(
    poi.title,
    poi.kind === 'cheer' ? 'osm-label--cheer' : poi.kind === 'finish' ? 'osm-label--finish' : '',
  ),
  size: [140, 24],
  anchor: [70, 28],
}));

export function RouteMap({ position, traveled, route = FULL_ROUTE }: Props) {
  return (
    <OsmMap
      position={position}
      traveled={traveled}
      route={route}
      markers={MARKERS}
      follow={false}
      zoom={13}
      variant="course"
    />
  );
}
