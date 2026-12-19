import { Navigate, Route, Routes, useLocation } from "react-router-dom";

import { AppLayout } from "@/components/templates/AppLayout";
import { AuthLayout } from "@/components/templates/AuthLayout";
import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
} from "@/components/ui/alert-dialog";
import { Skeleton } from "@/components/ui/skeleton";
import { AppShellProvider } from "@/hooks/useAppShell";
import { useAuth } from "@/hooks/useAuth";
import { useStockFeature } from "@/hooks/useStockFeature";
import {
  useWorkScheduleSettings,
  WorkScheduleSettingsProvider,
} from "@/hooks/useWorkScheduleSettings";
import { AdminPage } from "@/pages/AdminPage";
import { DiscountsPage } from "@/pages/DiscountsPage";
import { EmployeesPage } from "@/pages/EmployeesPage";
import { ForgotPasswordPage } from "@/pages/ForgotPasswordPage";
import { LandingPage } from "@/pages/LandingPage";
import { LoginPage } from "@/pages/LoginPage";
import { ForceChangePasswordPage } from "@/pages/ForceChangePasswordPage";
import { PinVerifyPage } from "@/pages/PinVerifyPage";
import { PosPage } from "@/pages/PosPage";
import { PrivacyPage } from "@/pages/PrivacyPage";
import { ProductsPage } from "@/pages/ProductsPage";
import { RegisterPage } from "@/pages/RegisterPage";
import { ReportsPage } from "@/pages/ReportsPage";
import { SalesMonitorPage } from "@/pages/SalesMonitorPage";
import { SetPasswordPage } from "@/pages/SetPasswordPage";
import { StockPage } from "@/pages/StockPage";
import { TermsPage } from "@/pages/TermsPage";
import { UiKitPage } from "@/pages/UiKitPage";
import { VerifyEmailPage } from "@/pages/VerifyEmailPage";

function SessionLoadingFallback() {
  return (
    <AuthLayout>
      <div aria-busy="true" className="space-y-3">
        <span className="sr-only">Memuat halaman</span>
        <Skeleton className="h-10 w-full rounded-full motion-reduce:animate-none" />
        <Skeleton className="mx-auto h-4 w-2/3 motion-reduce:animate-none" />
      </div>
    </AuthLayout>
  );
}

function AuthenticatedApp() {
  const { employee } = useAuth();
  const { stockFeatureEnabled, isStockFeatureLoading } = useStockFeature();
  const { settings: workSettings, isLoading: isWorkSettingsLoading } =
    useWorkScheduleSettings();

  if (!employee) return null;

  return (
    <AppShellProvider>
      <Routes>
        <Route path="/kebijakan-privasi" element={<PrivacyPage />} />
        <Route path="/ketentuan-layanan" element={<TermsPage />} />
        <Route
          path="/privasi"
          element={<Navigate to="/kebijakan-privasi" replace />}
        />
        <Route
          path="/ketentuan"
          element={<Navigate to="/ketentuan-layanan" replace />}
        />
        <Route path="/masuk" element={<Navigate to="/" replace />} />
        <Route path="/daftar" element={<Navigate to="/" replace />} />
        <Route path="/lupa-password" element={<Navigate to="/" replace />} />
        <Route path="/verifikasi-email" element={<Navigate to="/" replace />} />
        <Route path="/atur-password" element={<SetPasswordPage />} />
        <Route element={<AppLayout />}>
          <Route path="/" element={<PosPage />} />
          <Route
            path="/produk"
            element={
              employee.role === "owner" ? (
                <ProductsPage />
              ) : (
                <Navigate to="/" replace />
              )
            }
          />
          <Route
            path="/karyawan"
            element={
              employee.role === "owner" ? (
                <EmployeesPage />
              ) : isWorkSettingsLoading ? (
                <SessionLoadingFallback />
              ) : workSettings.scheduleEnabled ? (
                <EmployeesPage />
              ) : (
                <Navigate to="/" replace />
              )
            }
          />
            <Route
              path="/pantau"
              element={
                employee.role === "owner" ? (
                  <SalesMonitorPage />
                ) : (
                  <Navigate to="/" replace />
                )
              }
            />
            <Route
              path="/stok"
              element={
                employee.role !== "owner" ? (
                  <Navigate to="/" replace />
                ) : isStockFeatureLoading ? (
                  <SessionLoadingFallback />
                ) : stockFeatureEnabled ? (
                  <StockPage />
                ) : (
                  <Navigate to="/" replace />
                )
              }
            />
            <Route
              path="/diskon"
              element={
                employee.role === "owner" ? (
                  <DiscountsPage />
                ) : (
                  <Navigate to="/" replace />
                )
              }
            />
            <Route
              path="/laporan"
              element={
                employee.role === "owner" ? (
                  <ReportsPage />
                ) : (
                  <Navigate to="/riwayat" replace />
                )
              }
            />
            <Route path="/riwayat" element={<ReportsPage />} />
            {import.meta.env.DEV ? (
              <Route path="/ui-kit" element={<UiKitPage />} />
            ) : null}
            <Route path="/daftar" element={<Navigate to="/" replace />} />
            <Route path="*" element={<Navigate to="/" replace />} />
          </Route>
        </Routes>
    </AppShellProvider>
  );
}

