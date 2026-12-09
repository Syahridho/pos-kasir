import { useCallback, useEffect, useRef, useState } from "react";

import {
  loadPrintEnabled,
  loadPrintOutput,
  PrinterManager,
  savePrintEnabled,
  savePrintOutput,
} from "@/lib/printer/printerManager";
import type {
  ConnectedPrinterInfo,
  PrinterDriverKind,
  PrinterStatus,
  PrintOutputMode,
} from "@/lib/printer/types";
import { buildReceiptEscPos, type ReceiptData } from "@/lib/receiptEscPos";
import { downloadReceiptPdf } from "@/lib/receiptPdf";

export function useReceiptPrinter(managerArg?: PrinterManager) {
  const managerRef = useRef<PrinterManager>(managerArg ?? new PrinterManager());

  const [printEnabled, setPrintEnabledState] = useState<boolean>(() =>
    loadPrintEnabled(),
  );
  const [outputMode, setOutputModeState] = useState<PrintOutputMode>(() =>
    loadPrintOutput(),
  );
  const [status, setStatus] = useState<PrinterStatus>("checking");
  const [printer, setPrinter] = useState<ConnectedPrinterInfo | null>(null);
  const [isPrinting, setIsPrinting] = useState(false);
  const checkingRef = useRef(false);

  const setPrintEnabled = useCallback((next: boolean) => {
    setPrintEnabledState(next);
    savePrintEnabled(next);
  }, []);

  const setOutputMode = useCallback((next: PrintOutputMode) => {
    setOutputModeState((prev) => (prev === next ? prev : next));
    savePrintOutput(next);
  }, []);

  const checkPrinter = useCallback(async () => {
    if (checkingRef.current) return;
    checkingRef.current = true;
    try {
      setStatus((prev) => (prev === "checking" ? prev : "checking"));
      const res = await managerRef.current.checkStatus();
      setStatus((prev) => (prev === res.status ? prev : res.status));
      setPrinter((prev) =>
        prev?.name === res.printer?.name && prev?.driver === res.printer?.driver
          ? prev
          : res.printer,
      );
      if (res.status !== "connected") {
        setOutputMode("pdf");
      } else if (loadPrintOutput() === "printer") {
        setOutputModeState((prev) => (prev === "printer" ? prev : "printer"));
      }
    } finally {
      checkingRef.current = false;
    }
  }, [setOutputMode]);

  useEffect(() => {
    void checkPrinter();
  }, [checkPrinter]);

  const connectPrinter = useCallback(
    async (driver?: PrinterDriverKind) => {
      setStatus("checking");
      const res = await managerRef.current.connect(driver);
      setStatus(res.status);
      setPrinter(res.printer);
      if (res.status === "connected") {
        setOutputMode("printer");
      }
      return res;
    },
    [setOutputMode],
  );

  const printReceipt = useCallback(
    async (receipt: ReceiptData, forcedMode?: PrintOutputMode) => {
      const mode =
        forcedMode ?? (status === "connected" ? outputMode : "pdf");
      if (mode === "pdf") {
        downloadReceiptPdf(receipt);
        return;
      }
      setIsPrinting(true);
      try {
        const bytes = buildReceiptEscPos(receipt);
        await managerRef.current.printWithRetry(bytes);
      } finally {
        setIsPrinting(false);
      }
    },
    [outputMode, status],
  );

  return {
    printEnabled,
    setPrintEnabled,
    outputMode: status === "connected" ? outputMode : "pdf",
    setOutputMode,
    status,
    printer,
    isPrinting,
    isBrowserSupported: managerRef.current.isBrowserSupported(),
    checkPrinter,
    connectPrinter,
    printReceipt,
  };
}
