// src/api.ts
import { createClient } from "@connectrpc/connect";
import { createConnectTransport } from "@connectrpc/connect-web";

import type { Employee, PendingRegistrationProfile } from "@/lib/auth";
import type {
  ReceiptData,
  StoreReceiptSettingsData,
} from "@/lib/receiptEscPos";
import type { Employee as EmployeeMessage } from "./gen/pos/v1/employee_pb";
import { DiscountService } from "./gen/pos/v1/discount_pb";
import { EmployeeService } from "./gen/pos/v1/employee_pb";
import { ProductService } from "./gen/pos/v1/product_pb";
import { PaymentMethod, SaleService } from "./gen/pos/v1/sale_pb";
import { ReportService } from "./gen/pos/v1/report_pb";
import { SalesMonitorService } from "./gen/pos/v1/sales_monitor_pb";
import { ShiftService } from "./gen/pos/v1/shift_pb";
import { WorkScheduleService } from "./gen/pos/v1/work_schedule_pb";
import { PaymentProofService } from "./gen/pos/v1/payment_proof_pb";

/** Satu tempat untuk alamat backend. Kosong = memakai origin yang sama (proxy dev). */
export const API_URL = (import.meta.env.VITE_API_URL ?? "").replace(/\/$/, "");

let onUnauthenticated: (() => void) | null = null;

/** Dipakai AuthProvider agar RPC yang dibalas Unauthenticated mengembalikan tampilan ke login. */
export function setUnauthorizedHandler(handler: (() => void) | null) {
  onUnauthenticated = handler;
}

// Cookie sesi HttpOnly harus ikut di setiap request; token tidak disimpan di browser.
const fetchWithCredentials: typeof fetch = async (input, init) => {
  const response = await fetch(input, { ...init, credentials: "include" });
  if (response.status === 401) onUnauthenticated?.();
  return response;
};

const transport = createConnectTransport({
  baseUrl: `${API_URL}/`,
  fetch: fetchWithCredentials,
});

export const productClient = createClient(ProductService, transport);
export const saleClient = createClient(SaleService, transport);
export const employeeClient = createClient(EmployeeService, transport);
export const salesMonitorClient = createClient(SalesMonitorService, transport);
export const paymentProofClient = createClient(PaymentProofService, transport);
export const discountClient = createClient(DiscountService, transport);
export const reportClient = createClient(ReportService, transport);
export const shiftClient = createClient(ShiftService, transport);
export const workScheduleClient = createClient(WorkScheduleService, transport);

/** Unggah lampiran gambar surat dokter/cuti (maks 2 MB). */
export async function uploadWorkAttachment(file: File): Promise<string> {
  const form = new FormData();
  form.append("image", file);
  const res = await fetch(`${API_URL}/work/upload-attachment`, {
    method: "POST",
    body: form,
    credentials: "include",
  });
  const body = (await res.json().catch(() => ({}))) as {
    image_url?: string;
    error?: string;
  };
  if (res.status === 401) {
    onUnauthenticated?.();
  }
  if (!res.ok || !body.image_url) {
    throw new Error(body.error || "Gagal mengunggah lampiran.");
  }
  return body.image_url;
}

/** Alamat yang bisa dipakai di <img src>, termasuk untuk path relatif dari server. */
export const imageSrc = (path: string) =>
  path.startsWith("http://") || path.startsWith("https://")
    ? path
    : `${API_URL}${path}`;

export class ApiError extends Error {
  status: number;

  constructor(status: number, message: string) {
    super(message);
    this.status = status;
  }
}

function normalizeStatus(status?: string): Employee["status"] {
  if (status === "pending" || status === "inactive") return status;
  return "active";
}

function normalizeLoginMethods(methods?: string[]): Employee["loginMethods"] {
  if (!methods || methods.length === 0) return [];
  const out: NonNullable<Employee["loginMethods"]> = [];
  for (const m of methods) {
    if (m === "email" || m === "google") {
      if (!out.includes(m)) out.push(m);
    }
  }
  return out;
}

