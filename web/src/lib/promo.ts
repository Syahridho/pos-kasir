import {
  DiscountType,
  type AvailableDiscount,
} from "@/gen/pos/v1/discount_pb";
import { formatRupiah } from "@/lib/format";

export function formatPromoSummary(promo: AvailableDiscount): string {
  const valuePart =
    promo.type === DiscountType.PERCENT
      ? `${promo.value}%`
      : `Potongan ${formatRupiah(Number(promo.value))}`;
  if (promo.scopeSummary && promo.scopeSummary !== "Semua produk") {
    return `${valuePart} ${promo.scopeSummary}`;
  }
  return valuePart;
}

export function findLostSelectedPromo(
  selectedDiscountId: string,
  available: AvailableDiscount[],
): { shouldClear: boolean; lostName: string } {
  if (!selectedDiscountId) {
    return { shouldClear: false, lostName: "" };
  }
  const found = available.find((d) => d.id === selectedDiscountId);
  if (!found) {
    return { shouldClear: true, lostName: "" };
  }
  if (!found.eligible) {
    return { shouldClear: true, lostName: found.name };
  }
  return { shouldClear: false, lostName: "" };
}
