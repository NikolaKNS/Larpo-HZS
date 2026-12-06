import AsyncStorage from '@react-native-async-storage/async-storage';
import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useState,
  type ReactNode,
} from 'react';
import { useColorScheme as useSystemColorScheme } from 'react-native';

import { uiColors, type ColorSchemeName } from '@/constants/theme';

export type { ColorSchemeName };

const STORAGE_KEY = 'bgd.appearance';

type ThemeContextValue = {
  scheme: ColorSchemeName;
  setScheme: (scheme: ColorSchemeName) => void;
};

const ThemeContext = createContext<ThemeContextValue | undefined>(undefined);

function readStoredScheme(): ColorSchemeName | null {
  if (typeof localStorage === 'undefined') return null;
  try {
    const value = localStorage.getItem(STORAGE_KEY);
    return value === 'light' || value === 'dark' ? value : null;
  } catch {
    return null;
  }
}

export function ThemeProvider({ children }: { children: ReactNode }) {
  const system = useSystemColorScheme();
  const systemScheme: ColorSchemeName = system === 'dark' ? 'dark' : 'light';
  const [override, setOverride] = useState<ColorSchemeName | null>(readStoredScheme);

  useEffect(() => {
    let cancelled = false;
    AsyncStorage.getItem(STORAGE_KEY).then((value) => {
      if (cancelled) return;
      if (value === 'light' || value === 'dark') setOverride(value);
    });
    return () => {
      cancelled = true;
    };
  }, []);

  const scheme: ColorSchemeName = override ?? systemScheme;

  const setScheme = useCallback((next: ColorSchemeName) => {
    setOverride(next);
    AsyncStorage.setItem(STORAGE_KEY, next).catch(() => {});
  }, []);

  const value = useMemo(() => ({ scheme, setScheme }), [scheme, setScheme]);

  return <ThemeContext.Provider value={value}>{children}</ThemeContext.Provider>;
}

export function useTheme() {
  const ctx = useContext(ThemeContext);
  if (!ctx) throw new Error('useTheme must be used within ThemeProvider');
  return ctx;
}

export function usePalette() {
  const { scheme } = useTheme();
  return uiColors(scheme);
}
