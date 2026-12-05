declare module "react-native-maps-directions" {
  import { Component } from "react";

  type LatLng = { latitude: number; longitude: number };

  export default class MapViewDirections extends Component<{
    origin: LatLng;
    destination: LatLng;
    apikey: string;
    strokeWidth?: number;
    strokeColor?: string;
    mode?: "DRIVING" | "WALKING" | "BICYCLING" | "TRANSIT";
    onError?: (error: unknown) => void;
    onReady?: (result: { distance: number; duration: number; coordinates: LatLng[] }) => void;
  }> {}
}
