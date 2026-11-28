// src/api.ts
import { createClient } from "@connectrpc/connect";
import { createConnectTransport } from "@connectrpc/connect-web";
import { ProductService } from "./gen/pos/v1/product_pb";
import { SaleService } from "./gen/pos/v1/sale_pb";

/** Satu tempat untuk alamat backend. Kosong = memakai origin yang sama (proxy dev). */
export const API_URL = (import.meta.env.VITE_API_URL ?? "").replace(/\/$/, "");

const transport = createConnectTransport({ baseUrl: `${API_URL}/` });

export const productClient = createClient(ProductService, transport);
export const saleClient = createClient(SaleService, transport);

/** Alamat yang bisa dipakai di <img src>, termasuk untuk path relatif dari server. */
export const imageSrc = (path: string) =>
  path.startsWith("http://") || path.startsWith("https://")
    ? path
    : `${API_URL}${path}`;

/** Unggah gambar produk, mengembalikan path gambar dari server. */
export async function uploadImage(file: File): Promise<string> {
  const body = new FormData();
  body.append("image", file);

  const res = await fetch(`${API_URL}/upload`, { method: "POST", body });

  let data: { image_url?: string; error?: string } = {};
  try {
    data = await res.json();
  } catch {
    // Respons bukan JSON, pakai pesan umum di bawah.
  }

  if (!res.ok) {
    throw new Error(data.error ?? `Gambar gagal diunggah (${res.status}).`);
  }
  if (!data.image_url) {
    throw new Error("Server tidak mengembalikan alamat gambar.");
  }

  return data.image_url;
}
