import { describe, expect, it } from "vitest";

import type { Product } from "@/gen/pos/v1/product_pb";
import {
  ALL_CATEGORIES,
  countProductsByCategory,
  filterProductsByCategory,
} from "@/lib/productFilter";

function makeProduct(id: string, name: string, categoryId: string): Product {
  return {
    $typeName: "pos.v1.Product",
    id,
    name,
    price: 10000n,
    isActive: true,
    imageUrl: "",
    categoryId,
    trackStock: false,
    stockQuantity: 0,
    lowStockThreshold: 5,
    archivedAt: "",
    updatedAt: "",
  };
}

describe("productFilter", () => {
  const items = [
    { product: makeProduct("1", "Nasi Goreng", "cat-makanan") },
    { product: makeProduct("2", "Es Teh", "cat-minuman") },
    { product: makeProduct("3", "Keripik", "") },
  ];

  it("mengembalikan semua produk saat filter 'all'", () => {
    const res = filterProductsByCategory(items, ALL_CATEGORIES);
    expect(res).toHaveLength(3);
  });

  it("menyaring produk sesuai kategori yang dipilih", () => {
    const res = filterProductsByCategory(items, "cat-minuman");
    expect(res).toHaveLength(1);
    expect(res[0].product.name).toBe("Es Teh");
  });

  it("produk tanpa kategori hanya tampil di 'Semua'", () => {
    expect(filterProductsByCategory(items, "cat-makanan")).toHaveLength(1);
    expect(filterProductsByCategory(items, ALL_CATEGORIES)).toHaveLength(3);
  });

  it("menghitung jumlah produk per kategori dengan benar", () => {
    const counts = countProductsByCategory(items.map((i) => i.product));
    expect(counts.get("cat-makanan")).toBe(1);
    expect(counts.get("cat-minuman")).toBe(1);
    expect(counts.get("cat-camilan")).toBeUndefined();
  });
});
