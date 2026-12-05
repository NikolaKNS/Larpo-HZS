import { forwardRef, useImperativeHandle, useRef, type ReactNode } from "react";
import { Platform, StyleSheet } from "react-native";
import MapView, { Marker, Polyline, PROVIDER_GOOGLE, type MapMarkerProps, type Region } from "react-native-maps";
import { googleMapsKey } from "@/lib/api";
import { BELGRADE, colors } from "@/theme";

const darkMapStyle = [
  { elementType: "geometry", stylers: [{ color: "#12151c" }] },
  { elementType: "labels.text.fill", stylers: [{ color: "#8b93a7" }] },
  { elementType: "labels.text.stroke", stylers: [{ color: "#12151c" }] },
  { featureType: "road", elementType: "geometry", stylers: [{ color: "#2a3142" }] },
  { featureType: "water", elementType: "geometry", stylers: [{ color: "#0d1b2a" }] },
  { featureType: "poi", stylers: [{ visibility: "off" }] },
  { featureType: "transit", stylers: [{ visibility: "off" }] },
];

export type MapPoint = { latitude: number; longitude: number };

export type RaceMapHandle = {
  animateTo: (point: MapPoint, pitch?: number, heading?: number) => void;
};

type Pin = { id: string; latitude: number; longitude: number; title: string; color?: string; description?: string };

type Props = {
  coordinates?: MapPoint[];
  stroke?: string;
  extra?: { coordinates: MapPoint[]; color: string }[];
  markers?: Pin[];
  region?: Region;
  children?: ReactNode;
  onPress?: (point: MapPoint) => void;
  showsUserLocation?: boolean;
};

export const RaceMap = forwardRef<RaceMapHandle, Props>(function RaceMap(
  { coordinates = [], stroke = colors.gold, extra = [], markers = [], region, children, onPress, showsUserLocation = false },
  ref,
) {
  const mapRef = useRef<MapView>(null);
  useImperativeHandle(ref, () => ({
    animateTo(point, pitch = 0, heading = 0) {
      mapRef.current?.animateCamera(
        { center: point, pitch, heading, zoom: pitch > 20 ? 16.4 : 15 },
        { duration: 700 },
      );
    },
  }));

  return (
    <MapView
      ref={mapRef}
      style={StyleSheet.absoluteFill}
      initialRegion={region ?? BELGRADE}
      userInterfaceStyle="dark"
      provider={Platform.OS === "android" && googleMapsKey ? PROVIDER_GOOGLE : undefined}
      customMapStyle={Platform.OS === "android" && googleMapsKey ? darkMapStyle : undefined}
      showsUserLocation={showsUserLocation}
      showsCompass
      rotateEnabled
      pitchEnabled
      onPress={(event) => onPress?.(event.nativeEvent.coordinate)}
    >
      {coordinates.length > 1 ? (
        <Polyline coordinates={coordinates} strokeColor={stroke} strokeWidth={5} />
      ) : null}
      {extra.map((line, index) =>
        line.coordinates.length > 1 ? (
          <Polyline key={index} coordinates={line.coordinates} strokeColor={line.color} strokeWidth={4} />
        ) : null,
      )}
      {markers.map((marker) => (
        <Marker
          key={marker.id}
          coordinate={{ latitude: marker.latitude, longitude: marker.longitude }}
          title={marker.title}
          description={marker.description}
          pinColor={marker.color ?? colors.red}
          tracksViewChanges={false}
        />
      ))}
      {children}
    </MapView>
  );
});

export function toMap(points: { lat: number; lng: number }[]): MapPoint[] {
  return points.map((point) => ({ latitude: point.lat, longitude: point.lng }));
}

export type { MapMarkerProps };
