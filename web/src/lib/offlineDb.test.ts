import "fake-indexeddb/auto";
import { beforeEach, describe, expect, it } from "vitest";

import {
  loadCartCache,
  nextOfflineReceiptNo,
  offlineDb,
  saveCartCache,
} from "@/lib/offlineDb";

describe("offlineDb IndexedDB persistence", () => {
  beforeEach(async () => {
    await offlineDb.meta.clear();
    await offlineDb.cart.clear();
    await offlineDb.salesQueue.clear();
  });

  it("generates sequential offline receipt numbers", async () => {
    const day = new Date("2026-12-09T10:00:00+07:00");
    const r1 = await nextOfflineReceiptNo(day);
    const r2 = await nextOfflineReceiptNo(day);
    expect(r1).toBe("OFF-1-20261209-0001");
    expect(r2).toBe("OFF-1-20261209-0002");
  });

  it("isolates cart cache per userId", async () => {
    await saveCartCache("user-a", [
      {
        product: {
          $typeName: "pos.v1.Product",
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
        },
        qty: 2,
      },
    ]);
    await saveCartCache("user-b", []);

    const cartA = await loadCartCache("user-a");
    const cartB = await loadCartCache("user-b");
    expect(cartA).toHaveLength(1);
    expect(cartA[0].qty).toBe(2);
    expect(cartB).toHaveLength(0);
  });
});
