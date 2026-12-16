import { useCallback, useEffect, useState } from "react";

import { productClient } from "@/api";
import type { Product, ProductCategory } from "@/gen/pos/v1/product_pb";
import { useAuth } from "@/hooks/useAuth";
import {
  loadProductsCache,
  PRODUCTS_STALE_WARN_MS,
  saveProductsCache,
} from "@/lib/offlineDb";
import { errorText } from "@/lib/pos";

const MEM_STALE_MS = 60_000;

let memStoreId: number | null = null;
let memProducts: Product[] | null = null;
let memCategories: ProductCategory[] = [];
let memFetchedAt = 0;
let inFlightProducts: Promise<[Product[], ProductCategory[] | null]> | null =
  null;

export function clearProductsMemoryCache() {
  memStoreId = null;
  memProducts = null;
  memCategories = [];
  memFetchedAt = 0;
  inFlightProducts = null;
}

/**
 * Memperbarui cache memori produk & kategori (dipakai setelah mutasi di /produk)
 * agar halaman Kasir langsung menampilkan item baru tanpa refresh.
 */
export function updateProductsMemoryCache(
  storeId: number,
  products: Product[],
  categories: ProductCategory[],
) {
  memStoreId = storeId;
  memProducts = products;
  memCategories = categories;
  memFetchedAt = Date.now();
  inFlightProducts = null;
}

const fetchProducts = () =>
  productClient.listProducts({}).then((res) => res.products);

const fetchCategoriesSafe = async (): Promise<ProductCategory[] | null> => {
  try {
    const res = await productClient.listProductCategories({});
    // Deduplikasi defensif berdasarkan ID kategori.
    const seen = new Set<string>();
    return res.categories.filter((c) => {
      if (seen.has(c.id)) return false;
      seen.add(c.id);
      return true;
    });
  } catch {
    return null;
  }
};

function fetchProductsDedup(
  storeId: number,
  force = false,
): Promise<[Product[], ProductCategory[] | null]> {
  if (!force && inFlightProducts && memStoreId === storeId) {
    return inFlightProducts;
  }
  memStoreId = storeId;
  inFlightProducts = Promise.all([fetchProducts(), fetchCategoriesSafe()])
    .then(([list, cats]) => {
      if (memStoreId === storeId) {
        memProducts = list;
        if (cats !== null) {
          memCategories = cats;
        }
        memFetchedAt = Date.now();
      }
      return [list, cats] as [Product[], ProductCategory[] | null];
    })
    .finally(() => {
      inFlightProducts = null;
    });
  return inFlightProducts;
}

function mapCachedProducts(
  rows: Awaited<ReturnType<typeof loadProductsCache>>["products"],
): Product[] {
  return rows.map((r) => ({
    $typeName: "pos.v1.Product",
    id: r.id,
    name: r.name,
    price: BigInt(r.price),
    isActive: true,
    imageUrl: r.imageUrl,
    categoryId: r.categoryId,
    trackStock: r.trackStock,
    stockQuantity: r.stockQuantity,
    lowStockThreshold: r.lowStockThreshold,
    archivedAt: "",
    updatedAt: "",
  }));
}

function mapCachedCategories(
  rows: Awaited<ReturnType<typeof loadProductsCache>>["categories"],
): ProductCategory[] {
  return rows.map((c) => ({
    $typeName: "pos.v1.ProductCategory",
    id: c.id,
    name: c.name,
    sortOrder: c.sortOrder,
    productCount: 0,
  }));
}

async function persistProducts(
  storeId: number,
  list: Product[],
  cats: ProductCategory[],
) {
  await saveProductsCache(
    storeId,
    list.map((p) => ({
      id: p.id,
      name: p.name,
      price: Number(p.price),
      imageUrl: p.imageUrl,
      categoryId: p.categoryId,
      trackStock: p.trackStock,
      stockQuantity: p.stockQuantity,
      lowStockThreshold: p.lowStockThreshold,
    })),
    cats.map((c) => ({
      id: c.id,
      name: c.name,
      sortOrder: c.sortOrder,
    })),
  ).catch(() => {});
}

