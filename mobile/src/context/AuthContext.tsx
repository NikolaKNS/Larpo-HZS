import AsyncStorage from '@react-native-async-storage/async-storage';
import { createContext, useCallback, useContext, useEffect, useMemo, useState, type ReactNode } from 'react';

import { DEFAULT_AVATAR, type AvatarStyle } from '@/constants/avatar';
import { api, setToken, type User } from '@/lib/api';

export type RaceDistance = '10K' | '21K' | '42K';

export type Runner = {
  id: string;
  email: string;
  name: string;
  bib: string;
  distance: RaceDistance;
  avatar: AvatarStyle;
  xp: number;
  level: number;
  totalDistanceM: number;
};

export type AccountDraft = {
  name: string;
  bib: string;
  distance: RaceDistance;
};

export const DEMO_LOGIN = { name: 'Ana Petrović', bib: '1042' };

const USER_KEY = 'larpo.user';

const avatarKey = (id: string) => `larpo.avatar.${id}`;
const distanceKey = (id: string) => `larpo.distance.${id}`;

type AuthContextValue = {
  ready: boolean;
  user: User | null;
  runner: Runner | null;
  draft: AccountDraft | null;
  login: (name: string, bib: string, distance?: RaceDistance) => Promise<string | null>;
  register: (input: AccountDraft) => Promise<string | null>;
  saveAvatar: (avatar: AvatarStyle) => Promise<void>;
  setDistance: (distance: RaceDistance) => Promise<void>;
  logout: () => Promise<void>;
  refresh: () => Promise<void>;
};

const AuthContext = createContext<AuthContextValue | undefined>(undefined);

function isDistance(value: string | null): value is RaceDistance {
  return value === '10K' || value === '21K' || value === '42K';
}

function toRunner(user: User, avatar: AvatarStyle, distance: RaceDistance): Runner {
  return {
    id: user.id,
    email: '',
    name: user.name,
    bib: user.bibNumber,
    distance,
    avatar,
    xp: user.xp,
    level: user.level,
    totalDistanceM: user.totalDistanceM,
  };
}

async function readPrefs(user: User): Promise<{ avatar: AvatarStyle | null; distance: RaceDistance }> {
  const [rawAvatar, rawDistance] = await Promise.all([
    AsyncStorage.getItem(avatarKey(user.id)),
    AsyncStorage.getItem(distanceKey(user.id)),
  ]);
  let avatar: AvatarStyle | null = null;
  if (rawAvatar) {
    try {
      avatar = JSON.parse(rawAvatar) as AvatarStyle;
    } catch {
      avatar = null;
    }
  }
  return {
    avatar,
    distance: isDistance(rawDistance) ? rawDistance : '42K',
  };
}

export function categoryForDistance(distance: RaceDistance): string {
  if (distance === '10K') return '10k';
  if (distance === '21K') return 'half';
  return 'marathon';
}

export function AuthProvider({ children }: { children: ReactNode }) {
  const [ready, setReady] = useState(false);
  const [user, setUser] = useState<User | null>(null);
  const [runner, setRunner] = useState<Runner | null>(null);
  const [draft, setDraft] = useState<AccountDraft | null>(null);

  const applyUser = useCallback(async (next: User, preferredDistance?: RaceDistance) => {
    setToken(next.id);
    const prefs = await readPrefs(next);
    const distance = preferredDistance ?? prefs.distance;
    await AsyncStorage.setItem(USER_KEY, JSON.stringify(next));
    await AsyncStorage.setItem(distanceKey(next.id), distance);
    setUser(next);
    if (prefs.avatar) {
      setDraft(null);
      setRunner(toRunner(next, prefs.avatar, distance));
      return;
    }
    setRunner(null);
    setDraft({ name: next.name, bib: next.bibNumber, distance });
  }, []);

  useEffect(() => {
    let cancelled = false;
    (async () => {
      try {
        const raw = await AsyncStorage.getItem(USER_KEY);
        if (!raw || cancelled) return;
        const saved = JSON.parse(raw) as User;
        setToken(saved.id);
        try {
          const { user: fresh } = await api.me();
          if (!cancelled) await applyUser(fresh);
        } catch {
          if (!cancelled) await applyUser(saved);
        }
      } catch {
        setToken(null);
      } finally {
        if (!cancelled) setReady(true);
      }
    })();
    return () => {
      cancelled = true;
    };
  }, [applyUser]);

  const login = useCallback(
    async (name: string, bib: string, distance?: RaceDistance) => {
      const trimmedName = name.trim();
      const trimmedBib = bib.trim();
      if (trimmedName.length < 2) return 'Enter your name.';
      if (!/^\d{1,6}$/.test(trimmedBib)) return 'Bib must be 1–6 digits.';
      try {
        const { user: next } = await api.login(trimmedName, trimmedBib);
        await applyUser(next, distance);
        return null;
      } catch (error) {
        return error instanceof Error ? error.message : 'Login failed.';
      }
    },
    [applyUser],
  );

  const register = useCallback(
    async (input: AccountDraft) => {
      return login(input.name, input.bib, input.distance);
    },
    [login],
  );

  const saveAvatar = useCallback(
    async (avatar: AvatarStyle) => {
      const source = user;
      const pending = draft;
      if (!source || !pending) return;
      await AsyncStorage.setItem(avatarKey(source.id), JSON.stringify(avatar));
      setDraft(null);
      setRunner(toRunner(source, avatar, pending.distance));
    },
    [draft, user],
  );

  const setDistance = useCallback(
    async (distance: RaceDistance) => {
      if (!user) return;
      await AsyncStorage.setItem(distanceKey(user.id), distance);
      setDraft((current) => (current ? { ...current, distance } : current));
      setRunner((current) => (current ? { ...current, distance } : current));
    },
    [user],
  );

  const logout = useCallback(async () => {
    setToken(null);
    setUser(null);
    setRunner(null);
    setDraft(null);
    await AsyncStorage.removeItem(USER_KEY);
  }, []);

  const refresh = useCallback(async () => {
    const { user: next } = await api.me();
    const currentDistance = runner?.distance ?? draft?.distance ?? '42K';
    await applyUser(next, currentDistance);
  }, [applyUser, draft?.distance, runner?.distance]);

  const value = useMemo(
    () => ({
      ready,
      user,
      runner,
      draft,
      login,
      register,
      saveAvatar,
      setDistance,
      logout,
      refresh,
    }),
    [ready, user, runner, draft, login, register, saveAvatar, setDistance, logout, refresh],
  );

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export function useAuth() {
  const ctx = useContext(AuthContext);
  if (!ctx) throw new Error('useAuth must be used within AuthProvider');
  return ctx;
}
