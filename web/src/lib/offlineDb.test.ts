import "fake-indexeddb/auto";
import Dexie from "dexie";
import { beforeEach, describe, expect, it } from "vitest";

import {
  clearStoreCache,
  inspectStoreSwitch,
  loadCartCache,
  loadProductsCache,
  loadSessionCache,
  loadShiftCache,
  loadStoreSettingsCache,
  nextOfflineReceiptNo,
  offlineDb,
  PosOfflineDatabase,
  saveCartCache,
  saveProductsCache,
  saveShiftCache,
  saveStoreSettingsCache,
  setLastActiveStoreId,
  summarizeOtherStoresHeldQueue,
} from "@/lib/offlineDb";

const sampleProduct = {
  $typeName: "pos.v1.Product" as const,
  id: "p1",
  name: "Kopi",
  price: 10000n,
  isActive: true,
  imageUrl: "",
  categoryId: "",
  trackStock: false,
  stockQuantity: 0,
  lowStockThreshold: 5,
  archivedAt: "",
  updatedAt: "",
};

describe("offlineDb IndexedDB scoping & migration", () => {
  beforeEach(async () => {
    await offlineDb.products.clear();
    await offlineDb.categories.clear();
    await offlineDb.storeSettings.clear();
    await offlineDb.session.clear();
    await offlineDb.currentShift.clear();
    await offlineDb.meta.clear();
    await offlineDb.cart.clear();
    await offlineDb.salesQueue.clear();
  });

  it("generates sequential offline receipt numbers per storeId", async () => {
    const day = new Date("2026-12-09T10:00:00+07:00");
    const r1 = await nextOfflineReceiptNo(1, day);
    const r2 = await nextOfflineReceiptNo(1, day);
    const s2r1 = await nextOfflineReceiptNo(2, day);
    expect(r1).toBe("OFF-1-20261209-0001");
    expect(r2).toBe("OFF-1-20261209-0002");
    expect(s2r1).toBe("OFF-2-20261209-0001");
  });

  it("isolates products, categories, settings, shift, and cart per storeId", async () => {
    await saveProductsCache(
      1,
      [
        {
          id: "prod-a",
          name: "Kopi A",
          price: 15000,
          imageUrl: "",
          categoryId: "cat-a",
          trackStock: false,
          stockQuantity: 0,
          lowStockThreshold: 5,
        },
      ],
      [{ id: "cat-a", name: "Minuman", sortOrder: 1 }],
    );
    await saveProductsCache(
      2,
      [
        {
          id: "prod-b",
          name: "Teh B",
          price: 12000,
          imageUrl: "",
          categoryId: "cat-b",
          trackStock: false,
          stockQuantity: 0,
          lowStockThreshold: 5,
        },
      ],
      [{ id: "cat-b", name: "Teh", sortOrder: 1 }],
    );

    const store1Products = await loadProductsCache(1);
    const store2Products = await loadProductsCache(2);
    expect(store1Products.products.map((p) => p.name)).toEqual(["Kopi A"]);
    expect(store2Products.products.map((p) => p.name)).toEqual(["Teh B"]);

    await saveStoreSettingsCache(
      1,
      { storeName: "Toko A", address: "Jl A", phone: "081", footerText: "Thx" },
      true,
    );
    await saveStoreSettingsCache(
      2,
      { storeName: "Toko B", address: "Jl B", phone: "082", footerText: "Ok" },
      false,
    );
    expect((await loadStoreSettingsCache(1))?.settings.storeName).toBe("Toko A");
    expect((await loadStoreSettingsCache(2))?.settings.storeName).toBe("Toko B");

    await saveShiftCache(
      1,
      "user-1",
      {
        id: "shift-1",
        cashierId: "user-1",
        cashierName: "Budi",
        openedAt: "2026-12-15T08:00:00Z",
        openingCash: 100000,
        noteOpen: "",
      },
      {
        openingCash: 100000,
        cashSalesTotal: 0,
        nonCashSalesTotal: 0,
        cashInTotal: 0,
        cashOutTotal: 0,
        cashRefundTotal: 0,
        expectedCash: 100000,
        paidSalesCount: 0,
      },
    );
    expect((await loadShiftCache(1, "user-1"))?.shift.id).toBe("shift-1");
    expect(await loadShiftCache(2, "user-1")).toBeNull();

    await saveCartCache(1, "user-a", [{ product: sampleProduct, qty: 2 }]);
    await saveCartCache(2, "user-a", []);
    expect(await loadCartCache(1, "user-a")).toHaveLength(1);
    expect(await loadCartCache(2, "user-a")).toHaveLength(0);
  });

  it("detects store switch with unsynced queue and never deletes unsynced items on clearStoreCache", async () => {
    await setLastActiveStoreId(1);
    await saveProductsCache(
      1,
      [
        {
          id: "prod-1",
          name: "Nasi Goreng",
          price: 20000,
          imageUrl: "",
          categoryId: "",
          trackStock: false,
          stockQuantity: 0,
          lowStockThreshold: 5,
        },
      ],
      [],
    );
    await offlineDb.salesQueue.put({
      clientSaleId: "sale-pending-1",
      storeId: 1,
      userId: "user-1",
      deviceId: "dev-1",
      clientReceiptNo: "OFF-1-20261215-0001",
      serverReceiptNo: "",
      serverSaleId: "",
      occurredAt: "2026-12-15T10:00:00+07:00",
      items: [
        {
          productId: "prod-1",
          productName: "Nasi Goreng",
          qty: 1,
          clientUnitPrice: 20000,
        },
      ],
      subtotal: 20000,
      cashReceived: 20000,
      change: 0,
      status: "pending",
      attempts: 0,
      nextRetryAt: 0,
      lastError: "",
      needsReview: false,
      reviewReason: "",
      createdAtMs: Date.now(),
    });

    const inspection = await inspectStoreSwitch(2);
    expect(inspection).toEqual({
      switched: true,
      previousStoreId: 1,
      unsyncedCount: 1,
    });

    await clearStoreCache(1);
    expect((await loadProductsCache(1)).products).toHaveLength(0);
    // Antrean pending tetap utuh, tidak terhapus oleh clearStoreCache.
    const remaining = await offlineDb.salesQueue.get("sale-pending-1");
    expect(remaining?.storeId).toBe(1);
    expect(remaining?.status).toBe("pending");

    // Ringkasan toko lain hanya mengembalikan jumlah & status > 7 hari (tanpa detail).
    const nowMs = Date.now();
    const freshSummary = await summarizeOtherStoresHeldQueue(2, nowMs);
    expect(freshSummary.count).toBe(1);
    expect(freshSummary.hasStaleOver7Days).toBe(false);

    const eightDaysLater = nowMs + 8 * 24 * 60 * 60 * 1000;
    const staleSummary = await summarizeOtherStoresHeldQueue(2, eightDaysLater);
    expect(staleSummary.count).toBe(1);
    expect(staleSummary.hasStaleOver7Days).toBe(true);
  });

  it("migrates legacy v2 singleton IndexedDB data to v3 storeId=1 without losing unsynced queue", async () => {
    const dbName = `pos_kasir_migration_test_${Date.now()}`;
    const legacy = new Dexie(dbName);
    legacy.version(2).stores({
      products: "id, categoryId, name",
      categories: "id, sortOrder",
      storeSettings: "key",
      session: "key",
      cart: "key",
      salesQueue: "clientSaleId, userId, status, occurredAt, createdAtMs",
      meta: "key",
      currentShift: "key",
    });

    await legacy.open();
    await legacy.table("products").put({
      id: "legacy-prod",
      name: "Es Teh",
      price: 5000,
      imageUrl: "",
      categoryId: "legacy-cat",
      trackStock: false,
      stockQuantity: 0,
      lowStockThreshold: 5,
    });
    await legacy.table("categories").put({
      id: "legacy-cat",
      name: "Minuman",
      sortOrder: 1,
    });
    await legacy.table("storeSettings").put({
      key: "current",
      settings: {
        storeName: "Toko Lama",
        address: "Jl Lama",
        phone: "0800",
        footerText: "Makasih",
      },
      stockFeatureEnabled: true,
      updatedAt: 1000,
    });
    await legacy.table("currentShift").put({
      key: "current",
      userId: "u-legacy",
      shift: {
        id: "sh-legacy",
        cashierId: "u-legacy",
        cashierName: "Kasir Lama",
        openedAt: "2026-12-15T07:00:00Z",
        openingCash: 50000,
        noteOpen: "",
      },
      summary: {
        openingCash: 50000,
        cashSalesTotal: 0,
        nonCashSalesTotal: 0,
        cashInTotal: 0,
        cashOutTotal: 0,
        cashRefundTotal: 0,
        expectedCash: 50000,
        paidSalesCount: 0,
      },
      updatedAt: 1000,
    });
    await legacy.table("cart").put({
      key: "user:u-legacy",
      items: [{ product: sampleProduct, qty: 3 }],
      updatedAt: 1000,
    });
    await legacy.table("session").put({
      key: "current",
      employee: {
        id: "u-legacy",
        name: "Owner Lama",
        email: "owner@toko1.test",
        phone: "",
        role: "owner",
        status: "active",
        avatarUrl: "",
      },
      lastValidatedAt: 2000,
    });
    await legacy.table("salesQueue").put({
      clientSaleId: "legacy-sale-1",
      userId: "u-legacy",
      deviceId: "dev-legacy",
      clientReceiptNo: "OFF-1-20261215-0001",
      serverReceiptNo: "",
      serverSaleId: "",
      occurredAt: "2026-12-15T09:00:00+07:00",
      items: [
        {
          productId: "legacy-prod",
          productName: "Es Teh",
          qty: 2,
          clientUnitPrice: 5000,
        },
      ],
      subtotal: 10000,
      cashReceived: 10000,
      change: 0,
      status: "pending",
      attempts: 0,
      nextRetryAt: 0,
      lastError: "",
      needsReview: false,
      reviewReason: "",
      createdAtMs: 1000,
    });
    await legacy.table("meta").put({
      key: "products_last_sync_at",
      value: "123456",
    });
    legacy.close();

    // Buka ulang dengan skema v3 -> migrasi otomatis berjalan.
    const upgraded = new PosOfflineDatabase(dbName);
    await upgraded.open();
    try {
      // Singleton "current" lama sudah dihapus.
      expect(await upgraded.storeSettings.get("current")).toBeUndefined();
      expect(await upgraded.currentShift.get("current")).toBeUndefined();
      expect(await upgraded.session.get("current")).toBeUndefined();

      // Data berhasil dipindah ke storeId = 1.
      const prods = await loadProductsCache(1, upgraded);
      expect(prods.products).toHaveLength(1);
      expect(prods.products[0].storeId).toBe(1);
      expect(prods.lastSyncAt).toBe(123456);

      const settings = await loadStoreSettingsCache(1, upgraded);
      expect(settings?.settings.storeName).toBe("Toko Lama");

      const shift = await loadShiftCache(1, "u-legacy", upgraded);
      expect(shift?.shift.id).toBe("sh-legacy");

      const cart = await loadCartCache(1, "u-legacy", upgraded);
      expect(cart).toHaveLength(1);
      expect(cart[0].qty).toBe(3);

      const sess = await loadSessionCache(upgraded);
      expect(sess?.storeId).toBe(1);
      expect(sess?.employee.storeId).toBe(1);

      // Antrean transaksi offline Toko #1 tetap utuh dan bertanda storeId = 1.
      const queued = await upgraded.salesQueue.get("legacy-sale-1");
      expect(queued?.storeId).toBe(1);
      expect(queued?.status).toBe("pending");
      expect(queued?.subtotal).toBe(10000);

      // Login toko lain (storeId=2) langsung mendeteksi konflik antrean Toko #1.
      const switchCheck = await inspectStoreSwitch(2, upgraded);
      expect(switchCheck).toEqual({
        switched: true,
        previousStoreId: 1,
        unsyncedCount: 1,
      });
    } finally {
      upgraded.close();
      await Dexie.delete(dbName);
    }
  });
});
