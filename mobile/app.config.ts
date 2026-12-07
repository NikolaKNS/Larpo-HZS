import type { ConfigContext, ExpoConfig } from "expo/config";

export default ({ config }: ConfigContext): ExpoConfig => {
  const mapsKey = process.env.EXPO_PUBLIC_GOOGLE_MAPS_API_KEY;
  const plugins: ExpoConfig["plugins"] = [
    "expo-router",
    "expo-status-bar",
    [
      "expo-splash-screen",
      {
        image: "./assets/splash-icon.png",
        resizeMode: "contain",
        backgroundColor: "#15233B",
      },
    ],
    [
      "expo-location",
      {
        locationWhenInUsePermission:
          "Larpo uses your location to measure the race and place you on the Belgrade Marathon course.",
      },
    ],
    [
      "expo-sensors",
      {
        motionPermission: "Larpo counts steps during a run.",
      },
    ],
  ];
  // Never pass iosGoogleMapsApiKey — that switches iOS from MapKit to Google Maps.
  if (mapsKey) {
    plugins.push(["react-native-maps", { androidGoogleMapsApiKey: mapsKey }]);
  } else {
    plugins.push("react-native-maps");
  }

  return {
    ...config,
    name: "Larpo",
    slug: "larpo",
    scheme: "larpo",
    version: "1.0.0",
    orientation: "portrait",
    icon: "./assets/icon.png",
    userInterfaceStyle: "automatic",
    ios: {
      supportsTablet: true,
      bundleIdentifier: "rs.larpo.app",
      infoPlist: {
        NSLocationWhenInUseUsageDescription:
          "Larpo uses your location to measure the race and place you on the Belgrade Marathon course.",
        NSMotionUsageDescription: "Larpo counts steps during a run.",
      },
    },
    android: {
      package: "rs.larpo.app",
      predictiveBackGestureEnabled: false,
      permissions: ["ACCESS_COARSE_LOCATION", "ACCESS_FINE_LOCATION", "ACTIVITY_RECOGNITION"],
      adaptiveIcon: {
        backgroundColor: "#15233B",
        foregroundImage: "./assets/android-icon-foreground.png",
        backgroundImage: "./assets/android-icon-background.png",
        monochromeImage: "./assets/android-icon-monochrome.png",
      },
      ...(mapsKey ? { config: { googleMaps: { apiKey: mapsKey } } } : {}),
    },
    web: {
      bundler: "metro",
      output: "single",
      favicon: "./assets/favicon.png",
    },
    plugins,
    experiments: { typedRoutes: false },
  };
};
