export type PrinterStatus =
  | "checking"
  | "connected"
  | "not_found"
  | "permission_denied"
  | "unsupported";

export type PrinterDriverKind = "serial" | "usb";

export type PrintOutputMode = "printer" | "pdf";

export type ConnectedPrinterInfo = {
  name: string;
  driver: PrinterDriverKind;
};

export interface ReceiptPrinter {
  readonly kind: PrinterDriverKind;
  isSupported(): boolean;
  detectSaved(): Promise<ConnectedPrinterInfo | null>;
  requestConnect(): Promise<ConnectedPrinterInfo>;
  writeBytes(data: Uint8Array): Promise<void>;
}

export const PRINT_TIMEOUT_MS = 5000;

export function withTimeout<T>(
  promise: Promise<T>,
  ms = PRINT_TIMEOUT_MS,
  message = "Waktu kirim ke printer habis.",
): Promise<T> {
  return new Promise<T>((resolve, reject) => {
    const timer = setTimeout(() => reject(new Error(message)), ms);
    promise.then(
      (val) => {
        clearTimeout(timer);
        resolve(val);
      },
      (err: unknown) => {
        clearTimeout(timer);
        reject(err);
      },
    );
  });
}
