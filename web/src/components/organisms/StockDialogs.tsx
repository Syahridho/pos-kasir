import { useEffect, useState, type FormEvent } from "react";

import { FormField } from "@/components/molecules/FormField";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Label } from "@/components/ui/label";
import { ScrollArea } from "@/components/ui/scroll-area";
import { Switch } from "@/components/ui/switch";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import type { Product, StockMovement } from "@/gen/pos/v1/product_pb";
import { errorText } from "@/lib/pos";

export function AddStockDialog({
  product,
  saving,
  onClose,
  onSubmit,
}: {
  product: Product | null;
  saving: boolean;
  onClose: () => void;
  onSubmit: (productId: string, qty: number, note: string) => Promise<void>;
}) {
  const [qty, setQty] = useState("");
  const [note, setNote] = useState("");
  const [err, setErr] = useState<string | null>(null);

  useEffect(() => {
    if (product) {
      setQty("");
      setNote("");
      setErr(null);
    }
  }, [product]);

  const parsedQty = Number.parseInt(qty || "0", 10);
  const current = product?.stockQuantity ?? 0;

  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault();
    if (!product) return;
    if (!Number.isFinite(parsedQty) || parsedQty <= 0) {
      setErr("Jumlah harus lebih dari 0.");
      return;
    }
    setErr(null);
    try {
      await onSubmit(product.id, parsedQty, note.trim());
    } catch (e2) {
      setErr(errorText(e2));
    }
  };

  return (
    <Dialog open={product !== null} onOpenChange={(o) => !o && onClose()}>
      <DialogContent className="sm:max-w-md">
        <form onSubmit={handleSubmit} noValidate>
          <DialogHeader>
            <DialogTitle>Tambah Stok — {product?.name}</DialogTitle>
            <DialogDescription>
              Stok sekarang {current} → menjadi{" "}
              <span className="font-semibold text-foreground">
                {current + (parsedQty > 0 ? parsedQty : 0)}
              </span>
            </DialogDescription>
          </DialogHeader>
          <div className="space-y-3 py-4">
            <FormField
              id="add-stock-qty"
              label="Jumlah masuk"
              inputMode="numeric"
              value={qty}
              placeholder="10"
              error={err}
              disabled={saving}
              autoFocus
              onChange={(v) => setQty(v.replace(/\D/g, ""))}
            />
            <FormField
              id="add-stock-note"
              label="Catatan (opsional)"
              value={note}
              placeholder="Kulakan supplier"
              error={null}
              disabled={saving}
              onChange={setNote}
            />
          </div>
          <DialogFooter>
            <Button type="button" variant="outline" onClick={onClose} disabled={saving}>
              Batal
            </Button>
            <Button type="submit" disabled={saving}>
              {saving ? "Menyimpan..." : "Simpan"}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}

export function AdjustStockDialog({
  product,
  saving,
  onClose,
  onSubmit,
}: {
  product: Product | null;
  saving: boolean;
  onClose: () => void;
  onSubmit: (productId: string, newQty: number, note: string) => Promise<void>;
}) {
  const [newQty, setNewQty] = useState("");
  const [note, setNote] = useState("");
  const [qtyErr, setQtyErr] = useState<string | null>(null);
  const [noteErr, setNoteErr] = useState<string | null>(null);

  useEffect(() => {
    if (product) {
      setNewQty(String(product.stockQuantity));
      setNote("");
      setQtyErr(null);
      setNoteErr(null);
    }
  }, [product]);

  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault();
    if (!product) return;
    const parsed = Number.parseInt(newQty, 10);
    if (newQty === "" || !Number.isFinite(parsed) || parsed < 0) {
      setQtyErr("Masukkan jumlah stok yang valid (>= 0).");
      return;
    }
    if (!note.trim()) {
      setNoteErr("Catatan wajib diisi untuk koreksi stok.");
      return;
    }
    setQtyErr(null);
    setNoteErr(null);
    try {
      await onSubmit(product.id, parsed, note.trim());
    } catch (e2) {
      setNoteErr(errorText(e2));
    }
  };

  return (
    <Dialog open={product !== null} onOpenChange={(o) => !o && onClose()}>
      <DialogContent className="sm:max-w-md">
        <form onSubmit={handleSubmit} noValidate>
          <DialogHeader>
            <DialogTitle>Koreksi Stok — {product?.name}</DialogTitle>
            <DialogDescription>
              Sesuaikan jumlah stok sebenarnya (stock opname).
            </DialogDescription>
          </DialogHeader>
          <div className="space-y-3 py-4">
            <FormField
              id="adj-stock-qty"
              label="Stok sebenarnya"
              inputMode="numeric"
              value={newQty}
              placeholder="0"
              error={qtyErr}
              disabled={saving}
              autoFocus
              onChange={(v) => setNewQty(v.replace(/\D/g, ""))}
            />
            <FormField
              id="adj-stock-note"
              label="Catatan (wajib)"
              value={note}
              placeholder="Alasan penyesuaian"
              error={noteErr}
              disabled={saving}
              onChange={setNote}
            />
          </div>
          <DialogFooter>
            <Button type="button" variant="outline" onClick={onClose} disabled={saving}>
              Batal
            </Button>
            <Button type="submit" disabled={saving}>
              {saving ? "Menyimpan..." : "Simpan"}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}

