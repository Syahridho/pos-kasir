import Dexie, { type Table } from "dexie";

import type { Employee } from "@/lib/auth";
import type { CartItem } from "@/lib/cart";
import type { StoreReceiptSettingsData } from "@/lib/receiptEscPos";

export type OfflineProductRow = {
  id: string;
  name: string;
  price: number;
  imageUrl: string;
  categoryId: string;
  trackStock: boolean;
  stockQuantity: number;
  lowStockThreshold: number;
};

export type OfflineCategoryRow = {
  id: string;
  name: string;
  sortOrder: number;
};

export type OfflineStoreSettingsRow = {
  key: "current";
  settings: StoreReceiptSettingsData;
  stockFeatureEnabled: boolean;
  updatedAt: number;
};

export type OfflineSessionRow = {
  key: "current";
  employee: Employee;
  lastValidatedAt: number;
};

export type OfflineCartRow = {
  key: string; // user:<id>
  items: CartItem[];
  updatedAt: number;
};

export type OfflineShiftRow = {
  key: "current";
  userId: string;
  shift: {
    id: string;
    cashierId: string;
    cashierName: string;
    openedAt: string;
    openingCash: number;
    noteOpen: string;
  };
  summary: {
    openingCash: number;
    cashSalesTotal: number;
    nonCashSalesTotal: number;
    cashInTotal: number;
    cashOutTotal: number;
    cashRefundTotal: number;
    expectedCash: number;
    paidSalesCount: number;
  };
  updatedAt: number;
};

export type OfflineQueueStatus =
  | "pending"
  | "syncing"
  | "synced"
  | "failed"
  | "conflict";

export type OfflineQueueItem = {
  clientSaleId: string;
  userId: string;
  deviceId: string;
  clientReceiptNo: string;
  serverReceiptNo: string;
  serverSaleId: string;
  shiftId?: string;
  occurredAt: string; // ISO dengan offset lokal
  items: {
    productId: string;
    productName: string;
    qty: number;
    clientUnitPrice: number;
  }[];
  subtotal: number;
  cashReceived: number;
  change: number;
  status: OfflineQueueStatus;
  attempts: number;
  nextRetryAt: number;
  lastError: string;
  needsReview: boolean;
  reviewReason: string;
  createdAtMs: number;
};

export type OfflineMetaRow = {
  key: string;
  value: string;
};

class PosOfflineDatabase extends Dexie {
  products!: Table<OfflineProductRow, string>;
  categories!: Table<OfflineCategoryRow, string>;
  storeSettings!: Table<OfflineStoreSettingsRow, "current">;
  session!: Table<OfflineSessionRow, "current">;
  cart!: Table<OfflineCartRow, string>;
  salesQueue!: Table<OfflineQueueItem, string>;
  meta!: Table<OfflineMetaRow, string>;
  currentShift!: Table<OfflineShiftRow, "current">;

  constructor() {
    super("pos_kasir_offline_v1");
    this.version(1).stores({
      products: "id, categoryId, name",
      categories: "id, sortOrder",
      storeSettings: "key",
      session: "key",
      cart: "key",
      salesQueue: "clientSaleId, userId, status, occurredAt, createdAtMs",
      meta: "key",
    });
    this.version(2).stores({
      products: "id, categoryId, name",
      categories: "id, sortOrder",
      storeSettings: "key",
      session: "key",
      cart: "key",
      salesQueue: "clientSaleId, userId, status, occurredAt, createdAtMs",
      meta: "key",
      currentShift: "key",
    });
  }
}

export const offlineDb = new PosOfflineDatabase();

export const OFFLINE_SESSION_TTL_MS = 12 * 60 * 60 * 1000;
export const PRODUCTS_STALE_WARN_MS = 24 * 60 * 60 * 1000;

