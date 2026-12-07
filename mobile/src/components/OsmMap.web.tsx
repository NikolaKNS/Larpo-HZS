import L from 'leaflet';
import { useEffect, useState } from 'react';
import { MapContainer, Marker, Polyline, TileLayer, useMap, useMapEvents } from 'react-leaflet';
import { StyleSheet, View } from 'react-native';

import {
  OSM_ATTRIBUTION,
  OSM_TILE_MAX_ZOOM,
  OSM_TILE_URL,
} from '@/constants/osm';
import type { LatLng } from '@/constants/course';
import { selectMapLabels } from '@/constants/mapLabels';
import { mapStroke } from '@/constants/maps';
import { colors, systemFontStack } from '@/constants/theme';
import { useTheme } from '@/context/ThemeContext';

export type OsmMarker = {
  id: string;
  coordinate: LatLng;
  html: string;
  size: [number, number];
  anchor?: [number, number];
};

type Props = {
  position: LatLng;
  route: LatLng[];
  traveled: LatLng[];
  markers?: OsmMarker[];
  follow?: boolean;
  zoom?: number;
  onUserMove?: () => void;
  variant?: 'live' | 'course';
};

function ensureLeafletCss() {
  if (typeof document === 'undefined') return;
  if (!document.getElementById('leaflet-css')) {
    const link = document.createElement('link');
    link.id = 'leaflet-css';
    link.rel = 'stylesheet';
    link.href = 'https://unpkg.com/leaflet@1.9.4/dist/leaflet.css';
    document.head.appendChild(link);
  }
  let style = document.getElementById('osm-map-css');
  if (!style) {
    style = document.createElement('style');
    style.id = 'osm-map-css';
    document.head.appendChild(style);
  }
  style.textContent = `
    .osm-map, .osm-map .leaflet-container {
      width: 100%;
      height: 100%;
    }
    .osm-map--light .leaflet-container {
      background: ${colors.block};
    }
    .osm-map--dark .leaflet-container {
      background: ${colors.navyDeep};
    }
    .osm-map--dark .leaflet-tile-pane {
      filter: invert(1) hue-rotate(180deg) brightness(0.95) contrast(0.9) saturate(0.75);
    }
    .leaflet-container {
      font-family: ${systemFontStack};
    }
    .osm-html-icon {
      background: none !important;
      border: none !important;
    }
    .osm-label {
      background: ${colors.navy};
      border: 1px solid ${colors.cream};
      border-radius: 8px;
      padding: 4px 8px;
      font: 600 11px ${systemFontStack};
      color: ${colors.cream};
      white-space: nowrap;
      box-shadow: 0 2px 8px rgba(0, 0, 0, 0.35);
    }
    .osm-label--slavija {
      border-color: ${colors.burgundy};
      color: ${colors.cream};
    }
    .osm-label--cheer {
      background: ${colors.burgundy};
      border-color: ${colors.burgundy};
      color: #fff;
    }
    .osm-label--finish {
      border-color: ${colors.red};
    }
    .osm-runner {
      width: 26px;
      height: 26px;
      border-radius: 13px;
      background: ${colors.cream};
      display: flex;
      align-items: center;
      justify-content: center;
      box-shadow: 0 2px 8px rgba(0, 0, 0, 0.45);
    }
    .osm-runner span {
      width: 16px;
      height: 16px;
      border-radius: 8px;
      background: ${colors.burgundy};
      display: block;
    }
    .osm-map--live .leaflet-bottom.leaflet-right {
      bottom: 108px;
      right: 8px;
    }
    .osm-map--course .leaflet-bottom.leaflet-right {
      bottom: 12px;
    }
    .leaflet-control-attribution {
      font-size: 10px;
      background: rgba(12, 22, 40, 0.82);
      color: rgba(247, 248, 251, 0.72);
    }
    .leaflet-control-attribution a {
      color: ${colors.cream};
    }
  `;
}

function toLatLngs(points: LatLng[]): [number, number][] {
  return points.map((point) => [point.latitude, point.longitude]);
}

function htmlIcon(html: string, size: [number, number], anchor?: [number, number]) {
  return L.divIcon({
    className: 'osm-html-icon',
    html,
    iconSize: size,
    iconAnchor: anchor ?? [size[0] / 2, size[1] / 2],
  });
}