function normalizeInviteMethod(method?: string): Employee["inviteMethod"] {
  return method === "email" ? "email" : "google";
}

function toEmployee(message: EmployeeMessage): Employee {
  return {
    id: message.id,
    storeId: 0,
    name: message.name,
    email: message.email,
    phone: message.phone,
    role: message.role === "owner" ? "owner" : "cashier",
    status: normalizeStatus(message.status),
    avatarUrl: message.avatarUrl,
    hasPin: Boolean(message.hasPin),
    mustChangePassword: Boolean(message.mustChangePassword),
    loginMethods: normalizeLoginMethods(message.loginMethods),
    inviteMethod: normalizeInviteMethod(message.inviteMethod),
    createdAt: message.createdAt,
  };
}

type RawAuthEmployee = Partial<Employee> & {
  storeId?: number;
  hasPassword?: boolean;
  hasPin?: boolean;
  pinVerified?: boolean;
  mustChangePassword?: boolean;
  loginMethods?: string[];
  inviteMethod?: string;
  alreadyRegistered?: boolean;
  error?: string;
};

function parseAuthEmployee(
  data: RawAuthEmployee,
  httpStatus: number,
): Employee {
  if (!data.id) {
    throw new ApiError(httpStatus, "Respons autentikasi tidak valid.");
  }
  const hasPin = Boolean(data.hasPin);
  return {
    id: data.id,
    storeId: Number(data.storeId) || 1,
    name: data.name ?? "",
    email: data.email ?? "",
    phone: data.phone ?? "",
    role: data.role === "owner" ? "owner" : "cashier",
    status: normalizeStatus(data.status),
    avatarUrl: data.avatarUrl ?? "",
    hasPassword: Boolean(data.hasPassword),
    hasPin,
    pinVerified:
      typeof data.pinVerified === "boolean" ? data.pinVerified : !hasPin,
    mustChangePassword: Boolean(data.mustChangePassword),
    loginMethods: normalizeLoginMethods(data.loginMethods),
    inviteMethod: normalizeInviteMethod(data.inviteMethod),
  };
}

/** Memulihkan sesi dari cookie lewat GET /auth/me (mengembalikan storeId); 401 berarti belum login. */
export async function getMe(): Promise<Employee> {
  const res = await fetch(`${API_URL}/auth/me`, {
    method: "GET",
    credentials: "include",
    headers: { Accept: "application/json" },
  });

  let data: RawAuthEmployee = {};
  try {
    data = await res.json();
  } catch {
    // Respons bukan JSON.
  }

  if (!res.ok) {
    throw new ApiError(res.status, data.error ?? "Sesi tidak valid.");
  }
  return parseAuthEmployee(data, res.status);
}

export async function listEmployees(): Promise<Employee[]> {
  const response = await employeeClient.listEmployees({});
  return response.employees.map(toEmployee);
}

export async function createEmployee(input: {
  email: string;
  name?: string;
  role?: Employee["role"];
  loginMethod?: Employee["inviteMethod"];
  password?: string;
}): Promise<Employee> {
  const response = await employeeClient.createEmployee({
    email: input.email,
    name: input.name ?? "",
    phone: "",
    role: input.role ?? "cashier",
    loginMethod: input.loginMethod ?? "google",
    password: input.password ?? "",
  });
  if (!response.employee) throw new Error("Data karyawan kosong.");
  return toEmployee(response.employee);
}

export async function resetEmployeePassword(
  employeeId: string,
  newPassword: string,
): Promise<Employee> {
  const response = await employeeClient.resetEmployeePassword({
    employeeId,
    newPassword,
  });
  if (!response.employee) throw new Error("Data karyawan kosong.");
  return toEmployee(response.employee);
}

export async function removeEmployee(id: string): Promise<Employee> {
  const response = await employeeClient.removeEmployee({ id });
  if (!response.employee) throw new Error("Data karyawan kosong.");
  return toEmployee(response.employee);
}

