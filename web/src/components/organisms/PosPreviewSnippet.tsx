const SAMPLE_ITEMS = [
  { name: "Kopi Susu Gula Aren", price: "Rp18.000", qty: 1 },
  { name: "Es Teh Manis", price: "Rp6.000", qty: 2 },
  { name: "Nasi Goreng Kampung", price: "Rp22.000", qty: 0 },
  { name: "Pisang Goreng", price: "Rp12.000", qty: 0 },
];

/**
 * Potongan tampilan layar Kasir dari HTML/CSS dengan data contoh Indonesia.
 * Bersifat dekoratif/ilustratif (aria-hidden) agar tidak membingungkan screen reader.
 */
export function PosPreviewSnippet() {
  return (
    <div
      aria-hidden="true"
      className="rounded-[var(--radius-lg)] border border-border bg-surface p-4 text-left"
    >
      <div className="flex items-center justify-between gap-2 border-b border-border pb-3">
        <div>
          <p className="text-sm font-semibold text-foreground">
            Warung Kopi Pagi
          </p>
          <p className="text-xs text-muted-foreground">
            Shift Pagi · Kasir: Rina
          </p>
        </div>
        <span className="inline-flex items-center gap-1.5 rounded-full border border-success/25 bg-success-soft px-2.5 py-1 text-xs font-medium text-success-soft-foreground">
          <span className="size-1.5 rounded-full bg-primary" />
          Online
        </span>
      </div>

      <div className="mt-3 flex flex-wrap gap-1.5 text-xs">
        <span className="rounded-full bg-primary px-2.5 py-1 font-medium text-primary-foreground">
          Semua (4)
        </span>
        <span className="rounded-full border border-border px-2.5 py-1 text-muted-foreground">
          Minuman (2)
        </span>
        <span className="rounded-full border border-border px-2.5 py-1 text-muted-foreground">
          Makanan (2)
        </span>
      </div>

      <div className="mt-3 grid grid-cols-2 gap-2">
        {SAMPLE_ITEMS.map((item) => (
          <div
            key={item.name}
            className="rounded-[var(--radius-md)] border border-border bg-surface-muted p-2.5"
          >
            <p className="truncate text-xs font-medium text-foreground">
              {item.name}
            </p>
            <div className="mt-1 flex items-center justify-between gap-1">
              <span className="text-xs font-semibold tabular-nums text-foreground">
                {item.price}
              </span>
              {item.qty > 0 && (
                <span className="rounded bg-primary/15 px-1.5 py-0.5 text-xs font-medium text-primary">
                  x{item.qty}
                </span>
              )}
            </div>
          </div>
        ))}
      </div>

      <div className="mt-3 flex items-center justify-between gap-3 border-t border-border pt-3">
        <div>
          <p className="text-xs text-muted-foreground">3 item · Tunai / QRIS</p>
          <p className="text-sm font-semibold tabular-nums text-foreground">
            Total Rp30.000
          </p>
        </div>
        <span className="inline-flex h-9 items-center rounded-[var(--radius-md)] bg-primary px-4 text-xs font-semibold text-primary-foreground">
          Bayar
        </span>
      </div>
    </div>
  );
}
