import { ConnectError } from "@connectrpc/connect";

export type Notice = { type: "ok" | "error"; text: string };

export const errorText = (e: unknown) =>
  e instanceof ConnectError ? e.rawMessage : String(e);