export function RootPage() {
  const location = useLocation();
  const {
    status,
    employee,
    pendingRegistration,
    storeSwitchConflict,
    busy,
    postponeStoreSwitch,
    continueStoreSwitch,
  } = useAuth();

  // Panel Platform Admin (/admin) berdiri sendiri dengan sesi cookie pos_admin_session terpisah.
  if (
    location.pathname === "/admin" ||
    location.pathname.startsWith("/admin/")
  ) {
    return <AdminPage />;
  }

  // Jangan tampilkan login selagi sesi dipulihkan agar tidak berkedip.
  if (status === "memuat") {
    return <SessionLoadingFallback />;
  }

  if (status === "siap" && employee) {
    if (employee.hasPin && employee.pinVerified === false) {
      return <PinVerifyPage />;
    }
    if (employee.mustChangePassword) {
      return <ForceChangePasswordPage />;
    }
    return (
      <WorkScheduleSettingsProvider>
        <AuthenticatedApp />
      </WorkScheduleSettingsProvider>
    );
  }

  return (
    <>
      <Routes>
        <Route
          path="/"
          element={
            pendingRegistration ? (
              <Navigate to="/daftar" replace />
            ) : (
              <LandingPage />
            )
          }
        />
        <Route
          path="/masuk"
          element={
            pendingRegistration ? (
              <Navigate to="/daftar" replace />
            ) : (
              <LoginPage />
            )
          }
        />
        <Route path="/daftar" element={<RegisterPage />} />
        <Route path="/lupa-password" element={<ForgotPasswordPage />} />
        <Route path="/verifikasi-email" element={<VerifyEmailPage />} />
        <Route path="/atur-password" element={<SetPasswordPage />} />
        <Route path="/kebijakan-privasi" element={<PrivacyPage />} />
        <Route path="/ketentuan-layanan" element={<TermsPage />} />
        <Route
          path="/privasi"
          element={<Navigate to="/kebijakan-privasi" replace />}
        />
        <Route
          path="/ketentuan"
          element={<Navigate to="/ketentuan-layanan" replace />}
        />
        <Route path="*" element={<Navigate to="/masuk" replace />} />
      </Routes>

      <AlertDialog open={Boolean(storeSwitchConflict)}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>
              Masih ada transaksi offline toko sebelumnya
            </AlertDialogTitle>
            <AlertDialogDescription>
              Terdapat {storeSwitchConflict?.unsyncedCount ?? 0} transaksi
              offline yang belum tersinkron dari toko sebelumnya di perangkat
              ini. Antrean tidak akan dihapus dan tidak akan dikirim ke toko
              baru. Untuk perangkat bersama, selesaikan sinkronisasi sebelum
              berganti akun toko.
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel
              disabled={busy}
              onClick={() => {
                void postponeStoreSwitch();
              }}
            >
              Tunda masuk (Sinkronkan dulu)
            </AlertDialogCancel>
            <AlertDialogAction
              disabled={busy}
              onClick={() => {
                void continueStoreSwitch();
              }}
            >
              Tetap masuk (Tahan antrean)
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </>
  );
}