export function toLocalIsoWithOffset(d: Date = new Date()): string {
  const pad = (n: number) => String(Math.floor(Math.abs(n))).padStart(2, "0");
  const offsetMin = -d.getTimezoneOffset();
  const sign = offsetMin >= 0 ? "+" : "-";
  const hh = pad(offsetMin / 60);
  const mm = pad(offsetMin % 60);
  return (
    `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}` +
    `T${pad(d.getHours())}:${pad(d.getMinutes())}:${pad(d.getSeconds())}${sign}${hh}:${mm}`
  );
}

export async function getOrCreateDeviceId(): Promise<string> {
  const row = await offlineDb.meta.get("device_id");
  if (row?.value) return row.value;
  const id = crypto.randomUUID();
  await offlineDb.meta.put({ key: "device_id", value: id });
  return id;
}

export async function nextOfflineReceiptNo(now: Date = new Date()): Promise<string> {
  const y = now.getFullYear();
  const m = String(now.getMonth() + 1).padStart(2, "0");
  const d = String(now.getDate()).padStart(2, "0");
  const dayKey = `${y}${m}${d}`;
  const metaKey = `offline_seq:${dayKey}`;
  const seq = await offlineDb.transaction("rw", offlineDb.meta, async () => {
    const existing = await offlineDb.meta.get(metaKey);
    const next = (existing ? Number.parseInt(existing.value, 10) || 0 : 0) + 1;
    await offlineDb.meta.put({ key: metaKey, value: String(next) });
    return next;
  });
  return `OFF-1-${dayKey}-${String(seq).padStart(4, "0")}`;
}

export async function saveProductsCache(
  products: OfflineProductRow[],
  categories: OfflineCategoryRow[],
): Promise<void> {
  await offlineDb.transaction(
    "rw",
    offlineDb.products,
    offlineDb.categories,
    offlineDb.meta,
    async () => {
      await offlineDb.products.clear();
      await offlineDb.products.bulkPut(products);
      await offlineDb.categories.clear();
      await offlineDb.categories.bulkPut(categories);
      await offlineDb.meta.put({
        key: "products_last_sync_at",
        value: String(Date.now()),
      });
    },
  );
}

export async function loadProductsCache(): Promise<{
  products: OfflineProductRow[];
  categories: OfflineCategoryRow[];
  lastSyncAt: number | null;
}> {
  const [products, categories, meta] = await Promise.all([
    offlineDb.products.toArray(),
    offlineDb.categories.orderBy("sortOrder").toArray(),
    offlineDb.meta.get("products_last_sync_at"),
  ]);
  return {
    products,
    categories,
    lastSyncAt: meta ? Number.parseInt(meta.value, 10) || null : null,
  };
}

export async function saveSessionCache(employee: Employee): Promise<void> {
  await offlineDb.session.put({
    key: "current",
    employee,
    lastValidatedAt: Date.now(),
  });
}

export async function loadSessionCache(): Promise<OfflineSessionRow | null> {
  return (await offlineDb.session.get("current")) ?? null;
}

export async function clearSessionCache(): Promise<void> {
  await offlineDb.session.delete("current");
}

export async function saveCartCache(
  userId: string,
  items: CartItem[],
): Promise<void> {
  await offlineDb.cart.put({
    key: `user:${userId}`,
    items,
    updatedAt: Date.now(),
  });
}

export async function loadCartCache(userId: string): Promise<CartItem[]> {
  const row = await offlineDb.cart.get(`user:${userId}`);
  return row?.items ?? [];
}

let fallbackLockBusy = false;

/** Menjamin hanya satu tab/worker yang menjalankan sinkronisasi pada satu waktu. */
export async function withSyncLock(fn: () => Promise<void>): Promise<boolean> {
  if (typeof navigator !== "undefined" && navigator.locks?.request) {
    let ran = false;
    await navigator.locks.request(
      "pos-kasir-offline-sync",
      { ifAvailable: true },
      async (lock) => {
        if (!lock) return;
        ran = true;
        await fn();
      },
    );
    return ran;
  }
  if (fallbackLockBusy) return false;
  fallbackLockBusy = true;
  try {
    await fn();
    return true;
  } finally {
    fallbackLockBusy = false;
  }
}
