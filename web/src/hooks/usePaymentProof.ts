import { useCallback, useState } from "react";
import { Code, ConnectError } from "@connectrpc/connect";

import { paymentProofClient } from "@/api";

const MAX_PROOF_DIMENSION = 1280;
const TARGET_PROOF_BYTES = 300 * 1024;

export function proofErrorText(err: unknown): string {
  if (err instanceof ConnectError) {
    switch (err.code) {
      case Code.ResourceExhausted:
        return "Terlalu banyak unggahan, coba sebentar lagi.";
      case Code.InvalidArgument:
        return err.rawMessage || "File bukan gambar yang valid / terlalu besar.";
      case Code.PermissionDenied:
        return err.rawMessage || "Anda tidak memiliki izin untuk tindakan ini.";
      case Code.FailedPrecondition:
        return err.rawMessage || "Tindakan tidak dapat diproses saat ini.";
      case Code.Unavailable:
      case Code.DeadlineExceeded:
        return "Server tidak terjangkau. Periksa koneksi lalu coba lagi.";
      default:
        return err.rawMessage || "Gagal memproses bukti pembayaran.";
    }
  }
  if (err instanceof Error && err.message.trim()) {
    return err.message;
  }
  return "Terjadi kesalahan saat memproses bukti pembayaran.";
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

/** Kompres gambar bukti di browser (maks 1280px, WebP/JPEG ~0.8, target < 300 KB). */
export async function compressProofImage(
  file: File,
): Promise<{ bytes: Uint8Array; mimeType: string }> {
  const allowed = new Set(["image/jpeg", "image/png", "image/webp"]);
  if (!allowed.has(file.type)) {
    throw new Error("Format gambar harus JPEG, PNG, atau WebP.");
  }

  const bitmapUrl = URL.createObjectURL(file);
  try {
    const img = await new Promise<HTMLImageElement>((resolve, reject) => {
      const el = new Image();
      el.onload = () => resolve(el);
      el.onerror = () => reject(new Error("File bukan gambar yang valid."));
      el.src = bitmapUrl;
    });

    const scale = Math.min(
      1,
      MAX_PROOF_DIMENSION / Math.max(img.naturalWidth || 1, img.naturalHeight || 1),
    );
    const width = Math.max(1, Math.round(img.naturalWidth * scale));
    const height = Math.max(1, Math.round(img.naturalHeight * scale));

    const canvas = document.createElement("canvas");
    canvas.width = width;
    canvas.height = height;
    const ctx = canvas.getContext("2d");
    if (!ctx) {
      const buf = await file.arrayBuffer();
      return { bytes: new Uint8Array(buf), mimeType: file.type };
    }
    ctx.drawImage(img, 0, 0, width, height);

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
      const buf = await file.arrayBuffer();
      return { bytes: new Uint8Array(buf), mimeType: file.type };
    }
    const buf = await blob.arrayBuffer();
    return { bytes: new Uint8Array(buf), mimeType: blob.type || chosenMime };
  } finally {
    URL.revokeObjectURL(bitmapUrl);
  }
}

export function usePaymentProof() {
  const [isUploading, setIsUploading] = useState(false);
  const [isLoadingUrl, setIsLoadingUrl] = useState(false);
  const [isDeleting, setIsDeleting] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const uploadProof = useCallback(
    async (params: {
      clientRef: string;
      transactionId?: string;
      bytes: Uint8Array;
      mimeType: string;
    }) => {
      setIsUploading(true);
      setError(null);
      try {
        const res = await paymentProofClient.uploadPaymentProof({
          clientRef: params.clientRef,
          transactionId: params.transactionId ?? "",
          data: params.bytes,
          mimeType: params.mimeType,
        });
        return {
          proofId: res.proofId,
          sizeBytes: Number(res.sizeBytes),
          mimeType: res.mimeType,
        };
      } catch (e) {
        const msg = proofErrorText(e);
        setError(msg);
        throw new Error(msg, { cause: e });
      } finally {
        setIsUploading(false);
      }
    },
    [],
  );

  const getProofUrl = useCallback(async (proofId: string) => {
    setIsLoadingUrl(true);
    setError(null);
    try {
      const res = await paymentProofClient.getPaymentProofURL({ proofId });
      return {
        url: res.url,
        expiresAt: res.expiresAt,
      };
    } catch (e) {
      const msg = proofErrorText(e);
      setError(msg);
      throw new Error(msg, { cause: e });
    } finally {
      setIsLoadingUrl(false);
    }
  }, []);

  const deleteProof = useCallback(async (proofId: string) => {
    setIsDeleting(true);
    setError(null);
    try {
      await paymentProofClient.deletePaymentProof({ proofId });
    } catch (e) {
      const msg = proofErrorText(e);
      setError(msg);
      throw new Error(msg, { cause: e });
    } finally {
      setIsDeleting(false);
    }
  }, []);

  return {
    uploadProof,
    getProofUrl,
    deleteProof,
    isUploading,
    isLoadingUrl,
    isDeleting,
    error,
    clearError: () => setError(null),
  };
}
