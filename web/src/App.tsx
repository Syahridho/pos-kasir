import {
  useEffect,
  useRef,
  useState,
  type ChangeEvent,
  type FormEvent,
} from "react";
import { ConnectError } from "@connectrpc/connect";
import {
  AlertCircle,
  CheckCircle2,
  Image as ImageIcon,
  ImagePlus,
  Minus,
  Plus,
  ShoppingCart,
  Trash2,
} from "lucide-react";

import { imageSrc, productClient, saleClient, uploadImage } from "./api";
import type { Product } from "./gen/pos/v1/product_pb";

import { Alert, AlertDescription, AlertTitle } from "@/components/ui/alert";
import { Button } from "@/components/ui/button.tsx";
import {
  Card,
  CardAction,
  CardContent,
  CardFooter,
  CardHeader,
  CardTitle,
} from "@/components/ui/card";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogHeader,
  DialogTitle,
  DialogTrigger,
} from "@/components/ui/dialog";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Separator } from "@/components/ui/separator";

type CartItem = { product: Product; qty: number };
type Notice = { type: "ok" | "error"; text: string } | null;

const MAX_IMAGE_BYTES = 2 * 1024 * 1024;
const ALLOWED_IMAGE_TYPES = ["image/jpeg", "image/png", "image/webp"];

const rupiah = (n: number | bigint) => "Rp" + Number(n).toLocaleString("id-ID");

// Mulai dari 101 supaya tidak bentrok dengan struk tes sebelumnya
function nextReceiptNo() {
  const d = new Date().toISOString().slice(0, 10).replaceAll("-", "");
  const n = Number(localStorage.getItem("receipt_seq") ?? "100") + 1;
  localStorage.setItem("receipt_seq", String(n));
  return `KSR1-${d}-${String(n).padStart(4, "0")}`;
}

const errText = (e: unknown) =>
  e instanceof ConnectError ? e.rawMessage : String(e);

