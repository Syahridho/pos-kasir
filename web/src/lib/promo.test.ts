import { describe, expect, it } from "vitest";

import {
  DiscountScope,
  DiscountType,
  type AvailableDiscount,
} from "@/gen/pos/v1/discount_pb";
import { findLostSelectedPromo, formatPromoSummary } from "@/lib/promo";

function makePromo(overrides: Partial<AvailableDiscount> = {}): AvailableDiscount {
  return {
    $typeName: "pos.v1.AvailableDiscount",
    id: "promo-1",
    name: "Promo Minuman",
    description: "",
    type: DiscountType.PERCENT,
    value: 10n,
    maxDiscountAmount: 0n,
    minPurchaseAmount: 0n,
    scope: DiscountScope.CATEGORIES,
    estimatedAmount: 2000n,
    eligible: true,
    ineligibleReason: "",
    remainingQuota: 0,
    hasQuotaLimit: false,
    scopeSummary: "kategori Minuman",
    ...overrides,
  };
}

describe("promo helpers", () => {
  it("formats percent with scope summary and fixed discount", () => {
    expect(formatPromoSummary(makePromo())).toBe("10% kategori Minuman");
    expect(
      formatPromoSummary(
        makePromo({
          type: DiscountType.FIXED,
          value: 5000n,
          scopeSummary: "Semua produk",
        }),
      ),
    ).toBe("Potongan Rp5.000");
  });

  it("clears selected promo when it becomes ineligible or disappears", () => {
    const eligiblePromo = makePromo({ id: "p1", eligible: true });
    expect(findLostSelectedPromo("p1", [eligiblePromo])).toEqual({
      shouldClear: false,
      lostName: "",
    });

    const ineligiblePromo = makePromo({
      id: "p1",
      name: "Min 100rb",
      eligible: false,
    });
    expect(findLostSelectedPromo("p1", [ineligiblePromo])).toEqual({
      shouldClear: true,
      lostName: "Min 100rb",
    });

    expect(findLostSelectedPromo("p1", [])).toEqual({
      shouldClear: true,
      lostName: "",
    });
  });
});
