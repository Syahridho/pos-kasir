import { useEffect, useState, type ChangeEvent, type FormEvent } from "react";
import {
  AlertTriangle,
  Loader2,
  Package,
  QrCode,
  Receipt,
  ShieldCheck,
  Store,
} from "lucide-react";
import { toast } from "sonner";

import {
  getQrisProofPolicy,
  getQrisSettings,
  getStockFeatureSetting,
  getStoreReceiptSettings,
  getVoidSettings,
  setVoidPin,
  updateQrisProofPolicy,
  updateQrisSettings,
  updateStockFeatureSetting,
  updateStoreReceiptSettings,
  updateVoidSettings,
} from "@/api";
import { FormField } from "@/components/molecules/FormField";
import { ReceiptPreview } from "@/components/molecules/ReceiptPreview";
import { Alert, AlertDescription } from "@/components/ui/alert";
import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
} from "@/components/ui/alert-dialog";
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
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Separator } from "@/components/ui/separator";
import { Skeleton } from "@/components/ui/skeleton";
import { Switch } from "@/components/ui/switch";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { errorText } from "@/lib/pos";
import { decodeQrisImageFile, type ParsedQrisPreview } from "@/lib/qris";
import type { ReceiptData } from "@/lib/receiptEscPos";

type SettingsTab = "umum" | "struk" | "qris" | "stok" | "keamanan";

type StoreReceiptSettingsDialogProps = {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  onStockFeatureChanged?: (enabled: boolean) => void;
};

type InitialValues = {
  storeName: string;
  address: string;
  phone: string;
  footerText: string;
  stockEnabled: boolean;
  voidWindowMinutes: number;
  hasPin: boolean;
  qrisProofEnabled: boolean;
};

const defaultInitial: InitialValues = {
  storeName: "Toko POS",
  address: "",
  phone: "",
  footerText: "Terima kasih",
  stockEnabled: false,
  voidWindowMinutes: 1440,
  hasPin: false,
  qrisProofEnabled: false,
};

function DirtyDot({ show }: { show: boolean }) {
  if (!show) return null;
  return (
    <span
      aria-label="Ada perubahan belum disimpan"
      className="size-1.5 rounded-full bg-primary"
    />
  );
}