export async function createPin(pin: string): Promise<void> {
  await employeeClient.createPin({ pin });
}

export async function verifyPin(pin: string): Promise<void> {
  await employeeClient.verifyPin({ pin });
}

export async function resetEmployeePin(employeeId: string): Promise<void> {
  await employeeClient.resetEmployeePin({ employeeId });
}

export async function resetOwnPin(input: {
  currentPassword?: string;
  googleCredential?: string;
  newPin: string;
}): Promise<void> {
  await employeeClient.resetOwnPin({
    currentPassword: input.currentPassword ?? "",
    googleCredential: input.googleCredential ?? "",
    newPin: input.newPin,
  });
}

export async function getReceipt(transactionId: string): Promise<ReceiptData> {
  const response = await saleClient.getReceipt({ transactionId });
  const r = response.receipt;
  if (!r) throw new Error("Data struk tidak ditemukan.");
  return {
    transactionId: r.transactionId,
    receiptNo: r.receiptNo,
    createdAt: r.createdAt,
    cashierName: r.cashierName,
    paymentMethod: r.paymentMethod === PaymentMethod.QRIS ? "qris" : "cash",
    items: r.items.map((it) => ({
      name: it.name,
      price: Number(it.price),
      qty: Number(it.qty),
      subtotal: Number(it.subtotal),
    })),
    total: Number(r.total),
    cashReceived: Number(r.cashReceived),
    change: Number(r.change),
    subtotal: Number(r.subtotal || r.total),
    discountAmount: Number(r.discountAmount || 0),
    discountName: r.discountName || "",
    couponCode: r.couponCode || "",
    status: r.status || "paid",
    voidedAt: r.voidedAt || "",
    voidedByName: r.voidedByName || "",
    voidReasonCode: r.voidReasonCode || "",
    voidNote: r.voidNote || "",
    refundAmount: Number(r.refundAmount || 0),
    refundMethod: r.refundMethod || "",
    hasProof: r.hasProof,
    proofId: r.proofId || "",
    store: {
      storeName: r.store?.storeName ?? "Toko POS",
      address: r.store?.address ?? "",
      phone: r.store?.phone ?? "",
      footerText: r.store?.footerText ?? "Terima kasih",
    },
  };
}

export async function getStoreReceiptSettings(): Promise<StoreReceiptSettingsData> {
  const res = await saleClient.getStoreReceiptSettings({});
  return {
    storeName: res.settings?.storeName ?? "Toko POS",
    address: res.settings?.address ?? "",
    phone: res.settings?.phone ?? "",
    footerText: res.settings?.footerText ?? "Terima kasih",
  };
}

export async function updateStoreReceiptSettings(
  settings: StoreReceiptSettingsData,
): Promise<StoreReceiptSettingsData> {
  const res = await saleClient.updateStoreReceiptSettings({ settings });
  return {
    storeName: res.settings?.storeName ?? settings.storeName,
    address: res.settings?.address ?? settings.address,
    phone: res.settings?.phone ?? settings.phone,
    footerText: res.settings?.footerText ?? settings.footerText,
  };
}

export async function getQrisProofPolicy(): Promise<{
  qrisProofEnabled: boolean;
}> {
  const res = await saleClient.getQrisProofPolicy({});
  return {
    qrisProofEnabled: res.qrisProofEnabled,
  };
}

export async function updateQrisProofPolicy(
  qrisProofEnabled: boolean,
): Promise<{
  qrisProofEnabled: boolean;
}> {
  const res = await saleClient.updateQrisProofPolicy({
    qrisProofEnabled,
  });
  return {
    qrisProofEnabled: res.qrisProofEnabled,
  };
}

export async function getQrisSettings(): Promise<{
  configured: boolean;
  merchantName: string;
  nmid: string;
}> {
  const res = await saleClient.getQrisSettings({});
  return {
    configured: res.settings?.configured ?? false,
    merchantName: res.settings?.merchantName ?? "",
    nmid: res.settings?.nmid ?? "",
  };
}

