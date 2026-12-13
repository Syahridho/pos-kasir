// src/api.ts
import { createClient } from "@connectrpc/connect";
import { createConnectTransport } from "@connectrpc/connect-web";

import type { Employee } from "@/lib/auth";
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

function toEmployee(message: EmployeeMessage): Employee {
  return {
    id: message.id,
    name: message.name,
    email: message.email,
    phone: message.phone,
    role: message.role === "owner" ? "owner" : "cashier",
    status: normalizeStatus(message.status),
    avatarUrl: message.avatarUrl,
    createdAt: message.createdAt,
  };
}

/** Memulihkan sesi dari cookie; gagal berarti belum login. */
export async function getMe(): Promise<Employee> {
  const response = await employeeClient.getMe({});
  if (!response.employee) throw new Error("Data karyawan kosong.");
  return toEmployee(response.employee);
}

export async function listEmployees(): Promise<Employee[]> {
  const response = await employeeClient.listEmployees({});
  return response.employees.map(toEmployee);
}

export async function createEmployee(input: {
  email: string;
  name?: string;
  role?: Employee["role"];
}): Promise<Employee> {
  const response = await employeeClient.createEmployee({
    email: input.email,
    name: input.name ?? "",
    phone: "",
    role: input.role ?? "cashier",
  });
  if (!response.employee) throw new Error("Data karyawan kosong.");
  return toEmployee(response.employee);
}

export async function removeEmployee(id: string): Promise<Employee> {
  const response = await employeeClient.removeEmployee({ id });
  if (!response.employee) throw new Error("Data karyawan kosong.");
  return toEmployee(response.employee);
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

export async function loginWithGoogle(credential: string): Promise<Employee> {
  const res = await fetch(`${API_URL}/auth/google`, {
    method: "POST",
    credentials: "include",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ credential }),
  });

  let data: Partial<Employee> & { error?: string } = {};
  try {
    data = await res.json();
  } catch {
    // Respons bukan JSON, pakai pesan umum di bawah.
  }

  if (!res.ok) {
    throw new ApiError(res.status, data.error ?? "Login gagal. Coba lagi.");
  }
  if (!data.id) {
    throw new ApiError(res.status, "Respons login tidak valid.");
  }

  return {
    id: data.id,
    name: data.name ?? "",
    email: data.email ?? "",
    phone: data.phone ?? "",
    role: data.role === "owner" ? "owner" : "cashier",
    status: normalizeStatus(data.status),
    avatarUrl: data.avatarUrl ?? "",
  };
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