export default function App() {
  const [products, setProducts] = useState<Product[]>([]);
  const [cart, setCart] = useState<CartItem[]>([]);
  const [cash, setCash] = useState("");
  const [notice, setNotice] = useState<Notice>(null);
  const [name, setName] = useState("");
  const [price, setPrice] = useState("");
  const [dialogOpen, setDialogOpen] = useState(false);
  const [saving, setSaving] = useState(false);
  const [nameError, setNameError] = useState<string | null>(null);
  const [priceError, setPriceError] = useState<string | null>(null);
  const [formError, setFormError] = useState<string | null>(null);
  const [imageFile, setImageFile] = useState<File | null>(null);
  const [imagePreview, setImagePreview] = useState<string | null>(null);
  const [imageError, setImageError] = useState<string | null>(null);
  const fileInputRef = useRef<HTMLInputElement>(null);

  function pickImage(e: ChangeEvent<HTMLInputElement>) {
    const file = e.target.files?.[0];
    e.target.value = "";
    if (!file) return;

    if (!ALLOWED_IMAGE_TYPES.includes(file.type)) {
      setImageError("Format gambar harus JPG, PNG, atau WebP.");
      return;
    }
    if (file.size > MAX_IMAGE_BYTES) {
      setImageError("Ukuran gambar maksimal 2 MB.");
      return;
    }

    setImageError(null);
    setImageFile(file);
    setImagePreview((old) => {
      if (old) URL.revokeObjectURL(old);
      return URL.createObjectURL(file);
    });
  }

  function clearImage() {
    setImageFile(null);
    setImageError(null);
    setImagePreview((old) => {
      if (old) URL.revokeObjectURL(old);
      return null;
    });
  }

  async function loadProducts() {
    const res = await productClient.listProducts({});
    setProducts(res.products);
  }

  useEffect(() => {
    loadProducts().catch((e) => setNotice({ type: "error", text: errText(e) }));
  }, []);

  async function addProduct(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const cleanName = name.trim();
    const priceValue = Number(price);
    const nextNameError =
      cleanName === "" ? "Nama produk wajib diisi." : null;
    const nextPriceError =
      price.trim() === "" || !Number.isFinite(priceValue) || priceValue <= 0
        ? "Harga harus berupa angka lebih dari 0."
        : null;

    setNameError(nextNameError);
    setPriceError(nextPriceError);
    setFormError(null);
    if (nextNameError || nextPriceError) return;

    setSaving(true);
    try {
      let imageUrl = "";
      if (imageFile) {
        try {
          imageUrl = await uploadImage(imageFile);
        } catch (uploadErr) {
          setFormError(
            `Gambar gagal diunggah. ${uploadErr instanceof Error ? uploadErr.message : String(uploadErr)}`,
          );
          return;
        }
      }

      await productClient.createProduct({
        name: cleanName,
        price: BigInt(price),
        imageUrl,
      });
      setName("");
      setPrice("");
      clearImage();
      setDialogOpen(false);
      await loadProducts();
      setNotice({ type: "ok", text: `Produk "${cleanName}" berhasil disimpan.` });
    } catch (err) {
      setFormError(`Produk gagal disimpan. ${errText(err)}`);
    } finally {
      setSaving(false);
    }
  }

  function addToCart(p: Product) {
    setCart((prev) => {
      const found = prev.find((c) => c.product.id === p.id);
      if (found) {
        return prev.map((c) =>
          c.product.id === p.id ? { ...c, qty: c.qty + 1 } : c,
        );
      }
      return [...prev, { product: p, qty: 1 }];
    });
  }

  function changeQty(id: string, delta: number) {
    setCart((prev) =>
      prev
        .map((c) => (c.product.id === id ? { ...c, qty: c.qty + delta } : c))
        .filter((c) => c.qty > 0),
    );
  }

  const total = cart.reduce((s, c) => s + Number(c.product.price) * c.qty, 0);
  const change = Number(cash || 0) - total;
  const canPay = cart.length > 0 && cash !== "" && change >= 0;

  async function pay() {
    try {
      const res = await saleClient.createSale({
        id: crypto.randomUUID(),
        receiptNo: nextReceiptNo(),
        items: cart.map((c) => ({
          productId: c.product.id,
          qty: BigInt(c.qty),
        })),
        cashReceived: BigInt(cash),
      });
      setNotice({
        type: "ok",
        text: `${res.receiptNo} berhasil. Kembalian ${rupiah(res.change)}`,
      });
      setCart([]);
      setCash("");
    } catch (e) {
      setNotice({ type: "error", text: errText(e) });
    }
  }

  const quickCash = [50000, 100000, 200000];

  return (
    <div className="min-h-screen bg-muted/40 p-4 md:p-6">
      <div className="mx-auto grid max-w-6xl gap-6 lg:grid-cols-[1fr_380px]">
        {/* Kiri: produk */}
        <div className="space-y-6">
          <Card>
            <CardHeader>
              <CardTitle>Produk</CardTitle>
              <CardAction>
                <Dialog
                  open={dialogOpen}
                  onOpenChange={(open: boolean) => {
                    setDialogOpen(open);
                    if (!open) {
                      setNameError(null);
                      setPriceError(null);
                      setFormError(null);
                    }
                  }}
                >
                  <DialogTrigger
                    render={
                      <Button size="sm" variant="outline" className="h-9 px-3">
                        <Plus />
                        Tambah produk
                      </Button>
                    }
                  />
                  <DialogContent className="sm:max-w-md">
                    <DialogHeader>
                      <DialogTitle>Tambah produk</DialogTitle>
                      <DialogDescription>
                        Isi nama dan harga jual produk baru.
                      </DialogDescription>
                    </DialogHeader>
                    <form onSubmit={addProduct} className="space-y-4">
                      {formError && (
                        <p className="flex items-start gap-2 rounded-lg border border-destructive/40 bg-destructive/10 p-3 text-sm text-destructive">
                          <AlertCircle className="mt-0.5 size-4 shrink-0" />
                          {formError}
                        </p>
                      )}
                      <div className="space-y-2">
                        <Label htmlFor="product-name">Nama</Label>
                        <Input
                          id="product-name"
                          autoFocus
                          value={name}
                          onChange={(e) => {
                            setName(e.target.value);
                            if (nameError) setNameError(null);
                          }}
                          placeholder="Kopi Susu"
                          aria-invalid={nameError ? true : undefined}
                          aria-describedby={
                            nameError ? "product-name-error" : undefined
                          }
                          disabled={saving}
                        />
                        {nameError && (
                          <p
                            id="product-name-error"
                            className="text-sm text-destructive"
                          >
                            {nameError}
                          </p>
                        )}
                      </div>
                      <div className="space-y-2">
                        <Label htmlFor="product-price">Harga</Label>
                        <Input
                          id="product-price"
                          inputMode="numeric"
                          value={price}
                          onChange={(e) => {
                            setPrice(e.target.value.replace(/\D/g, ""));
                            if (priceError) setPriceError(null);
                          }}
                          placeholder="18000"
                          aria-invalid={priceError ? true : undefined}
                          aria-describedby={
                            priceError ? "product-price-error" : undefined
                          }
                          disabled={saving}
                        />
                        {priceError && (
                          <p
                            id="product-price-error"
                            className="text-sm text-destructive"
                          >
                            {priceError}
                          </p>
                        )}
                      </div>
                      <div className="space-y-2">
                        <Label htmlFor="product-image">Gambar (opsional)</Label>
                        <input
                          ref={fileInputRef}
                          id="product-image"
                          type="file"
                          accept="image/jpeg,image/png,image/webp"
                          className="sr-only"
                          onChange={pickImage}
                          disabled={saving}
                        />
                        {imagePreview ? (
                          <div className="space-y-2">
                            <img
                              src={imagePreview}
                              alt="Pratinjau gambar produk"
                              className="h-32 w-full rounded-lg border object-cover"
                            />
                            <div className="flex gap-2">
                              <Button
                                type="button"
                                variant="outline"
                                className="h-11 px-4"
                                disabled={saving}
                                onClick={() => fileInputRef.current?.click()}
                              >
                                Ganti gambar
                              </Button>
                              <Button
                                type="button"
                                variant="ghost"
                                className="h-11 px-4"
                                disabled={saving}
                                onClick={clearImage}
                              >
                                Hapus
                              </Button>
                            </div>
                          </div>
                        ) : (
                          <Button
                            type="button"
                            variant="outline"
                            className="h-11 w-full justify-start px-4"
                            disabled={saving}
                            onClick={() => fileInputRef.current?.click()}
                          >
                            <ImagePlus />
                            Pilih gambar
                          </Button>
                        )}
                        <p className="text-xs text-muted-foreground">
                          JPG, PNG, atau WebP, maksimal 2 MB.
                        </p>
                        {imageError && (
                          <p className="text-sm text-destructive">{imageError}</p>
                        )}
                      </div>
                      <div className="flex justify-end gap-2 pt-2">
                        <Button
                          type="button"
                          variant="outline"
                          className="h-11 px-4"
                          disabled={saving}
                          onClick={() => setDialogOpen(false)}
                        >
                          Batal
                        </Button>
                        <Button
                          type="submit"
                          className="h-11 px-4"
                          disabled={saving}
                        >
                          {saving ? "Menyimpan…" : "Simpan"}
                        </Button>
                      </div>
                    </form>
                  </DialogContent>
                </Dialog>
              </CardAction>
            </CardHeader>
            <CardContent>
              {products.length === 0 ? (
                <p className="text-sm text-muted-foreground">
                  Belum ada produk. Klik Tambah produk untuk mengisi daftar.
                </p>
              ) : (
                <div className="grid grid-cols-2 gap-3 sm:grid-cols-3 md:grid-cols-4">
                  {products.map((p) => (
                    <button
                      key={p.id}
                      onClick={() => addToCart(p)}
                      className="rounded-lg border bg-card p-3 text-left shadow-sm transition hover:border-primary hover:shadow-md active:scale-95"
                    >
                      <div className="mb-2 flex aspect-[4/3] items-center justify-center overflow-hidden rounded-md bg-muted">
                        {p.imageUrl ? (
                          <img
                            src={imageSrc(p.imageUrl)}
                            alt={p.name}
                            loading="lazy"
                            className="size-full object-cover"
                          />
                        ) : (
                          <ImageIcon
                            className="size-4 text-muted-foreground"
                            strokeWidth={1.5}
                            aria-hidden="true"
                          />
                        )}
                      </div>
                      <div className="font-medium leading-tight">{p.name}</div>
                      <div className="mt-1 text-sm text-muted-foreground">
                        {rupiah(p.price)}
                      </div>
                    </button>
                  ))}
                </div>
              )}
            </CardContent>
          </Card>
        </div>

        {/* Kanan: keranjang */}
        <Card className="h-fit lg:sticky lg:top-6">
          <CardHeader>
            <CardTitle className="flex items-center gap-2">
              <ShoppingCart className="size-5" />
              Keranjang
            </CardTitle>
          </CardHeader>

          <CardContent className="space-y-3">
            {cart.length === 0 && (
              <p className="text-sm text-muted-foreground">
                Klik produk untuk menambah.
              </p>
            )}

            {cart.map((c) => (
              <div key={c.product.id} className="flex items-center gap-2">
                <div className="min-w-0 flex-1">
                  <div className="truncate text-sm font-medium">
                    {c.product.name}
                  </div>
                  <div className="text-xs text-muted-foreground">
                    {rupiah(c.product.price)}
                  </div>
                </div>
                <Button
                  size="icon"
                  variant="outline"
                  className="size-7"
                  onClick={() => changeQty(c.product.id, -1)}
                >
                  {c.qty === 1 ? (
                    <Trash2 className="size-3.5" />
                  ) : (
                    <Minus className="size-3.5" />
                  )}
                </Button>
                <span className="w-6 text-center text-sm">{c.qty}</span>
                <Button
                  size="icon"
                  variant="outline"
                  className="size-7"
                  onClick={() => changeQty(c.product.id, 1)}
                >
                  <Plus className="size-3.5" />
                </Button>
                <div className="w-24 text-right text-sm">
                  {rupiah(Number(c.product.price) * c.qty)}
                </div>
              </div>
            ))}

            <Separator />

            <div className="flex items-center justify-between text-lg font-semibold">
              <span>Total</span>
              <span>{rupiah(total)}</span>
            </div>

            <div className="space-y-2">
              <Label htmlFor="cash">Uang diterima</Label>
              <Input
                id="cash"
                inputMode="numeric"
                value={cash}
                onChange={(e: any) =>
                  setCash(e.target.value.replace(/\D/g, ""))
                }
                placeholder="0"
              />
              <div className="flex flex-wrap gap-2">
                <Button
                  size="sm"
                  variant="secondary"
                  disabled={total === 0}
                  onClick={() => setCash(String(total))}
                >
                  Uang pas
                </Button>
                {quickCash.map((n) => (
                  <Button
                    key={n}
                    size="sm"
                    variant="secondary"
                    onClick={() => setCash(String(n))}
                  >
                    {n / 1000}rb
                  </Button>
                ))}
              </div>
            </div>

            {cash !== "" && (
              <div className="flex items-center justify-between rounded-md bg-muted p-3">
                <span className="text-sm">Kembalian</span>
                <span
                  className={
                    change >= 0
                      ? "font-semibold"
                      : "font-semibold text-destructive"
                  }
                >
                  {change >= 0 ? rupiah(change) : "Uang kurang"}
                </span>
              </div>
            )}
          </CardContent>

          <CardFooter className="flex-col gap-2">
            <Button
              className="w-full"
              size="lg"
              disabled={!canPay}
              onClick={pay}
            >
              Bayar Cash
            </Button>
            <Button
              className="w-full"
              variant="ghost"
              disabled={cart.length === 0}
              onClick={() => setCart([])}
            >
              Kosongkan
            </Button>

            {notice && (
              <Alert
                variant={notice.type === "error" ? "destructive" : "default"}
              >
                {notice.type === "error" ? (
                  <AlertCircle className="size-4" />
                ) : (
                  <CheckCircle2 className="size-4" />
                )}
                <AlertTitle>
                  {notice.type === "error" ? "Gagal" : "Sukses"}
                </AlertTitle>
                <AlertDescription>{notice.text}</AlertDescription>
              </Alert>
            )}
          </CardFooter>
        </Card>
      </div>
    </div>
  );
}
