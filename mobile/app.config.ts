import type { ConfigContext, ExpoConfig } from "expo/config";

export default ({ config }: ConfigContext): ExpoConfig => {
  const mapsKey = process.env.EXPO_PUBLIC_GOOGLE_MAPS_API_KEY;
  const plugins: ExpoConfig["plugins"] = [
    "expo-router",
    "expo-status-bar",
    [
      "expo-location",
      {
        locationWhenInUsePermission:
          "Larpo koristi tvoju lokaciju da meri trku i da te vodi do staze.",
      },
    ],
    [
      "expo-sensors",
      {
        motionPermission: "Larpo broji korake tokom trke.",
      },
    ],
  ];
  if (mapsKey) {
    plugins.push(["react-native-maps", { androidGoogleMapsApiKey: mapsKey }]);
  }

  return {
    ...config,
    name: "Larpo",
    slug: "larpo",
    scheme: "larpo",
    version: "1.0.0",
    orientation: "portrait",
    icon: "./assets/icon.png",
    userInterfaceStyle: "dark",
    ios: {
      supportsTablet: true,
      bundleIdentifier: "rs.larpo.app",
      // iOS maps stay on Apple Maps. A Google key is never required for this build.
      infoPlist: {
        NSLocationWhenInUseUsageDescription:
          "Larpo koristi tvoju lokaciju da meri trku i da te vodi do staze.",
        NSMotionUsageDescription: "Larpo broji korake tokom trke.",
      },
    },
    android: {
      package: "rs.larpo.app",
      predictiveBackGestureEnabled: false,
      permissions: ["ACCESS_COARSE_LOCATION", "ACCESS_FINE_LOCATION", "ACTIVITY_RECOGNITION"],
      adaptiveIcon: {
        backgroundColor: "#07080D",
        foregroundImage: "./assets/android-icon-foreground.png",
        backgroundImage: "./assets/android-icon-background.png",
        monochromeImage: "./assets/android-icon-monochrome.png",
      },
      ...(mapsKey ? { config: { googleMaps: { apiKey: mapsKey } } } : {}),
    },
    web: { favicon: "./assets/favicon.png" },
    plugins,
    experiments: { typedRoutes: false },
  };
};