export async function updateQrisSettings(qrisStaticPayload: string): Promise<{
  configured: boolean;
  merchantName: string;
  nmid: string;
}> {
  const res = await saleClient.updateQrisSettings({ qrisStaticPayload });
  return {
    configured: res.settings?.configured ?? false,
    merchantName: res.settings?.merchantName ?? "",
    nmid: res.settings?.nmid ?? "",
  };
}

export async function getStockFeatureSetting(): Promise<boolean> {
  const res = await saleClient.getStockFeatureSetting({});
  return res.enabled;
}

export async function updateStockFeatureSetting(
  enabled: boolean,
): Promise<boolean> {
  const res = await saleClient.updateStockFeatureSetting({ enabled });
  return res.enabled;
}

export async function getVoidSettings(): Promise<{
  hasPin: boolean;
  employeeVoidWindowMinutes: number;
}> {
  const res = await saleClient.getVoidSettings({});
  return {
    hasPin: res.settings?.hasPin ?? false,
    employeeVoidWindowMinutes: res.settings?.employeeVoidWindowMinutes ?? 1440,
  };
}

export async function setVoidPin(
  newPin: string,
  currentPin: string,
): Promise<boolean> {
  const res = await saleClient.setVoidPin({ newPin, currentPin });
  return res.hasPin;
}

export async function updateVoidSettings(
  employeeVoidWindowMinutes: number,
): Promise<{ hasPin: boolean; employeeVoidWindowMinutes: number }> {
  const res = await saleClient.updateVoidSettings({
    employeeVoidWindowMinutes,
  });
  return {
    hasPin: res.settings?.hasPin ?? false,
    employeeVoidWindowMinutes:
      res.settings?.employeeVoidWindowMinutes ?? employeeVoidWindowMinutes,
  };
}

/** Memeriksa apakah pendaftaran toko baru sedang dibuka (publik, tanpa sesi). */
export async function getRegistrationStatus(): Promise<boolean> {
  const res = await fetch(`${API_URL}/auth/registration-status`, {
    method: "GET",
    headers: { Accept: "application/json" },
  });
  if (!res.ok) return false;
  try {
    const data = (await res.json()) as { open?: boolean };
    return Boolean(data.open);
  } catch {
    return false;
  }
}

export type GoogleLoginResult =
  | { status: "authenticated"; employee: Employee; alreadyRegistered?: boolean }
  | { status: "needs_registration"; profile: PendingRegistrationProfile };

export async function loginWithGoogle(
  credential: string,
  intent?: "register",
): Promise<GoogleLoginResult> {
  const res = await fetch(`${API_URL}/auth/google`, {
    method: "POST",
    credentials: "include",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(intent ? { credential, intent } : { credential }),
  });

  let data: Omit<RawAuthEmployee, "status"> & {
    status?: string;
    profile?: Partial<PendingRegistrationProfile>;
  } = {};
  try {
    data = await res.json();
  } catch {
    // Respons bukan JSON, pakai pesan umum di bawah.
  }

  if (!res.ok) {
    throw new ApiError(res.status, data.error ?? "Login gagal. Coba lagi.");
  }

  if (data.status === "needs_registration" && data.profile?.email) {
    return {
      status: "needs_registration",
      profile: {
        email: data.profile.email,
        name: data.profile.name ?? "",
        avatarUrl: data.profile.avatarUrl ?? "",
        authMethod: "google",
      },
    };
  }

  return {
    status: "authenticated",
    employee: parseAuthEmployee(
      { ...data, status: normalizeStatus(data.status) },
      res.status,
    ),
    alreadyRegistered: Boolean(data.alreadyRegistered),
  };
}

