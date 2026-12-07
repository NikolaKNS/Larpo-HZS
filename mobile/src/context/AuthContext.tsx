import AsyncStorage from '@react-native-async-storage/async-storage';
import { createContext, useCallback, useContext, useEffect, useMemo, useRef, useState, type ReactNode } from 'react';

import type { AvatarStyle } from '@/constants/avatar';
import { api, ApiError, setToken, type User } from '@/lib/api';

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

type Session = { user: User; token: string | null };

const SESSION_KEY = 'larpo.session';

const avatarKey = (id: string) => `larpo.avatar.${id}`;
const distanceKey = (id: string) => `larpo.distance.${id}`;

type AuthContextValue = {
  ready: boolean;
  user: User | null;
  localDemo: boolean;
  runner: Runner | null;
  draft: AccountDraft | null;
  login: (name: string, bib: string, password: string) => Promise<string | null>;
  register: (input: AccountDraft, password: string) => Promise<string | null>;
  startDemo: () => Promise<string | null>;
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
  const [session, setSession] = useState<Session | null>(null);
  const sessionRef = useRef<Session | null>(null);
  const user = session?.user ?? null;
  const [runner, setRunner] = useState<Runner | null>(null);
  const [draft, setDraft] = useState<AccountDraft | null>(null);

  const applySession = useCallback(async (next: Session, preferredDistance?: RaceDistance) => {
    const prefs = await readPrefs(next.user);
    const distance = preferredDistance ?? prefs.distance;
    await AsyncStorage.setItem(SESSION_KEY, JSON.stringify(next));
    await AsyncStorage.setItem(distanceKey(next.user.id), distance);
    sessionRef.current = next;
    setToken(next.token, next.token === null);
    setSession(next);
    if (prefs.avatar) {
      setDraft(null);
      setRunner(toRunner(next.user, prefs.avatar, distance));
      return;
    }
    setRunner(null);
    setDraft({ name: next.user.name, bib: next.user.bibNumber, distance });
  }, []);

  useEffect(() => {
    let cancelled = false;
    (async () => {
      try {
        const raw = await AsyncStorage.getItem(SESSION_KEY);
        if (!raw || cancelled) return;
        const saved = JSON.parse(raw) as Session;
        setToken(saved.token, saved.token === null);
        try {
          const { user: fresh } = await api.me();
          if (!cancelled) await applySession({ ...saved, user: fresh });
        } catch (error) {
          if (cancelled) return;
          if (error instanceof ApiError && error.status === 401) {
            setToken(null);
            await AsyncStorage.removeItem(SESSION_KEY);
          } else {
            await applySession(saved);
          }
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
  }, [applySession]);

  const login = useCallback(
    async (name: string, bib: string, password: string) => {
      const trimmedName = name.trim();
      const trimmedBib = bib.trim();
      if (trimmedName.length < 2) return 'Enter your name.';
      if (!/^\d{1,6}$/.test(trimmedBib)) return 'Bib must be 1–6 digits.';
      if (!password) return 'Enter your runner password.';
      try {
        setToken(null);
        await applySession(await api.login(trimmedName, trimmedBib, password));
        return null;
      } catch (error) {
        return error instanceof Error ? error.message : 'Login failed.';
      }
    },
    [applySession],
  );

  const register = useCallback(
    async (input: AccountDraft, password: string) => {
      if (input.name.trim().length < 2) return 'Enter your name.';
      if (!/^\d{1,6}$/.test(input.bib.trim())) return 'Bib must be 1–6 digits.';
      if (password.length < 8) return 'Use at least 8 characters for your password.';
      try {
        setToken(null);
        await applySession(await api.register(input.name.trim(), input.bib.trim(), password), input.distance);
        return null;
      } catch (error) {
        return error instanceof Error ? error.message : 'Account creation failed.';
      }
    },
    [applySession],
  );

  const startDemo = useCallback(async () => {
    try {
      await applySession({ ...api.demo(), token: null }, '42K');
      return null;
    } catch (error) {
      return error instanceof Error ? error.message : 'The demo could not start.';
    }
  }, [applySession]);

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
    const revoke = sessionRef.current?.token ? api.logout().catch(() => undefined) : undefined;
    sessionRef.current = null;
    setToken(null);
    setSession(null);
    setRunner(null);
    setDraft(null);
    await AsyncStorage.removeItem(SESSION_KEY);
    await revoke;
  }, []);

  const refresh = useCallback(async () => {
    const current = sessionRef.current;
    if (!current) return;
    const { user: next } = await api.me();
    if (sessionRef.current !== current) return;
    const currentDistance = runner?.distance ?? draft?.distance ?? '42K';
    await applySession({ ...current, user: next }, currentDistance);
  }, [applySession, draft?.distance, runner?.distance]);

  const value = useMemo(
    () => ({
      ready,
      user,
      localDemo: session?.token === null,
      runner,
      draft,
      login,
      register,
      startDemo,
      saveAvatar,
      setDistance,
      logout,
      refresh,
    }),
    [ready, user, session?.token, runner, draft, login, register, startDemo, saveAvatar, setDistance, logout, refresh],
  );

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export function useAuth() {
  const ctx = useContext(AuthContext);
  if (!ctx) throw new Error('useAuth must be used within AuthProvider');
  return ctx;
}