function MapSync({
  position,
  follow,
  onUserMove,
  fitPoints,
}: {
  position: LatLng;
  follow: boolean;
  onUserMove?: () => void;
  fitPoints?: LatLng[];
}) {
  const map = useMap();

  useMapEvents({
    dragstart() {
      onUserMove?.();
    },
  });

  useEffect(() => {
    const frame = requestAnimationFrame(() => map.invalidateSize());
    const container = map.getContainer();
    const observer =
      typeof ResizeObserver !== 'undefined'
        ? new ResizeObserver(() => map.invalidateSize())
        : null;
    observer?.observe(container);
    const onResize = () => map.invalidateSize();
    window.addEventListener('resize', onResize);
    return () => {
      cancelAnimationFrame(frame);
      observer?.disconnect();
      window.removeEventListener('resize', onResize);
    };
  }, [map]);

  useEffect(() => {
    if (!fitPoints || fitPoints.length < 2) return;
    const bounds = L.latLngBounds(toLatLngs(fitPoints));
    map.fitBounds(bounds, { padding: [56, 56], maxZoom: 14 });
    // Fit the course once on mount so the runner can move without resetting zoom.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [map]);

  useEffect(() => {
    if (!follow) return;
    map.panTo([position.latitude, position.longitude], { animate: true, duration: 0.25 });
  }, [follow, map, position.latitude, position.longitude]);

  return null;
}

function runnerMarker(position: LatLng): OsmMarker {
  return {
    id: 'runner',
    coordinate: position,
    html: '<div class="osm-runner"><span></span></div>',
    size: [26, 26],
  };
}

function MapMarkers({ markers, position }: { markers: OsmMarker[]; position: LatLng }) {
  const map = useMap();
  const [zoom, setZoom] = useState(() => map.getZoom());
  useMapEvents({ zoomend: () => setZoom(map.getZoom()) });
  const labels = selectMapLabels(
    markers,
    zoom >= 15 ? (coordinate) => map.project([coordinate.latitude, coordinate.longitude], zoom) : undefined,
    position,
  );

  return [...labels, runnerMarker(position)].map((marker) => (
    <Marker
      key={marker.id}
      position={[marker.coordinate.latitude, marker.coordinate.longitude]}
      icon={htmlIcon(marker.html, marker.size, marker.anchor)}
      zIndexOffset={marker.id === 'runner' ? 1000 : 0}
    />
  ));
}

export function OsmMap({
  position,
  route,
  traveled,
  markers = [],
  follow = false,
  zoom = 16,
  onUserMove,
  variant = 'live',
}: Props) {
  ensureLeafletCss();
  const { scheme } = useTheme();
  const stroke = mapStroke(scheme, variant);

  return (
    <View style={styles.fill}>
      <div className={`osm-map osm-map--${variant} osm-map--${scheme}`}>
        <MapContainer
          id={`osm-${variant}`}
          center={[position.latitude, position.longitude]}
          zoom={zoom}
          zoomControl={false}
          attributionControl
          scrollWheelZoom
          style={{ width: '100%', height: '100%' }}
        >
          <TileLayer url={OSM_TILE_URL} attribution={OSM_ATTRIBUTION} maxZoom={OSM_TILE_MAX_ZOOM} />
          <MapSync
            position={position}
            follow={follow}
            onUserMove={onUserMove}
            fitPoints={variant === 'course' ? route : undefined}
          />
          {route.length > 1 ? (
            <Polyline
              positions={toLatLngs(route)}
              pathOptions={{
                color: stroke.route,
                weight: variant === 'course' ? 5 : 6,
                lineCap: 'round',
                lineJoin: 'round',
              }}
            />
          ) : null}
          {traveled.length > 1 ? (
            <Polyline
              positions={toLatLngs(traveled)}
              pathOptions={{
                color: stroke.traveled,
                weight: variant === 'course' ? 5 : 6,
                lineCap: 'round',
              }}
            />
          ) : null}
          <MapMarkers markers={markers} position={position} />
        </MapContainer>
      </div>
    </View>
  );
}

export function osmLabel(title: string, extra = ''): string {
  return `<div class="osm-label ${extra}">${title}</div>`;
}

const styles = StyleSheet.create({
  fill: {
    ...StyleSheet.absoluteFill,
  },
});
