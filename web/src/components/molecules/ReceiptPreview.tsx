import { formatRupiah } from "@/lib/format";
import {
  formatReceiptDateTime,
  type ReceiptData,
} from "@/lib/receiptEscPos";

type ReceiptPreviewProps = {
  receipt: ReceiptData;
};

export function ReceiptPreview({ receipt }: ReceiptPreviewProps) {
  return (
    <div className="mx-auto w-[260px] rounded-md border bg-white p-4 font-mono text-xs text-black shadow-sm">
      <div className="text-center">
        <p className="font-bold">{receipt.store.storeName || "Toko POS"}</p>
        {receipt.store.address ? (
          <p className="text-[11px]">{receipt.store.address}</p>
        ) : null}
        {receipt.store.phone ? (
          <p className="text-[11px]">Telp: {receipt.store.phone}</p>
        ) : null}
      </div>

      <div className="my-2 border-t border-dashed border-neutral-400" />

      <div className="space-y-0.5 text-[11px]">
        <div className="flex justify-between gap-2">
          <span>No</span>
          <span>{receipt.receiptNo}</span>
        </div>
        <div className="flex justify-between gap-2">
          <span>Tgl</span>
          <span>{formatReceiptDateTime(receipt.createdAt)} WIB</span>
        </div>
        <div className="flex justify-between gap-2">
          <span>Kasir</span>
          <span>{receipt.cashierName || "Kasir"}</span>
        </div>
      </div>

      <div className="my-2 border-t border-dashed border-neutral-400" />

      <div className="space-y-1.5 text-[11px]">
        {receipt.items.map((item, idx) => (
          <div key={`${item.name}-${idx}`}>
            <p className="break-words">{item.name}</p>
            <div className="flex justify-between pl-2">
              <span>
                {item.qty} x {formatRupiah(item.price)}
              </span>
              <span>{formatRupiah(item.subtotal)}</span>
            </div>
          </div>
        ))}
      </div>

      <div className="my-2 border-t border-dashed border-neutral-400" />

      <div className="space-y-0.5 text-[11px]">
        {(receipt.discountAmount ?? 0) > 0 && (
          <>
            <div className="flex justify-between">
              <span>Subtotal</span>
              <span>
                {formatRupiah(
                  receipt.subtotal ??
                    receipt.total + (receipt.discountAmount ?? 0),
                )}
              </span>
            </div>
            <div className="flex justify-between text-emerald-700">
              <span className="truncate">
                {receipt.discountName || "Diskon"}
                {receipt.couponCode ? ` (${receipt.couponCode})` : ""}
              </span>
              <span>-{formatRupiah(receipt.discountAmount ?? 0)}</span>
            </div>
          </>
        )}
        <div className="flex justify-between font-bold">
          <span>TOTAL</span>
          <span>{formatRupiah(receipt.total)}</span>
        </div>
        <div className="flex justify-between">
          <span>Metode</span>
          <span>{receipt.paymentMethod === "qris" ? "QRIS" : "Cash"}</span>
        </div>
        {receipt.paymentMethod === "cash" ? (
          <>
            <div className="flex justify-between">
              <span>Tunai</span>
              <span>{formatRupiah(receipt.cashReceived)}</span>
            </div>
            <div className="flex justify-between">
              <span>Kembalian</span>
              <span>{formatRupiah(receipt.change)}</span>
            </div>
          </>
        ) : null}
      </div>

      <div className="my-2 border-t border-dashed border-neutral-400" />

      <p className="text-center text-[11px]">
        {receipt.store.footerText || "Terima kasih"}
      </p>
    </div>
  );
}
