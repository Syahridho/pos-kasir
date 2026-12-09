import jsQR from "jsqr";

export type ParsedQrisPreview = {
  payload: string;
  merchantName: string;
  nmid: string;
};

export function crc16Ccitt(text: string): string {
  let crc = 0xffff;
  for (let i = 0; i < text.length; i++) {
    crc ^= text.charCodeAt(i) << 8;
    for (let bit = 0; bit < 8; bit++) {
      if ((crc & 0x8000) !== 0) {
        crc = ((crc << 1) ^ 0x1021) & 0xffff;
      } else {
        crc = (crc << 1) & 0xffff;
      }
    }
  }
  return crc.toString(16).toUpperCase().padStart(4, "0");
}

function parseTlv(payload: string): { tag: string; value: string }[] {
  const items: { tag: string; value: string }[] = [];
  let i = 0;
  while (i < payload.length) {
    if (i + 4 > payload.length) throw new Error("Format TLV QRIS tidak valid.");
    const tag = payload.slice(i, i + 2);
    const len = Number.parseInt(payload.slice(i + 2, i + 4), 10);
    if (Number.isNaN(len) || len < 0 || i + 4 + len > payload.length) {
      throw new Error(`Panjang tag ${tag} tidak valid.`);
    }
    items.push({ tag, value: payload.slice(i + 4, i + 4 + len) });
    i += 4 + len;
  }
  return items;
}

export function validateQrisPayload(raw: string): ParsedQrisPreview {
  const payload = raw.trim();
  if (payload.length < 12) {
    throw new Error("Payload QRIS terlalu pendek.");
  }
  const items = parseTlv(payload);
  const last = items[items.length - 1];
  if (!last || last.tag !== "63" || last.value.length !== 4) {
    throw new Error("Tag CRC (63) QRIS tidak ditemukan.");
  }
  const expected = crc16Ccitt(payload.slice(0, payload.length - 4));
  if (last.value.toUpperCase() !== expected) {
    throw new Error("Checksum CRC QRIS tidak valid.");
  }

  let merchantName = "";
  let nmid = "";
  for (const item of items) {
    if (item.tag === "59") {
      merchantName = item.value;
    } else if (item.tag === "51") {
      try {
        const subs = parseTlv(item.value);
        const found = subs.find((s) => s.tag === "02");
        if (found) nmid = found.value;
      } catch {
        // Abaikan subtag non-TLV.
      }
    }
  }

  return { payload, merchantName, nmid };
}

export async function decodeQrisImageFile(
  file: File,
): Promise<ParsedQrisPreview> {
  const url = URL.createObjectURL(file);
  try {
    const img = await new Promise<HTMLImageElement>((resolve, reject) => {
      const el = new Image();
      el.onload = () => resolve(el);
      el.onerror = () => reject(new Error("Gagal membaca file gambar QRIS."));
      el.src = url;
    });

    const canvas = document.createElement("canvas");
    canvas.width = img.naturalWidth || img.width;
    canvas.height = img.naturalHeight || img.height;
    const ctx = canvas.getContext("2d");
    if (!ctx) throw new Error("Canvas tidak tersedia di browser.");
    ctx.drawImage(img, 0, 0);

    const imageData = ctx.getImageData(0, 0, canvas.width, canvas.height);
    const decoded = jsQR(imageData.data, imageData.width, imageData.height);
    if (!decoded?.data) {
      throw new Error("QR code tidak terdeteksi pada gambar.");
    }

    return validateQrisPayload(decoded.data);
  } finally {
    URL.revokeObjectURL(url);
  }
}
