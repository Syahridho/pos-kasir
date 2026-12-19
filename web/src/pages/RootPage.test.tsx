// @vitest-environment jsdom
import { MemoryRouter } from "react-router-dom";
import { cleanup, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";

import type { AuthContextValue } from "@/hooks/useAuth";
import { ThemeProvider } from "@/hooks/useTheme";

let mockAuth: AuthContextValue;

vi.mock("@/hooks/useAuth", () => ({
  useAuth: () => mockAuth,
}));

vi.mock("@/hooks/useRegistrationStatus", () => ({
  useRegistrationStatus: () => ({
    registrationOpen: false,
    isCheckingRegistration: false,
  }),
}));

vi.mock("@/hooks/useGoogleSignIn", () => ({
  useGoogleSignIn: () => ({
    containerRef: { current: null },
    loading: false,
    error: null,
  }),
}));

vi.mock("@/hooks/useStockFeature", () => ({
  useStockFeature: () => ({
    stockFeatureEnabled: false,
    isStockFeatureLoading: false,
    setStockFeatureEnabled: vi.fn(),
    reloadStockFeature: vi.fn(),
  }),
}));

vi.mock("@/hooks/useWorkScheduleSettings", () => ({
  WorkScheduleSettingsProvider: ({ children }: { children: React.ReactNode }) => children,
  useWorkScheduleSettings: () => ({
    settings: { scheduleEnabled: false },
    isLoading: false,
  }),
}));

vi.mock("@/hooks/useAppShell", () => ({
  AppShellProvider: ({ children }: { children: React.ReactNode }) => children,
}));

vi.mock("@/components/templates/AppLayout", async () => {
  const { Outlet } = await import("react-router-dom");
  return {
    AppLayout: () => (
      <div data-testid="app-layout">
        <Outlet />
      </div>
    ),
  };
});

vi.mock("@/pages/PosPage", () => ({
  PosPage: () => <div data-testid="pos-page">Halaman Kasir</div>,
}));

import { RootPage } from "@/pages/RootPage";

function baseAuth(overrides: Partial<AuthContextValue> = {}): AuthContextValue {
  return {
    status: "belum-login",
    employee: null,
    message: null,
    busy: false,
    offlineExpired: false,
    pendingRegistration: null,
    showOnboarding: false,
    alreadyRegisteredNotice: null,
    storeSwitchConflict: null,
    signIn: vi.fn(),
    signInWithPassword: vi.fn(),
    signOut: vi.fn(),
    setEmailPendingRegistration: vi.fn(),
    markPasswordConfigured: vi.fn(),
    markPinCreated: vi.fn(),
    markPinVerified: vi.fn(),
    completeRegistration: vi.fn(),
    cancelRegistration: vi.fn(),
    dismissOnboarding: vi.fn(),
    dismissAlreadyRegisteredNotice: vi.fn(),
    postponeStoreSwitch: vi.fn(),
    continueStoreSwitch: vi.fn(),
    ...overrides,
  };
}

function renderAt(path: string) {
  return render(
    <ThemeProvider>
      <MemoryRouter initialEntries={[path]}>
        <RootPage />
      </MemoryRouter>
    </ThemeProvider>,
  );
}

afterEach(cleanup);

describe("RootPage routing guards", () => {
  it("shows neutral loading fallback without flashing landing while checking session", () => {
    mockAuth = baseAuth({ status: "memuat" });
    renderAt("/");
    expect(screen.getByText("Memuat halaman")).toBeTruthy();
    expect(
      screen.queryByRole("heading", { name: /Kasir tunai dan QRIS/i }),
    ).toBeNull();
  });

  it("renders landing at / when unauthenticated and redirects protected app routes to /masuk", () => {
    mockAuth = baseAuth({ status: "belum-login" });
    renderAt("/");
    expect(
      screen.getByRole("heading", { name: /Kasir tunai dan QRIS/i }),
    ).toBeTruthy();
    cleanup();

    renderAt("/produk");
    expect(screen.getByRole("heading", { name: "Masuk" })).toBeTruthy();
  });

  it("redirects / and /masuk to /daftar when pendingRegistration is in memory", () => {
    mockAuth = baseAuth({
      status: "belum-login",
      pendingRegistration: {
        email: "baru@example.com",
        name: "Baru",
        avatarUrl: "",
      },
    });
    renderAt("/");
    expect(screen.getByText("Langkah 2 dari 2")).toBeTruthy();
    expect(screen.getByText("baru@example.com")).toBeTruthy();
  });

  it("redirects authenticated users on /, /masuk, and /daftar directly to Kasir", () => {
    mockAuth = baseAuth({
      status: "siap",
      employee: {
        id: "emp-1",
        storeId: 1,
        name: "Owner",
        email: "owner@toko.test",
        phone: "",
        role: "owner",
        status: "active",
        avatarUrl: "",
      },
    });

    for (const route of ["/", "/masuk", "/daftar"]) {
      renderAt(route);
      expect(screen.getByTestId("pos-page")).toBeTruthy();
      cleanup();
    }
  });

  it("blocks app routes and shows PIN verification when employee has PIN and pinVerified is false", () => {
    mockAuth = baseAuth({
      status: "siap",
      employee: {
        id: "emp-pin",
        storeId: 1,
        name: "Kasir Budi",
        email: "budi@toko.test",
        phone: "",
        role: "cashier",
        status: "active",
        avatarUrl: "",
        hasPin: true,
        pinVerified: false,
      },
    });

    for (const route of ["/", "/produk", "/laporan"]) {
      renderAt(route);
      expect(screen.getByRole("heading", { name: "Masukkan PIN" })).toBeTruthy();
      expect(screen.queryByTestId("pos-page")).toBeNull();
      cleanup();
    }
  });

  it("forces password change on first login when mustChangePassword is true", () => {
    mockAuth = baseAuth({
      status: "siap",
      employee: {
        id: "emp-chpw",
        storeId: 1,
        name: "Kasir Baru",
        email: "baru@toko.test",
        phone: "",
        role: "cashier",
        status: "active",
        avatarUrl: "",
        hasPin: false,
        pinVerified: true,
        mustChangePassword: true,
      },
    });

    renderAt("/");
    expect(screen.getByRole("heading", { name: "Ganti Password" })).toBeTruthy();
    expect(screen.queryByTestId("pos-page")).toBeNull();
  });
});
