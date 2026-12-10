import { Navigate, Route, Routes } from "react-router-dom";

import { AppLayout } from "@/components/templates/AppLayout";
import { AuthLayout } from "@/components/templates/AuthLayout";
import { Skeleton } from "@/components/ui/skeleton";
import { AppShellProvider } from "@/hooks/useAppShell";
import { useAuth } from "@/hooks/useAuth";
import { useStockFeature } from "@/hooks/useStockFeature";
import {
  useWorkScheduleSettings,
  WorkScheduleSettingsProvider,
} from "@/hooks/useWorkScheduleSettings";
import { DiscountsPage } from "@/pages/DiscountsPage";
import { EmployeesPage } from "@/pages/EmployeesPage";
import { LoginPage } from "@/pages/LoginPage";
import { PosPage } from "@/pages/PosPage";
import { ProductsPage } from "@/pages/ProductsPage";
import { ReportsPage } from "@/pages/ReportsPage";
import { SalesMonitorPage } from "@/pages/SalesMonitorPage";
import { StockPage } from "@/pages/StockPage";
import { UiKitPage } from "@/pages/UiKitPage";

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
            <Route path="*" element={<Navigate to="/" replace />} />
          </Route>
        </Routes>
    </AppShellProvider>
  );
}

export function RootPage() {
  const { status, employee } = useAuth();

  // Jangan tampilkan login selagi sesi dipulihkan agar tidak berkedip.
  if (status === "memuat") {
    return <SessionLoadingFallback />;
  }

  if (status === "siap" && employee) {
    return (
      <WorkScheduleSettingsProvider>
        <AuthenticatedApp />
      </WorkScheduleSettingsProvider>
    );
  }

  return <LoginPage />;
}