export async function loginWithPassword(
  email: string,
  password: string,
): Promise<Employee> {
  const res = await fetch(`${API_URL}/auth/login`, {
    method: "POST",
    credentials: "include",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ email, password }),
  });

  let data: RawAuthEmployee = {};
  try {
    data = await res.json();
  } catch {
    // Respons bukan JSON.
  }

  if (!res.ok) {
    throw new ApiError(res.status, data.error ?? "Email atau password salah.");
  }
  return parseAuthEmployee(data, res.status);
}

export async function registerWithEmail(
  email: string,
): Promise<{ message: string }> {
  const res = await fetch(`${API_URL}/auth/register-email`, {
    method: "POST",
    credentials: "include",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ email }),
  });
  let data: { message?: string; error?: string } = {};
  try {
    data = await res.json();
  } catch {
    // Respons bukan JSON.
  }
  if (!res.ok) {
    throw new ApiError(res.status, data.error ?? "Gagal mengirim email verifikasi.");
  }
  return { message: data.message ?? "Cek email Anda untuk melanjutkan." };
}

export async function verifyEmailToken(
  token: string,
): Promise<PendingRegistrationProfile> {
  const res = await fetch(`${API_URL}/auth/verify-email`, {
    method: "POST",
    credentials: "include",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ token }),
  });
  let data: {
    profile?: Partial<PendingRegistrationProfile>;
    error?: string;
  } = {};
  try {
    data = await res.json();
  } catch {
    // Respons bukan JSON.
  }
  if (!res.ok || !data.profile?.email) {
    throw new ApiError(
      res.status,
      data.error ?? "Tautan verifikasi tidak valid atau sudah kedaluwarsa.",
    );
  }
  return {
    email: data.profile.email,
    name: data.profile.name ?? "",
    avatarUrl: data.profile.avatarUrl ?? "",
    authMethod: "email",
  };
}

export async function requestPasswordReset(
  email: string,
): Promise<{ message: string }> {
  const res = await fetch(`${API_URL}/auth/forgot-password`, {
    method: "POST",
    credentials: "include",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ email }),
  });
  let data: { message?: string; error?: string } = {};
  try {
    data = await res.json();
  } catch {
    // Respons bukan JSON.
  }
  if (!res.ok) {
    throw new ApiError(res.status, data.error ?? "Gagal memproses permintaan.");
  }
  return {
    message:
      data.message ??
      "Jika email terdaftar, tautan atur ulang password telah dikirim.",
  };
}

export async function setPasswordWithToken(
  token: string,
  password: string,
): Promise<{ message: string }> {
  const res = await fetch(`${API_URL}/auth/set-password`, {
    method: "POST",
    credentials: "include",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ token, password }),
  });
  let data: { message?: string; error?: string } = {};
  try {
    data = await res.json();
  } catch {
    // Respons bukan JSON.
  }
  if (!res.ok) {
    throw new ApiError(
      res.status,
      data.error ?? "Tautan tidak valid atau sudah kedaluwarsa.",
    );
  }
  return {
    message: data.message ?? "Password berhasil disimpan. Silakan masuk.",
  };
}

export async function changeAccountPassword(input: {
  currentPassword?: string;
  newPassword: string;
  googleCredential?: string;
}): Promise<{ message: string }> {
  const res = await fetch(`${API_URL}/auth/change-password`, {
    method: "POST",
    credentials: "include",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(input),
  });
  if (res.status === 401) {
    // Jangan otomatis logout bila hanya password saat ini yang salah; cek body error.
  }
  let data: { message?: string; error?: string } = {};
  try {
    data = await res.json();
  } catch {
    // Respons bukan JSON.
  }
  if (!res.ok) {
    throw new ApiError(res.status, data.error ?? "Gagal memperbarui password.");
  }
  return { message: data.message ?? "Password berhasil diperbarui." };
}

