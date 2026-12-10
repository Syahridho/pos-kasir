// @vitest-environment jsdom
import { MemoryRouter } from "react-router-dom";
import {
  cleanup,
  fireEvent,
  render,
  screen,
  waitFor,
} from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";

import type { Product, ProductCategory } from "@/gen/pos/v1/product_pb";
import { ProductsView } from "@/views/ProductsView";

vi.mock("@/components/templates/PosLayout", () => ({
  PosLayout: ({ children }: { children: React.ReactNode }) => (
    <div>{children}</div>
  ),
}));

const CAT_MAKANAN = "fbfbd75c-d945-49d0-8f12-111111111111";
const CAT_CAMILAN = "fbfbd75c-d945-49d0-8f12-222222222222";

const sampleCategories = [
  { id: CAT_MAKANAN, name: "Makanan", sortOrder: 1 },
  { id: CAT_CAMILAN, name: "Camilan", sortOrder: 2 },
] as unknown as ProductCategory[];

const sampleProducts = [
  {
    id: "p1",
    name: "Nasi Goreng",
    price: BigInt(20000),
    isActive: true,
    archivedAt: "",
    categoryId: CAT_MAKANAN,
    imageUrl: "",
    trackStock: false,
    stockQuantity: 0,
    lowStockThreshold: 5,
  },
  {
    id: "p2",
    name: "Keripik Singkong",
    price: BigInt(10000),
    isActive: true,
    archivedAt: "",
    categoryId: CAT_CAMILAN,
    imageUrl: "",
    trackStock: false,
    stockQuantity: 0,
    lowStockThreshold: 5,
  },
  {
    id: "p3",
    name: "Air Mineral",
    price: BigInt(5000),
    isActive: true,
    archivedAt: "",
    categoryId: "",
    imageUrl: "",
    trackStock: false,
    stockQuantity: 0,
    lowStockThreshold: 5,
  },
  {
    id: "p4",
    name: "Mie Goreng Lama",
    price: BigInt(15000),
    isActive: false,
    archivedAt: "2026-01-01T00:00:00Z",
    categoryId: CAT_MAKANAN,
    imageUrl: "",
    trackStock: false,
    stockQuantity: 0,
    lowStockThreshold: 5,
  },
] as unknown as Product[];

function renderProductsView(
  categories: ProductCategory[] = sampleCategories,
  products: Product[] = sampleProducts,
) {
  return render(
    <MemoryRouter>
      <ProductsView
        products={products}
        categories={categories}
        uncategorizedCount={1}
        isLoading={false}
        loadError={null}
        stockFeatureEnabled={false}
        onRetryLoad={vi.fn()}
        onCreateProduct={vi.fn()}
        onUpdateProduct={vi.fn()}
        onArchiveProduct={vi.fn()}
        onRestoreProduct={vi.fn()}
        onCreateCategory={vi.fn()}
        onUpdateCategory={vi.fn()}
        onPreviewDeleteCategory={vi.fn()}
        onDeleteCategory={vi.fn()}
        onReorderCategories={vi.fn()}
      />
    </MemoryRouter>,
  );
}

function selectOption(option: HTMLElement) {
  fireEvent.pointerDown(option);
  fireEvent.mouseDown(option);
  fireEvent.pointerUp(option);
  fireEvent.mouseUp(option);
  fireEvent.click(option);
}

