import { useState } from "react";
import { KeyboardAvoidingView, Platform, StyleSheet, Text, TextInput, View } from "react-native";
import { Banner, Button, Wordmark } from "@/components/ui";
import { apiUrl } from "@/lib/api";
import { useAuth } from "@/state/auth";
import { colors } from "@/theme";

export default function LoginScreen() {
  const { login } = useAuth();
  const [name, setName] = useState("");
  const [bib, setBib] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);

  async function submit(nextName: string, nextBib: string) {
    setBusy(true);
    setError(null);
    try {
      await login(nextName, nextBib);
    } catch (err) {
      setError(err instanceof Error ? err.message : "Prijava nije uspela.");
    } finally {
      setBusy(false);
    }
  }

  return (
    <KeyboardAvoidingView style={styles.screen} behavior={Platform.OS === "ios" ? "padding" : undefined}>
      <View style={styles.hero}>
        <Wordmark />
        <Text style={styles.lead}>Prati svoju trku, drugare na stazi i rang Beogradskog maratona.</Text>
      </View>
      <TextInput
        value={name}
        onChangeText={setName}
        placeholder="Ime i prezime"
        placeholderTextColor={colors.muted}
        style={styles.input}
        autoCapitalize="words"
      />
      <TextInput
        value={bib}
        onChangeText={setBib}
        placeholder="Startni broj"
        placeholderTextColor={colors.muted}
        style={styles.input}
        keyboardType="number-pad"
      />
      {error ? <Banner text={error} tone="bad" /> : null}
      <Button label={busy ? "Prijava..." : "Prijavi se"} onPress={() => submit(name, bib)} disabled={busy} />
      <Button
        label="Demo nalog · Ana Petrović 1042"
        tone="ghost"
        onPress={() => submit("Ana Petrović", "1042")}
        disabled={busy}
      />
      <Text style={styles.note}>Nalog je demo: startni broj je identitet, nema lozinke. API: {apiUrl}</Text>
    </KeyboardAvoidingView>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1, backgroundColor: colors.bg, padding: 24, justifyContent: "center", gap: 12 },
  hero: { marginBottom: 12 },
  lead: { color: colors.muted, marginTop: 14, fontSize: 16, lineHeight: 22 },
  input: {
    backgroundColor: colors.card,
    color: colors.text,
    borderRadius: 14,
    borderWidth: 1,
    borderColor: colors.line,
    paddingHorizontal: 16,
    paddingVertical: 14,
    fontSize: 16,
  },
  note: { color: colors.muted, fontSize: 12, lineHeight: 18, marginTop: 8 },
});
