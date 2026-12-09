import {
  type ConnectedPrinterInfo,
  type PrinterDriverKind,
  type PrinterStatus,
  type PrintOutputMode,
  type ReceiptPrinter,
} from "@/lib/printer/types";
import { WebSerialDriver } from "@/lib/printer/webSerialDriver";
import { WebUsbDriver } from "@/lib/printer/webUsbDriver";

const KEY_ENABLED = "pos_print_enabled";
const KEY_OUTPUT = "pos_print_output";
const KEY_DRIVER = "pos_printer_driver";

export function loadPrintEnabled(): boolean {
  try {
    return localStorage.getItem(KEY_ENABLED) === "true";
  } catch {
    return false;
  }
}

export function savePrintEnabled(enabled: boolean): void {
  try {
    localStorage.setItem(KEY_ENABLED, String(enabled));
  } catch {
    // Abaikan jika storage tidak tersedia.
  }
}

export function loadPrintOutput(): PrintOutputMode {
  try {
    return localStorage.getItem(KEY_OUTPUT) === "printer" ? "printer" : "pdf";
  } catch {
    return "pdf";
  }
}

export function savePrintOutput(mode: PrintOutputMode): void {
  try {
    localStorage.setItem(KEY_OUTPUT, mode);
  } catch {
    // Abaikan jika storage tidak tersedia.
  }
}

export function loadPreferredDriver(): PrinterDriverKind {
  try {
    return localStorage.getItem(KEY_DRIVER) === "usb" ? "usb" : "serial";
  } catch {
    return "serial";
  }
}

export function savePreferredDriver(driver: PrinterDriverKind): void {
  try {
    localStorage.setItem(KEY_DRIVER, driver);
  } catch {
    // Abaikan jika storage tidak tersedia.
  }
}

export class PrinterManager {
  private drivers: ReceiptPrinter[];
  private activeDriver: ReceiptPrinter | null = null;
  private printing = false;

  constructor(drivers?: ReceiptPrinter[]) {
    this.drivers = drivers ?? [new WebSerialDriver(), new WebUsbDriver()];
  }

  isBrowserSupported(): boolean {
    return this.drivers.some((d) => d.isSupported());
  }

  async checkStatus(): Promise<{
    status: PrinterStatus;
    printer: ConnectedPrinterInfo | null;
  }> {
    if (!this.isBrowserSupported()) {
      return { status: "unsupported", printer: null };
    }

    const preferred = loadPreferredDriver();
    const ordered = [
      ...this.drivers.filter((d) => d.kind === preferred),
      ...this.drivers.filter((d) => d.kind !== preferred),
    ];

    for (const driver of ordered) {
      if (!driver.isSupported()) continue;
      try {
        const info = await driver.detectSaved();
        if (info) {
          this.activeDriver = driver;
          savePreferredDriver(driver.kind);
          return { status: "connected", printer: info };
        }
      } catch {
        // Lanjut ke driver berikutnya.
      }
    }

    this.activeDriver = null;
    return { status: "not_found", printer: null };
  }

  async connect(preferredKind?: PrinterDriverKind): Promise<{
    status: PrinterStatus;
    printer: ConnectedPrinterInfo | null;
  }> {
    if (!this.isBrowserSupported()) {
      return { status: "unsupported", printer: null };
    }

    const driver =
      this.drivers.find(
        (d) => d.kind === (preferredKind ?? "serial") && d.isSupported(),
      ) ?? this.drivers.find((d) => d.isSupported());

    if (!driver) {
      return { status: "unsupported", printer: null };
    }

    try {
      const info = await driver.requestConnect();
      this.activeDriver = driver;
      savePreferredDriver(driver.kind);
      return { status: "connected", printer: info };
    } catch (err) {
      const name = err instanceof Error ? err.name : "";
      if (name === "NotAllowedError" || name === "SecurityError") {
        return { status: "permission_denied", printer: null };
      }
      return { status: "not_found", printer: null };
    }
  }

  async printWithRetry(bytes: Uint8Array): Promise<void> {
    if (this.printing) {
      throw new Error("Proses cetak sedang berjalan.");
    }
    const driver = this.activeDriver;
    if (!driver) {
      throw new Error("Printer belum terhubung.");
    }

    this.printing = true;
    try {
      try {
        await driver.writeBytes(bytes);
      } catch {
        // Retry sekali jika pengiriman pertama gagal/timeout.
        await driver.writeBytes(bytes);
      }
    } finally {
      this.printing = false;
    }
  }
}
