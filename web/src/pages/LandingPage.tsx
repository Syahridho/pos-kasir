import { useDocumentMeta } from "@/hooks/useDocumentMeta";
import { useRegistrationStatus } from "@/hooks/useRegistrationStatus";
import { LandingView } from "@/views/LandingView";

export function LandingPage() {
  useDocumentMeta(
    "POS Kasir — Kasir Tunai dan QRIS yang Tetap Jalan Saat Offline",
    "Aplikasi kasir web untuk pencatatan penjualan tunai dan QRIS dinamis, tetap jalan saat offline, lengkap dengan stok, diskon, shift kasir, dan laporan Excel/PDF.",
  );
  const { registrationOpen, isCheckingRegistration } = useRegistrationStatus();

  return (
    <LandingView
      registrationOpen={registrationOpen}
      isCheckingRegistration={isCheckingRegistration}
    />
  );
}
