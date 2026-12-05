import { Ionicons } from "@expo/vector-icons";
import type { ReactNode } from "react";
import { ActivityIndicator, Pressable, ScrollView, StyleSheet, Text, View, type ViewStyle } from "react-native";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import { colors } from "@/theme";

export function Screen({
  children,
  scroll = false,
  padded = true,
}: {
  children: ReactNode;
  scroll?: boolean;
  padded?: boolean;
}) {
  const insets = useSafeAreaInsets();
  const content = <View style={[styles.flex, padded && styles.pad]}>{children}</View>;
  return (
    <View style={[styles.flex, { backgroundColor: colors.bg, paddingTop: insets.top }]}>
      {scroll ? (
        <ScrollView style={styles.flex} contentContainerStyle={{ paddingBottom: insets.bottom + 28 }}>{content}</ScrollView>
      ) : (
        content
      )}
    </View>
  );
}

export function Wordmark() {
  return (
    <View>
      <Text style={styles.word}>LARPO</Text>
      <Text style={styles.sub}>Beogradski maraton</Text>
    </View>
  );
}

export function Stat({ label, value, hint }: { label: string; value: string; hint?: string }) {
  return (
    <View style={styles.stat}>
      <Text style={styles.statLabel}>{label}</Text>
      <Text style={styles.statValue}>{value}</Text>
      {hint ? <Text style={styles.statHint}>{hint}</Text> : null}
    </View>
  );
}

export function Button({
  label,
  onPress,
  tone = "gold",
  disabled,
  icon,
}: {
  label: string;
  onPress: () => void;
  tone?: "gold" | "red" | "ghost" | "mint";
  disabled?: boolean;
  icon?: keyof typeof Ionicons.glyphMap;
}) {
  return (
    <Pressable
      onPress={onPress}
      disabled={disabled}
      style={({ pressed }) => [
        styles.button,
        tone === "gold" && { backgroundColor: colors.gold },
        tone === "red" && { backgroundColor: colors.red },
        tone === "mint" && { backgroundColor: colors.mint },
        tone === "ghost" && { backgroundColor: colors.cardAlt, borderWidth: 1, borderColor: colors.line },
        (pressed || disabled) && { opacity: 0.72 },
      ]}
    >
      {icon ? (
        <Ionicons name={icon} size={18} color={tone === "ghost" ? colors.text : "#1A1203"} style={{ marginRight: 8 }} />
      ) : null}
      <Text style={[styles.buttonText, tone === "ghost" && { color: colors.text }]}>{label}</Text>
    </Pressable>
  );
}

export function Chip({
  label,
  active,
  onPress,
}: {
  label: string;
  active?: boolean;
  onPress?: () => void;
}) {
  return (
    <Pressable onPress={onPress} style={[styles.chip, active && styles.chipOn]}>
      <Text style={[styles.chipText, active && { color: "#1A1203" }]}>{label}</Text>
    </Pressable>
  );
}

export function Card({ children, style }: { children: ReactNode; style?: ViewStyle }) {
  return <View style={[styles.card, style]}>{children}</View>;
}

export function Banner({ text, tone = "info" }: { text: string; tone?: "info" | "bad" }) {
  return (
    <View style={[styles.banner, tone === "bad" && { borderColor: colors.red }]}>
      <Text style={styles.bannerText}>{text}</Text>
    </View>
  );
}

export function Loading() {
  return (
    <View style={styles.center}>
      <ActivityIndicator color={colors.gold} />
    </View>
  );
}

const styles = StyleSheet.create({
  flex: { flex: 1 },
  pad: { paddingHorizontal: 20, paddingTop: 8 },
  word: { color: colors.text, fontSize: 28, fontWeight: "800", letterSpacing: 3 },
  sub: { color: colors.gold, marginTop: 2, letterSpacing: 0.4, fontSize: 13 },
  stat: {
    flex: 1,
    backgroundColor: colors.card,
    borderRadius: 16,
    padding: 14,
    borderWidth: 1,
    borderColor: colors.line,
    minWidth: "46%",
  },
  statLabel: { color: colors.muted, fontSize: 12, textTransform: "uppercase", letterSpacing: 0.8 },
  statValue: { color: colors.text, fontSize: 26, fontWeight: "700", marginTop: 4, fontVariant: ["tabular-nums"] },
  statHint: { color: colors.muted, marginTop: 2, fontSize: 12 },
  button: {
    minHeight: 52,
    borderRadius: 16,
    alignItems: "center",
    justifyContent: "center",
    flexDirection: "row",
    paddingHorizontal: 16,
  },
  buttonText: { fontWeight: "800", fontSize: 16, color: "#1A1203" },
  chip: {
    paddingHorizontal: 14,
    paddingVertical: 8,
    borderRadius: 999,
    backgroundColor: colors.card,
    borderWidth: 1,
    borderColor: colors.line,
    marginRight: 8,
  },
  chipOn: { backgroundColor: colors.gold, borderColor: colors.gold },
  chipText: { color: colors.text, fontWeight: "700", fontSize: 13 },
  card: {
    backgroundColor: colors.card,
    borderRadius: 18,
    padding: 16,
    borderWidth: 1,
    borderColor: colors.line,
  },
  banner: {
    backgroundColor: colors.cardAlt,
    borderRadius: 14,
    padding: 12,
    borderWidth: 1,
    borderColor: colors.line,
  },
  bannerText: { color: colors.text, lineHeight: 20 },
  center: { flex: 1, alignItems: "center", justifyContent: "center", backgroundColor: colors.bg },
});
