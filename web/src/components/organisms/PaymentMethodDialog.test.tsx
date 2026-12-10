// @vitest-environment jsdom
import { useState } from "react";
import {
  cleanup,
  fireEvent,
  render,
  screen,
  waitFor,
} from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";

import { PaymentMethodDialog } from "@/components/organisms/PaymentMethodDialog";
import type { DynamicQrisSession } from "@/hooks/useCheckout";

function TestHarness() {
  const [open, setOpen] = useState(false);
  const [sessionKey, setSessionKey] = useState(0);
  const [cash, setCash] = useState("");
  const [notice, setNotice] = useState<string | null>(null);
  const [lastSaleId, setLastSaleId] = useState<string | null>(null);

  const total = 25000;
  const cashNum = Number(cash || 0);
  const change = cashNum - total;

  const openPayment = () => {
    setNotice(null);
    setCash("");
    setSessionKey((k) => k + 1);
    setOpen(true);
  };

  return (
    <div>
      <button type="button" onClick={openPayment}>
        Bayar
      </button>
      {notice && <div data-testid="notice">{notice}</div>}
      {lastSaleId && <div data-testid="reprint">Cetak ulang {lastSaleId}</div>}

      <PaymentMethodDialog
        key={sessionKey}
        open={open}
        isOwner
        total={total}
        cash={cash}
        change={change}
        canPayCash={cash !== "" && change >= 0}
        isSubmitting={false}
        printProps={{
          printEnabled: false,
          outputMode: "pdf",
          status: "unsupported",
          printer: null,
          isBrowserSupported: false,
          onTogglePrint: vi.fn(),
          onChangeOutput: vi.fn(),
          onConnectPrinter: vi.fn(),
          onCheckPrinter: vi.fn().mockResolvedValue(undefined),
        }}
        buildPreviewReceipt={(method) => ({
          transactionId: "preview",
          receiptNo: "KSR1-PREVIEW",
          createdAt: new Date().toISOString(),
          cashierName: "Kasir",
          paymentMethod: method,
          items: [],
          total,
          cashReceived: total,
          change: 0,
          store: {
            storeName: "Toko",
            address: "",
            phone: "",
            footerText: "",
          },
        })}
        onOpenChange={setOpen}
        onCashChange={(val) => setCash(val.replace(/\D/g, ""))}
        onSetCash={setCash}
        onConfirmCash={() => {
          setCash("");
          setOpen(false);
          setLastSaleId("sale-cash-1");
          setNotice("KSR1-001 berhasil (Cash).");
        }}
        onCreateQris={async (): Promise<DynamicQrisSession> => ({
          transactionId: "tx-qris-1",
          receiptNo: "KSR1-002",
          total,
          dynamicPayload: "0002010102125802ID5904TOKO6304ABCD",
          merchantName: "TOKO",
        })}
        onConfirmQris={(txId) => {
          setOpen(false);
          setLastSaleId(txId);
          setNotice("KSR1-002 berhasil (QRIS).");
        }}
        onResetCash={() => setCash("")}
      />
    </div>
  );
}

describe("PaymentMethodDialog reset & flow", () => {
  afterEach(() => {
    cleanup();
    vi.restoreAllMocks();
  });

  it("resets to method selection after paying Cash and keeps notice/reprint intact", () => {
    render(<TestHarness />);

    fireEvent.click(screen.getByRole("button", { name: "Bayar" }));
    expect(screen.getByText("Pilih Metode Pembayaran")).toBeTruthy();

    fireEvent.click(screen.getByRole("button", { name: /Cash/i }));
    expect(screen.getByText("Pembayaran Tunai (Cash)")).toBeTruthy();

    const cashInput = screen.getByLabelText("Uang diterima") as HTMLInputElement;
    expect(cashInput.getAttribute("autocomplete")).toBe("off");

    fireEvent.change(cashInput, { target: { value: "50000" } });
    fireEvent.click(
      screen.getByRole("button", { name: "Konfirmasi Pembayaran" }),
    );

    expect(screen.getByTestId("notice").textContent).toContain("berhasil (Cash)");
    expect(screen.getByTestId("reprint").textContent).toContain("sale-cash-1");

    // Re-open for second transaction: must show method selection, not Cash step
    fireEvent.click(screen.getByRole("button", { name: "Bayar" }));
    expect(screen.getByText("Pilih Metode Pembayaran")).toBeTruthy();
    expect(screen.queryByText("Pembayaran Tunai (Cash)")).toBeNull();
  });

  it("resets to method selection after paying QRIS, then allows choosing Cash", async () => {
    render(<TestHarness />);

    fireEvent.click(screen.getByRole("button", { name: "Bayar" }));
    fireEvent.click(screen.getByRole("button", { name: /QRIS/i }));

    await waitFor(() => {
      const confirmBtn = screen.getByRole("button", {
        name: "Tandai Sudah Dibayar",
      }) as HTMLButtonElement;
      expect(confirmBtn.disabled).toBe(false);
    });

    fireEvent.click(
      screen.getByRole("button", { name: "Tandai Sudah Dibayar" }),
    );
    expect(screen.getByTestId("notice").textContent).toContain("berhasil (QRIS)");

    // Open next payment -> should start at method choice, then can pick Cash
    fireEvent.click(screen.getByRole("button", { name: "Bayar" }));
    expect(screen.getByText("Pilih Metode Pembayaran")).toBeTruthy();
    fireEvent.click(screen.getByRole("button", { name: /Cash/i }));
    expect(screen.getByText("Pembayaran Tunai (Cash)")).toBeTruthy();
  });

  it("resets when closed mid-process or using Kembali from Cash and QRIS", async () => {
    render(<TestHarness />);

    // Open -> Cash -> Kembali
    fireEvent.click(screen.getByRole("button", { name: "Bayar" }));
    fireEvent.click(screen.getByRole("button", { name: /Cash/i }));
    const cashInput = screen.getByLabelText("Uang diterima") as HTMLInputElement;
    fireEvent.change(cashInput, { target: { value: "30000" } });
    fireEvent.click(screen.getByRole("button", { name: /Kembali/i }));
    expect(screen.getByText("Pilih Metode Pembayaran")).toBeTruthy();

    // Pick Cash again -> cash should be reset to empty
    fireEvent.click(screen.getByRole("button", { name: /Cash/i }));
    expect(
      (screen.getByLabelText("Uang diterima") as HTMLInputElement).value,
    ).toBe("");

    // Close dialog via Close button mid-process and re-open
    fireEvent.click(screen.getByRole("button", { name: /Close|Tutup/i }));
    fireEvent.click(screen.getByRole("button", { name: "Bayar" }));
    expect(screen.getByText("Pilih Metode Pembayaran")).toBeTruthy();

    // Open QRIS -> Kembali
    fireEvent.click(screen.getByRole("button", { name: /QRIS/i }));
    await waitFor(() => {
      expect(screen.getByText("Pembayaran QRIS")).toBeTruthy();
    });
    fireEvent.click(screen.getByRole("button", { name: /Kembali/i }));
    expect(screen.getByText("Pilih Metode Pembayaran")).toBeTruthy();
  });
});
