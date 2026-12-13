// @vitest-environment jsdom
import "@testing-library/jest-dom/vitest";
import { fireEvent, render, screen } from "@testing-library/react";
import { MemoryRouter } from "react-router-dom";
import { describe, expect, it, vi } from "vitest";

import { ReportsView } from "./ReportsView";

vi.mock("@/hooks/useAuth", () => ({
  useAuth: () => ({
    employee: { id: "1", name: "Owner", email: "owner@test.com", role: "owner" },
    logout: vi.fn(),
  }),
}));

vi.mock("@/components/organisms/SaleDetailSheet", () => ({
  SaleDetailSheet: () => null,
}));

vi.mock("@/components/organisms/VoidSaleDialog", () => ({
  VoidSaleDialog: () => null,
}));

vi.mock("@/components/organisms/ShiftHistoryPanel", () => ({
  ShiftHistoryPanel: () => <div data-testid="shift-history" />,
}));

vi.mock("@/components/organisms/PaymentProofModal", () => ({
  PaymentProofModal: () => null,
}));

describe("ReportsView mobile UI", () => {
  it("shows Indonesian labels instead of raw 'all', renders all 4 tabs, search clear, and Reset filter", () => {
    const onFiltersChange = vi.fn();

    render(
      <MemoryRouter>
        <ReportsView
          isOwner
          filters={{
            from: "2026-12-13",
            to: "2026-12-13",
            search: "KSR1",
            cashierId: "",
            paymentMethod: "",
            status: "",
            onlyNeedsReview: false,
            groupBy: "day",
            tab: "ringkasan",
          }}
          onFiltersChange={onFiltersChange}
          sales={[]}
          hasMore={false}
          isLoadingList={false}
          isLoadingMore={false}
          listError={null}
          report={null}
          isLoadingReport={false}
          reportError={null}
          cashiers={[]}
          isExporting={false}
          onRetry={vi.fn()}
          onLoadMore={vi.fn()}
          onExportExcel={vi.fn()}
          onExportPdf={vi.fn()}
          detailOpen={false}
          detailReceipt={null}
          detailLoading={false}
          detailError={null}
          onOpenDetail={vi.fn()}
          onDetailOpenChange={vi.fn()}
          onReprintReceipt={vi.fn()}
          voidOpen={false}
          voidTarget={null}
          onOpenVoid={vi.fn()}
          onVoidOpenChange={vi.fn()}
          onVoidSuccess={vi.fn()}
          shifts={[]}
          isLoadingShifts={false}
          shiftsError={null}
          onRetryShifts={vi.fn()}
          onFetchShiftDetail={vi.fn()}
        />
      </MemoryRouter>,
    );

    expect(screen.getByText("Semua kasir")).toBeInTheDocument();
    expect(screen.getByText("Semua metode")).toBeInTheDocument();
    expect(screen.getByText("Semua status")).toBeInTheDocument();
    expect(screen.queryByText(/^all$/i)).not.toBeInTheDocument();

    expect(screen.getByRole("tab", { name: "Ringkasan" })).toBeInTheDocument();
    expect(screen.getByRole("tab", { name: "Transaksi" })).toBeInTheDocument();
    expect(
      screen.getByRole("tab", { name: "Produk & Kategori" }),
    ).toBeInTheDocument();
    expect(
      screen.getByRole("tab", { name: "Riwayat Shift" }),
    ).toBeInTheDocument();

    fireEvent.click(screen.getByRole("button", { name: "Hapus pencarian" }));
    expect(onFiltersChange).toHaveBeenCalledWith({ search: "" });

    expect(
      screen.getByRole("button", { name: "Reset filter" }),
    ).toBeInTheDocument();
  });
});
