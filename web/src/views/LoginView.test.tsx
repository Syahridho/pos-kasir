// @vitest-environment jsdom
import "@testing-library/jest-dom/vitest";
import { cleanup, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";

import { ThemeProvider } from "@/hooks/useTheme";
import { LoginView } from "@/views/LoginView";

vi.mock("@/hooks/useGoogleSignIn", () => ({
  useGoogleSignIn: () => ({
    containerRef: { current: null },
    loading: false,
    error: null,
  }),
}));

afterEach(() => {
  cleanup();
});

describe("LoginView", () => {
  it("renders closed-registration notice, home link, legal links, and connection badge", () => {
    render(
      <ThemeProvider>
        <LoginView
          status="belum-login"
          message={null}
          busy={false}
          connection="online"
          registrationOpen={false}
          onCredential={() => {}}
        />
      </ThemeProvider>,
    );

    expect(screen.getByRole("heading", { name: "Masuk" })).toBeInTheDocument();
    expect(
      screen.getByText("Masuk dengan email dan password atau akun Google."),
    ).toBeInTheDocument();
    expect(
      screen.getByText(/Pendaftaran toko baru belum dibuka/i),
    ).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "Kembali ke beranda" })).toHaveAttribute("href", "/");
    expect(screen.getByRole("link", { name: "Kebijakan Privasi" })).toHaveAttribute(
      "href",
      "/kebijakan-privasi",
    );
    expect(screen.getByRole("link", { name: "Ketentuan Layanan" })).toHaveAttribute(
      "href",
      "/ketentuan-layanan",
    );
    expect(screen.getByRole("status")).toHaveTextContent("Online");
  });

  it("shows Daftar link when registration is open and alert box when denied", () => {
    render(
      <ThemeProvider>
        <LoginView
          status="ditolak"
          message="Akun Google ini belum terdaftar. Karyawan perlu didaftarkan pemilik toko. Pemilik baru bisa mendaftar toko di halaman Daftar."
          busy={true}
          connection="offline"
          registrationOpen={true}
          onCredential={() => {}}
        />
      </ThemeProvider>,
    );

    expect(screen.getByRole("link", { name: "Daftar toko di sini" })).toHaveAttribute(
      "href",
      "/daftar",
    );
    const alerts = screen.getAllByRole("alert");
    expect(
      alerts.some((a) => a.textContent?.includes("Akun Google ini belum terdaftar")),
    ).toBe(true);
    expect(
      alerts.some((a) => a.textContent?.includes("Tidak ada koneksi internet")),
    ).toBe(true);
  });
});
