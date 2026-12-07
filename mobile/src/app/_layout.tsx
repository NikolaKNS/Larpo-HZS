import { Anton_400Regular } from '@expo-google-fonts/anton';
import { BebasNeue_400Regular } from '@expo-google-fonts/bebas-neue';
import { Oswald_600SemiBold, Oswald_700Bold } from '@expo-google-fonts/oswald';
import { useFonts } from 'expo-font';
import { Stack } from 'expo-router';
import { Stack as JSStack } from 'expo-router/js-stack';
import * as SplashScreen from 'expo-splash-screen';
import { StatusBar } from 'expo-status-bar';
import { useEffect } from 'react';
import { Platform, StyleSheet, View, useWindowDimensions } from 'react-native';

import { FADE_MS, PUSH_MS, fadeTiming, useReduceMotion } from '@/constants/motion';
import { colors, systemFontStack, uiColors } from '@/constants/theme';
import { AuthProvider } from '@/context/AuthContext';
import { RaceProvider } from '@/context/RaceContext';
import { ThemeProvider, useTheme } from '@/context/ThemeContext';
import { RunProvider } from '@/state/run';

const AppStack = Platform.OS === 'web' ? JSStack : Stack;
export { ErrorBoundary } from 'expo-router';

SplashScreen.preventAutoHideAsync();

const SYSTEM_FONT_STYLE_ID = 'app-system-font';

function ensureSystemFontCss() {
  if (Platform.OS !== 'web' || typeof document === 'undefined') return;
  if (document.getElementById(SYSTEM_FONT_STYLE_ID)) return;
  const style = document.createElement('style');
  style.id = SYSTEM_FONT_STYLE_ID;
  style.textContent = `
html, body, #root {
  font-family: ${systemFontStack};
  -webkit-font-smoothing: antialiased;
  -moz-osx-font-smoothing: grayscale;
}
input, textarea, button, select {
  font-family: inherit;
}
`;
  document.head.appendChild(style);
}

export default function RootLayout() {
  ensureSystemFontCss();

  const [loaded, error] = useFonts({
    Anton_400Regular,
    BebasNeue_400Regular,
    Oswald_600SemiBold,
    Oswald_700Bold,
    SpaceMono: require('../../assets/fonts/SpaceMono-Regular.ttf'),
  });

  useEffect(() => {
    if (error) throw error;
  }, [error]);

  useEffect(() => {
    if (loaded) SplashScreen.hideAsync();
  }, [loaded]);

  if (!loaded) return null;

  return (
    <ThemeProvider>
      <AuthProvider>
        <RunProvider>
          <RaceProvider>
            <ThemedShell />
          </RaceProvider>
        </RunProvider>
      </AuthProvider>
    </ThemeProvider>
  );
}

function ThemedShell() {
  const { scheme } = useTheme();
  const { width, height } = useWindowDimensions();
  const ui = uiColors(scheme);
  const landscape = width > height;

  return (
    <>
      <StatusBar style={scheme === 'dark' ? 'light' : 'dark'} />
      <View
        style={[
          styles.shell,
          { backgroundColor: Platform.OS === 'web' ? '#1a1d27' : ui.bg },
        ]}
      >
        <View style={[styles.phone, Platform.OS === 'web' && { maxWidth: landscape ? 960 : 430 }]}>
          <RootStack />
        </View>
      </View>
    </>
  );
}

function RootStack() {
  const reduceMotion = useReduceMotion();
  const { scheme } = useTheme();
  const sceneBg = { backgroundColor: uiColors(scheme).bg, flex: 1 };
  const duration = reduceMotion ? 0 : PUSH_MS;
  const fadeDuration = reduceMotion ? 0 : FADE_MS;
  const none = reduceMotion ? 'none' : undefined;

  return (
    <AppStack
      screenOptions={{
        headerShown: false,
        animation: none ?? 'fade',
        animationDuration: fadeDuration,
        contentStyle: sceneBg,
        cardStyle: sceneBg,
        transitionSpec: reduceMotion ? undefined : fadeTiming,
      }}
    >
      <AppStack.Screen
        name="index"
        options={{
          animation: none ?? 'fade',
          animationTypeForReplace: 'pop',
          animationDuration: fadeDuration,
          transitionSpec: reduceMotion ? undefined : fadeTiming,
        }}
      />
      <AppStack.Screen
        name="avatar"
        options={{
          animation: none ?? 'fade_from_bottom',
          animationTypeForReplace: 'push',
          animationDuration: duration,
        }}
      />
      <AppStack.Screen
        name="spectator"
        options={{
          animation: none ?? 'slide_from_right',
          animationDuration: duration,
        }}
      />
      <AppStack.Screen
        name="(tabs)"
        options={{
          animation: none ?? 'fade_from_bottom',
          animationTypeForReplace: 'push',
          animationDuration: duration,
        }}
      />
      <AppStack.Screen
        name="account"
        options={{
          animation: none ?? 'slide_from_right',
          animationDuration: duration,
        }}
      />
      <AppStack.Screen
        name="settings"
        options={{
          animation: none ?? 'slide_from_right',
          animationDuration: duration,
        }}
      />
      <AppStack.Screen
        name="feedback"
        options={{
          animation: none ?? 'slide_from_right',
          animationDuration: duration,
        }}
      />
      <AppStack.Screen
        name="friends"
        options={{
          animation: none ?? 'slide_from_right',
          animationDuration: duration,
        }}
      />
      <AppStack.Screen
        name="history"
        options={{
          animation: none ?? 'slide_from_right',
          animationDuration: duration,
        }}
      />
      <AppStack.Screen
        name="run/[id]"
        options={{
          animation: none ?? 'slide_from_right',
          animationDuration: duration,
        }}
      />
      <AppStack.Screen
        name="+not-found"
        options={{
          animation: none ?? 'fade',
          animationDuration: fadeDuration,
          transitionSpec: reduceMotion ? undefined : fadeTiming,
        }}
      />
    </AppStack>
  );
}

const styles = StyleSheet.create({
  shell: {
    flex: 1,
    backgroundColor: Platform.OS === 'web' ? '#1a1d27' : colors.cream,
    ...(Platform.OS === 'web' ? { height: '100dvh' as unknown as number } : null),
  },
  phone: {
    flex: 1,
    width: '100%',
    alignSelf: 'center',
    overflow: Platform.OS === 'ios' ? 'visible' : 'hidden',
  },
});
