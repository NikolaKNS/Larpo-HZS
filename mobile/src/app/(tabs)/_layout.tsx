import { Redirect, Tabs } from 'expo-router';
import { useRef } from 'react';

import { RaceTabBar } from '@/components/RaceTabBar';
import { tabFadeTiming, useReduceMotion } from '@/constants/motion';
import { useAuth } from '@/context/AuthContext';
import { usePalette } from '@/context/ThemeContext';

export default function TabLayout() {
  const { ready, runner } = useAuth();
  const reduceMotion = useReduceMotion();
  const ui = usePalette();
  const hadRunner = useRef(false);
  if (runner) hadRunner.current = true;

  if (!ready) return null;
  if (!runner && !hadRunner.current) {
    return <Redirect href="/" />;
  }

  return (
    <Tabs
      tabBar={(props) => <RaceTabBar {...props} />}
      screenOptions={{
        headerShown: false,
        sceneStyle: { backgroundColor: ui.bg },
        animation: reduceMotion ? 'none' : 'fade',
        transitionSpec: reduceMotion ? undefined : tabFadeTiming,
      }}
    >
      <Tabs.Screen name="run" options={{ title: 'Run' }} />
      <Tabs.Screen name="leaderboard" options={{ title: 'Leaderboard' }} />
      <Tabs.Screen name="route" options={{ title: 'Route' }} />
    </Tabs>
  );
}
