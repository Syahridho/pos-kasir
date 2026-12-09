import { useEffect, useState } from "react";
import { X } from "lucide-react";

import { imageSrc } from "@/api";
import { ProductImage } from "@/components/atoms/ProductImage";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Checkbox } from "@/components/ui/checkbox";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { RadioGroup, RadioGroupItem } from "@/components/ui/radio-group";
import { ScrollArea } from "@/components/ui/scroll-area";
import {
  Select,
  SelectContent,
  SelectGroup,
  SelectItem,
  SelectLabel,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { Skeleton } from "@/components/ui/skeleton";
import type { Product, ProductCategory } from "@/gen/pos/v1/product_pb";
import { formatRupiah } from "@/lib/format";
import { cn } from "@/lib/utils";

export type DiscountScopeValue = "all" | "categories" | "products";

type DiscountScopeSelectorProps = {
  scope: DiscountScopeValue;
  catIds: string[];
  prodIds: string[];
  categories: ProductCategory[];
  products: Product[];
  isLoadingProducts: boolean;
  productsError: string | null;
  error?: string | null;
  onRetryProducts: () => void;
  onScopeChange: (scope: DiscountScopeValue) => void;
  onToggleCategory: (id: string) => void;
  onToggleProduct: (id: string) => void;
  onSelectManyProducts: (ids: string[]) => void;
  onClearProducts: () => void;
};

const MAX_CHIPS = 5;

export function DiscountScopeSelector({
  scope,
  catIds,
  prodIds,
  categories,
  products,
  isLoadingProducts,
  productsError,
  error,
  onRetryProducts,
  onScopeChange,
  onToggleCategory,
  onToggleProduct,
  onSelectManyProducts,
  onClearProducts,
}: DiscountScopeSelectorProps) {
  const [searchInput, setSearchInput] = useState("");
  const [debouncedSearch, setDebouncedSearch] = useState("");
  const [catFilter, setCatFilter] = useState("all");

  useEffect(() => {
    const t = setTimeout(() => setDebouncedSearch(searchInput), 180);
    return () => clearTimeout(t);
  }, [searchInput]);

  const categoryNameMap = new Map(categories.map((c) => [c.id, c.name]));
  const productMap = new Map(products.map((p) => [p.id, p]));
  const productCountByCat = new Map<string, number>();
  for (const p of products) {
    if (p.categoryId) {
      productCountByCat.set(
        p.categoryId,
        (productCountByCat.get(p.categoryId) ?? 0) + 1,
      );
    }
  }

  const filteredProducts = products.filter((p) => {
    if (
      debouncedSearch.trim() &&
      !p.name.toLowerCase().includes(debouncedSearch.trim().toLowerCase())
    ) {
      return false;
    }
    if (catFilter !== "all" && p.categoryId !== catFilter) {
      return false;
    }
    return true;
  });

  const visibleChips = prodIds.slice(0, MAX_CHIPS);
  const extraChipCount = prodIds.length - visibleChips.length;

  return (
    <div className="space-y-4 rounded-lg border bg-card p-4">
      <RadioGroup
        value={scope}
        onValueChange={(v) =>
          onScopeChange(
            v === "categories"
              ? "categories"
              : v === "products"
                ? "products"
                : "all",
          )
        }
        className="flex flex-wrap gap-4"
      >
        <div className="flex items-center gap-2">
          <RadioGroupItem id="sc-all" value="all" />
          <Label htmlFor="sc-all" className="cursor-pointer">
            Semua produk
          </Label>
        </div>
        <div className="flex items-center gap-2">
          <RadioGroupItem id="sc-cat" value="categories" />
          <Label htmlFor="sc-cat" className="cursor-pointer">
            Kategori tertentu
          </Label>
        </div>
        <div className="flex items-center gap-2">
          <RadioGroupItem id="sc-prod" value="products" />
          <Label htmlFor="sc-prod" className="cursor-pointer">
            Produk tertentu
          </Label>
        </div>
      </RadioGroup>

      {scope === "categories" && (
        <div className="space-y-2 rounded-md border p-3">
          {isLoadingProducts ? (
            <div aria-busy="true" className="space-y-2">
              <span className="sr-only">Memuat kategori</span>
              {Array.from({ length: 3 }, (_, i) => (
                <Skeleton
                  key={i}
                  className="h-9 w-full motion-reduce:animate-none"
                />
              ))}
            </div>
          ) : categories.length === 0 ? (
            <p className="py-4 text-center text-xs text-muted-foreground">
              Belum ada kategori.
            </p>
          ) : (
            <div className="grid gap-2 sm:grid-cols-2">
              {categories.map((c) => {
                const checked = catIds.includes(c.id);
                const count = productCountByCat.get(c.id) ?? 0;
                return (
                  <button
                    key={c.id}
                    type="button"
                    onClick={() => onToggleCategory(c.id)}
                    className={cn(
                      "flex items-center justify-between rounded-md border p-2.5 text-left text-sm transition hover:bg-muted/50",
                      checked && "border-primary bg-primary/5",
                    )}
                  >
                    <span className="flex items-center gap-2.5">
                      <Checkbox checked={checked} tabIndex={-1} />
                      <span className="font-medium">{c.name}</span>
                    </span>
                    <Badge variant="secondary" className="text-xs">
                      {count} produk
                    </Badge>
                  </button>
                );
              })}
            </div>
          )}
        </div>
      )}

      {scope === "products" && (
        <div className="space-y-3">
          {prodIds.length > 0 && (
            <div className="flex flex-wrap items-center gap-1.5">
              {visibleChips.map((id) => {
                const p = productMap.get(id);
                return (
                  <Badge key={id} variant="secondary" className="gap-1 pr-1">
                    <span className="max-w-32 truncate">
                      {p?.name ?? "Produk"}
                    </span>
                    <button
                      type="button"
                      onClick={() => onToggleProduct(id)}
                      aria-label={`Hapus ${p?.name ?? "produk"}`}
                      className="rounded-full p-0.5 hover:bg-muted"
                    >
                      <X className="size-3" />
                    </button>
                  </Badge>
                );
              })}
              {extraChipCount > 0 && (
                <Badge variant="outline">+{extraChipCount} lagi</Badge>
              )}
            </div>
          )}

          <div className="flex flex-wrap items-center gap-2">
            <Input
              placeholder="Cari produk..."
              value={searchInput}
              onChange={(e) => setSearchInput(e.target.value)}
              className="min-w-44 flex-1"
            />
            <Select
              value={catFilter}
              onValueChange={(v) => setCatFilter(v || "all")}
            >
              <SelectTrigger className="w-40">
                <SelectValue placeholder="Kategori" />
              </SelectTrigger>
              <SelectContent>
                <SelectGroup>
                  <SelectLabel>Filter Kategori</SelectLabel>
                  <SelectItem value="all">Semua kategori</SelectItem>
                  {categories.map((c) => (
                    <SelectItem key={c.id} value={c.id}>
                      {c.name}
                    </SelectItem>
                  ))}
                </SelectGroup>
              </SelectContent>
            </Select>
            <Button
              type="button"
              variant="outline"
              size="sm"
              disabled={filteredProducts.length === 0}
              onClick={() =>
                onSelectManyProducts(filteredProducts.map((p) => p.id))
              }
            >
              Pilih semua hasil
            </Button>
            <Button
              type="button"
              variant="ghost"
              size="sm"
              disabled={prodIds.length === 0}
              onClick={onClearProducts}
            >
              Kosongkan
            </Button>
            <span className="ml-auto text-xs text-muted-foreground">
              {prodIds.length} produk dipilih
            </span>
          </div>

          <ScrollArea className="h-80 rounded-md border p-2">
            {isLoadingProducts ? (
              <div
                aria-busy="true"
                className="grid gap-2 sm:grid-cols-2"
              >
                <span className="sr-only">Memuat daftar produk</span>
                {Array.from({ length: 6 }, (_, i) => (
                  <div
                    key={i}
                    className="flex items-center gap-3 rounded-md border p-2"
                  >
                    <Skeleton className="size-4 shrink-0 rounded motion-reduce:animate-none" />
                    <Skeleton className="size-12 shrink-0 rounded-md motion-reduce:animate-none" />
                    <div className="flex-1 space-y-1.5">
                      <Skeleton className="h-4 w-3/4 motion-reduce:animate-none" />
                      <Skeleton className="h-3 w-1/2 motion-reduce:animate-none" />
                    </div>
                  </div>
                ))}
              </div>
            ) : productsError ? (
              <div className="flex h-64 flex-col items-center justify-center gap-3 text-center">
                <p className="text-sm text-destructive">Gagal memuat produk</p>
                <Button
                  type="button"
                  variant="outline"
                  size="sm"
                  onClick={onRetryProducts}
                >
                  Coba lagi
                </Button>
              </div>
            ) : filteredProducts.length === 0 ? (
              <p className="py-12 text-center text-sm text-muted-foreground">
                Produk tidak ditemukan.
              </p>
            ) : (
              <div className="grid gap-2 sm:grid-cols-2">
                {filteredProducts.map((p) => {
                  const checked = prodIds.includes(p.id);
                  const catName = p.categoryId
                    ? categoryNameMap.get(p.categoryId)
                    : undefined;
                  return (
                    <button
                      key={p.id}
                      type="button"
                      onClick={() => onToggleProduct(p.id)}
                      className={cn(
                        "flex items-center gap-3 rounded-md border p-2 text-left transition hover:bg-muted/50",
                        checked && "border-primary bg-primary/5",
                      )}
                    >
                      <Checkbox checked={checked} tabIndex={-1} />
                      <ProductImage
                        src={p.imageUrl ? imageSrc(p.imageUrl) : null}
                        alt={p.name}
                        className="mb-0 size-12 shrink-0 aspect-square"
                      />
                      <div className="min-w-0 flex-1">
                        <p className="truncate text-sm font-medium">{p.name}</p>
                        <div className="mt-0.5 flex items-center gap-1.5 text-xs text-muted-foreground">
                          <span className="tabular-nums">
                            {formatRupiah(Number(p.price))}
                          </span>
                          {catName && (
                            <Badge
                              variant="outline"
                              className="px-1.5 py-0 text-[10px]"
                            >
                              {catName}
                            </Badge>
                          )}
                        </div>
                      </div>
                    </button>
                  );
                })}
              </div>
            )}
          </ScrollArea>
        </div>
      )}

      {error && <p className="text-xs text-destructive">{error}</p>}
    </div>
  );
}
