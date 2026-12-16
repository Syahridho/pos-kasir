// @vitest-environment jsdom
import { cleanup, fireEvent, render, screen, within } from "@testing-library/react";
import { MemoryRouter, Route, Routes } from "react-router-dom";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

import { AppLayout } from "@/components/templates/AppLayout";
import type { Employee } from "@/lib/auth";

const mockUseAuth = vi.fn();
const mockUseStockFeature = vi.fn();
const mockUseAppShell = vi.fn();

vi.mock("@/hooks/useAuth", () => ({
  useAuth: () => mockUseAuth(),
}));

vi.mock("@/hooks/useStockFeature", () => ({
  useStockFeature: () => mockUseStockFeature(),
}));

vi.mock("@/hooks/useAppShell", () => ({
  useAppShell: () => mockUseAppShell(),
}));

vi.mock("@/components/organisms/StoreReceiptSettingsDialog", () => ({
  StoreReceiptSettingsDialog: () => null,
}));

vi.mock("@/components/organisms/OfflineQueueSheet", () => ({
  OfflineQueueSheet: () => null,
}));

const ownerEmployee: Employee = {
  id: "emp-owner",
  storeId: 1,
  email: "owner@toko.id",
  name: "Budi Owner",
  phone: "",
  role: "owner",
  status: "active",
  avatarUrl: "",
};

const cashierEmployee: Employee = {
  id: "emp-cashier",
  storeId: 1,
  email: "kasir@toko.id",
  name: "Siti Kasir",
  phone: "",
  role: "cashier",
  status: "active",
  avatarUrl: "",
};

function renderWithRoute(initialEntry: string) {
  return render(
    <MemoryRouter initialEntries={[initialEntry]}>
      <Routes>
        <Route element={<AppLayout />}>
          <Route path="/" element={<div>Halaman Kasir</div>} />
          <Route path="/karyawan" element={<div>Halaman Karyawan</div>} />
          <Route path="/riwayat" element={<div>Halaman Riwayat</div>} />
        </Route>
      </Routes>
    </MemoryRouter>,
  );
}

function getNavbarLabels(): string[] {
  const nav = screen.getByRole("navigation", { name: "Navigasi utama" });
  return within(nav)
    .getAllByRole("button")
    .map((btn) => btn.textContent?.trim() ?? "");
}

function openDropdownAndGetMenuLabels(triggerText: string): string[] {
  const trigger = screen.getByRole("button", { name: new RegExp(triggerText, "i") });
  fireEvent.click(trigger);
  const items = screen.getAllByRole("menuitem");
  return items.map((item) => item.textContent?.trim() ?? "");
}

describe("AppLayout navigation consistency across routes", () => {
  beforeEach(() => {
    mockUseStockFeature.mockReturnValue({
      stockFeatureEnabled: true,
      isStockFeatureLoading: false,
      setStockFeatureEnabled: vi.fn(),
    });
    mockUseAppShell.mockReturnValue({
      connection: "online",
      isOffline: false,
      canInstallPwa: false,
      promptInstallPwa: vi.fn(),
      storeSettings: {
        storeName: "Toko POS",
        address: "",
        phone: "",
        footerText: "Terima kasih",
      },
      refreshStoreSettings: vi.fn(),
      queue: [],
      pendingCount: 0,
      conflictCount: 0,
      isSyncing: false,
      enqueueSale: vi.fn(),
      syncNow: vi.fn(),
      clearSyncedHistory: vi.fn(),
      queueSheetOpen: false,
      setQueueSheetOpen: vi.fn(),
      receiptSettingsOpen: false,
      setReceiptSettingsOpen: vi.fn(),
      logoutWarnOpen: false,
      setLogoutWarnOpen: vi.fn(),
      requestSignOut: vi.fn(),
      confirmSignOut: vi.fn(),
    });
  });

  afterEach(() => {
    cleanup();
    vi.clearAllMocks();
  });

  it("renders identical navbar, status badge, and dropdown menu on / and /karyawan for owner", () => {
    mockUseAuth.mockReturnValue({
      status: "siap",
      employee: ownerEmployee,
      offlineExpired: false,
    });

    const first = renderWithRoute("/");
    expect(screen.getByText("Online")).toBeTruthy();
    const navAtHome = getNavbarLabels();
    const menuAtHome = openDropdownAndGetMenuLabels("Budi Owner");
    first.unmount();

    renderWithRoute("/karyawan");
    expect(screen.getByText("Online")).toBeTruthy();
    const navAtEmployees = getNavbarLabels();
    const menuAtEmployees = openDropdownAndGetMenuLabels("Budi Owner");

    expect(navAtHome).toEqual([
      "Kasir",
      "Produk",
      "Karyawan",
      "Pantau Penjualan",
      "Stok",
      "Diskon",
      "Laporan",
    ]);
    expect(navAtEmployees).toEqual(navAtHome);
    expect(menuAtEmployees).toEqual(menuAtHome);
    expect(menuAtHome).toContain("Pengaturan Toko");
    expect(menuAtHome).toContain("Keluar");
  });

  it("renders identical navbar and dropdown menu on / and /riwayat for cashier", () => {
    mockUseAuth.mockReturnValue({
      status: "siap",
      employee: cashierEmployee,
      offlineExpired: false,
    });

    const first = renderWithRoute("/");
    const navAtHome = getNavbarLabels();
    const menuAtHome = openDropdownAndGetMenuLabels("Siti Kasir");
    first.unmount();

    renderWithRoute("/riwayat");
    const navAtHistory = getNavbarLabels();
    const menuAtHistory = openDropdownAndGetMenuLabels("Siti Kasir");

    expect(navAtHome).toEqual(["Kasir", "Riwayat"]);
    expect(navAtHistory).toEqual(navAtHome);
    expect(menuAtHistory).toEqual(menuAtHome);
    expect(menuAtHome).not.toContain("Pengaturan Toko");
    expect(menuAtHome).toContain("Keluar");
  });
});
