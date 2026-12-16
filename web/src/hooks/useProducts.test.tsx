// @vitest-environment jsdom
import "fake-indexeddb/auto";
import { act, renderHook, waitFor } from "@testing-library/react";
import { beforeEach, describe, expect, it, vi } from "vitest";

const listProductsMock = vi.fn();
const listProductCategoriesMock = vi.fn();

vi.mock("@/api", () => ({
  productClient: {
    listProducts: (...args: unknown[]) => listProductsMock(...args),
    listProductCategories: (...args: unknown[]) =>
      listProductCategoriesMock(...args),
  },
}));

vi.mock("@/hooks/useAuth", () => ({
  useAuth: () => ({
    employee: {
      id: "emp-1",
      storeId: 1,
      name: "Owner 1",
      email: "owner1@test.local",
      phone: "",
      role: "owner",
      status: "active",
      avatarUrl: "",
    },
  }),
}));

import { clearProductsMemoryCache, useProducts } from "@/hooks/useProducts";
import { loadProductsCache, offlineDb, saveProductsCache } from "@/lib/offlineDb";

describe("useProducts category storeId isolation & cache sync", () => {
  beforeEach(async () => {
    clearProductsMemoryCache();
    listProductsMock.mockReset();
    listProductCategoriesMock.mockReset();
    await offlineDb.products.clear();
    await offlineDb.categories.clear();
    await offlineDb.meta.clear();
  });

  it("only returns active storeId categories from IndexedDB and removes deleted categories on sync/reload", async () => {
    // Seed IndexedDB dengan kategori milik 2 toko berbeda (storeId 1 & storeId 2).
    await saveProductsCache(
      1,
      [],
      [
        { id: "cat-1a", name: "Makanan", sortOrder: 1 },
        { id: "cat-1b", name: "Minuman", sortOrder: 2 },
        { id: "cat-1c", name: "Camilan", sortOrder: 3 },
      ],
    );
    await saveProductsCache(
      2,
      [],
      [
        { id: "cat-2a", name: "Makanan Toko 2", sortOrder: 1 },
        { id: "cat-2b", name: "Minuman Toko 2", sortOrder: 2 },
      ],
    );

    // Server mengembalikan hanya 2 kategori untuk Toko #1 (Camilan sudah dihapus di server).
    listProductsMock.mockResolvedValue({ products: [] });
    listProductCategoriesMock.mockResolvedValueOnce({
      categories: [
        {
          $typeName: "pos.v1.ProductCategory",
          id: "cat-1a",
          name: "Makanan",
          sortOrder: 1,
          productCount: 0,
        },
        {
          $typeName: "pos.v1.ProductCategory",
          id: "cat-1b",
          name: "Minuman",
          sortOrder: 2,
          productCount: 0,
        },
      ],
    });

    const { result } = renderHook(() => useProducts());

    await waitFor(() => {
      expect(result.current.isLoading).toBe(false);
    });

    // Hanya kategori Toko #1 yang masih ada di server; tidak boleh ada kategori Toko #2 maupun Camilan lama.
    expect(result.current.categories.map((c) => c.id)).toEqual([
      "cat-1a",
      "cat-1b",
    ]);

    // Cache IndexedDB Toko #1 harus sudah menghapus cat-1c, sementara Toko #2 tetap terisolasi.
    await waitFor(async () => {
      const cached1 = await loadProductsCache(1);
      expect(cached1.categories.map((c) => c.id)).toEqual(["cat-1a", "cat-1b"]);
    });
    const cached2 = await loadProductsCache(2);
    expect(cached2.categories.map((c) => c.id)).toEqual(["cat-2a", "cat-2b"]);

    // Saat reload() dan semua kategori Toko #1 dihapus di server ([]), state dan cache wajib ikut kosong!
    listProductCategoriesMock.mockResolvedValueOnce({ categories: [] });
    await act(async () => {
      await result.current.reload();
    });

    expect(result.current.categories).toEqual([]);
    const cached1AfterEmpty = await loadProductsCache(1);
    expect(cached1AfterEmpty.categories).toEqual([]);
  });
});
