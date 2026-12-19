// @vitest-environment jsdom
import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, beforeAll, describe, expect, it, vi } from "vitest";

import { CreatePinDialog } from "@/components/organisms/CreatePinDialog";
import { EmployeeTable } from "@/components/organisms/EmployeeTable";
import { ThemeProvider } from "@/hooks/useTheme";
import type { Employee } from "@/lib/auth";
import {
  formatPinCountdown,
  isWeakPin,
  parsePinLockoutSeconds,
} from "@/lib/pin";
import { PinVerifyView } from "@/views/PinVerifyView";

vi.mock("@/hooks/useGoogleSignIn", () => ({
  useGoogleSignIn: () => ({
    containerRef: { current: null },
    loading: false,
    error: null,
  }),
}));

beforeAll(() => {
  if (!document.elementFromPoint) {
    document.elementFromPoint = () => null;
  }
});

afterEach(cleanup);

const baseOwner: Employee = {
  id: "owner-1",
  storeId: 1,
  name: "Pemilik Toko",
  email: "owner@toko.test",
  phone: "",
  role: "owner",
  status: "active",
  avatarUrl: "",
  hasPassword: true,
  hasPin: true,
  pinVerified: false,
};

const baseCashier: Employee = {
  id: "cashier-1",
  storeId: 1,
  name: "Kasir Budi",
  email: "budi@toko.test",
  phone: "",
  role: "cashier",
  status: "active",
  avatarUrl: "",
  hasPin: true,
  pinVerified: false,
};

describe("PIN validation helpers", () => {
  it("flags common/repeated/sequential PINs as weak and accepts strong PINs", () => {
    expect(isWeakPin("000000")).toBe(true);
    expect(isWeakPin("111111")).toBe(true);
    expect(isWeakPin("123456")).toBe(true);
    expect(isWeakPin("654321")).toBe(true);
    expect(isWeakPin("121212")).toBe(true);
    expect(isWeakPin("248159")).toBe(false);
    expect(isWeakPin("739204")).toBe(false);
  });

  it("parses lockout duration and formats mm:ss countdown", () => {
    expect(
      parsePinLockoutSeconds(
        "terlalu banyak percobaan PIN salah, akun terkunci selama 15 menit",
      ),
    ).toBe(900);
    expect(
      parsePinLockoutSeconds(
        "terlalu banyak percobaan PIN salah, coba lagi dalam 7 menit",
      ),
    ).toBe(420);
    expect(parsePinLockoutSeconds("PIN salah, sisa percobaan 3 kali")).toBeNull();
    expect(formatPinCountdown(895)).toBe("14:55");
    expect(formatPinCountdown(5)).toBe("00:05");
  });
});

