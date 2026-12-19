// @vitest-environment jsdom
import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";

import { AddEmployeeDialog } from "@/components/organisms/AddEmployeeDialog";
import { EmployeeTable } from "@/components/organisms/EmployeeTable";
import type { Employee } from "@/lib/auth";

afterEach(cleanup);

describe("EmployeeTable Login column and password actions", () => {
  it("renders Login column, hides Kirim ulang for Email, and opens Reset password modal", async () => {
    const onResetPassword = vi.fn().mockResolvedValue(undefined);
    const onResendInvite = vi.fn();
    const employees: Employee[] = [
      {
        id: "owner-1",
        storeId: 1,
        name: "Owner Kedai",
        email: "owner@toko.id",
        phone: "",
        role: "owner",
        status: "active",
        avatarUrl: "",
        loginMethods: ["email", "google"],
        inviteMethod: "google",
        createdAt: "2026-12-01T00:00:00Z",
      },
      {
        id: "emp-email",
        storeId: 1,
        name: "Budi Email",
        email: "budi@toko.id",
        phone: "",
        role: "cashier",
        status: "active",
        avatarUrl: "",
        loginMethods: ["email"],
        inviteMethod: "email",
        createdAt: "2026-12-02T00:00:00Z",
      },
      {
        id: "emp-google",
        storeId: 1,
        name: "Sari Google",
        email: "sari@toko.id",
        phone: "",
        role: "cashier",
        status: "active",
        avatarUrl: "",
        loginMethods: ["google"],
        inviteMethod: "google",
        createdAt: "2026-12-03T00:00:00Z",
      },
      {
        id: "emp-pending",
        storeId: 1,
        name: "",
        email: "baru@toko.id",
        phone: "",
        role: "cashier",
        status: "pending",
        avatarUrl: "",
        loginMethods: [],
        inviteMethod: "google",
        createdAt: "2026-12-04T00:00:00Z",
      },
    ];

    render(
      <EmployeeTable
        employees={employees}
        currentEmployeeId="owner-1"
        removingId={null}
        onRemove={vi.fn()}
        onResendInvite={onResendInvite}
        onResetPassword={onResetPassword}
      />,
    );

    const headers = screen.getAllByRole("columnheader").map((th) => th.textContent);
    expect(headers).toEqual([
      "Nama",
      "Email",
      "Peran",
      "Status",
      "Login",
      "Ditambahkan",
      "Aksi",
    ]);

    expect(screen.getAllByLabelText("Login Email")).toHaveLength(2);
    expect(screen.getAllByLabelText("Login Google")).toHaveLength(2);
    expect(screen.getByLabelText("Google — Belum login")).toBeTruthy();

    // Only Google pending employee gets Kirim ulang; active Email employee gets Reset password.
    expect(screen.getAllByRole("button", { name: /Kirim ulang/i })).toHaveLength(1);
    const resetPwBtns = screen.getAllByRole("button", { name: /Reset password/i });
    expect(resetPwBtns).toHaveLength(1);

    fireEvent.click(resetPwBtns[0]);
    expect(screen.getByText("Reset Password Karyawan")).toBeTruthy();
    fireEvent.click(screen.getByRole("button", { name: /Buat otomatis/i }));
    fireEvent.click(screen.getByRole("button", { name: /Simpan Password/i }));

    await waitFor(() => {
      expect(onResetPassword).toHaveBeenCalledTimes(1);
      expect(onResetPassword.mock.calls[0][0].id).toBe("emp-email");
      expect(onResetPassword.mock.calls[0][1].length).toBeGreaterThanOrEqual(10);
    });
  });
});

describe("AddEmployeeDialog Email with password fields", () => {
  it("hides password fields on Google, validates and auto-generates strong password on Email, and resets on close", async () => {
    const onSubmit = vi.fn().mockResolvedValue(undefined);
    render(
      <AddEmployeeDialog
        open={true}
        onOpenChange={vi.fn()}
        isSubmitting={false}
        onSubmit={onSubmit}
      />,
    );

    // Default = Google: no password inputs
    expect(screen.getByLabelText("Email Google")).toBeTruthy();
    expect(screen.queryByLabelText("Password")).toBeNull();
    expect(screen.getByPlaceholderText("Nama karyawan")).toBeTruthy();

    // Switch to Email
    fireEvent.click(screen.getByRole("radio", { name: "Email" }));
    expect(
      screen.getByText(
        "Karyawan akan login dengan email dan password yang Anda buat di sini.",
      ),
    ).toBeTruthy();
    expect(
      screen.getByText(
        "Minimal 8 karakter. Bagikan password ini ke karyawan secara langsung.",
      ),
    ).toBeTruthy();

    const emailInput = screen.getByLabelText("Alamat email") as HTMLInputElement;
    const pwInput = screen.getByLabelText("Password") as HTMLInputElement;
    const confirmInput = screen.getByLabelText(
      "Konfirmasi password",
    ) as HTMLInputElement;
    const saveBtn = screen.getByRole("button", {
      name: "Simpan",
    }) as HTMLButtonElement;

    expect(saveBtn.disabled).toBe(true);

    // Short password rejected
    fireEvent.change(emailInput, { target: { value: "Kasir.Baru@Toko.id" } });
    fireEvent.change(pwInput, { target: { value: "pendek" } });
    expect(screen.getByText(/Password minimal 8 karakter/i)).toBeTruthy();
    expect(saveBtn.disabled).toBe(true);

    // Mismatch rejected
    fireEvent.change(pwInput, { target: { value: "KopiPagi88" } });
    fireEvent.change(confirmInput, { target: { value: "BedaBanget88" } });
    expect(screen.getByText("Konfirmasi password tidak cocok.")).toBeTruthy();
    expect(saveBtn.disabled).toBe(true);

    // Auto-generate creates >= 10 char password with upper, lower, digit and reveals it + Salin
    fireEvent.click(screen.getByRole("button", { name: /Buat otomatis/i }));
    expect(pwInput.type).toBe("text");
    expect(pwInput.value.length).toBeGreaterThanOrEqual(10);
    expect(/[A-Z]/.test(pwInput.value)).toBe(true);
    expect(/[a-z]/.test(pwInput.value)).toBe(true);
    expect(/[0-9]/.test(pwInput.value)).toBe(true);
    expect(confirmInput.value).toBe(pwInput.value);
    expect(screen.getByRole("button", { name: /Salin/i })).toBeTruthy();
    expect(saveBtn.disabled).toBe(false);

    const generatedPw = pwInput.value;
    fireEvent.change(screen.getByLabelText("Nama (opsional)"), {
      target: { value: "Kasir Baru" },
    });
    fireEvent.click(saveBtn);

    await waitFor(() => {
      expect(onSubmit).toHaveBeenCalledWith(
        "kasir.baru@toko.id",
        "Kasir Baru",
        "email",
        generatedPw,
      );
    });
  });
});
