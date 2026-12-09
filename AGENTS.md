# AGENTS.md

## web/ — struktur & aturan frontend

Frontend `web/src` memakai atomic design + pemisahan Page/View:

```
components/atoms/       # elemen terkecil tanpa logika bisnis (Money, ProductImage)
components/molecules/   # gabungan atom (FormField, ImagePicker, ProductCard, ProductCardSkeleton, CartItemRow, QuickCashButtons, NoticeAlert)
components/organisms/   # bagian layar utuh (ProductCatalog, ProductGrid, ProductGridSkeleton, CartPanel, AddProductDialog)
components/templates/   # kerangka layout tanpa data (PosLayout)
components/ui/          # shadcn — JANGAN diubah
components/templates/   # PosLayout (header pengguna + 2 kolom), AuthLayout
views/                  # PosView, LoginView: murni props -> JSX
pages/                  # PosPage, LoginPage, RootPage (gate status auth)
hooks/                  # useAuth/AuthProvider, useGoogleSignIn, useProducts, useCart, useCheckout, useProductForm
lib/                    # fungsi murni + tipe: auth, formatRupiah, cartTotal, cashChange, canPay, validateImageFile, nextReceiptNo, errorText
api.ts                  # klien RPC/upload + login/logout — tetap satu file, jangan dipecah
App.tsx                 # AuthProvider + RootPage
```

Aturan:

1. Hanya `pages/` dan `hooks/` yang boleh mengimpor `@/api`. Page menyambungkan hooks ke View; View tidak memanggil API, `fetch`, atau `useEffect` untuk data.
2. Arah impor satu arah: `atoms <- molecules <- organisms <- templates <- views <- pages`. Jangan impor balik ke arah sebaliknya.
3. State bisnis ada di hooks/page. State UI lokal murni (mis. dialog terbuka) boleh di komponen pemakainya.
4. Perhitungan (total, kembalian) dan format rupiah ada di `lib/` sebagai fungsi murni; uang tetap integer, format hanya saat tampil.
5. Props bertipe eksplisit, tanpa `any`. Pakai alias `@/`. Satu komponen per file, nama file = nama komponen.
6. Jangan menambah library baru dan jangan mengedit `components/ui/` atau `web/src/gen/`.
7. Jangan memecah komponen kecil yang hanya dipakai sekali; atomic design dipakai untuk memperjelas, bukan memperbanyak file.
8. Login memakai Google Identity Services (skrip resmi, tanpa library tambahan). Sesi hanya di cookie HttpOnly; jangan pernah menyimpan token di localStorage/sessionStorage. RPC/upload memakai `credentials: "include"` dari transport di `api.ts`, dan status auth dikembalikan ke login saat backend membalas Unauthenticated.
9. Keadaan daftar produk dipilih di View dari props (`isLoading`, `loadError`): skeleton hanya saat pemuatan awal, daftar lama tetap tampil saat reload setelah menyimpan. Skeleton memakai `aria-hidden` + teks `sr-only`, container `aria-busy`, dan `motion-reduce:animate-none`.

Verifikasi: `cd web && npm run build` harus lulus. `npm run lint` masih melaporkan error lama di `components/ui/button.tsx` dan warning di file generate.
