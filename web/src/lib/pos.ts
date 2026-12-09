import { ConnectError } from "@connectrpc/connect";

export type Notice = { type: "ok" | "error"; text: string };

// Mulai dari 101 supaya tidak bentrok dengan struk tes sebelumnya
export function nextReceiptNo() {
  const d = new Date().toISOString().slice(0, 10).replaceAll("-", "");
  const n = Number(localStorage.getItem("receipt_seq") ?? "100") + 1;
  localStorage.setItem("receipt_seq", String(n));
  return `KSR1-${d}-${String(n).padStart(4, "0")}`;
}

export const errorText = (e: unknown) =>
  e instanceof ConnectError ? e.rawMessage : String(e);
