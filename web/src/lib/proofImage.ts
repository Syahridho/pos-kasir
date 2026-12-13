const MAX_PROOF_DIMENSION = 1280;
const TARGET_PROOF_BYTES = 300 * 1024;

export function canUseInAppCamera(): boolean {
  if (typeof window === "undefined" || typeof navigator === "undefined") {
    return false;
  }
  return (
    window.isSecureContext &&
    typeof navigator.mediaDevices?.getUserMedia === "function"
  );
}

async function canvasToBlob(
  canvas: HTMLCanvasElement,
  mimeType: string,
  quality: number,
): Promise<Blob | null> {
  return new Promise((resolve) => {
    canvas.toBlob((blob) => resolve(blob), mimeType, quality);
  });
}

async function encodeCanvasProof(
  canvas: HTMLCanvasElement,
): Promise<{ blob: Blob; bytes: Uint8Array; mimeType: string }> {
  let chosenMime = "image/webp";
  let blob = await canvasToBlob(canvas, chosenMime, 0.8);
  if (!blob || blob.type !== "image/webp") {
    chosenMime = "image/jpeg";
    blob = await canvasToBlob(canvas, chosenMime, 0.8);
  }
  if (blob && blob.size > TARGET_PROOF_BYTES) {
    const smaller = await canvasToBlob(canvas, chosenMime, 0.65);
    if (smaller && smaller.size < blob.size) {
      blob = smaller;
    }
  }
  if (!blob) {
    throw new Error("Gagal mengonversi foto bukti.");
  }
  const buf = await blob.arrayBuffer();
  return {
    blob,
    bytes: new Uint8Array(buf),
    mimeType: blob.type || chosenMime,
  };
}

/** Tangkap satu frame dari elemen video (maks 1280px, WebP/JPEG ~0.8, target < 300 KB). */
export async function captureVideoFrame(video: HTMLVideoElement): Promise<{
  bytes: Uint8Array;
  mimeType: string;
  previewUrl: string;
}> {
  const srcWidth = video.videoWidth || 1280;
  const srcHeight = video.videoHeight || 720;
  const scale = Math.min(
    1,
    MAX_PROOF_DIMENSION / Math.max(srcWidth, srcHeight, 1),
  );
  const width = Math.max(1, Math.round(srcWidth * scale));
  const height = Math.max(1, Math.round(srcHeight * scale));

  const canvas = document.createElement("canvas");
  canvas.width = width;
  canvas.height = height;
  const ctx = canvas.getContext("2d");
  if (!ctx) {
    throw new Error("Canvas tidak tersedia di browser ini.");
  }
  ctx.drawImage(video, 0, 0, width, height);

  const { blob, bytes, mimeType } = await encodeCanvasProof(canvas);
  return {
    bytes,
    mimeType,
    previewUrl: URL.createObjectURL(blob),
  };
}

/** Kompres gambar dari fallback kamera perangkat dengan orientasi EXIF yang benar. */
export async function compressProofImage(file: File): Promise<{
  bytes: Uint8Array;
  mimeType: string;
  previewUrl: string;
}> {
  const allowed = new Set(["image/jpeg", "image/png", "image/webp"]);
  if (file.type && !allowed.has(file.type)) {
    throw new Error("Format gambar harus JPEG, PNG, atau WebP.");
  }

  let sourceWidth = 0;
  let sourceHeight = 0;
  let drawSource: CanvasImageSource | null = null;
  let bitmapToClose: ImageBitmap | null = null;
  let objectUrlToRevoke: string | null = null;

  try {
    if (typeof createImageBitmap === "function") {
      try {
        const bitmap = await createImageBitmap(file, {
          imageOrientation: "from-image",
        });
        bitmapToClose = bitmap;
        drawSource = bitmap;
        sourceWidth = bitmap.width;
        sourceHeight = bitmap.height;
      } catch {
        // Fallback ke Image element di bawah
      }
    }

    if (!drawSource) {
      objectUrlToRevoke = URL.createObjectURL(file);
      const img = await new Promise<HTMLImageElement>((resolve, reject) => {
        const el = new Image();
        el.onload = () => resolve(el);
        el.onerror = () => reject(new Error("File bukan gambar yang valid."));
        el.src = objectUrlToRevoke!;
      });
      drawSource = img;
      sourceWidth = img.naturalWidth || 1;
      sourceHeight = img.naturalHeight || 1;
    }

    const scale = Math.min(
      1,
      MAX_PROOF_DIMENSION / Math.max(sourceWidth, sourceHeight, 1),
    );
    const width = Math.max(1, Math.round(sourceWidth * scale));
    const height = Math.max(1, Math.round(sourceHeight * scale));

    const canvas = document.createElement("canvas");
    canvas.width = width;
    canvas.height = height;
    const ctx = canvas.getContext("2d");
    if (!ctx) {
      throw new Error("Canvas tidak tersedia di browser ini.");
    }
    ctx.drawImage(drawSource, 0, 0, width, height);

    const { blob, bytes, mimeType } = await encodeCanvasProof(canvas);
    return {
      bytes,
      mimeType,
      previewUrl: URL.createObjectURL(blob),
    };
  } finally {
    bitmapToClose?.close();
    if (objectUrlToRevoke) {
      URL.revokeObjectURL(objectUrlToRevoke);
    }
  }
}