export async function resendEmployeeInvite(
  employeeId: string,
): Promise<{ message: string }> {
  const res = await fetch(
    `${API_URL}/auth/employees/${encodeURIComponent(employeeId)}/resend-invite`,
    {
      method: "POST",
      credentials: "include",
      headers: { "Content-Type": "application/json" },
    },
  );
  if (res.status === 401) onUnauthenticated?.();
  let data: { message?: string; error?: string } = {};
  try {
    data = await res.json();
  } catch {
    // Respons bukan JSON.
  }
  if (!res.ok) {
    throw new ApiError(
      res.status,
      data.error ?? "Gagal mengirim ulang undangan.",
    );
  }
  return { message: data.message ?? "Undangan telah dikirim ulang." };
}

export async function registerStore(input: {
  storeName: string;
  ownerName: string;
  phone?: string;
  password?: string;
}): Promise<Employee> {
  const res = await fetch(`${API_URL}/auth/register-store`, {
    method: "POST",
    credentials: "include",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      storeName: input.storeName,
      ownerName: input.ownerName,
      ...(input.phone ? { phone: input.phone } : {}),
      ...(input.password ? { password: input.password } : {}),
    }),
  });

  let data: RawAuthEmployee = {};
  try {
    data = await res.json();
  } catch {
    // Respons bukan JSON.
  }

  if (!res.ok) {
    throw new ApiError(res.status, data.error ?? "Gagal membuat toko. Coba lagi.");
  }

  return parseAuthEmployee(data, res.status);
}

export async function logout(): Promise<void> {
  const res = await fetch(`${API_URL}/auth/logout`, {
    method: "POST",
    credentials: "include",
  });
  // 401 = sesi memang sudah tidak ada, anggap berhasil keluar.
  if (!res.ok && res.status !== 401) {
    throw new ApiError(res.status, "Gagal keluar. Coba lagi.");
  }
}

/** Unggah gambar produk, mengembalikan path gambar dari server. */
export async function uploadImage(file: File): Promise<string> {
  const body = new FormData();
  body.append("image", file);

  const res = await fetch(`${API_URL}/upload`, {
    method: "POST",
    credentials: "include",
    body,
  });

  let data: { image_url?: string; error?: string } = {};
  try {
    data = await res.json();
  } catch {
    // Respons bukan JSON, pakai pesan umum di bawah.
  }

  if (!res.ok) {
    throw new Error(data.error ?? `Gambar gagal diunggah (${res.status}).`);
  }
  if (!data.image_url) {
    throw new Error("Server tidak mengembalikan alamat gambar.");
  }

  return data.image_url;
}

// ============================================================================
// Platform Admin API (/api/admin/* — memakai cookie terpisah pos_admin_session)
// ============================================================================

export type PlatformAdminUser = {
  id: string;
  email: string;
  name: string;
};

export type AdminOverviewData = {
  totalStores: number;
  activeStores: number;
  suspendedStores: number;
  newStores7d: number;
  totalEmployees: number;
  totalProducts: number;
  todaySalesCount: number;
  todayRevenue: number;
  monthSalesCount: number;
  monthRevenue: number;
};

export type AdminStoreSummary = {
  id: number;
  name: string;
  status: string;
  suspendedReason: string;
  ownerName: string;
  ownerEmail: string;
  employeeCount: number;
  productCount: number;
  salesCount30d: number;
  revenue30d: number;
  createdAt: string;
  suspendedAt: string;
  lastSaleAt: string;
};

export type AdminStoreDetail = {
  store: {
    id: number;
    name: string;
    status: string;
    suspendedReason: string;
    suspendedAt: string;
    createdAt: string;
    ownerName: string;
    ownerEmail: string;
    phone: string;
    address: string;
    stockFeatureEnabled: boolean;
    employeeCount: number;
    productCount: number;
    totalSalesCount: number;
    totalRevenue: number;
    openShiftsCount: number;
    lastSaleAt: string;
  };
  employees: {
    id: string;
    name: string;
    email: string;
    role: string;
    status: string;
    isActive: boolean;
    createdAt: string;
  }[];
};

