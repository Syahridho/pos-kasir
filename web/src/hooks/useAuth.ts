import { createContext, useContext } from "react";

import type {
  AuthStatus,
  Employee,
  PendingRegistrationProfile,
} from "@/lib/auth";

export type StoreSwitchConflict = {
  previousStoreId: number;
  unsyncedCount: number;
  incomingEmployee: Employee;
};

export type RegisterStoreResult =
  | { ok: true }
  | { ok: false; expired?: boolean; error?: string };

export type AuthContextValue = {
  status: AuthStatus;
  employee: Employee | null;
  /** Pesan untuk layar login (mis. email belum terdaftar atau sesi pendaftaran habis). */
  message: string | null;
  busy: boolean;
  offlineExpired: boolean;
  /** Profil Google sementara dari respons needs_registration (hanya di memori). */
  pendingRegistration: PendingRegistrationProfile | null;
  /** Ditampilkan sekali setelah pendaftaran toko baru berhasil. */
  showOnboarding: boolean;
  /** Pemberitahuan singkat ketika akun lama masuk lewat tombol Google di /daftar. */
  alreadyRegisteredNotice: string | null;
  /** Konflik antrean offline saat berpindah toko di perangkat yang sama. */
  storeSwitchConflict: StoreSwitchConflict | null;
  signIn: (credential: string, opts?: { intent?: "register" }) => Promise<void>;
  signInWithPassword: (email: string, password: string) => Promise<void>;
  signOut: () => Promise<void>;
  setEmailPendingRegistration: (profile: PendingRegistrationProfile) => void;
  markPasswordConfigured: () => void;
  markPinCreated: () => void;
  markPinVerified: () => void;
  completeRegistration: (input: {
    storeName: string;
    ownerName: string;
    phone?: string;
    password?: string;
  }) => Promise<RegisterStoreResult>;
  cancelRegistration: () => void;
  dismissOnboarding: () => void;
  dismissAlreadyRegisteredNotice: () => void;
  postponeStoreSwitch: () => Promise<void>;
  continueStoreSwitch: () => Promise<void>;
};

export const AuthContext = createContext<AuthContextValue | null>(null);

export function useAuth(): AuthContextValue {
  const ctx = useContext(AuthContext);
  if (!ctx) throw new Error("useAuth harus dipakai di dalam AuthProvider.");
  return ctx;
}
