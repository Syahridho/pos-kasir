import { useEffect, useState, type FormEvent } from "react";
import { Calendar, Layers, Loader2, Percent, Shuffle, Ticket } from "lucide-react";

import { DateTimePickerField } from "@/components/molecules/DateTimePickerField";
import { FormField } from "@/components/molecules/FormField";
import {
  DiscountScopeSelector,
  type DiscountScopeValue,
} from "@/components/organisms/DiscountScopeSelector";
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
import { RadioGroup, RadioGroupItem } from "@/components/ui/radio-group";
import {
  Select,
  SelectContent,
  SelectGroup,
  SelectItem,
  SelectLabel,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { Switch } from "@/components/ui/switch";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import {
  DiscountScope,
  DiscountTrigger,
  DiscountType,
  type Discount,
} from "@/gen/pos/v1/discount_pb";
import type { Product, ProductCategory } from "@/gen/pos/v1/product_pb";
import type { DiscountInputPayload } from "@/hooks/useDiscounts";
import { errorText } from "@/lib/pos";

type DiscountTab = "dasar" | "jadwal" | "cakupan" | "pemicu";

const DAY_LABELS = ["Sen", "Sel", "Rab", "Kam", "Jum", "Sab", "Min"];

function toWibLocalInput(iso?: string): string {
  const d = iso ? new Date(iso) : new Date();
  if (Number.isNaN(d.getTime())) return "";
  const parts = new Intl.DateTimeFormat("sv-SE", {
    timeZone: "Asia/Jakarta",
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
    hour: "2-digit",
    minute: "2-digit",
    hour12: false,
  })
    .format(d)
    .replace(" ", "T");
  return parts.slice(0, 16);
}

function wibLocalToIso(localStr: string): string {
  if (!localStr) return "";
  return new Date(`${localStr}:00+07:00`).toISOString();
}

function parseWibDate(localStr: string): Date | undefined {
  if (!localStr) return undefined;
  const d = new Date(`${localStr}:00+07:00`);
  return Number.isNaN(d.getTime()) ? undefined : d;
}

function formatWibReadable(localStr: string): string {
  const d = parseWibDate(localStr);
  if (!d) return "";
  return new Intl.DateTimeFormat("id-ID", {
    timeZone: "Asia/Jakarta",
    day: "2-digit",
    month: "short",
    year: "numeric",
    hour: "2-digit",
    minute: "2-digit",
    hour12: false,
  }).format(d);
}

function randomCouponCode(): string {
  const chars = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
  let code = "PROMO-";
  for (let i = 0; i < 6; i++) {
    code += chars[Math.floor(Math.random() * chars.length)];
  }
  return code;
}

type FieldErrors = {
  name?: string;
  value?: string;
  endsLocal?: string;
  scope?: string;
  couponCode?: string;
};

type DiscountDialogProps = {
  open: boolean;
  editing: Discount | null;
  categories: ProductCategory[];
  products: Product[];
  isLoadingProducts: boolean;
  productsError: string | null;
  saving: boolean;
  onRetryProducts: () => void;
  onOpenChange: (open: boolean) => void;
  onSave: (payload: DiscountInputPayload, editingId?: string) => Promise<void>;
};

export function DiscountDialog({
  open,
  editing,
  categories,
  products,
  isLoadingProducts,
  productsError,
  saving,
  onRetryProducts,
  onOpenChange,
  onSave,
}: DiscountDialogProps) {
  const [tab, setTab] = useState<DiscountTab>("dasar");
  const [submitted, setSubmitted] = useState(false);
  const [fieldErrors, setFieldErrors] = useState<FieldErrors>({});
  const [submitError, setSubmitError] = useState<string | null>(null);
  const [confirmDiscard, setConfirmDiscard] = useState(false);

  const [name, setName] = useState("");
  const [description, setDescription] = useState("");
  const [isActive, setIsActive] = useState(true);
  const [dtype, setDtype] = useState<"percent" | "fixed">("percent");
  const [value, setValue] = useState("10");
  const [maxDiscount, setMaxDiscount] = useState("");
  const [minPurchase, setMinPurchase] = useState("");

  const [startsLocal, setStartsLocal] = useState("");
  const [endsLocal, setEndsLocal] = useState("");
  const [limitRecurring, setLimitRecurring] = useState(false);
  const [daysMask, setDaysMask] = useState(0);
  const [timeStart, setTimeStart] = useState("14:00");
  const [timeEnd, setTimeEnd] = useState("17:00");

  const [scope, setScope] = useState<DiscountScopeValue>("all");
  const [catIds, setCatIds] = useState<string[]>([]);
  const [prodIds, setProdIds] = useState<string[]>([]);

  const [trigger, setTrigger] = useState<"auto" | "coupon">("auto");
  const [couponCode, setCouponCode] = useState("");
  const [showInPos, setShowInPos] = useState(true);
  const [usageLimit, setUsageLimit] = useState("");

  const [dirty, setDirty] = useState(false);

  useEffect(() => {
    if (!open) return;
    setTab("dasar");
    setSubmitted(false);
    setFieldErrors({});
    setSubmitError(null);
    setDirty(false);

    if (editing) {
      setName(editing.name);
      setDescription(editing.description);
      setIsActive(editing.isActive);
      setDtype(editing.type === DiscountType.FIXED ? "fixed" : "percent");
      setValue(String(editing.value));
      setMaxDiscount(
        editing.maxDiscountAmount > 0 ? String(editing.maxDiscountAmount) : "",
      );
      setMinPurchase(
        editing.minPurchaseAmount > 0 ? String(editing.minPurchaseAmount) : "",
      );
      setStartsLocal(toWibLocalInput(editing.startsAt));
      setEndsLocal(editing.endsAt ? toWibLocalInput(editing.endsAt) : "");
      const hasRec =
        editing.daysOfWeek !== 0 ||
        Boolean(editing.timeStart && editing.timeEnd);
      setLimitRecurring(hasRec);
      setDaysMask(editing.daysOfWeek);
      setTimeStart(editing.timeStart || "14:00");
      setTimeEnd(editing.timeEnd || "17:00");
      setScope(
        editing.scope === DiscountScope.CATEGORIES
          ? "categories"
          : editing.scope === DiscountScope.PRODUCTS
            ? "products"
            : "all",
      );
      setCatIds([...editing.categoryIds]);
      setProdIds([...editing.productIds]);
      setTrigger(
        editing.trigger === DiscountTrigger.COUPON ? "coupon" : "auto",
      );
      setCouponCode(editing.couponCode);
      setShowInPos(editing.showInPos);
      setUsageLimit(editing.usageLimit > 0 ? String(editing.usageLimit) : "");
    } else {
      setName("");
      setDescription("");
      setIsActive(true);
      setDtype("percent");
      setValue("10");
      setMaxDiscount("");
      setMinPurchase("");
      setStartsLocal(toWibLocalInput());
      setEndsLocal("");
      setLimitRecurring(false);
      setDaysMask(0);
      setTimeStart("14:00");
      setTimeEnd("17:00");
      setScope("all");
      setCatIds([]);
      setProdIds([]);
      setTrigger("auto");
      setCouponCode("");
      setShowInPos(true);
      setUsageLimit("");
    }
  }, [open, editing]);

  const markDirty = () => {
    setDirty(true);
    setSubmitError(null);
  };

  const toggleDay = (idx: number) => {
    markDirty();
    setDaysMask((m) => m ^ (1 << idx));
  };

  const toggleId = (list: string[], id: string, setter: (v: string[]) => void) => {
    markDirty();
    setter(list.includes(id) ? list.filter((x) => x !== id) : [...list, id]);
  };

  const applyPreset = (preset: "today" | "7d" | "30d" | "eom") => {
    markDirty();
    const now = new Date();
    const startStr = toWibLocalInput(now.toISOString()).slice(0, 10) + "T00:00";
    setStartsLocal(startStr);

    const endDate = new Date(now);
    if (preset === "today") {
      setEndsLocal(startStr.slice(0, 10) + "T23:59");
    } else if (preset === "7d") {
      endDate.setDate(endDate.getDate() + 7);
      setEndsLocal(toWibLocalInput(endDate.toISOString()).slice(0, 10) + "T23:59");
    } else if (preset === "30d") {
      endDate.setDate(endDate.getDate() + 30);
      setEndsLocal(toWibLocalInput(endDate.toISOString()).slice(0, 10) + "T23:59");
    } else {
      const eom = new Date(now.getFullYear(), now.getMonth() + 1, 0);
      setEndsLocal(toWibLocalInput(eom.toISOString()).slice(0, 10) + "T23:59");
    }
  };

  const handleClose = (next: boolean) => {
    if (!next && !saving) {
      if (dirty) {
        setConfirmDiscard(true);
        return;
      }
      onOpenChange(false);
    }
  };

  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault();
    setSubmitted(true);
    setSubmitError(null);

    const errs: FieldErrors = {};
    let firstBadTab: DiscountTab | null = null;

    const val = Number.parseInt(value || "0", 10);
    if (!name.trim()) {
      errs.name = "Nama diskon wajib diisi.";
      firstBadTab ??= "dasar";
    }
    if (dtype === "percent" && (val < 1 || val > 100)) {
      errs.value = "Persentase diskon harus antara 1 dan 100.";
      firstBadTab ??= "dasar";
    } else if (dtype === "fixed" && val <= 0) {
      errs.value = "Nominal diskon harus lebih dari 0.";
      firstBadTab ??= "dasar";
    }

    if (endsLocal) {
      const s = parseWibDate(startsLocal);
      const en = parseWibDate(endsLocal);
      if (s && en && en.getTime() <= s.getTime()) {
        errs.endsLocal = "Tanggal selesai harus setelah tanggal mulai.";
        firstBadTab ??= "jadwal";
      }
    }

    if (scope === "categories" && catIds.length === 0) {
      errs.scope = "Pilih minimal satu kategori.";
      firstBadTab ??= "cakupan";
    } else if (scope === "products" && prodIds.length === 0) {
      errs.scope = "Pilih minimal satu produk.";
      firstBadTab ??= "cakupan";
    }

    const cleanCoupon = couponCode.trim().toUpperCase();
    if (trigger === "coupon") {
      if (!showInPos && !cleanCoupon) {
        errs.couponCode = "Kode kupon wajib diisi untuk kupon rahasia.";
        firstBadTab ??= "pemicu";
      } else if (cleanCoupon && !/^[A-Z0-9-]{3,20}$/.test(cleanCoupon)) {
        errs.couponCode = "Kode kupon harus 3-20 karakter (A-Z, 0-9, atau -).";
        firstBadTab ??= "pemicu";
      }
    }

    setFieldErrors(errs);
    if (firstBadTab) {
      setTab(firstBadTab);
      return;
    }

    const payload: DiscountInputPayload = {
      name: name.trim(),
      description: description.trim(),
      isActive,
      type: dtype === "fixed" ? DiscountType.FIXED : DiscountType.PERCENT,
      value: val,
      maxDiscountAmount:
        dtype === "percent" ? Number.parseInt(maxDiscount || "0", 10) : 0,
      minPurchaseAmount: Number.parseInt(minPurchase || "0", 10),
      scope:
        scope === "categories"
          ? DiscountScope.CATEGORIES
          : scope === "products"
            ? DiscountScope.PRODUCTS
            : DiscountScope.ALL,
      trigger:
        trigger === "coupon" ? DiscountTrigger.COUPON : DiscountTrigger.AUTO,
      couponCode: trigger === "coupon" ? cleanCoupon : "",
      showInPos: trigger === "coupon" ? showInPos : true,
      usageLimit: Number.parseInt(usageLimit || "0", 10),
      startsAt: wibLocalToIso(startsLocal),
      endsAt: endsLocal ? wibLocalToIso(endsLocal) : "",
      daysOfWeek: limitRecurring ? daysMask : 0,
      timeStart: limitRecurring ? timeStart : "",
      timeEnd: limitRecurring ? timeEnd : "",
      categoryIds: scope === "categories" ? catIds : [],
      productIds: scope === "products" ? prodIds : [],
    };

    try {
      await onSave(payload, editing?.id);
      setDirty(false);
      onOpenChange(false);
    } catch (err) {
      setSubmitError(errorText(err));
    }
  };

  const errDasar = Boolean(submitted && (fieldErrors.name || fieldErrors.value));
  const errJadwal = Boolean(submitted && fieldErrors.endsLocal);
  const errCakupan = Boolean(submitted && fieldErrors.scope);
  const errPemicu = Boolean(submitted && fieldErrors.couponCode);

  const selectedDayNames = DAY_LABELS.filter((_, i) => (daysMask & (1 << i)) !== 0);
  const scheduleSummary = [
    startsLocal ? `Berlaku ${formatWibReadable(startsLocal)}` : "Berlaku segera",
    endsLocal ? `s/d ${formatWibReadable(endsLocal)}` : "(tanpa batas akhir)",
    limitRecurring
      ? `, ${selectedDayNames.length > 0 ? selectedDayNames.join(", ") : "setiap hari"} pukul ${timeStart}-${timeEnd}`
      : "",
    " (WIB)",
  ].join(" ");

  return (
    <>
      <Dialog open={open} onOpenChange={handleClose}>
        <DialogContent className="flex max-h-[90vh] w-[calc(100vw-2rem)] flex-col gap-0 overflow-hidden p-0 sm:max-w-5xl">
          <DialogHeader className="shrink-0 border-b px-6 pt-6 pb-4">
            <DialogTitle>
              {editing ? "Ubah Diskon" : "Tambah Diskon"}
            </DialogTitle>
            <DialogDescription>
              Atur potongan harga otomatis atau kode kupon untuk pelanggan.
            </DialogDescription>
          </DialogHeader>

          <form
            onSubmit={handleSubmit}
            noValidate
            className="flex min-h-0 flex-1 flex-col"
          >
            <div className="min-h-0 flex-1 overflow-y-auto px-6 py-4">
              <Tabs
                value={tab}
                onValueChange={(v) => setTab(v as DiscountTab)}
                className="w-full"
              >
                <TabsList className="sticky top-0 z-10 grid w-full grid-cols-4 bg-muted">
                  <TabsTrigger value="dasar" className="gap-1.5">
                    <Percent className="size-4" />
                    <span className="hidden sm:inline">Dasar</span>
                    {errDasar && (
                      <span className="size-1.5 rounded-full bg-destructive" />
                    )}
                  </TabsTrigger>
                  <TabsTrigger value="jadwal" className="gap-1.5">
                    <Calendar className="size-4" />
                    <span className="hidden sm:inline">Jadwal</span>
                    {errJadwal && (
                      <span className="size-1.5 rounded-full bg-destructive" />
                    )}
                  </TabsTrigger>
                  <TabsTrigger value="cakupan" className="gap-1.5">
                    <Layers className="size-4" />
                    <span className="hidden sm:inline">Cakupan</span>
                    {errCakupan && (
                      <span className="size-1.5 rounded-full bg-destructive" />
                    )}
                  </TabsTrigger>
                  <TabsTrigger value="pemicu" className="gap-1.5">
                    <Ticket className="size-4" />
                    <span className="hidden sm:inline">Pemicu</span>
                    {errPemicu && (
                      <span className="size-1.5 rounded-full bg-destructive" />
                    )}
                  </TabsTrigger>
                </TabsList>

                <div className="min-h-[26rem] pt-4">
                  <TabsContent value="dasar" className="mt-0">
                    <div className="grid gap-4 sm:grid-cols-2">
                      <div className="space-y-4 rounded-lg border bg-card p-4">
                        <div className="flex items-center justify-between gap-2">
                          <Label
                            htmlFor="disc-active"
                            className="cursor-pointer"
                          >
                            Status aktif
                          </Label>
                          <Switch
                            id="disc-active"
                            checked={isActive}
                            onCheckedChange={(v) => {
                              markDirty();
                              setIsActive(v);
                            }}
                            disabled={saving}
                          />
                        </div>

                        <FormField
                          id="disc-name"
                          label="Nama diskon"
                          value={name}
                          placeholder="Promo Akhir Tahun"
                          error={
                            submitted ? (fieldErrors.name ?? null) : null
                          }
                          disabled={saving}
                          onChange={(v) => {
                            markDirty();
                            setName(v);
                            if (fieldErrors.name) {
                              setFieldErrors((f) => ({ ...f, name: undefined }));
                            }
                          }}
                        />

                        <FormField
                          id="disc-desc"
                          label="Deskripsi (opsional)"
                          value={description}
                          placeholder="Diskon spesial pelanggan"
                          error={null}
                          disabled={saving}
                          onChange={(v) => {
                            markDirty();
                            setDescription(v);
                          }}
                        />
                      </div>

                      <div className="space-y-4 rounded-lg border bg-card p-4">
                        <div className="space-y-2">
                          <Label htmlFor="disc-type">Tipe potongan</Label>
                          <Select
                            value={dtype}
                            onValueChange={(v) => {
                              markDirty();
                              setDtype(v === "fixed" ? "fixed" : "percent");
                            }}
                            disabled={saving}
                          >
                            <SelectTrigger id="disc-type" className="w-full">
                              <SelectValue />
                            </SelectTrigger>
                            <SelectContent>
                              <SelectGroup>
                                <SelectLabel>Tipe Potongan</SelectLabel>
                                <SelectItem value="percent">
                                  Persentase (%)
                                </SelectItem>
                                <SelectItem value="fixed">
                                  Nominal Tetap (Rp)
                                </SelectItem>
                              </SelectGroup>
                            </SelectContent>
                          </Select>
                        </div>

                        <FormField
                          id="disc-value"
                          label={
                            dtype === "percent" ? "Nilai (%)" : "Nominal (Rp)"
                          }
                          inputMode="numeric"
                          value={value}
                          placeholder={dtype === "percent" ? "10" : "5000"}
                          error={
                            submitted ? (fieldErrors.value ?? null) : null
                          }
                          disabled={saving}
                          onChange={(v) => {
                            markDirty();
                            setValue(v.replace(/\D/g, ""));
                            if (fieldErrors.value) {
                              setFieldErrors((f) => ({
                                ...f,
                                value: undefined,
                              }));
                            }
                          }}
                        />

                        {dtype === "percent" && (
                          <FormField
                            id="disc-max"
                            label="Plafon maksimal (Rp, opsional)"
                            inputMode="numeric"
                            value={maxDiscount}
                            placeholder="20000"
                            error={null}
                            disabled={saving}
                            onChange={(v) => {
                              markDirty();
                              setMaxDiscount(v.replace(/\D/g, ""));
                            }}
                          />
                        )}

                        <FormField
                          id="disc-min"
                          label="Minimal belanja (Rp, opsional)"
                          inputMode="numeric"
                          value={minPurchase}
                          placeholder="50000"
                          error={null}
                          disabled={saving}
                          onChange={(v) => {
                            markDirty();
                            setMinPurchase(v.replace(/\D/g, ""));
                          }}
                        />
                      </div>
                    </div>
                  </TabsContent>

                  <TabsContent value="jadwal" className="mt-0 space-y-4">
                    <div className="space-y-4 rounded-lg border bg-card p-4">
                      <div className="flex flex-wrap items-center gap-2">
                        <span className="text-xs font-medium text-muted-foreground">
                          Preset cepat:
                        </span>
                        <Button
                          type="button"
                          variant="outline"
                          size="xs"
                          onClick={() => applyPreset("today")}
                        >
                          Hari ini
                        </Button>
                        <Button
                          type="button"
                          variant="outline"
                          size="xs"
                          onClick={() => applyPreset("7d")}
                        >
                          7 hari
                        </Button>
                        <Button
                          type="button"
                          variant="outline"
                          size="xs"
                          onClick={() => applyPreset("30d")}
                        >
                          30 hari
                        </Button>
                        <Button
                          type="button"
                          variant="outline"
                          size="xs"
                          onClick={() => applyPreset("eom")}
                        >
                          Akhir bulan
                        </Button>
                      </div>

                      <div className="grid gap-4 sm:grid-cols-2">
                        <DateTimePickerField
                          id="disc-start"
                          label="Mulai (WIB)"
                          value={startsLocal}
                          disabled={saving}
                          onChange={(v) => {
                            markDirty();
                            setStartsLocal(v);
                          }}
                        />

                        <DateTimePickerField
                          id="disc-end"
                          label="Selesai (opsional)"
                          value={endsLocal}
                          minDate={parseWibDate(startsLocal)}
                          clearable
                          disabled={saving}
                          error={
                            submitted ? (fieldErrors.endsLocal ?? null) : null
                          }
                          onChange={(v) => {
                            markDirty();
                            setEndsLocal(v);
                            if (fieldErrors.endsLocal) {
                              setFieldErrors((f) => ({
                                ...f,
                                endsLocal: undefined,
                              }));
                            }
                          }}
                        />
                      </div>

                      <div className="flex items-center justify-between gap-2 rounded-md border p-3">
                        <Label htmlFor="disc-rec" className="cursor-pointer">
                          Batasi hari & jam berulang
                        </Label>
                        <Switch
                          id="disc-rec"
                          checked={limitRecurring}
                          onCheckedChange={(v) => {
                            markDirty();
                            setLimitRecurring(v);
                          }}
                          disabled={saving}
                        />
                      </div>

                      {limitRecurring && (
                        <div className="space-y-3 rounded-md border bg-muted/20 p-3">
                          <div className="flex flex-wrap gap-1.5">
                            {DAY_LABELS.map((lbl, idx) => {
                              const active = (daysMask & (1 << idx)) !== 0;
                              return (
                                <Button
                                  key={lbl}
                                  type="button"
                                  size="xs"
                                  variant={active ? "default" : "outline"}
                                  onClick={() => toggleDay(idx)}
                                >
                                  {lbl}
                                </Button>
                              );
                            })}
                          </div>
                          <div className="grid grid-cols-2 gap-3">
                            <div className="space-y-1">
                              <Label htmlFor="disc-tstart" className="text-xs">
                                Jam mulai
                              </Label>
                              <Input
                                id="disc-tstart"
                                type="time"
                                value={timeStart}
                                onChange={(e) => {
                                  markDirty();
                                  setTimeStart(e.target.value);
                                }}
                              />
                            </div>
                            <div className="space-y-1">
                              <Label htmlFor="disc-tend" className="text-xs">
                                Jam selesai
                              </Label>
                              <Input
                                id="disc-tend"
                                type="time"
                                value={timeEnd}
                                onChange={(e) => {
                                  markDirty();
                                  setTimeEnd(e.target.value);
                                }}
                              />
                            </div>
                          </div>
                        </div>
                      )}

                      <p className="rounded-md bg-muted px-3 py-2 text-xs text-muted-foreground">
                        {scheduleSummary}
                      </p>
                    </div>
                  </TabsContent>

                  <TabsContent value="cakupan" className="mt-0">
                    <DiscountScopeSelector
                      scope={scope}
                      catIds={catIds}
                      prodIds={prodIds}
                      categories={categories}
                      products={products}
                      isLoadingProducts={isLoadingProducts}
                      productsError={productsError}
                      error={submitted ? (fieldErrors.scope ?? null) : null}
                      onRetryProducts={onRetryProducts}
                      onScopeChange={(s) => {
                        markDirty();
                        setScope(s);
                        if (fieldErrors.scope) {
                          setFieldErrors((f) => ({ ...f, scope: undefined }));
                        }
                      }}
                      onToggleCategory={(id) => {
                        toggleId(catIds, id, setCatIds);
                        if (fieldErrors.scope) {
                          setFieldErrors((f) => ({ ...f, scope: undefined }));
                        }
                      }}
                      onToggleProduct={(id) => {
                        toggleId(prodIds, id, setProdIds);
                        if (fieldErrors.scope) {
                          setFieldErrors((f) => ({ ...f, scope: undefined }));
                        }
                      }}
                      onSelectManyProducts={(ids) => {
                        markDirty();
                        setProdIds((prev) =>
                          Array.from(new Set([...prev, ...ids])),
                        );
                        if (fieldErrors.scope) {
                          setFieldErrors((f) => ({ ...f, scope: undefined }));
                        }
                      }}
                      onClearProducts={() => {
                        markDirty();
                        setProdIds([]);
                      }}
                    />
                  </TabsContent>

                  <TabsContent value="pemicu" className="mt-0 space-y-4">
                    <div className="space-y-4 rounded-lg border bg-card p-4">
                      <RadioGroup
                        value={trigger}
                        onValueChange={(v) => {
                          markDirty();
                          setTrigger(v === "coupon" ? "coupon" : "auto");
                        }}
                        className="flex gap-6"
                      >
                        <div className="flex items-center gap-2">
                          <RadioGroupItem id="tr-auto" value="auto" />
                          <Label htmlFor="tr-auto" className="cursor-pointer">
                            Otomatis
                          </Label>
                        </div>
                        <div className="flex items-center gap-2">
                          <RadioGroupItem id="tr-coupon" value="coupon" />
                          <Label htmlFor="tr-coupon" className="cursor-pointer">
                            Pakai kode kupon
                          </Label>
                        </div>
                      </RadioGroup>

                      {trigger === "coupon" && (
                        <div className="space-y-4">
                          <div className="flex items-center justify-between gap-4 rounded-md border bg-muted/20 p-3">
                            <div>
                              <Label
                                htmlFor="disc-show-in-pos"
                                className="cursor-pointer font-medium"
                              >
                                Tampilkan di kasir (kasir cukup menyalakan toggle)
                              </Label>
                              <p className="text-xs text-muted-foreground">
                                {showInPos
                                  ? "Kode tidak perlu diketahui kasir. Isi hanya bila ingin bisa dipakai lewat kode juga."
                                  : "Kupon rahasia, hanya bisa dipakai dengan mengetik kode."}
                              </p>
                            </div>
                            <Switch
                              id="disc-show-in-pos"
                              checked={showInPos}
                              disabled={saving}
                              onCheckedChange={(v) => {
                                markDirty();
                                setShowInPos(v);
                                if (v && !couponCode.trim() && fieldErrors.couponCode) {
                                  setFieldErrors((f) => ({
                                    ...f,
                                    couponCode: undefined,
                                  }));
                                }
                              }}
                            />
                          </div>

                          <div className="grid gap-4 sm:grid-cols-2">
                            <div className="space-y-2">
                              <Label htmlFor="disc-coupon">
                                {showInPos
                                  ? "Kode kupon (opsional)"
                                  : "Kode kupon"}
                              </Label>
                              <div className="flex gap-2">
                                <Input
                                  id="disc-coupon"
                                  value={couponCode}
                                  placeholder="HEMAT5K"
                                  className="uppercase"
                                  onChange={(e) => {
                                    markDirty();
                                    setCouponCode(e.target.value.toUpperCase());
                                    if (fieldErrors.couponCode) {
                                      setFieldErrors((f) => ({
                                        ...f,
                                        couponCode: undefined,
                                      }));
                                    }
                                  }}
                                  disabled={saving}
                                />
                                <Button
                                  type="button"
                                  variant="outline"
                                  onClick={() => {
                                    markDirty();
                                    setCouponCode(randomCouponCode());
                                    setFieldErrors((f) => ({
                                      ...f,
                                      couponCode: undefined,
                                    }));
                                  }}
                                >
                                  <Shuffle className="size-4" />
                                  Acak
                                </Button>
                              </div>
                              {submitted && fieldErrors.couponCode && (
                                <p className="text-xs text-destructive">
                                  {fieldErrors.couponCode}
                                </p>
                              )}
                            </div>

                            <FormField
                              id="disc-limit"
                              label="Batas pemakaian total (opsional)"
                              inputMode="numeric"
                              value={usageLimit}
                              placeholder="100"
                              error={null}
                              disabled={saving}
                              onChange={(v) => {
                                markDirty();
                                setUsageLimit(v.replace(/\D/g, ""));
                              }}
                            />
                          </div>
                        </div>
                      )}
                    </div>
                  </TabsContent>
                </div>
              </Tabs>
            </div>

            <DialogFooter className="shrink-0 flex-wrap items-center justify-between gap-2 border-t bg-background px-6 py-4">
              <div className="text-xs text-destructive">
                {submitError ?? ""}
              </div>
              <div className="flex items-center gap-2">
                <Button
                  type="button"
                  variant="outline"
                  onClick={() => handleClose(false)}
                  disabled={saving}
                >
                  Batal
                </Button>
                <Button type="submit" disabled={saving}>
                  {saving && <Loader2 className="size-4 animate-spin" />}
                  {saving ? "Menyimpan..." : "Simpan"}
                </Button>
              </div>
            </DialogFooter>
          </form>
        </DialogContent>
      </Dialog>

      <AlertDialog open={confirmDiscard} onOpenChange={setConfirmDiscard}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>Buang perubahan?</AlertDialogTitle>
            <AlertDialogDescription>
              Ada perubahan diskon yang belum disimpan.
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel>Lanjut edit</AlertDialogCancel>
            <AlertDialogAction
              variant="destructive"
              onClick={() => {
                setConfirmDiscard(false);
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
