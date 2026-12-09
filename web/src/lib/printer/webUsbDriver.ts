import {
  withTimeout,
  type ConnectedPrinterInfo,
  type ReceiptPrinter,
} from "@/lib/printer/types";

type USBEndpointLike = {
  endpointNumber: number;
  direction: "in" | "out";
};

type USBInterfaceLike = {
  interfaceNumber: number;
  alternates: {
    interfaceClass: number;
    endpoints: USBEndpointLike[];
  }[];
};

type USBDeviceLike = {
  productName?: string;
  opened: boolean;
  configuration: { interfaces: USBInterfaceLike[] } | null;
  open(): Promise<void>;
  close(): Promise<void>;
  selectConfiguration(configurationValue: number): Promise<void>;
  claimInterface(interfaceNumber: number): Promise<void>;
  transferOut(endpointNumber: number, data: BufferSource): Promise<unknown>;
};

type NavigatorUSB = {
  getDevices(): Promise<USBDeviceLike[]>;
  requestDevice(options: {
    filters: { classCode?: number }[];
  }): Promise<USBDeviceLike>;
};

function getUSB(): NavigatorUSB | null {
  if (typeof navigator === "undefined") return null;
  const nav = navigator as unknown as { usb?: NavigatorUSB };
  return nav.usb ?? null;
}

export class WebUsbDriver implements ReceiptPrinter {
  readonly kind = "usb" as const;
  private activeDevice: USBDeviceLike | null = null;

  isSupported(): boolean {
    return (
      typeof window !== "undefined" &&
      window.isSecureContext &&
      getUSB() !== null
    );
  }

  async detectSaved(): Promise<ConnectedPrinterInfo | null> {
    const usb = getUSB();
    if (!usb) return null;
    const devices = await usb.getDevices();
    if (devices.length === 0) {
      this.activeDevice = null;
      return null;
    }
    this.activeDevice = devices[0];
    return {
      name: devices[0].productName || "Printer Thermal (USB)",
      driver: "usb",
    };
  }

  async requestConnect(): Promise<ConnectedPrinterInfo> {
    const usb = getUSB();
    if (!usb) {
      throw new Error("Browser tidak mendukung WebUSB.");
    }
    // Class 7 = Printer USB; fallback empty filter jika vendor non-standar.
    const device = await usb.requestDevice({ filters: [{ classCode: 7 }] });
    this.activeDevice = device;
    return {
      name: device.productName || "Printer Thermal (USB)",
      driver: "usb",
    };
  }

  async writeBytes(data: Uint8Array): Promise<void> {
    if (!this.activeDevice) {
      await this.detectSaved();
    }
    const dev = this.activeDevice;
    if (!dev) {
      throw new Error("Printer USB belum terhubung.");
    }
    await withTimeout(this.sendOnce(dev, data));
  }

  private async sendOnce(dev: USBDeviceLike, data: Uint8Array): Promise<void> {
    if (!dev.opened) {
      await dev.open();
    }
    if (!dev.configuration) {
      await dev.selectConfiguration(1);
    }
    const interfaces = dev.configuration?.interfaces ?? [];
    for (const iface of interfaces) {
      for (const alt of iface.alternates) {
        const outEp = alt.endpoints.find((e) => e.direction === "out");
        if (outEp) {
          await dev.claimInterface(iface.interfaceNumber);
          const copy = new Uint8Array(data);
          await dev.transferOut(outEp.endpointNumber, copy.buffer);
          return;
        }
      }
    }
    throw new Error("Endpoint output USB printer tidak ditemukan.");
  }
}
