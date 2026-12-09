/** Format uang (integer rupiah) untuk ditampilkan. */
export const formatRupiah = (value: number | bigint) =>
  "Rp" + Number(value).toLocaleString("id-ID");
