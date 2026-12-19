import { useCallback, useEffect, useState, type ReactNode } from "react";
import { Code, ConnectError } from "@connectrpc/connect";

import {
  ApiError,
  getMe,
  loginWithGoogle,
  loginWithPassword,
  logout,
  registerStore,
  setUnauthorizedHandler,
} from "@/api";
import {
  AuthContext,
  type RegisterStoreResult,
  type StoreSwitchConflict,
} from "@/hooks/useAuth";
import { clearProductsMemoryCache } from "@/hooks/useProducts";
import type {
  AuthStatus,
  Employee,
  PendingRegistrationProfile,
} from "@/lib/auth";
import {
  clearSessionCache,
  clearStoreCache,
  inspectStoreSwitch,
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
  const [pendingRegistration, setPendingRegistration] =
    useState<PendingRegistrationProfile | null>(null);
  const [showOnboarding, setShowOnboarding] = useState(false);
  const [alreadyRegisteredNotice, setAlreadyRegisteredNotice] = useState<
    string | null
  >(null);
  const [storeSwitchConflict, setStoreSwitchConflict] =
    useState<StoreSwitchConflict | null>(null);

  const finalizeAuthenticatedSession = useCallback(async (me: Employee) => {
    clearProductsMemoryCache();
    setEmployee(me);
    setOfflineExpired(false);
    setPendingRegistration(null);
    setStoreSwitchConflict(null);
    setMessage(null);
    setStatus("siap");
    await saveSessionCache(me).catch(() => {});
  }, []);

  const enterWithStoreSwitchCheck = useCallback(
    async (me: Employee) => {
      const inspection = await inspectStoreSwitch(me.storeId).catch(() => ({
        switched: false,
        previousStoreId: null,
        unsyncedCount: 0,
      }));
      if (inspection.switched && inspection.previousStoreId) {
        if (inspection.unsyncedCount > 0) {
          setPendingRegistration(null);
          setStoreSwitchConflict({
            previousStoreId: inspection.previousStoreId,
            unsyncedCount: inspection.unsyncedCount,
            incomingEmployee: me,
          });
          return;
        }
        await clearStoreCache(inspection.previousStoreId).catch(() => {});
      }
      await finalizeAuthenticatedSession(me);
    },
    [finalizeAuthenticatedSession],
  );

  useEffect(() => {
    let active = true;

    // Sesi bisa habis kapan saja: RPC yang dibalas Unauthenticated mengembalikan ke login.
    setUnauthorizedHandler(() => {
      if (!active) return;
      clearProductsMemoryCache();
      void clearSessionCache().catch(() => {});
      setEmployee(null);
      setOfflineExpired(false);
      setShowOnboarding(false);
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
          (err instanceof ApiError && err.status === 401) ||
          (err instanceof ConnectError && err.code === Code.Unauthenticated);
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

  const signIn = useCallback(
    async (credential: string, opts?: { intent?: "register" }) => {
      setBusy(true);
      setMessage(null);
      try {
        const res = await loginWithGoogle(credential, opts?.intent);
        if (res.status === "needs_registration") {
          setPendingRegistration(res.profile);
          setStatus("belum-login");
          return;
        }
        if (res.alreadyRegistered || opts?.intent === "register") {
          setAlreadyRegisteredNotice(
            "Akun Anda sudah terdaftar, Anda sudah masuk.",
          );
        }
        await enterWithStoreSwitchCheck(res.employee);
      } catch (e) {
        if (e instanceof ApiError && e.status === 403) {
          setPendingRegistration(null);
          setStatus("ditolak");
          setMessage(
            e.message ||
              "Email belum terdaftar sebagai karyawan. Hubungi pemilik toko.",
          );
        } else if (e instanceof ApiError && e.status === 401) {
          setStatus("belum-login");
          setMessage(e.message || "Token Google tidak valid. Coba lagi.");
        } else if (e instanceof ApiError && e.status === 429) {
          setStatus("belum-login");
          setMessage(
            e.message ||
              "Terlalu banyak percobaan login. Tunggu sebentar lalu coba lagi.",
          );
        } else {
          setStatus("belum-login");
          setMessage(
            e instanceof Error ? e.message : "Login gagal. Coba lagi.",
          );
        }
      } finally {
        setBusy(false);
      }
    },
    [enterWithStoreSwitchCheck],
  );

  const signInWithPassword = useCallback(
    async (email: string, password: string) => {
      setBusy(true);
      setMessage(null);
      try {
        const me = await loginWithPassword(email, password);
        await enterWithStoreSwitchCheck(me);
      } catch (e) {
        if (e instanceof ApiError && e.status === 403) {
          setStatus("ditolak");
          setMessage(e.message || "Akun Anda dinonaktifkan, hubungi pemilik toko.");
        } else if (e instanceof ApiError && e.status === 429) {
          setStatus("belum-login");
          setMessage(
            e.message ||
              "Terlalu banyak percobaan. Coba lagi beberapa menit lagi.",
          );
        } else if (e instanceof ApiError && e.status === 503) {
          setStatus("belum-login");
          setMessage(e.message || "Layanan sedang sibuk. Coba lagi sebentar.");
        } else if (e instanceof ApiError && e.status === 401) {
          setStatus("belum-login");
          setMessage(e.message || "Email atau password salah.");
        } else {
          setStatus("belum-login");
          setMessage(
            e instanceof Error ? e.message : "Tidak dapat masuk. Coba lagi.",
          );
        }
      } finally {
        setBusy(false);
      }
    },
    [enterWithStoreSwitchCheck],
  );

  const setEmailPendingRegistration = useCallback(
    (profile: PendingRegistrationProfile) => {
      setPendingRegistration({ ...profile, authMethod: "email" });
      setMessage(null);
      setStatus("belum-login");
    },
    [],
  );

  const markPasswordConfigured = useCallback(() => {
    setEmployee((prev) =>
      prev ? { ...prev, hasPassword: true, mustChangePassword: false } : prev,
    );
  }, []);

  const markPinCreated = useCallback(() => {
    setEmployee((prev) =>
      prev ? { ...prev, hasPin: true, pinVerified: true } : prev,
    );
  }, []);

  const markPinVerified = useCallback(() => {
    setEmployee((prev) => (prev ? { ...prev, pinVerified: true } : prev));
  }, []);

  const completeRegistration = useCallback(
    async (input: {
      storeName: string;
      ownerName: string;
      phone?: string;
      password?: string;
    }): Promise<RegisterStoreResult> => {
      setBusy(true);
      try {
        const me = await registerStore(input);
        setShowOnboarding(true);
        await enterWithStoreSwitchCheck(me);
        return { ok: true };
      } catch (e) {
        if (e instanceof ApiError && e.status === 401) {
          setPendingRegistration(null);
          setStatus("belum-login");
          setMessage(
            "Sesi pendaftaran berakhir. Masuk dengan Google lagi untuk melanjutkan.",
          );
          return { ok: false, expired: true };
        }
        if (e instanceof ApiError && e.status === 409) {
          return {
            ok: false,
            error: e.message || "Email ini sudah terdaftar.",
          };
        }
        if (e instanceof ApiError && e.status === 429) {
          return {
            ok: false,
            error:
              e.message ||
              "Terlalu banyak percobaan pendaftaran. Tunggu sebentar lalu coba lagi.",
          };
        }
        return {
          ok: false,
          error:
            e instanceof Error ? e.message : "Gagal membuat toko. Coba lagi.",
        };
      } finally {
        setBusy(false);
      }
    },
    [enterWithStoreSwitchCheck],
  );

  const cancelRegistration = useCallback(() => {
    setPendingRegistration(null);
    setMessage(null);
    setStatus("belum-login");
  }, []);

  const dismissOnboarding = useCallback(() => {
    setShowOnboarding(false);
  }, []);

  const dismissAlreadyRegisteredNotice = useCallback(() => {
    setAlreadyRegisteredNotice(null);
  }, []);

  const postponeStoreSwitch = useCallback(async () => {
    setBusy(true);
    try {
      await logout();
    } catch {
      // Abaikan bila sesi sudah tidak aktif.
    } finally {
      setStoreSwitchConflict(null);
      setShowOnboarding(false);
      setStatus("belum-login");
      setMessage(
        "Masuk kembali dengan akun toko sebelumnya untuk menyinkronkan antrean offline.",
      );
      setBusy(false);
    }
  }, []);

  const continueStoreSwitch = useCallback(async () => {
    if (!storeSwitchConflict) return;
    const incoming = storeSwitchConflict.incomingEmployee;
    // Jangan hapus salesQueue milik toko sebelumnya — tetap terisolasi di IndexedDB
    // dan tidak akan dikirim oleh sesi toko yang baru.
    await finalizeAuthenticatedSession(incoming);
  }, [storeSwitchConflict, finalizeAuthenticatedSession]);

  const signOut = useCallback(async () => {
    setBusy(true);
    try {
      await logout();
    } catch {
      // Sesi mungkin sudah kedaluwarsa; tetap keluar di sisi klien.
    } finally {
      clearProductsMemoryCache();
      await clearSessionCache().catch(() => {});
      setEmployee(null);
      setOfflineExpired(false);
      setPendingRegistration(null);
      setShowOnboarding(false);
      setStatus("belum-login");
      setMessage(null);
      setBusy(false);
    }
  }, []);

  return (
    <AuthContext.Provider
      value={{
        status,
        employee,
        message,
        busy,
        offlineExpired,
        pendingRegistration,
        showOnboarding,
        alreadyRegisteredNotice,
        storeSwitchConflict,
        signIn,
        signInWithPassword,
        signOut,
        setEmailPendingRegistration,
        markPasswordConfigured,
        markPinCreated,
        markPinVerified,
        completeRegistration,
        cancelRegistration,
        dismissOnboarding,
        dismissAlreadyRegisteredNotice,
        postponeStoreSwitch,
        continueStoreSwitch,
      }}
    >
      {children}
    </AuthContext.Provider>
  );
}