describe("PinVerifyView", () => {
  it("shows 'Hubungi pemilik toko' for cashier, slot aria-labels, eye toggle, and wrong PIN error", () => {
    const onSignOut = vi.fn();
    render(
      <ThemeProvider>
        <PinVerifyView
          employee={baseCashier}
          pin="248159"
          busy={false}
          error="PIN salah, sisa percobaan 3 kali"
          resetOpen={false}
          resetBusy={false}
          resetError={null}
          onPinChange={vi.fn()}
          onSubmitPin={vi.fn()}
          onToggleReset={vi.fn()}
          onSubmitOwnerReset={vi.fn()}
          onSignOut={onSignOut}
        />
      </ThemeProvider>,
    );

    expect(screen.getByRole("heading", { name: "Masukkan PIN" })).toBeTruthy();
    expect(screen.getByLabelText("Digit 1 dari 6")).toBeTruthy();
    expect(screen.getByLabelText("Digit 6 dari 6")).toBeTruthy();
    expect(screen.getByRole("alert").textContent).toContain("sisa percobaan 3 kali");
    expect(screen.getByText(/Hubungi pemilik toko/i)).toBeTruthy();
    expect(screen.queryByRole("button", { name: /Lupa PIN/i })).toBeNull();

    const eyeBtn = screen.getByRole("button", { name: "Tampilkan PIN" });
    fireEvent.click(eyeBtn);
    expect(screen.getByRole("button", { name: "Sembunyikan PIN" })).toBeTruthy();

    fireEvent.click(screen.getByRole("button", { name: /Keluar/i }));
    expect(onSignOut).toHaveBeenCalledTimes(1);
  });

  it("disables OTP input and shows countdown when locked out", () => {
    render(
      <ThemeProvider>
        <PinVerifyView
          employee={baseCashier}
          pin=""
          busy={false}
          error={null}
          lockoutSecondsLeft={895}
          resetOpen={false}
          resetBusy={false}
          resetError={null}
          onPinChange={vi.fn()}
          onSubmitPin={vi.fn()}
          onToggleReset={vi.fn()}
          onSubmitOwnerReset={vi.fn()}
          onSignOut={vi.fn()}
        />
      </ThemeProvider>,
    );

    expect(screen.getByRole("alert").textContent).toContain("14:55");
    const otpInput = document.getElementById("verify-pin-otp") as HTMLInputElement;
    expect(otpInput.disabled).toBe(true);
    const submitBtn = screen.getByRole("button", {
      name: /Terkunci \(14:55\)/i,
    }) as HTMLButtonElement;
    expect(submitBtn.disabled).toBe(true);
  });

  it("allows owner to open forgot-PIN re-authentication flow", () => {
    const onToggleReset = vi.fn();
    render(
      <ThemeProvider>
        <PinVerifyView
          employee={baseOwner}
          pin=""
          busy={false}
          error={null}
          resetOpen={false}
          resetBusy={false}
          resetError={null}
          onPinChange={vi.fn()}
          onSubmitPin={vi.fn()}
          onToggleReset={onToggleReset}
          onSubmitOwnerReset={vi.fn()}
          onSignOut={vi.fn()}
        />
      </ThemeProvider>,
    );

    const forgotBtn = screen.getByRole("button", { name: /Lupa PIN/i });
    fireEvent.click(forgotBtn);
    expect(onToggleReset).toHaveBeenCalledWith(true);
  });

  it("renders owner reset form with password re-auth and new PIN inputs", () => {
    render(
      <ThemeProvider>
        <PinVerifyView
          employee={baseOwner}
          pin=""
          busy={false}
          error={null}
          resetOpen={true}
          resetBusy={false}
          resetError={null}
          onPinChange={vi.fn()}
          onSubmitPin={vi.fn()}
          onToggleReset={vi.fn()}
          onSubmitOwnerReset={vi.fn()}
          onSignOut={vi.fn()}
        />
      </ThemeProvider>,
    );

    expect(
      screen.getByRole("heading", { name: /Atur ulang PIN/i }),
    ).toBeTruthy();
    expect(screen.getByLabelText(/Password saat ini/i)).toBeTruthy();
    expect(screen.getByRole("button", { name: /Simpan PIN baru/i })).toBeTruthy();
  });
});