export function StoreReceiptSettingsDialog({
  open,
  onOpenChange,
  onStockFeatureChanged,
}: StoreReceiptSettingsDialogProps) {
  const [activeTab, setActiveTab] = useState<SettingsTab>("umum");
  const [loading, setLoading] = useState(false);
  const [saving, setSaving] = useState(false);

  const [initial, setInitial] = useState<InitialValues>(defaultInitial);
  const [storeName, setStoreName] = useState("Toko POS");
  const [address, setAddress] = useState("");
  const [phone, setPhone] = useState("");
  const [footerText, setFooterText] = useState("Terima kasih");
  const [nameError, setNameError] = useState<string | null>(null);

  const [savedQris, setSavedQris] = useState<{
    configured: boolean;
    merchantName: string;
    nmid: string;
  }>({ configured: false, merchantName: "", nmid: "" });
  const [pendingQris, setPendingQris] = useState<ParsedQrisPreview | null>(
    null,
  );
  const [qrisError, setQrisError] = useState<string | null>(null);
  const [qrisProofEnabled, setQrisProofEnabled] = useState(false);

  const [stockEnabled, setStockEnabled] = useState(false);
  const [voidWindowMinutes, setVoidWindowMinutes] = useState("1440");
  const [hasPin, setHasPin] = useState(false);
  const [currentPin, setCurrentPin] = useState("");
  const [newPin, setNewPin] = useState("");
  const [pinError, setPinError] = useState<string | null>(null);
  const [confirmDisableOpen, setConfirmDisableOpen] = useState(false);
  const [confirmDiscardOpen, setConfirmDiscardOpen] = useState(false);

  useEffect(() => {
    if (!open) return;
    setActiveTab("umum");
    setPendingQris(null);
    setQrisError(null);
    setNameError(null);
    setCurrentPin("");
    setNewPin("");
    setPinError(null);
    setLoading(true);

    Promise.all([
      getStoreReceiptSettings(),
      getQrisSettings(),
      getStockFeatureSetting(),
      getVoidSettings(),
      getQrisProofPolicy(),
    ])
      .then(([s, q, stockOn, voidCfg, proofPolicy]) => {
        const init: InitialValues = {
          storeName: s.storeName,
          address: s.address,
          phone: s.phone,
          footerText: s.footerText,
          stockEnabled: stockOn,
          voidWindowMinutes: voidCfg.employeeVoidWindowMinutes,
          hasPin: voidCfg.hasPin,
          qrisProofEnabled: proofPolicy.qrisProofEnabled,
        };
        setInitial(init);
        setStoreName(init.storeName);
        setAddress(init.address);
        setPhone(init.phone);
        setFooterText(init.footerText);
        setSavedQris(q);
        setStockEnabled(init.stockEnabled);
        setVoidWindowMinutes(String(init.voidWindowMinutes));
        setHasPin(init.hasPin);
        setQrisProofEnabled(init.qrisProofEnabled);
      })
      .catch((e) => toast.error(errorText(e)))
      .finally(() => setLoading(false));
  }, [open]);

  const dirtyUmum =
    storeName.trim() !== initial.storeName.trim() ||
    address.trim() !== initial.address.trim() ||
    phone.trim() !== initial.phone.trim();
  const dirtyStruk = footerText.trim() !== initial.footerText.trim();
  const dirtyQris =
    pendingQris !== null ||
    qrisProofEnabled !== initial.qrisProofEnabled;
  const dirtyStok = stockEnabled !== initial.stockEnabled;
  const dirtyKeamanan =
    Number.parseInt(voidWindowMinutes || "0", 10) !==
      initial.voidWindowMinutes || newPin.trim().length > 0;
  const isDirty =
    dirtyUmum || dirtyStruk || dirtyQris || dirtyStok || dirtyKeamanan;

  const handleQrisFile = async (e: ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;
    setQrisError(null);
    try {
      const parsed = await decodeQrisImageFile(file);
      setPendingQris(parsed);
    } catch (err) {
      setPendingQris(null);
      setQrisError(
        err instanceof Error ? err.message : "Gambar QRIS tidak valid.",
      );
    }
  };

  const handleToggleStock = (next: boolean) => {
    if (!next && stockEnabled) {
      setConfirmDisableOpen(true);
      return;
    }
    setStockEnabled(next);
  };

  const handleDialogClose = (next: boolean) => {
    if (!next && !saving) {
      if (isDirty) {
        setConfirmDiscardOpen(true);
        return;
      }
      onOpenChange(false);
    }
  };

  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault();
    if (!storeName.trim()) {
      setNameError("Nama toko wajib diisi.");
      setActiveTab("umum");
      return;
    }
    const mins = Number.parseInt(voidWindowMinutes || "0", 10);
    if (!Number.isFinite(mins) || mins <= 0) {
      setPinError("Batas waktu void harus lebih dari 0 menit.");
      setActiveTab("keamanan");
      return;
    }
    if (newPin.trim()) {
      if (!/^\d{6}$/.test(newPin.trim())) {
        setPinError("PIN baru harus berupa 6 digit angka.");
        setActiveTab("keamanan");
        return;
      }
      if (hasPin && !/^\d{6}$/.test(currentPin.trim())) {
        setPinError("PIN lama wajib diisi (6 digit angka).");
        setActiveTab("keamanan");
        return;
      }
    }
    setNameError(null);
    setPinError(null);
    setSaving(true);
    try {
      await updateStoreReceiptSettings({
        storeName: storeName.trim(),
        address: address.trim(),
        phone: phone.trim(),
        footerText: footerText.trim(),
      });
      if (pendingQris) {
        await updateQrisSettings(pendingQris.payload);
      }
      if (qrisProofEnabled !== initial.qrisProofEnabled) {
        await updateQrisProofPolicy(qrisProofEnabled);
      }
      if (stockEnabled !== initial.stockEnabled) {
        const updated = await updateStockFeatureSetting(stockEnabled);
        onStockFeatureChanged?.(updated);
      }
      if (mins !== initial.voidWindowMinutes) {
        await updateVoidSettings(mins);
      }
      if (newPin.trim()) {
        await setVoidPin(newPin.trim(), currentPin.trim());
        setHasPin(true);
        setCurrentPin("");
        setNewPin("");
      }
      toast.success("Pengaturan toko berhasil disimpan.");
      onOpenChange(false);
    } catch (err) {
      toast.error(errorText(err));
    } finally {
      setSaving(false);
    }
  };

  const sampleReceipt: ReceiptData = {
    transactionId: "sample",
    receiptNo: "KSR1-20261209-0101",
    createdAt: new Date().toISOString(),
    cashierName: "Kasir",
    paymentMethod: "cash",
    items: [
      { name: "Kopi Susu", price: 18000, qty: 2, subtotal: 36000 },
    ],
    total: 36000,
    cashReceived: 50000,
    change: 14000,
    store: {
      storeName: storeName.trim() || "Toko POS",
      address: address.trim(),
      phone: phone.trim(),
      footerText: footerText.trim() || "Terima kasih",
    },
  };

  const turnedOnNow = !initial.stockEnabled && stockEnabled;

  return (
    <>
      <Dialog open={open} onOpenChange={handleDialogClose}>
        <DialogContent className="flex max-h-[85vh] w-[calc(100%-2rem)] flex-col overflow-hidden p-0 sm:max-w-2xl">
          <DialogHeader className="border-b px-6 py-4">
            <DialogTitle>Pengaturan Toko</DialogTitle>
            <DialogDescription>
              Kelola identitas toko, tampilan struk, QRIS statis, dan fitur
              pelacakan stok.
            </DialogDescription>
          </DialogHeader>

          <form
            id="store-settings-form"
            onSubmit={handleSubmit}
            noValidate
            className="flex min-h-0 flex-1 flex-col"
          >
            <div className="flex-1 overflow-y-auto px-6 py-4">
              <Tabs
                value={activeTab}
                onValueChange={(v) => setActiveTab(v as SettingsTab)}
                className="w-full"
              >
                <TabsList className="grid w-full grid-cols-5">
                  <TabsTrigger value="umum" className="gap-1.5">
                    <Store className="size-4" />
                    <span className="hidden sm:inline">Umum</span>
                    <DirtyDot show={dirtyUmum} />
                  </TabsTrigger>
                  <TabsTrigger value="struk" className="gap-1.5">
                    <Receipt className="size-4" />
                    <span className="hidden sm:inline">Struk</span>
                    <DirtyDot show={dirtyStruk} />
                  </TabsTrigger>
                  <TabsTrigger value="qris" className="gap-1.5">
                    <QrCode className="size-4" />
                    <span className="hidden sm:inline">QRIS</span>
                    <DirtyDot show={dirtyQris} />
                  </TabsTrigger>
                  <TabsTrigger value="stok" className="gap-1.5">
                    <Package className="size-4" />
                    <span className="hidden sm:inline">Stok</span>
                    <DirtyDot show={dirtyStok} />
                  </TabsTrigger>
                  <TabsTrigger value="keamanan" className="gap-1.5">
                    <ShieldCheck className="size-4" />
                    <span className="hidden sm:inline">Keamanan</span>
                    <DirtyDot show={dirtyKeamanan} />
                  </TabsTrigger>
                </TabsList>

                <div className="min-h-[22rem] pt-4">
                  {loading ? (
                    <div aria-busy="true" className="space-y-4">
                      <span className="sr-only">Memuat pengaturan toko</span>
                      <Skeleton className="h-10 w-full motion-reduce:animate-none" />
                      <div className="grid gap-4 sm:grid-cols-2">
                        <Skeleton className="h-10 w-full motion-reduce:animate-none" />
                        <Skeleton className="h-10 w-full motion-reduce:animate-none" />
                      </div>
                      <Skeleton className="h-24 w-full motion-reduce:animate-none" />
                    </div>
                  ) : (
                    <>
                      <TabsContent value="umum" className="mt-0 space-y-4">
                        <div className="space-y-4 rounded-lg border bg-card p-4">
                          <FormField
                            id="store-name"
                            label="Nama Toko"
                            value={storeName}
                            placeholder="Nama toko"
                            error={nameError}
                            disabled={saving}
                            onChange={setStoreName}
                          />
                          <div className="grid gap-4 sm:grid-cols-2">
                            <FormField
                              id="store-address"
                              label="Alamat (opsional)"
                              value={address}
                              placeholder="Jl. Contoh No. 123"
                              error={null}
                              disabled={saving}
                              onChange={setAddress}
                            />
                            <FormField
                              id="store-phone"
                              label="Telepon (opsional)"
                              value={phone}
                              placeholder="08123456789"
                              error={null}
                              disabled={saving}
                              onChange={setPhone}
                            />
                          </div>
                        </div>
                      </TabsContent>

                      <TabsContent value="struk" className="mt-0 space-y-4">
                        <div className="grid gap-4 sm:grid-cols-[1fr_auto]">
                          <div className="space-y-2 rounded-lg border bg-card p-4">
                            <FormField
                              id="store-footer"
                              label="Teks Footer"
                              value={footerText}
                              placeholder="Terima kasih atas kunjungan Anda"
                              error={null}
                              disabled={saving}
                              onChange={setFooterText}
                            />
                            <p className="text-xs text-muted-foreground">
                              Teks ini tampil di bagian bawah setiap struk yang
                              dicetak.
                            </p>
                          </div>
                          <div className="rounded-lg border bg-muted/30 p-3">
                            <p className="mb-2 text-center text-xs font-medium text-muted-foreground">
                              Pratinjau Langsung
                            </p>
                            <ReceiptPreview receipt={sampleReceipt} />
                          </div>
                        </div>
                      </TabsContent>

                      <TabsContent value="qris" className="mt-0 space-y-4">
                        <div className="space-y-4 rounded-lg border bg-card p-4">
                          <div className="flex items-center justify-between gap-2">
                            <div>
                              <Label htmlFor="qris-upload">
                                QRIS Statis Toko
                              </Label>
                              <p className="mt-0.5 text-xs text-muted-foreground">
                                Unggah gambar QRIS statis toko Anda. Sistem
                                membaca kodenya untuk membuat QRIS dinamis per
                                transaksi.
                              </p>
                            </div>
                            <Badge
                              variant={
                                savedQris.configured ? "default" : "secondary"
                              }
                            >
                              {savedQris.configured
                                ? "Terpasang"
                                : "Belum diatur"}
                            </Badge>
                          </div>

                          <Input
                            id="qris-upload"
                            type="file"
                            accept="image/*"
                            disabled={saving}
                            onChange={(e) => {
                              void handleQrisFile(e);
                            }}
                          />
                          {qrisError && (
                            <p className="text-xs text-destructive">
                              {qrisError}
                            </p>
                          )}

                          {(pendingQris || savedQris.configured) && (
                            <div className="rounded-md border bg-muted/30 p-3 text-xs">
                              <p className="font-medium text-foreground">
                                Merchant:{" "}
                                {pendingQris?.merchantName ||
                                  savedQris.merchantName ||
                                  "-"}
                              </p>
                              <p className="mt-0.5 text-muted-foreground">
                                NMID:{" "}
                                {pendingQris?.nmid || savedQris.nmid || "-"}
                              </p>
                            </div>
                          )}

                          <Separator />

                          <div className="flex items-start justify-between gap-3">
                            <div className="min-w-0 space-y-0.5">
                              <Label
                                htmlFor="qris-proof-enabled"
                                className="cursor-pointer text-sm font-medium"
                              >
                                Foto bukti transfer QRIS
                              </Label>
                              <p className="text-xs text-muted-foreground">
                                Jika aktif, kasir harus memotret bukti
                                transfer dari layar pelanggan sebelum
                                konfirmasi pembayaran QRIS.
                              </p>
                            </div>
                            <Switch
                              id="qris-proof-enabled"
                              checked={qrisProofEnabled}
                              disabled={saving}
                              onCheckedChange={setQrisProofEnabled}
                              className="shrink-0"
                            />
                          </div>
                        </div>
                      </TabsContent>

                      <TabsContent value="stok" className="mt-0 space-y-4">
                        <div className="space-y-4 rounded-lg border bg-card p-4">
                          <div className="flex items-start justify-between gap-4">
                            <div className="space-y-1">
                              <Label
                                htmlFor="store-stock-feature"
                                className="cursor-pointer text-sm font-medium"
                              >
                                Aktifkan fitur stok
                              </Label>
                              <p className="text-xs text-muted-foreground">
                                Jika dimatikan, stok tidak dihitung dan semua
                                produk bisa dijual tanpa batas.
                              </p>
                              <p className="text-xs text-muted-foreground">
                                Data stok tidak dihapus saat fitur dimatikan.
                              </p>
                            </div>
                            <Switch
                              id="store-stock-feature"
                              checked={stockEnabled}
                              onCheckedChange={handleToggleStock}
                              disabled={saving}
                            />
                          </div>

                          {turnedOnNow && (
                            <Alert className="border-amber-500/40 bg-amber-500/10 text-amber-900 dark:text-amber-200">
                              <AlertTriangle className="size-4" />
                              <AlertDescription className="text-xs">
                                Stok yang tercatat bisa tidak akurat karena
                                penjualan selama fitur mati tidak mengurangi
                                stok. Lakukan koreksi stok bila perlu.
                              </AlertDescription>
                            </Alert>
                          )}
                        </div>
                      </TabsContent>

                      <TabsContent value="keamanan" className="mt-0 space-y-4">
                        <div className="space-y-4 rounded-lg border bg-card p-4">
                          <div className="flex items-center justify-between gap-2">
                            <div>
                              <p className="text-sm font-medium">
                                PIN Otorisasi Pembatalan (Void)
                              </p>
                              <p className="text-xs text-muted-foreground">
                                Karyawan wajib memasukkan PIN 6 digit ini saat
                                membatalkan transaksi.
                              </p>
                            </div>
                            <Badge variant={hasPin ? "default" : "outline"}>
                              {hasPin ? "PIN Terpasang" : "Belum Diatur"}
                            </Badge>
                          </div>

                          <div className="grid gap-4 sm:grid-cols-2">
                            {hasPin && (
                              <div className="space-y-2">
                                <Label htmlFor="void-current-pin">
                                  PIN Lama (6 digit)
                                </Label>
                                <Input
                                  id="void-current-pin"
                                  type="password"
                                  inputMode="numeric"
                                  maxLength={6}
                                  placeholder="••••••"
                                  value={currentPin}
                                  disabled={saving}
                                  onChange={(e) => {
                                    setPinError(null);
                                    setCurrentPin(
                                      e.target.value.replace(/\D/g, ""),
                                    );
                                  }}
                                />
                              </div>
                            )}

                            <div className="space-y-2">
                              <Label htmlFor="void-new-pin">
                                {hasPin ? "PIN Baru (opsional)" : "PIN Baru (6 digit)"}
                              </Label>
                              <Input
                                id="void-new-pin"
                                type="password"
                                inputMode="numeric"
                                maxLength={6}
                                placeholder="••••••"
                                value={newPin}
                                disabled={saving}
                                onChange={(e) => {
                                  setPinError(null);
                                  setNewPin(e.target.value.replace(/\D/g, ""));
                                }}
                              />
                            </div>
                          </div>

                          <div className="space-y-2">
                            <Label htmlFor="void-window-minutes">
                              Batas waktu void karyawan (menit)
                            </Label>
                            <Input
                              id="void-window-minutes"
                              type="number"
                              min={1}
                              max={525600}
                              value={voidWindowMinutes}
                              disabled={saving}
                              onChange={(e) => {
                                setPinError(null);
                                setVoidWindowMinutes(
                                  e.target.value.replace(/\D/g, ""),
                                );
                              }}
                            />
                            <p className="text-xs text-muted-foreground">
                              Default 1440 menit (24 jam) sejak transaksi dibuat.
                              Owner tidak dibatasi waktu.
                            </p>
                          </div>

                          {pinError && (
                            <p className="text-xs text-destructive">
                              {pinError}
                            </p>
                          )}
                        </div>
                      </TabsContent>
                    </>
                  )}
                </div>
              </Tabs>
            </div>

            <DialogFooter className="border-t bg-background px-6 py-3">
              <Button
                type="button"
                variant="outline"
                onClick={() => handleDialogClose(false)}
                disabled={saving}
              >
                Batal
              </Button>
              <Button type="submit" disabled={saving || loading}>
                {saving && <Loader2 className="size-4 animate-spin" />}
                {saving ? "Menyimpan..." : "Simpan"}
              </Button>
            </DialogFooter>
          </form>
        </DialogContent>
      </Dialog>

      <AlertDialog
        open={confirmDisableOpen}
        onOpenChange={setConfirmDisableOpen}
      >
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>Matikan fitur stok?</AlertDialogTitle>
            <AlertDialogDescription>
              Stok tidak akan dihitung dan semua produk bisa dijual tanpa
              batas. Data stok dan riwayat tetap tersimpan.
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel>Batal</AlertDialogCancel>
            <AlertDialogAction
              onClick={() => {
                setStockEnabled(false);
                setConfirmDisableOpen(false);
              }}
            >
              Ya, matikan
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>

      <AlertDialog
        open={confirmDiscardOpen}
        onOpenChange={setConfirmDiscardOpen}
      >
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>Buang perubahan?</AlertDialogTitle>
            <AlertDialogDescription>
              Ada perubahan yang belum disimpan. Yakin ingin menutup tanpa
              menyimpan?
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel>Lanjut edit</AlertDialogCancel>
            <AlertDialogAction
              variant="destructive"
              onClick={() => {
                setConfirmDiscardOpen(false);
                onOpenChange(false);
              }}
            >
              Tutup tanpa simpan
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </>
  );
}
