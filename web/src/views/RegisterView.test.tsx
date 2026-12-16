// @vitest-environment jsdom
import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";

import { ThemeProvider } from "@/hooks/useTheme";
import { validateRegistrationInput } from "@/lib/auth";
import { RegisterView } from "@/views/RegisterView";

vi.mock("@/hooks/useGoogleSignIn", () => ({
  useGoogleSignIn: () => ({
    containerRef: { current: null },
    loading: false,
    error: null,
  }),
}));

afterEach(cleanup);

describe("validateRegistrationInput", () => {
  it("validates store name 2 to 60 chars, owner name 2 to 80 chars, optional phone, and rejects control characters", () => {
    expect(validateRegistrationInput("A", "B")).toEqual({
      storeName: "Nama toko minimal 2 karakter.",
      ownerName: "Nama pemilik minimal 2 karakter.",
    });
    expect(validateRegistrationInput("a".repeat(61), "Budi")).toEqual({
      storeName: "Nama toko maksimal 60 karakter.",
    });
    expect(validateRegistrationInput("Toko\u0007", "Budi")).toEqual({
      storeName: "Nama toko mengandung karakter tidak valid.",
    });
    expect(
      validateRegistrationInput("Warung Kopi", "Budi Santoso", "abc#"),
    ).toEqual({
      phone:
        "Nomor telepon hanya boleh berisi angka, spasi, +, -, atau tanda kurung.",
    });
    expect(
      validateRegistrationInput("Warung Kopi", "Budi Santoso", "0812-3456-7890"),
    ).toEqual({});
  });
});

describe("RegisterView", () => {
  const baseProps = {
    registrationOpen: true,
    profile: {
      email: "owner.baru@example.com",
      name: "Budi Santoso",
      avatarUrl: "",
    },
    storeName: "",
    ownerName: "Budi Santoso",
    fieldErrors: {},
    serverError: null,
    busy: false,
    onGoogleCredential: vi.fn(),
    onStoreNameChange: vi.fn(),
    onOwnerNameChange: vi.fn(),
    onSubmit: vi.fn((e: React.FormEvent<HTMLFormElement>) => e.preventDefault()),
    onSwitchAccount: vi.fn(),
  };

  it("shows honest closed message without Google button when registration is closed", () => {
    render(
      <ThemeProvider>
        <RegisterView {...baseProps} registrationOpen={false} profile={null} />
      </ThemeProvider>,
    );

    expect(
      screen.getByRole("heading", { name: "Pendaftaran Belum Dibuka" }),
    ).toBeTruthy();
    expect(screen.getByRole("link", { name: "Masuk" }).getAttribute("href")).toBe("/masuk");
    expect(screen.getByRole("link", { name: "Kembali ke beranda" }).getAttribute("href")).toBe("/");
  });

  it("shows Step 1 with expired session alert when profile is null and registration is open", () => {
    render(
      <ThemeProvider>
        <RegisterView
          {...baseProps}
          profile={null}
          serverError="Sesi pendaftaran berakhir. Masuk dengan Google lagi untuk melanjutkan."
        />
      </ThemeProvider>,
    );

    expect(screen.getByText("Langkah 1 dari 2")).toBeTruthy();
    expect(screen.getByRole("alert").textContent).toContain(
      "Sesi pendaftaran berakhir.",
    );
  });

  it("renders Step 2 accessible labels, owner notice, read-only Google name & email, optional phone, and switch account action", () => {
    render(
      <ThemeProvider>
        <RegisterView {...baseProps} onPhoneChange={vi.fn()} />
      </ThemeProvider>,
    );

    expect(screen.getByText("Langkah 2 dari 2")).toBeTruthy();
    expect(screen.getByText("Budi Santoso")).toBeTruthy();
    expect(screen.getByText("owner.baru@example.com")).toBeTruthy();
    expect(
      screen.getByText("Anda akan menjadi pemilik (owner) toko ini."),
    ).toBeTruthy();
    expect(screen.getByLabelText("Nama toko")).toBeTruthy();
    expect(screen.getByLabelText("Nama pemilik")).toBeTruthy();
    expect(screen.getByLabelText("Telepon toko (opsional)")).toBeTruthy();
    expect(
      screen.getByRole("link", { name: "Ketentuan Layanan" }).getAttribute("href"),
    ).toBe("/ketentuan-layanan");
    expect(
      screen.getByRole("link", { name: "Kebijakan Privasi" }).getAttribute("href"),
    ).toBe("/kebijakan-privasi");

    fireEvent.click(screen.getByRole("button", { name: "Pakai akun lain" }));
    expect(baseProps.onSwitchAccount).toHaveBeenCalledTimes(1);
  });

  it("shows expired session view with Kembali ke Langkah 1 button when sessionExpired is true", () => {
    const onResetExpired = vi.fn();
    render(
      <ThemeProvider>
        <RegisterView
          {...baseProps}
          profile={null}
          sessionExpired
          onResetExpired={onResetExpired}
        />
      </ThemeProvider>,
    );

    expect(screen.getByRole("alert").textContent).toContain(
      "Sesi pendaftaran berakhir. Masuk dengan Google lagi untuk melanjutkan.",
    );
    fireEvent.click(
      screen.getByRole("button", { name: "Kembali ke Langkah 1" }),
    );
    expect(onResetExpired).toHaveBeenCalledTimes(1);
  });

  it("wires field and server errors with aria-invalid and role=alert and disables submit while busy", () => {
    render(
      <ThemeProvider>
        <RegisterView
          {...baseProps}
          busy
          fieldErrors={{ storeName: "Nama toko minimal 2 karakter." }}
          serverError="Email ini sudah terdaftar"
        />
      </ThemeProvider>,
    );

    const storeInput = screen.getByLabelText("Nama toko");
    expect(storeInput.getAttribute("aria-invalid")).toBe("true");
    expect(storeInput.getAttribute("aria-describedby")).toBe(
      "register-store-name-error",
    );
    const alerts = screen.getAllByRole("alert");
    expect(alerts.some((el) => el.textContent?.includes("Nama toko minimal 2 karakter."))).toBe(true);
    expect(alerts.some((el) => el.textContent?.includes("Email ini sudah terdaftar"))).toBe(true);

    const submit = screen.getByRole("button", { name: /Membuat toko/i });
    expect((submit as HTMLButtonElement).disabled).toBe(true);
  });
});
