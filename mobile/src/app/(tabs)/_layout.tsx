import { Ionicons } from "@expo/vector-icons";
import { Tabs } from "expo-router";
import { colors } from "@/theme";

export default function TabsLayout() {
  return (
    <Tabs
      screenOptions={{
        headerShown: false,
        tabBarStyle: {
          backgroundColor: colors.elevated,
          borderTopColor: colors.line,
          height: 64,
          paddingBottom: 8,
          paddingTop: 6,
        },
        tabBarActiveTintColor: colors.gold,
        tabBarInactiveTintColor: colors.muted,
        tabBarLabelStyle: { fontSize: 11, fontWeight: "700" },
      }}
    >
      <Tabs.Screen
        name="index"
        options={{ title: "Trka", tabBarIcon: ({ color, size }) => <Ionicons name="footsteps" color={typeof color === "string" ? color : colors.muted} size={size} /> }}
      />
      <Tabs.Screen
        name="route"
        options={{ title: "Staza", tabBarIcon: ({ color, size }) => <Ionicons name="map" color={typeof color === "string" ? color : colors.muted} size={size} /> }}
      />
      <Tabs.Screen
        name="friends"
        options={{ title: "Ljudi", tabBarIcon: ({ color, size }) => <Ionicons name="people" color={typeof color === "string" ? color : colors.muted} size={size} /> }}
      />
      <Tabs.Screen
        name="board"
        options={{ title: "Rang", tabBarIcon: ({ color, size }) => <Ionicons name="trophy" color={typeof color === "string" ? color : colors.muted} size={size} /> }}
      />
      <Tabs.Screen
        name="profile"
        options={{ title: "Profil", tabBarIcon: ({ color, size }) => <Ionicons name="person" color={typeof color === "string" ? color : colors.muted} size={size} /> }}
      />
    </Tabs>
  );
}
