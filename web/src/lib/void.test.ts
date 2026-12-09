import { describe, expect, it } from "vitest";

import { validateVoidForm } from "@/lib/void";

describe("validateVoidForm", () => {
  it("requires note when reason is lainnya", () => {
    expect(
      validateVoidForm({
        reasonCode: "lainnya",
        note: "   ",
        isOwner: true,
        ownerPin: "",
      }),
    ).toBe("Catatan wajib diisi untuk alasan Lainnya.");
  });

  it("requires 6-digit PIN for employee", () => {
    expect(
      validateVoidForm({
        reasonCode: "salah_input",
        note: "",
        isOwner: false,
        ownerPin: "123",
      }),
    ).toBe("Masukkan PIN owner 6 digit.");

    expect(
      validateVoidForm({
        reasonCode: "salah_input",
        note: "",
        isOwner: false,
        ownerPin: "123456",
      }),
    ).toBeNull();
  });
});