export function StockSettingsDialog({
  product,
  saving,
  onClose,
  onSubmit,
}: {
  product: Product | null;
  saving: boolean;
  onClose: () => void;
  onSubmit: (
    productId: string,
    trackStock: boolean,
    threshold: number,
    initialStock: number,
  ) => Promise<void>;
}) {
  const [trackStock, setTrackStock] = useState(false);
  const [threshold, setThreshold] = useState("5");
  const [initialStock, setInitialStock] = useState("0");
  const [err, setErr] = useState<string | null>(null);

  useEffect(() => {
    if (product) {
      setTrackStock(product.trackStock);
      setThreshold(String(product.lowStockThreshold));
      setInitialStock("0");
      setErr(null);
    }
  }, [product]);

  const showInitial = product !== null && !product.trackStock && trackStock;

  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault();
    if (!product) return;
    const t = Number.parseInt(threshold || "5", 10);
    const init = Number.parseInt(initialStock || "0", 10);
    if (t < 0 || init < 0) {
      setErr("Nilai tidak boleh negatif.");
      return;
    }
    setErr(null);
    try {
      await onSubmit(product.id, trackStock, t, showInitial ? init : 0);
    } catch (e2) {
      setErr(errorText(e2));
    }
  };

  return (
    <Dialog open={product !== null} onOpenChange={(o) => !o && onClose()}>
      <DialogContent className="sm:max-w-md">
        <form onSubmit={handleSubmit} noValidate>
          <DialogHeader>
            <DialogTitle>Pengaturan Stok — {product?.name}</DialogTitle>
            <DialogDescription>
              Aktifkan pelacakan stok dan batas peringatan stok menipis.
            </DialogDescription>
          </DialogHeader>
          <div className="space-y-4 py-4">
            <div className="flex items-center justify-between rounded-md border p-3">
              <Label htmlFor="track-stock-switch" className="cursor-pointer">
                Lacak stok produk ini
              </Label>
              <Switch
                id="track-stock-switch"
                checked={trackStock}
                onCheckedChange={setTrackStock}
                disabled={saving}
              />
            </div>

            <FormField
              id="low-threshold"
              label="Ambang stok menipis"
              inputMode="numeric"
              value={threshold}
              placeholder="5"
              error={err}
              disabled={saving}
              onChange={(v) => setThreshold(v.replace(/\D/g, ""))}
            />

            {showInitial && (
              <FormField
                id="initial-stock"
                label="Stok awal"
                inputMode="numeric"
                value={initialStock}
                placeholder="0"
                error={null}
                disabled={saving}
                onChange={(v) => setInitialStock(v.replace(/\D/g, ""))}
              />
            )}
          </div>
          <DialogFooter>
            <Button type="button" variant="outline" onClick={onClose} disabled={saving}>
              Batal
            </Button>
            <Button type="submit" disabled={saving}>
              {saving ? "Menyimpan..." : "Simpan"}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}