export type AdminRegistrationSettings = {
  registrationEnabled: boolean;
  registrationAllowlist: string;
  source: string;
  updatedAt: string;
  message?: string;
};

export type AdminAuditLogItem = {
  id: string;
  adminEmail: string;
  adminName: string;
  action: string;
  targetStoreId: number | null;
  targetStoreName: string;
  reason: string;
  ip: string;
  createdAt: string;
};

export type AdminSystemHealth = {
  databaseOk: boolean;
  redisOk: boolean;
  redisMemory: string;
  smtpConfigured: boolean;
  uploadFiles: number;
  uploadBytes: number;
};

async function adminFetchJSON<T>(
  path: string,
  init?: RequestInit,
): Promise<T> {
  const res = await fetch(`${API_URL}${path}`, {
    ...init,
    credentials: "include",
    headers: {
      Accept: "application/json",
      ...(init?.body ? { "Content-Type": "application/json" } : {}),
      ...init?.headers,
    },
  });
  if (res.status === 204) return undefined as T;
  let data: Record<string, unknown> = {};
  try {
    data = (await res.json()) as Record<string, unknown>;
  } catch {
    // Non-JSON response
  }
  if (!res.ok) {
    throw new ApiError(
      res.status,
      typeof data.error === "string"
        ? data.error
        : "Permintaan admin gagal.",
    );
  }
  return data as T;
}

export function adminLogin(email: string, password: string) {
  return adminFetchJSON<PlatformAdminUser>("/api/admin/auth/login", {
    method: "POST",
    body: JSON.stringify({ email, password }),
  });
}

export function adminLogout() {
  return adminFetchJSON<void>("/api/admin/auth/logout", { method: "POST" });
}

export function adminGetMe() {
  return adminFetchJSON<PlatformAdminUser>("/api/admin/auth/me");
}

export function adminGetOverview() {
  return adminFetchJSON<AdminOverviewData>("/api/admin/overview");
}

export function adminListStores(params?: { q?: string; status?: string }) {
  const qs = new URLSearchParams();
  if (params?.q) qs.set("q", params.q);
  if (params?.status) qs.set("status", params.status);
  const query = qs.toString();
  return adminFetchJSON<{ stores: AdminStoreSummary[] }>(
    `/api/admin/stores${query ? `?${query}` : ""}`,
  );
}

export function adminGetStoreDetail(id: number) {
  return adminFetchJSON<AdminStoreDetail>(`/api/admin/stores/${id}`);
}

export function adminSuspendStore(id: number, reason: string) {
  return adminFetchJSON<{ message: string; status: string }>(
    `/api/admin/stores/${id}/suspend`,
    { method: "POST", body: JSON.stringify({ reason }) },
  );
}

export function adminActivateStore(id: number, reason: string) {
  return adminFetchJSON<{ message: string; status: string }>(
    `/api/admin/stores/${id}/activate`,
    { method: "POST", body: JSON.stringify({ reason }) },
  );
}

export function adminRevokeStoreSessions(id: number, reason: string) {
  return adminFetchJSON<{ message: string; revokedEmployees: number }>(
    `/api/admin/stores/${id}/revoke-sessions`,
    { method: "POST", body: JSON.stringify({ reason }) },
  );
}

export function adminGetRegistrationSettings() {
  return adminFetchJSON<AdminRegistrationSettings>(
    "/api/admin/settings/registration",
  );
}

export function adminUpdateRegistrationSettings(input: {
  registrationEnabled: boolean;
  registrationAllowlist: string;
  reason?: string;
}) {
  return adminFetchJSON<AdminRegistrationSettings>(
    "/api/admin/settings/registration",
    { method: "PUT", body: JSON.stringify(input) },
  );
}

export function adminListAuditLogs() {
  return adminFetchJSON<{ logs: AdminAuditLogItem[] }>("/api/admin/audit-logs");
}

export function adminGetSystemHealth() {
  return adminFetchJSON<AdminSystemHealth>("/api/admin/system-health");
}
