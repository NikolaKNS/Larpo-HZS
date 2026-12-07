import { Link, Stack } from 'expo-router';
import { StyleSheet, Text, View } from 'react-native';

import { colors, fonts } from '@/constants/theme';

export default function NotFoundScreen() {
  return (
    <>
      <Stack.Screen options={{ headerShown: false }} />
      <View style={styles.container}>
        <Text style={styles.title}>This screen doesn’t exist.</Text>
        <Link href="/" style={styles.link}>
          <Text style={styles.linkText}>Back to the race</Text>
        </Link>
      </View>
    </>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
    padding: 20,
    backgroundColor: colors.navy,
  },
  title: {
    ...fonts.display,
    fontSize: 28,
    color: colors.white,
  },
  link: {
    marginTop: 16,
    minHeight: 44,
    justifyContent: 'center',
  },
  linkText: {
    ...fonts.bodySemi,
    fontSize: 16,
    color: colors.red,
  },
});