export function useProducts() {
  const { employee } = useAuth();
  const storeId = employee?.storeId ?? null;
  const hasMatchingMem = storeId !== null && memStoreId === storeId && memProducts !== null;

  const [products, setProducts] = useState<Product[]>(() =>
    hasMatchingMem ? (memProducts ?? []) : [],
  );
  const [categories, setCategories] = useState<ProductCategory[]>(() =>
    hasMatchingMem ? memCategories : [],
  );
  const [isLoading, setIsLoading] = useState(() => !hasMatchingMem);
  const [error, setError] = useState<string | null>(null);
  const [lastSyncAt, setLastSyncAt] = useState<number | null>(() =>
    hasMatchingMem && memFetchedAt > 0 ? memFetchedAt : null,
  );

  useEffect(() => {
    if (!storeId) {
      setProducts([]);
      setCategories([]);
      setIsLoading(false);
      return;
    }

    let active = true;

    if (
      memStoreId === storeId &&
      memProducts !== null &&
      Date.now() - memFetchedAt < MEM_STALE_MS
    ) {
      setProducts(memProducts);
      setCategories(memCategories);
      setIsLoading(false);
      return () => {
        active = false;
      };
    }

    if (memStoreId !== storeId) {
      memProducts = null;
      memCategories = [];
      memFetchedAt = 0;
      setProducts([]);
      setCategories([]);
      setIsLoading(true);
    }

    if (memProducts === null) {
      loadProductsCache(storeId)
        .then((cached) => {
          if (!active || cached.products.length === 0) return;
          setProducts(mapCachedProducts(cached.products));
          setCategories(mapCachedCategories(cached.categories));
          setLastSyncAt(cached.lastSyncAt);
          setIsLoading(false);
        })
        .catch(() => {});
    }

    fetchProductsDedup(storeId, false)
      .then(([list, cats]) => {
        if (!active) return;
        setProducts(list);
        const nextCats = cats ?? [];
        if (cats !== null) {
          setCategories(cats);
        }
        setError(null);
        setLastSyncAt(Date.now());
        if (cats !== null) {
          void persistProducts(storeId, list, nextCats);
        }
      })
      .catch(async (e: unknown) => {
        if (!active) return;
        const cached = await loadProductsCache(storeId).catch(() => null);
        if (cached && cached.products.length > 0 && active) {
          setProducts(mapCachedProducts(cached.products));
          setCategories(mapCachedCategories(cached.categories));
          setLastSyncAt(cached.lastSyncAt);
          setError(null);
        } else if (active) {
          setError(errorText(e));
        }
      })
      .finally(() => {
        if (active) setIsLoading(false);
      });
    return () => {
      active = false;
    };
  }, [storeId]);

  /** Muat ulang setelah menyimpan produk; daftar lama tetap tampil selama proses. */
  const reload = useCallback(async () => {
    if (!storeId) return;
    const [list, cats] = await fetchProductsDedup(storeId, true);
    setProducts(list);
    if (cats !== null) {
      setCategories(cats);
      await persistProducts(storeId, list, cats);
    }
    setError(null);
    setLastSyncAt(Date.now());
  }, [storeId]);

  /** Coba lagi dari keadaan gagal memuat. */
  const retryLoad = useCallback(async () => {
    if (!storeId) return;
    try {
      const [list, cats] = await fetchProductsDedup(storeId, true);
      setProducts(list);
      if (cats !== null) {
        setCategories(cats);
        await persistProducts(storeId, list, cats);
      }
      setError(null);
      setLastSyncAt(Date.now());
    } catch (e) {
      setError(errorText(e));
    }
  }, [storeId]);

  const isStale =
    lastSyncAt !== null && Date.now() - lastSyncAt > PRODUCTS_STALE_WARN_MS;

  return {
    products,
    categories,
    isLoading,
    error,
    lastSyncAt,
    isStale,
    reload,
    retryLoad,
  };
}
