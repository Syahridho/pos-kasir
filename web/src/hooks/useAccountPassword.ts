import { useState } from "react";

import { changeAccountPassword } from "@/api";

export function useAccountPassword() {
  const [busy, setBusy] = useState(false);

  async function submitPasswordChange(input: {
    currentPassword?: string;
    newPassword: string;
    googleCredential?: string;
  }): Promise<{ ok: true; message: string } | { ok: false; error: string }> {
    setBusy(true);
    try {
      const res = await changeAccountPassword(input);
      return { ok: true, message: res.message };
    } catch (e) {
      return {
        ok: false,
        error:
          e instanceof Error ? e.message : "Gagal memperbarui password.",
      };
    } finally {
      setBusy(false);
    }
  }

  return { busy, submitPasswordChange };
}