const movementTypeLabel: Record<string, string> = {
  restock: "Stok Masuk",
  sale: "Penjualan",
  adjustment: "Koreksi",
  initial: "Stok Awal",
};

function formatWibDateTime(iso: string): string {
  const d = new Date(iso);
  if (Number.isNaN(d.getTime())) return "-";
  return new Intl.DateTimeFormat("id-ID", {
    timeZone: "Asia/Jakarta",
    day: "2-digit",
    month: "short",
    hour: "2-digit",
    minute: "2-digit",
    hour12: false,
  }).format(d);
}

export function StockHistoryDialog({
  product,
  onClose,
  fetchMovements,
}: {
  product: Product | null;
  onClose: () => void;
  fetchMovements: (
    productId: string,
    cursor?: string,
  ) => Promise<{ movements: StockMovement[]; nextCursor: string }>;
}) {
  const [movements, setMovements] = useState<StockMovement[]>([]);
  const [nextCursor, setNextCursor] = useState("");
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    if (!product) return;
    setLoading(true);
    fetchMovements(product.id)
      .then((res) => {
        setMovements(res.movements);
        setNextCursor(res.nextCursor);
      })
      .finally(() => setLoading(false));
  }, [product, fetchMovements]);

  const loadMore = async () => {
    if (!product || !nextCursor) return;
    setLoading(true);
    try {
      const res = await fetchMovements(product.id, nextCursor);
      setMovements((prev) => [...prev, ...res.movements]);
      setNextCursor(res.nextCursor);
    } finally {
      setLoading(false);
    }
  };

  return (
    <Dialog open={product !== null} onOpenChange={(o) => !o && onClose()}>
      <DialogContent className="sm:max-w-2xl">
        <DialogHeader>
          <DialogTitle>Riwayat Stok — {product?.name}</DialogTitle>
        </DialogHeader>
        <ScrollArea className="max-h-96">
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Tanggal (WIB)</TableHead>
                <TableHead>Jenis</TableHead>
                <TableHead className="text-right">Perubahan</TableHead>
                <TableHead className="text-right">Sisa</TableHead>
                <TableHead>Catatan</TableHead>
                <TableHead>Oleh</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {movements.length === 0 ? (
                <TableRow>
                  <TableCell
                    colSpan={6}
                    className="py-8 text-center text-sm text-muted-foreground"
                  >
                    {loading ? "Memuat..." : "Belum ada riwayat perubahan stok."}
                  </TableCell>
                </TableRow>
              ) : (
                movements.map((m) => (
                  <TableRow key={m.id}>
                    <TableCell className="text-xs text-muted-foreground">
                      {formatWibDateTime(m.createdAt)}
                    </TableCell>
                    <TableCell>
                      <Badge variant="outline">
                        {movementTypeLabel[m.type] ?? m.type}
                      </Badge>
                    </TableCell>
                    <TableCell
                      className={`text-right font-medium tabular-nums ${
                        m.quantityDelta > 0
                          ? "text-emerald-600"
                          : m.quantityDelta < 0
                            ? "text-destructive"
                            : ""
                      }`}
                    >
                      {m.quantityDelta > 0
                        ? `+${m.quantityDelta}`
                        : m.quantityDelta}
                    </TableCell>
                    <TableCell className="text-right tabular-nums">
                      {m.quantityAfter}
                    </TableCell>
                    <TableCell className="max-w-40 truncate text-xs text-muted-foreground">
                      {m.note || "-"}
                    </TableCell>
                    <TableCell className="text-xs">
                      {m.createdByName}
                    </TableCell>
                  </TableRow>
                ))
              )}
            </TableBody>
          </Table>
        </ScrollArea>
        <DialogFooter>
          {nextCursor && (
            <Button
              type="button"
              variant="outline"
              size="sm"
              disabled={loading}
              onClick={() => {
                void loadMore();
              }}
            >
              Muat lebih banyak
            </Button>
          )}
          <Button type="button" variant="outline" onClick={onClose}>
            Tutup
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
