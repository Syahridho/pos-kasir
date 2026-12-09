import { useCallback, useEffect, useState, type ReactNode } from "react";
import { Code, ConnectError } from "@connectrpc/connect";

import { ApiError, getMe, loginWithGoogle, logout, setUnauthorizedHandler } from "@/api";
import { AuthContext } from "@/hooks/useAuth";
import type { AuthStatus, Employee } from "@/lib/auth";
import {
  clearSessionCache,
  loadSessionCache,
  OFFLINE_SESSION_TTL_MS,
  saveSessionCache,
} from "@/lib/offlineDb";

export function AuthProvider({ children }: { children: ReactNode }) {
  const [status, setStatus] = useState<AuthStatus>("memuat");
  const [employee, setEmployee] = useState<Employee | null>(null);
  const [message, setMessage] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);
  const [offlineExpired, setOfflineExpired] = useState(false);

  useEffect(() => {
    let active = true;

    // Sesi bisa habis kapan saja: RPC yang dibalas Unauthenticated mengembalikan ke login.
    setUnauthorizedHandler(() => {
      if (!active) return;
      void clearSessionCache().catch(() => {});
      setEmployee(null);
      setOfflineExpired(false);
      setStatus("belum-login");
    });

    getMe()
      .then((me) => {
        if (!active) return;
        setEmployee(me);
        setOfflineExpired(false);
        setStatus("siap");
        void saveSessionCache(me).catch(() => {});
      })
      .catch(async (err: unknown) => {
        if (!active) return;
        const isUnauth =
          err instanceof ConnectError && err.code === Code.Unauthenticated;
        if (!isUnauth) {
          const cached = await loadSessionCache().catch(() => null);
          if (cached && active) {
            const expired =
              Date.now() - cached.lastValidatedAt > OFFLINE_SESSION_TTL_MS;
            setEmployee(cached.employee);
            setOfflineExpired(expired);
            setStatus("siap");
            return;
          }
        }
        if (active) setStatus("belum-login");
      });

    return () => {
      active = false;
      setUnauthorizedHandler(null);
    };
  }, []);

  const signIn = useCallback(async (credential: string) => {
    setBusy(true);
    setMessage(null);
    try {
      const me = await loginWithGoogle(credential);
      setEmployee(me);
      setOfflineExpired(false);
      setStatus("siap");
      await saveSessionCache(me).catch(() => {});
    } catch (e) {
      if (e instanceof ApiError && e.status === 403) {
        setStatus("ditolak");
        setMessage("Email belum terdaftar sebagai karyawan. Hubungi pemilik toko.");
      } else if (e instanceof ApiError && e.status === 401) {
        setStatus("belum-login");
        setMessage("Token Google tidak valid. Coba lagi.");
      } else {
        setStatus("belum-login");
        setMessage(e instanceof Error ? e.message : "Login gagal. Coba lagi.");
      }
    } finally {
      setBusy(false);
    }
  }, []);

  const signOut = useCallback(async () => {
    setBusy(true);
    try {
      await logout();
    } catch {
      // Sesi mungkin sudah kedaluwarsa; tetap keluar di sisi klien.
    } finally {
      await clearSessionCache().catch(() => {});
      setEmployee(null);
      setOfflineExpired(false);
      setStatus("belum-login");
      setMessage(null);
      setBusy(false);
    }
  }, []);

  return (
    <AuthContext.Provider
      value={{ status, employee, message, busy, offlineExpired, signIn, signOut }}
    >
      {children}
    </AuthContext.Provider>
  );
}
