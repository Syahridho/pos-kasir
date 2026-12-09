import {
  withTimeout,
  type ConnectedPrinterInfo,
  type ReceiptPrinter,
} from "@/lib/printer/types";

type SerialPortLike = {
  open(options: { baudRate: number }): Promise<void>;
  close(): Promise<void>;
  writable: WritableStream<Uint8Array> | null;
  getInfo?: () => { usbVendorId?: number; usbProductId?: number };
};

type NavigatorSerial = {
  getPorts(): Promise<SerialPortLike[]>;
  requestPort(): Promise<SerialPortLike>;
};

function getSerial(): NavigatorSerial | null {
  if (typeof navigator === "undefined") return null;
  const nav = navigator as unknown as { serial?: NavigatorSerial };
  return nav.serial ?? null;
}

function describePort(port: SerialPortLike): string {
  const info = port.getInfo?.();
  if (info?.usbVendorId) {
    return `Thermal Serial (${info.usbVendorId.toString(16).toUpperCase()})`;
  }
  return "Printer Thermal (Serial)";
}

export class WebSerialDriver implements ReceiptPrinter {
  readonly kind = "serial" as const;
  private activePort: SerialPortLike | null = null;

  isSupported(): boolean {
    return (
      typeof window !== "undefined" &&
      window.isSecureContext &&
      getSerial() !== null
    );
  }

  async detectSaved(): Promise<ConnectedPrinterInfo | null> {
    const serial = getSerial();
    if (!serial) return null;
    const ports = await serial.getPorts();
    if (ports.length === 0) {
      this.activePort = null;
      return null;
    }
    this.activePort = ports[0];
    return { name: describePort(ports[0]), driver: "serial" };
  }

  async requestConnect(): Promise<ConnectedPrinterInfo> {
    const serial = getSerial();
    if (!serial) {
      throw new Error("Browser tidak mendukung Web Serial API.");
    }
    const port = await serial.requestPort();
    this.activePort = port;
    return { name: describePort(port), driver: "serial" };
  }

  async writeBytes(data: Uint8Array): Promise<void> {
    if (!this.activePort) {
      await this.detectSaved();
    }
    const port = this.activePort;
    if (!port) {
      throw new Error("Printer serial belum terhubung.");
    }

    await withTimeout(this.sendOnce(port, data));
  }

  private async sendOnce(port: SerialPortLike, data: Uint8Array): Promise<void> {
    let openedHere = false;
    if (!port.writable) {
      await port.open({ baudRate: 9600 });
      openedHere = true;
    }
    const writer = port.writable?.getWriter();
    if (!writer) {
      throw new Error("Port printer tidak dapat ditulis.");
    }
    try {
      await writer.write(data);
    } finally {
      writer.releaseLock();
      if (openedHere) {
        await port.close().catch(() => {});
      }
    }
  }
}