describe("ProductsView category filter", () => {
  afterEach(() => {
    cleanup();
    vi.restoreAllMocks();
  });

  it("displays category name (not UUID) on trigger, syncs checkmark, and filters products with search & status tabs", async () => {
    renderProductsView();

    const trigger = screen.getByRole("combobox", {
      name: "Filter kategori produk",
    });
    expect(trigger.textContent).toContain("Semua kategori");
    expect(screen.getAllByText("Nasi Goreng").length).toBeGreaterThan(0);
    expect(screen.getAllByText("Keripik Singkong").length).toBeGreaterThan(0);
    expect(screen.getAllByText("Air Mineral").length).toBeGreaterThan(0);

    // Open dropdown and select "Makanan"
    fireEvent.click(trigger);
    const makananOption = await screen.findByRole("option", {
      name: "Makanan",
    });
    selectOption(makananOption);

    await waitFor(() => {
      expect(trigger.textContent).toContain("Makanan");
      expect(trigger.textContent).not.toContain(CAT_MAKANAN);
    });

    // Only active Makanan product is visible
    expect(screen.getAllByText("Nasi Goreng").length).toBeGreaterThan(0);
    expect(screen.queryByText("Keripik Singkong")).toBeNull();
    expect(screen.queryByText("Air Mineral")).toBeNull();
    expect(screen.queryByText("Tidak ada hasil yang cocok.")).toBeNull();

    // Re-open dropdown: Makanan should be selected (aria-selected="true"), not Camilan
    fireEvent.click(trigger);
    const makananAfter = await screen.findByRole("option", { name: "Makanan" });
    const camilanAfter = await screen.findByRole("option", { name: "Camilan" });
    expect(makananAfter.getAttribute("aria-selected")).toBe("true");
    expect(camilanAfter.getAttribute("aria-selected")).toBe("false");

    // Select "Tanpa kategori"
    selectOption(
      await screen.findByRole("option", { name: "Tanpa kategori" }),
    );
    await waitFor(() => {
      expect(trigger.textContent).toContain("Tanpa kategori");
      expect(screen.getAllByText("Air Mineral").length).toBeGreaterThan(0);
      expect(screen.queryByText("Nasi Goreng")).toBeNull();
    });

    // Switch back to Makanan + switch tab to Diarsipkan -> shows archived Makanan
    fireEvent.click(trigger);
    selectOption(await screen.findByRole("option", { name: "Makanan" }));
    fireEvent.click(screen.getByRole("tab", { name: /Diarsipkan/i }));
    await waitFor(() => {
      expect(screen.getAllByText("Mie Goreng Lama").length).toBeGreaterThan(0);
      expect(screen.queryByText("Nasi Goreng")).toBeNull();
    });

    // Search filter combined with category + tab
    const searchInput = screen.getByPlaceholderText("Cari nama produk...");
    fireEvent.change(searchInput, { target: { value: "tidak ada" } });
    await waitFor(() => {
      expect(screen.getByText("Tidak ada hasil yang cocok.")).toBeTruthy();
    });
  });

  it("resets category filter to 'Semua kategori' when the selected category is removed", async () => {
    const { rerender } = renderProductsView();

    const trigger = screen.getByRole("combobox", {
      name: "Filter kategori produk",
    });
    fireEvent.click(trigger);
    selectOption(await screen.findByRole("option", { name: "Camilan" }));

    await waitFor(() => {
      expect(trigger.textContent).toContain("Camilan");
    });

    // Re-render without CAT_CAMILAN in categories (simulating category deletion)
    rerender(
      <MemoryRouter>
        <ProductsView
          products={sampleProducts}
          categories={[sampleCategories[0]]}
          uncategorizedCount={1}
          isLoading={false}
          loadError={null}
          stockFeatureEnabled={false}
          onRetryLoad={vi.fn()}
          onCreateProduct={vi.fn()}
          onUpdateProduct={vi.fn()}
          onArchiveProduct={vi.fn()}
          onRestoreProduct={vi.fn()}
          onCreateCategory={vi.fn()}
          onUpdateCategory={vi.fn()}
          onPreviewDeleteCategory={vi.fn()}
          onDeleteCategory={vi.fn()}
          onReorderCategories={vi.fn()}
        />
      </MemoryRouter>,
    );

    await waitFor(() => {
      expect(trigger.textContent).toContain("Semua kategori");
      expect(screen.getAllByText("Nasi Goreng").length).toBeGreaterThan(0);
      expect(screen.getAllByText("Keripik Singkong").length).toBeGreaterThan(0);
    });
  });
});
