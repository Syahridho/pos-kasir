import Dexie, { type Table } from "dexie";

import type { Employee } from "@/lib/auth";
import type { CartItem } from "@/lib/cart";
import type { StoreReceiptSettingsData } from "@/lib/receiptEscPos";

export const LEGACY_DEFAULT_STORE_ID = 1;

export type OfflineProductRow = {
  id: string;
  storeId: number;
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
  storeId: number;
  name: string;
  sortOrder: number;
};

export type OfflineStoreSettingsRow = {
  key: string; // store:<storeId>
  storeId: number;
  settings: StoreReceiptSettingsData;
  stockFeatureEnabled: boolean;
  updatedAt: number;
};

export type OfflineSessionRow = {
  key: string; // store:<storeId>
  storeId: number;
  employee: Employee;
  lastValidatedAt: number;
};

export type OfflineCartRow = {
  key: string; // store:<storeId>:user:<userId>
  storeId: number;
  userId: string;
  items: CartItem[];
  updatedAt: number;
};

export type OfflineShiftRow = {
  key: string; // store:<storeId>:user:<userId>
  storeId: number;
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
  storeId: number;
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

export function storeSettingsKey(storeId: number): string {
  return `store:${storeId}`;
}

export function sessionKey(storeId: number): string {
  return `store:${storeId}`;
}

export function cartKey(storeId: number, userId: string): string {
  return `store:${storeId}:user:${userId}`;
}

export function shiftKey(storeId: number, userId: string): string {
  return `store:${storeId}:user:${userId}`;
}

export function productsLastSyncMetaKey(storeId: number): string {
  return `products_last_sync_at:${storeId}`;
}

export const LAST_ACTIVE_STORE_META_KEY = "last_active_store_id";
export const ACTIVE_SESSION_META_KEY = "active_session_key";

export class PosOfflineDatabase extends Dexie {
  products!: Table<OfflineProductRow, string>;
  categories!: Table<OfflineCategoryRow, string>;
  storeSettings!: Table<OfflineStoreSettingsRow, string>;
  session!: Table<OfflineSessionRow, string>;
  cart!: Table<OfflineCartRow, string>;
  salesQueue!: Table<OfflineQueueItem, string>;
  meta!: Table<OfflineMetaRow, string>;
  currentShift!: Table<OfflineShiftRow, string>;

  constructor(name = "pos_kasir_offline_v1") {
    super(name);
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
    this.version(3)
      .stores({
        products: "id, storeId, categoryId, name",
        categories: "id, storeId, sortOrder",
        storeSettings: "key, storeId",
        session: "key, storeId",
        cart: "key, storeId, userId",
        salesQueue:
          "clientSaleId, storeId, userId, [storeId+userId], status, occurredAt, createdAtMs",
        meta: "key",
        currentShift: "key, storeId, userId",
      })
      .upgrade(async (tx) => {
        const defaultSid = LEGACY_DEFAULT_STORE_ID;

        // 1. Produk & kategori lama -> milik Toko #1.
        await tx
          .table("products")
          .toCollection()
          .modify((row: Partial<OfflineProductRow>) => {
            if (!row.storeId) row.storeId = defaultSid;
          });
        await tx
          .table("categories")
          .toCollection()
          .modify((row: Partial<OfflineCategoryRow>) => {
            if (!row.storeId) row.storeId = defaultSid;
          });

        // 2. Antrean transaksi offline lama -> pertahankan utuh milik Toko #1.
        await tx
          .table("salesQueue")
          .toCollection()
          .modify((row: Partial<OfflineQueueItem>) => {
            if (!row.storeId) row.storeId = defaultSid;
          });

        // 3. storeSettings singleton "current" -> "store:1".
        const settingsTbl = tx.table("storeSettings");
        const legacySettings = await settingsTbl.get("current");
        if (legacySettings) {
          await settingsTbl.put({
            ...legacySettings,
            key: storeSettingsKey(defaultSid),
            storeId: defaultSid,
          });
          await settingsTbl.delete("current");
        }

        // 4. currentShift singleton "current" -> "store:1:user:<userId>".
        const shiftTbl = tx.table("currentShift");
        const legacyShift = await shiftTbl.get("current");
        if (legacyShift) {
          const uid = String(legacyShift.userId ?? "");
          if (uid) {
            await shiftTbl.put({
              ...legacyShift,
              key: shiftKey(defaultSid, uid),
              storeId: defaultSid,
              userId: uid,
            });
          }
          await shiftTbl.delete("current");
        }

        // 5. cart "user:<id>" -> "store:1:user:<id>".
        const cartTbl = tx.table("cart");
        const allCarts = await cartTbl.toArray();
        for (const c of allCarts) {
          if (typeof c.key === "string" && c.key.startsWith("user:")) {
            const uid = c.key.slice("user:".length);
            await cartTbl.put({
              ...c,
              key: cartKey(defaultSid, uid),
              storeId: defaultSid,
              userId: uid,
            });
            await cartTbl.delete(c.key);
          }
        }

        // 6. session singleton "current" -> "store:<sid>" + meta penunjuk.
        const metaTbl = tx.table("meta");
        const sessionTbl = tx.table("session");
        const legacySession = await sessionTbl.get("current");
        if (legacySession) {
          const sid = Number(legacySession.employee?.storeId) || defaultSid;
          const nextKey = sessionKey(sid);
          await sessionTbl.put({
            ...legacySession,
            key: nextKey,
            storeId: sid,
            employee: {
              ...legacySession.employee,
              storeId: sid,
            },
          });
          await sessionTbl.delete("current");
          await metaTbl.put({ key: ACTIVE_SESSION_META_KEY, value: nextKey });
          await metaTbl.put({
            key: LAST_ACTIVE_STORE_META_KEY,
            value: String(sid),
          });
        } else {
          // Jika ada antrean atau cache lama tanpa sesi aktif, tandai Toko #1 sebagai toko terakhir.
          const hasLegacyQueue = (await tx.table("salesQueue").count()) > 0;
          const hasLegacyProducts = (await tx.table("products").count()) > 0;
          if (hasLegacyQueue || hasLegacyProducts || legacySettings) {
            await metaTbl.put({
              key: LAST_ACTIVE_STORE_META_KEY,
              value: String(defaultSid),
            });
          }
        }

        // 7. Meta lama (products_last_sync_at & offline_seq:<day>).
        const legacySync = await metaTbl.get("products_last_sync_at");
        if (legacySync) {
          await metaTbl.put({
            key: productsLastSyncMetaKey(defaultSid),
            value: legacySync.value,
          });
          await metaTbl.delete("products_last_sync_at");
        }
        const allMeta = await metaTbl.toArray();
        for (const m of allMeta) {
          if (
            typeof m.key === "string" &&
            m.key.startsWith("offline_seq:") &&
            m.key.split(":").length === 2
          ) {
            const dayKey = m.key.slice("offline_seq:".length);
            await metaTbl.put({
              key: `offline_seq:${defaultSid}:${dayKey}`,
              value: m.value,
            });
            await metaTbl.delete(m.key);
          }
        }
      });
  }
}

export const offlineDb = new PosOfflineDatabase();

export const OFFLINE_SESSION_TTL_MS = 12 * 60 * 60 * 1000;
export const PRODUCTS_STALE_WARN_MS = 24 * 60 * 60 * 1000;
export const HELD_QUEUE_STALE_MS = 7 * 24 * 60 * 60 * 1000;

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

export async function getOrCreateDeviceId(
  db: PosOfflineDatabase = offlineDb,
): Promise<string> {
  const row = await db.meta.get("device_id");
  if (row?.value) return row.value;
  const id = crypto.randomUUID();
  await db.meta.put({ key: "device_id", value: id });
  return id;
}

export async function nextOfflineReceiptNo(
  storeId: number,
  now: Date = new Date(),
  db: PosOfflineDatabase = offlineDb,
): Promise<string> {
  const y = now.getFullYear();
  const m = String(now.getMonth() + 1).padStart(2, "0");
  const d = String(now.getDate()).padStart(2, "0");
  const dayKey = `${y}${m}${d}`;
  const metaKey = `offline_seq:${storeId}:${dayKey}`;
  const seq = await db.transaction("rw", db.meta, async () => {
    const existing = await db.meta.get(metaKey);
    const next = (existing ? Number.parseInt(existing.value, 10) || 0 : 0) + 1;
    await db.meta.put({ key: metaKey, value: String(next) });
    return next;
  });
  return `OFF-${storeId}-${dayKey}-${String(seq).padStart(4, "0")}`;
}

export async function saveProductsCache(
  storeId: number,
  products: Omit<OfflineProductRow, "storeId">[],
  categories: Omit<OfflineCategoryRow, "storeId">[],
  db: PosOfflineDatabase = offlineDb,
): Promise<void> {
  await db.transaction("rw", db.products, db.categories, db.meta, async () => {
    await db.products.where("storeId").equals(storeId).delete();
    await db.products.bulkPut(products.map((p) => ({ ...p, storeId })));
    await db.categories.where("storeId").equals(storeId).delete();
    await db.categories.bulkPut(categories.map((c) => ({ ...c, storeId })));
    await db.meta.put({
      key: productsLastSyncMetaKey(storeId),
      value: String(Date.now()),
    });
  });
}

export async function loadProductsCache(
  storeId: number,
  db: PosOfflineDatabase = offlineDb,
): Promise<{
  products: OfflineProductRow[];
  categories: OfflineCategoryRow[];
  lastSyncAt: number | null;
}> {
  const [productsRaw, categoriesRaw, meta] = await Promise.all([
    db.products.where("storeId").equals(storeId).toArray(),
    db.categories.where("storeId").equals(storeId).toArray(),
    db.meta.get(productsLastSyncMetaKey(storeId)),
  ]);
  const products = productsRaw.filter((p) => p.storeId === storeId);
  const categories = categoriesRaw
    .filter((c) => c.storeId === storeId)
    .sort((a, b) => a.sortOrder - b.sortOrder);
  return {
    products,
    categories,
    lastSyncAt: meta ? Number.parseInt(meta.value, 10) || null : null,
  };
}

export async function saveStoreSettingsCache(
  storeId: number,
  settings: StoreReceiptSettingsData,
  stockFeatureEnabled: boolean,
  db: PosOfflineDatabase = offlineDb,
): Promise<void> {
  await db.storeSettings.put({
    key: storeSettingsKey(storeId),
    storeId,
    settings,
    stockFeatureEnabled,
    updatedAt: Date.now(),
  });
}

export async function loadStoreSettingsCache(
  storeId: number,
  db: PosOfflineDatabase = offlineDb,
): Promise<OfflineStoreSettingsRow | null> {
  return (await db.storeSettings.get(storeSettingsKey(storeId))) ?? null;
}

export async function saveShiftCache(
  storeId: number,
  userId: string,
  shift: OfflineShiftRow["shift"],
  summary: OfflineShiftRow["summary"],
  db: PosOfflineDatabase = offlineDb,
): Promise<void> {
  await db.currentShift.put({
    key: shiftKey(storeId, userId),
    storeId,
    userId,
    shift,
    summary,
    updatedAt: Date.now(),
  });
}

export async function loadShiftCache(
  storeId: number,
  userId: string,
  db: PosOfflineDatabase = offlineDb,
): Promise<OfflineShiftRow | null> {
  return (await db.currentShift.get(shiftKey(storeId, userId))) ?? null;
}

export async function clearShiftCache(
  storeId: number,
  userId: string,
  db: PosOfflineDatabase = offlineDb,
): Promise<void> {
  await db.currentShift.delete(shiftKey(storeId, userId));
}

export async function saveSessionCache(
  employee: Employee,
  db: PosOfflineDatabase = offlineDb,
): Promise<void> {
  const key = sessionKey(employee.storeId);
  await db.transaction("rw", db.session, db.meta, async () => {
    await db.session.put({
      key,
      storeId: employee.storeId,
      employee,
      lastValidatedAt: Date.now(),
    });
    await db.meta.put({ key: ACTIVE_SESSION_META_KEY, value: key });
    await db.meta.put({
      key: LAST_ACTIVE_STORE_META_KEY,
      value: String(employee.storeId),
    });
  });
}

export async function loadSessionCache(
  db: PosOfflineDatabase = offlineDb,
): Promise<OfflineSessionRow | null> {
  const activeKey = await db.meta.get(ACTIVE_SESSION_META_KEY);
  if (!activeKey?.value) return null;
  return (await db.session.get(activeKey.value)) ?? null;
}

export async function clearSessionCache(
  db: PosOfflineDatabase = offlineDb,
): Promise<void> {
  await db.transaction("rw", db.session, db.meta, async () => {
    const activeKey = await db.meta.get(ACTIVE_SESSION_META_KEY);
    if (activeKey?.value) {
      await db.session.delete(activeKey.value);
    }
    await db.meta.delete(ACTIVE_SESSION_META_KEY);
  });
}

export async function saveCartCache(
  storeId: number,
  userId: string,
  items: CartItem[],
  db: PosOfflineDatabase = offlineDb,
): Promise<void> {
  await db.cart.put({
    key: cartKey(storeId, userId),
    storeId,
    userId,
    items,
    updatedAt: Date.now(),
  });
}

export async function loadCartCache(
  storeId: number,
  userId: string,
  db: PosOfflineDatabase = offlineDb,
): Promise<CartItem[]> {
  const row = await db.cart.get(cartKey(storeId, userId));
  return row?.items ?? [];
}

export async function getLastActiveStoreId(
  db: PosOfflineDatabase = offlineDb,
): Promise<number | null> {
  const row = await db.meta.get(LAST_ACTIVE_STORE_META_KEY);
  if (!row?.value) return null;
  const parsed = Number.parseInt(row.value, 10);
  return Number.isFinite(parsed) && parsed > 0 ? parsed : null;
}

export async function setLastActiveStoreId(
  storeId: number,
  db: PosOfflineDatabase = offlineDb,
): Promise<void> {
  await db.meta.put({
    key: LAST_ACTIVE_STORE_META_KEY,
    value: String(storeId),
  });
}

export async function countUnsyncedQueueForStore(
  storeId: number,
  db: PosOfflineDatabase = offlineDb,
): Promise<number> {
  const rows = await db.salesQueue.where("storeId").equals(storeId).toArray();
  return rows.filter((r) => r.status !== "synced").length;
}

export type OtherStoresHeldSummary = {
  count: number;
  oldestCreatedAtMs: number | null;
  hasStaleOver7Days: boolean;
};

/**
 * Menghitung ringkasan agregat antrean offline milik toko LAIN yang tertahan di
 * perangkat ini. Sengaja HANYA mengembalikan jumlah & umur tertua — tidak pernah
 * membocorkan rincian transaksi, nominal, produk, atau nama toko lain.
 */
export async function summarizeOtherStoresHeldQueue(
  currentStoreId: number,
  nowMs: number = Date.now(),
  db: PosOfflineDatabase = offlineDb,
): Promise<OtherStoresHeldSummary> {
  const rows = await db.salesQueue
    .where("storeId")
    .notEqual(currentStoreId)
    .toArray();
  let count = 0;
  let oldestCreatedAtMs: number | null = null;
  for (const r of rows) {
    if (r.storeId !== currentStoreId && r.status !== "synced") {
      count += 1;
      if (oldestCreatedAtMs === null || r.createdAtMs < oldestCreatedAtMs) {
        oldestCreatedAtMs = r.createdAtMs;
      }
    }
  }
  return {
    count,
    oldestCreatedAtMs,
    hasStaleOver7Days:
      oldestCreatedAtMs !== null && nowMs - oldestCreatedAtMs > HELD_QUEUE_STALE_MS,
  };
}

export type StoreSwitchInspection = {
  switched: boolean;
  previousStoreId: number | null;
  unsyncedCount: number;
};

/**
 * Memeriksa apakah pengguna yang baru login berasal dari toko berbeda dibanding
 * toko terakhir di perangkat, dan menghitung antrean offline yang belum tersinkron.
 */
export async function inspectStoreSwitch(
  incomingStoreId: number,
  db: PosOfflineDatabase = offlineDb,
): Promise<StoreSwitchInspection> {
  const previousStoreId = await getLastActiveStoreId(db);
  if (!previousStoreId || previousStoreId === incomingStoreId) {
    return { switched: false, previousStoreId: null, unsyncedCount: 0 };
  }
  const unsyncedCount = await countUnsyncedQueueForStore(previousStoreId, db);
  return { switched: true, previousStoreId, unsyncedCount };
}

/**
 * Menghapus data cache milik satu toko (produk, kategori, pengaturan, shift,
 * keranjang, sesi, dan riwayat antrean yang sudah tersinkron).
 * Antrean yang belum tersinkron TIDAK pernah dihapus oleh fungsi ini.
 */
export async function clearStoreCache(
  storeId: number,
  db: PosOfflineDatabase = offlineDb,
): Promise<void> {
  await db.transaction(
    "rw",
    [
      db.products,
      db.categories,
      db.storeSettings,
      db.currentShift,
      db.cart,
      db.session,
      db.salesQueue,
      db.meta,
    ],
    async () => {
      await db.products.where("storeId").equals(storeId).delete();
      await db.categories.where("storeId").equals(storeId).delete();
      await db.storeSettings.delete(storeSettingsKey(storeId));
      await db.currentShift.where("storeId").equals(storeId).delete();
      await db.cart.where("storeId").equals(storeId).delete();
      await db.session.delete(sessionKey(storeId));
      await db.meta.delete(productsLastSyncMetaKey(storeId));

      const syncedIds = (
        await db.salesQueue.where("storeId").equals(storeId).toArray()
      )
        .filter((r) => r.status === "synced")
        .map((r) => r.clientSaleId);
      if (syncedIds.length > 0) {
        await db.salesQueue.bulkDelete(syncedIds);
      }
    },
  );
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