describe("CreatePinDialog", () => {
  it("rejects weak PIN, shows mismatch/match states, disables button until valid, and keeps server errors", async () => {
    const onSubmit = vi
      .fn()
      .mockRejectedValueOnce(new Error("Gagal menyimpan ke server"))
      .mockResolvedValueOnce(undefined);
    const onOpenChange = vi.fn();

    render(
      <CreatePinDialog
        open={true}
        onOpenChange={onOpenChange}
        onSubmit={onSubmit}
      />,
    );

    const pinInput = document.getElementById("create-pin-otp") as HTMLInputElement;
    const confirmInput = document.getElementById(
      "confirm-pin-otp",
    ) as HTMLInputElement;
    const saveBtn = screen.getByRole("button", {
      name: /Simpan PIN/i,
    }) as HTMLButtonElement;

    expect(saveBtn.disabled).toBe(true);

    // 1. Weak PIN rejected
    fireEvent.change(pinInput, { target: { value: "123456" } });
    expect(screen.getByText("PIN terlalu mudah ditebak")).toBeTruthy();
    expect(saveBtn.disabled).toBe(true);

    // 2. Strong PIN + mismatch
    fireEvent.change(pinInput, { target: { value: "248159" } });
    fireEvent.change(confirmInput, { target: { value: "951842" } });
    expect(screen.getByText("PIN tidak sama")).toBeTruthy();
    expect(saveBtn.disabled).toBe(true);

    // 3. Matching strong PIN enables Save and shows green match status
    fireEvent.change(confirmInput, { target: { value: "248159" } });
    expect(screen.getByText("PIN cocok")).toBeTruthy();
    expect(saveBtn.disabled).toBe(false);

    // 4. Server error stays visible inside dialog
    fireEvent.click(saveBtn);
    expect(
      await screen.findByText(/Gagal menyimpan ke server/i),
    ).toBeTruthy();
    expect(onOpenChange).not.toHaveBeenCalledWith(false);

    // 5. Retry succeeds and closes dialog
    fireEvent.click(saveBtn);
    await waitFor(() => {
      expect(onSubmit).toHaveBeenCalledTimes(2);
      expect(onSubmit).toHaveBeenLastCalledWith("248159");
      expect(onOpenChange).toHaveBeenCalledWith(false);
    });
  });

  it("supports paste, backspace, Esc close, and clean reset when opened twice in a row", async () => {
    const onSubmit = vi.fn().mockResolvedValue(undefined);
    let currentOpen = true;
    const onOpenChange = vi.fn((next: boolean) => {
      currentOpen = next;
    });

    const { rerender } = render(
      <CreatePinDialog
        open={currentOpen}
        onOpenChange={onOpenChange}
        onSubmit={onSubmit}
      />,
    );

    const pinInput = document.getElementById("create-pin-otp") as HTMLInputElement;
    // Paste formatted 6 digits (strips non-digits via pasteTransformer)
    fireEvent.paste(pinInput, {
      clipboardData: { getData: () => "248-159" },
    });
    fireEvent.change(pinInput, { target: { value: "248159" } });
    expect(pinInput.value).toBe("248159");

    // Simulate Backspace removing last digit
    fireEvent.keyDown(pinInput, { key: "Backspace", code: "Backspace" });
    fireEvent.change(pinInput, { target: { value: "24815" } });
    expect(pinInput.value).toBe("24815");

    // Close via Esc
    fireEvent.keyDown(document, { key: "Escape", code: "Escape" });
    await waitFor(() => {
      expect(onOpenChange).toHaveBeenCalledWith(false);
    });

    rerender(
      <CreatePinDialog
        open={false}
        onOpenChange={onOpenChange}
        onSubmit={onSubmit}
      />,
    );

    // Reopen second time -> inputs must be reset cleanly
    rerender(
      <CreatePinDialog
        open={true}
        onOpenChange={onOpenChange}
        onSubmit={onSubmit}
      />,
    );

    const reopenedPinInput = document.getElementById(
      "create-pin-otp",
    ) as HTMLInputElement;
    expect(reopenedPinInput.value).toBe("");
  });
});

describe("EmployeeTable Reset PIN action", () => {
  it("shows Reset PIN only for other employees with hasPin and confirms before calling onResetPin", () => {
    const onResetPin = vi.fn();
    const employees: Employee[] = [
      baseOwner,
      baseCashier,
      {
        ...baseCashier,
        id: "cashier-2",
        name: "Kasir Tanpa PIN",
        email: "nopin@toko.test",
        hasPin: false,
      },
    ];

    render(
      <EmployeeTable
        employees={employees}
        currentEmployeeId={baseOwner.id}
        removingId={null}
        onRemove={vi.fn()}
        onResetPin={onResetPin}
      />,
    );

    const resetButtons = screen.getAllByRole("button", { name: /Reset PIN/i });
    expect(resetButtons).toHaveLength(1);

    fireEvent.click(resetButtons[0]);
    expect(screen.getByText("Reset PIN karyawan?")).toBeTruthy();

    fireEvent.click(screen.getByRole("button", { name: /Ya, reset PIN/i }));
    expect(onResetPin).toHaveBeenCalledWith(baseCashier);
  });
});
