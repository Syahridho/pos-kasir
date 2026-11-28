import { useEffect, useState } from "react";
import { ConnectError } from "@connectrpc/connect";
import {
  AlertCircle,
  CheckCircle2,
  Minus,
  Plus,
  ShoppingCart,
  Trash2,
} from "lucide-react";

import { productClient, saleClient } from "./api";
import type { Product } from "./gen/pos/v1/product_pb";

import { Alert, AlertDescription, AlertTitle } from "@/components/ui/alert";
import { Button } from "@/components/ui/button.tsx";
import {
  Card,
  CardContent,
  CardFooter,
  CardHeader,
  CardTitle,
} from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Separator } from "@/components/ui/separator";

type CartItem = { product: Product; qty: number };
type Notice = { type: "ok" | "error"; text: string } | null;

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

  async function loadProducts() {
    const res = await productClient.listProducts({});
    setProducts(res.products);
  }

  useEffect(() => {
    loadProducts().catch((e) => setNotice({ type: "error", text: errText(e) }));
  }, []);

  async function addProduct() {
    try {
      await productClient.createProduct({ name, price: BigInt(price) });
      setName("");
      setPrice("");
      await loadProducts();
    } catch (e) {
      setNotice({ type: "error", text: errText(e) });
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
            </CardHeader>
            <CardContent>
              {products.length === 0 ? (
                <p className="text-sm text-muted-foreground">
                  Belum ada produk. Tambahkan di bawah.
                </p>
              ) : (
                <div className="grid grid-cols-2 gap-3 sm:grid-cols-3 md:grid-cols-4">
                  {products.map((p) => (
                    <button
                      key={p.id}
                      onClick={() => addToCart(p)}
                      className="rounded-lg border bg-card p-4 text-left shadow-sm transition hover:border-primary hover:shadow-md active:scale-95"
                    >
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

          <Card>
            <CardHeader>
              <CardTitle>Tambah produk</CardTitle>
            </CardHeader>
            <CardContent className="flex flex-col gap-3 sm:flex-row sm:items-end">
              <div className="flex-1 space-y-2">
                <Label htmlFor="name">Nama</Label>
                <Input
                  id="name"
                  value={name}
                  onChange={(e: any) => setName(e.target.value)}
                  placeholder="Kopi Susu"
                />
              </div>
              <div className="space-y-2 sm:w-40">
                <Label htmlFor="price">Harga</Label>
                <Input
                  id="price"
                  inputMode="numeric"
                  value={price}
                  onChange={(e: any) =>
                    setPrice(e.target.value.replace(/\D/g, ""))
                  }
                  placeholder="18000"
                />
              </div>
              <Button onClick={addProduct} disabled={!name.trim() || !price}>
                Simpan
              </Button>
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
