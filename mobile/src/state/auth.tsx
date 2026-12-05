import AsyncStorage from "@react-native-async-storage/async-storage";
import { createContext, useCallback, useContext, useEffect, useMemo, useState, type ReactNode } from "react";
import { api, setToken, type User } from "@/lib/api";

const KEY = "larpo.user";

type AuthValue = {
  ready: boolean;
  user: User | null;
  login: (name: string, bibNumber: string) => Promise<void>;
  logout: () => Promise<void>;
  refresh: () => Promise<void>;
};

const AuthContext = createContext<AuthValue | null>(null);

export function AuthProvider({ children }: { children: ReactNode }) {
  const [ready, setReady] = useState(false);
  const [user, setUser] = useState<User | null>(null);

  useEffect(() => {
    AsyncStorage.getItem(KEY)
      .then((raw) => {
        if (!raw) return;
        const saved = JSON.parse(raw) as User;
        setToken(saved.id);
        setUser(saved);
      })
      .finally(() => setReady(true));
  }, []);

  const login = useCallback(async (name: string, bibNumber: string) => {
    const { user: next } = await api.login(name, bibNumber);
    setToken(next.id);
    setUser(next);
    await AsyncStorage.setItem(KEY, JSON.stringify(next));
  }, []);

  const logout = useCallback(async () => {
    setToken(null);
    setUser(null);
    await AsyncStorage.removeItem(KEY);
  }, []);

  const refresh = useCallback(async () => {
    const { user: next } = await api.me();
    setUser(next);
    await AsyncStorage.setItem(KEY, JSON.stringify(next));
  }, []);

  const value = useMemo<AuthValue>(() => ({ ready, user, login, logout, refresh }), [ready, user, login, logout, refresh]);

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export function useAuth() {
  const value = useContext(AuthContext);
  if (!value) throw new Error("useAuth outside provider");
  return value;
}
