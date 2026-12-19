export type EmployeeRole = "owner" | "cashier";

export type EmployeeStatus = "pending" | "active" | "inactive";

export type LoginMethod = "email" | "google";

export type Employee = {
  id: string;
  storeId: number;
  name: string;
  email: string;
  phone: string;
  role: EmployeeRole;
  status: EmployeeStatus;
  avatarUrl: string;
  hasPassword?: boolean;
  hasPin?: boolean;
  pinVerified?: boolean;
  mustChangePassword?: boolean;
  loginMethods?: LoginMethod[];
  inviteMethod?: LoginMethod;
  createdAt?: string;
};

export type PendingRegistrationProfile = {
  email: string;
  name: string;
  avatarUrl: string;
  authMethod?: "google" | "email";
};

export type AuthStatus = "memuat" | "belum-login" | "siap" | "ditolak";

export type RegistrationFieldErrors = {
  storeName?: string;
  ownerName?: string;
  phone?: string;
  password?: string;
  confirmPassword?: string;
};

export const PASSWORD_MIN_LENGTH = 10;
export const INITIAL_PASSWORD_MIN_LENGTH = 8;
export const PASSWORD_MAX_LENGTH = 128;

export function validateEmailInput(email: string): string | null {
  const trimmed = email.trim();
  if (!trimmed) return "Email wajib diisi.";
  if (trimmed.length > 254 || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(trimmed)) {
    return "Format email tidak valid.";
  }
  return null;
}

export function validatePasswordInput(password: string): string | null {
  const len = Array.from(password).length;
  if (len < PASSWORD_MIN_LENGTH) {
    return `Password minimal ${PASSWORD_MIN_LENGTH} karakter.`;
  }
  if (len > PASSWORD_MAX_LENGTH) {
    return `Password maksimal ${PASSWORD_MAX_LENGTH} karakter.`;
  }
  return null;
}

export function validateInitialPasswordInput(password: string): string | null {
  const len = Array.from(password).length;
  if (len < INITIAL_PASSWORD_MIN_LENGTH) {
    return `Password minimal ${INITIAL_PASSWORD_MIN_LENGTH} karakter.`;
  }
  if (len > PASSWORD_MAX_LENGTH) {
    return `Password maksimal ${PASSWORD_MAX_LENGTH} karakter.`;
  }
  return null;
}

function randomInt(max: number): number {
  if (typeof crypto !== "undefined" && typeof crypto.getRandomValues === "function") {
    const buf = new Uint32Array(1);
    const limit = Math.floor(0x100000000 / max) * max;
    let val: number;
    do {
      crypto.getRandomValues(buf);
      val = buf[0] ?? 0;
    } while (val >= limit);
    return val % max;
  }
  return Math.floor(Math.random() * max);
}

/**
 * Membuat password acak kuat (>= 10 karakter) yang memuat huruf besar, huruf kecil,
 * dan angka agar mudah dibagikan owner ke karyawan.
 */
export function generateStrongPassword(length = 12): string {
  const targetLen = Math.max(10, length);
  const upper = "ABCDEFGHJKLMNPQRSTUVWXYZ";
  const lower = "abcdefghijkmnpqrstuvwxyz";
  const digits = "23456789";
  const all = upper + lower + digits;

  const chars = [
    upper[randomInt(upper.length)],
    lower[randomInt(lower.length)],
    digits[randomInt(digits.length)],
  ];
  while (chars.length < targetLen) {
    chars.push(all[randomInt(all.length)]);
  }
  for (let i = chars.length - 1; i > 0; i -= 1) {
    const j = randomInt(i + 1);
    [chars[i], chars[j]] = [chars[j], chars[i]];
  }
  return chars.join("");
}

/**
 * Membaca token dari fragmen URL (#token=...) dan langsung membersihkannya dari
 * address bar / riwayat browser memakai history.replaceState (K3).
 */
export function extractAndClearHashToken(): string | null {
  if (typeof window === "undefined") return null;
  const rawHash = window.location.hash.replace(/^#/, "");
  if (!rawHash) return null;
  const params = new URLSearchParams(rawHash);
  const token = params.get("token")?.trim() || null;
  if (token) {
    window.history.replaceState(
      null,
      "",
      window.location.pathname + window.location.search,
    );
  }
  return token;
}

function hasControlChars(value: string): boolean {
  for (let i = 0; i < value.length; i += 1) {
    const code = value.charCodeAt(i);
    if (code <= 0x1f || code === 0x7f) return true;
  }
  return false;
}

export function validateRegistrationInput(
  storeName: string,
  ownerName: string,
  phone = "",
): RegistrationFieldErrors {
  const errors: RegistrationFieldErrors = {};
  const trimmedStore = storeName.trim();
  const trimmedOwner = ownerName.trim();
  const trimmedPhone = phone.trim();

  if (trimmedStore.length < 2) {
    errors.storeName = "Nama toko minimal 2 karakter.";
  } else if (trimmedStore.length > 60) {
    errors.storeName = "Nama toko maksimal 60 karakter.";
  } else if (hasControlChars(trimmedStore)) {
    errors.storeName = "Nama toko mengandung karakter tidak valid.";
  }

  if (trimmedOwner.length < 2) {
    errors.ownerName = "Nama pemilik minimal 2 karakter.";
  } else if (trimmedOwner.length > 80) {
    errors.ownerName = "Nama pemilik maksimal 80 karakter.";
  } else if (hasControlChars(trimmedOwner)) {
    errors.ownerName = "Nama pemilik mengandung karakter tidak valid.";
  }

  if (trimmedPhone) {
    if (trimmedPhone.length > 30) {
      errors.phone = "Nomor telepon maksimal 30 karakter.";
    } else if (!/^[0-9+\-\s()]+$/.test(trimmedPhone)) {
      errors.phone =
        "Nomor telepon hanya boleh berisi angka, spasi, +, -, atau tanda kurung.";
    }
  }

  return errors;
}

export function isOwner(employee: Employee | null): boolean {
  return employee?.role === "owner";
}

export function employeeInitials(name: string, email: string): string {
  const source = name.trim() || email.trim();
  if (!source) return "?";
  const parts = source.split(/\s+/).filter(Boolean);
  if (parts.length >= 2) return (parts[0][0] + parts[1][0]).toUpperCase();
  return source.slice(0, 2).toUpperCase();
}
