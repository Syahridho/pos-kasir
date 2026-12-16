// @vitest-environment jsdom
import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { MemoryRouter } from "react-router-dom";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

import { ThemeProvider } from "@/hooks/useTheme";
import { extractAndClearHashToken, validatePasswordInput } from "@/lib/auth";
import { LoginView } from "@/views/LoginView";
import { RegisterView } from "@/views/RegisterView";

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

describe("Password auth helpers & views (C.14)", () => {
  beforeEach(() => {
    window.history.replaceState(null, "", "/atur-password");
  });

  it("reads #token= from location.hash and clears it from URL history (K3)", () => {
    window.history.replaceState(null, "", "/atur-password#token=rahasia-tok-123");
    expect(window.location.hash).toBe("#token=rahasia-tok-123");

    const extracted = extractAndClearHashToken();
    expect(extracted).toBe("rahasia-tok-123");
    expect(window.location.hash).toBe("");
    expect(window.location.pathname).toBe("/atur-password");
  });

  it("validates minimum and maximum password length", () => {
    expect(validatePasswordInput("pendek123")).toContain("minimal 10");
    expect(validatePasswordInput("kopisusupagi2026")).toBeNull();
    expect(validatePasswordInput("a".repeat(129))).toContain("maksimal 128");
  });

  it("LoginView renders email+password form, show/hide toggle, Lupa password, and offline alert", () => {
    const onPasswordSubmit = vi.fn((e: React.FormEvent) => e.preventDefault());
    const { rerender } = render(
      <ThemeProvider>
        <MemoryRouter>
        <LoginView
          status="belum-login"
          message={null}
          busy={false}
          connection="online"
          registrationOpen={false}
          email="kasir@toko.id"
          password="kopi-susu-pagi"
          onEmailChange={vi.fn()}
          onPasswordChange={vi.fn()}
          onPasswordSubmit={onPasswordSubmit}
          onCredential={vi.fn()}
        />
        </MemoryRouter>
      </ThemeProvider>,
    );

    const pwInput = screen.getByLabelText("Password") as HTMLInputElement;
    expect(pwInput.type).toBe("password");
    expect(pwInput.getAttribute("autocomplete")).toBe("current-password");

    fireEvent.click(screen.getByRole("button", { name: "Tampilkan password" }));
    expect(pwInput.type).toBe("text");

    expect(screen.getByRole("link", { name: "Lupa password?" }).getAttribute("href")).toBe(
      "/lupa-password",
    );
    expect(screen.getByText("atau")).toBeTruthy();

    fireEvent.click(screen.getByRole("button", { name: "Masuk" }));
    expect(onPasswordSubmit).toHaveBeenCalledTimes(1);

    // Offline state disables login and displays alert.
    rerender(
      <ThemeProvider>
        <MemoryRouter>
        <LoginView
          status="belum-login"
          message={null}
          busy={false}
          connection="offline"
          registrationOpen={false}
          email="kasir@toko.id"
          password="kopi-susu-pagi"
          onEmailChange={vi.fn()}
          onPasswordChange={vi.fn()}
          onPasswordSubmit={onPasswordSubmit}
          onCredential={vi.fn()}
        />
        </MemoryRouter>
      </ThemeProvider>,
    );
    expect(screen.getByRole("alert").textContent).toContain(
      "Tidak ada koneksi internet",
    );
    expect(
      (screen.getByRole("button", { name: "Masuk" }) as HTMLButtonElement)
        .disabled,
    ).toBe(true);
  });

  it("RegisterView handles closed vs open state, email-only step 1, and password step 2 (K5)", async () => {
    const onEmailSubmit = vi.fn((e: React.FormEvent) => e.preventDefault());

    // 1. Closed registration
    const { rerender } = render(
      <ThemeProvider>
        <MemoryRouter>
        <RegisterView
          registrationOpen={false}
          isCheckingRegistration={false}
          profile={null}
          storeName=""
          ownerName=""
          fieldErrors={{}}
          serverError={null}
          busy={false}
          onStoreNameChange={vi.fn()}
          onOwnerNameChange={vi.fn()}
          onSubmit={vi.fn()}
          onSwitchAccount={vi.fn()}
        />
        </MemoryRouter>
      </ThemeProvider>,
    );
    expect(screen.getByText("Pendaftaran Belum Dibuka")).toBeTruthy();

    // 2. Open registration step 1 (Google + email only, no password input yet)
    rerender(
      <ThemeProvider>
        <MemoryRouter>
        <RegisterView
          registrationOpen={true}
          isCheckingRegistration={false}
          profile={null}
          storeName=""
          ownerName=""
          emailInput="baru@toko.id"
          fieldErrors={{}}
          serverError={null}
          busy={false}
          onGoogleCredential={vi.fn()}
          onEmailInputChange={vi.fn()}
          onEmailSubmit={onEmailSubmit}
          onStoreNameChange={vi.fn()}
          onOwnerNameChange={vi.fn()}
          onSubmit={vi.fn()}
          onSwitchAccount={vi.fn()}
        />
        </MemoryRouter>
      </ThemeProvider>,
    );
    expect(screen.getByLabelText("Email")).toBeTruthy();
    expect(screen.queryByLabelText("Password")).toBeNull();
    expect(screen.getByText("Sudah punya akun?")).toBeTruthy();

    fireEvent.click(screen.getByRole("button", { name: "Daftar dengan Email" }));
    await waitFor(() => expect(onEmailSubmit).toHaveBeenCalledTimes(1));

    // 3. Step 1 after email sent -> generic message
    rerender(
      <ThemeProvider>
        <MemoryRouter>
        <RegisterView
          registrationOpen={true}
          isCheckingRegistration={false}
          profile={null}
          storeName=""
          ownerName=""
          emailInput="baru@toko.id"
          emailSentMessage="Cek email Anda untuk melanjutkan."
          fieldErrors={{}}
          serverError={null}
          busy={false}
          onGoogleCredential={vi.fn()}
          onEmailInputChange={vi.fn()}
          onEmailSubmit={onEmailSubmit}
          onStoreNameChange={vi.fn()}
          onOwnerNameChange={vi.fn()}
          onSubmit={vi.fn()}
          onSwitchAccount={vi.fn()}
        />
        </MemoryRouter>
      </ThemeProvider>,
    );
    expect(screen.getByRole("status").textContent).toContain(
      "Cek email Anda untuk melanjutkan.",
    );

    // 4. Step 2 via email -> shows Store Name, Owner Name, and Password inputs (K5)
    rerender(
      <ThemeProvider>
        <MemoryRouter>
        <RegisterView
          registrationOpen={true}
          isCheckingRegistration={false}
          profile={{
            email: "baru@toko.id",
            name: "",
            avatarUrl: "",
            authMethod: "email",
          }}
          storeName="Warung Kopi"
          ownerName="Budi"
          password=""
          confirmPassword=""
          fieldErrors={{}}
          serverError={null}
          busy={false}
          onStoreNameChange={vi.fn()}
          onOwnerNameChange={vi.fn()}
          onPasswordChange={vi.fn()}
          onConfirmPasswordChange={vi.fn()}
          onSubmit={vi.fn()}
          onSwitchAccount={vi.fn()}
        />
        </MemoryRouter>
      </ThemeProvider>,
    );
    expect(screen.getByLabelText("Nama toko")).toBeTruthy();
    expect(screen.getByLabelText("Password")).toBeTruthy();
    expect(screen.getByLabelText("Ulangi password")).toBeTruthy();
  });
});
