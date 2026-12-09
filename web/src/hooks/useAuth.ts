import { createContext, useContext } from "react";

import type { AuthStatus, Employee } from "@/lib/auth";

export type AuthContextValue = {
  status: AuthStatus;
  employee: Employee | null;
  /** Pesan untuk layar login (mis. email belum terdaftar). */
  message: string | null;
  busy: boolean;
  offlineExpired: boolean;
  signIn: (credential: string) => Promise<void>;
  signOut: () => Promise<void>;
};

export const AuthContext = createContext<AuthContextValue | null>(null);

export function useAuth(): AuthContextValue {
  const ctx = useContext(AuthContext);
  if (!ctx) throw new Error("useAuth harus dipakai di dalam AuthProvider.");
  return ctx;
}
