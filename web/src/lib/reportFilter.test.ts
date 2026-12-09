import { describe, expect, it } from "vitest";

import {
  buildReportSearchParams,
  parseReportFiltersFromSearch,
} from "@/lib/reportFilter";

describe("reportFilter URL sync", () => {
  it("round-trips owner filters with URLSearchParams", () => {
    const sp = buildReportSearchParams({
      from: "2026-12-01",
      to: "2026-12-09",
      cashierId: "c-1",
      paymentMethod: "qris",
      status: "voided",
      onlyNeedsReview: false,
      search: "KSR1",
      tab: "transaksi",
      groupBy: "hour",
    });

    const parsed = parseReportFiltersFromSearch(sp.toString(), true);
    expect(parsed).toEqual({
      from: "2026-12-01",
      to: "2026-12-09",
      cashierId: "c-1",
      paymentMethod: "qris",
      status: "voided",
      onlyNeedsReview: false,
      search: "KSR1",
      tab: "transaksi",
      groupBy: "hour",
    });
  });

  it("forces employee to transaksi tab without cashier filter", () => {
    const parsed = parseReportFiltersFromSearch(
      "from=2026-12-01&to=2026-12-09&cashier=other&tab=ringkasan",
      false,
    );
    expect(parsed.tab).toBe("transaksi");
    expect(parsed.cashierId).toBe("");
  });
});
