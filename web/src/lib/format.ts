/** Format angka ribuan gaya Indonesia tanpa simbol mata uang (mis. 20.000). */
export const formatThousandsId = (value: number | bigint) =>
  Number(value).toLocaleString("id-ID");

/** Format uang (integer rupiah) untuk ditampilkan. */
export const formatRupiah = (value: number | bigint) =>
  "Rp" + formatThousandsId(value);
