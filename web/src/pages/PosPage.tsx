import { useCallback, useEffect, useRef, useState } from "react";
import { useNavigate } from "react-router-dom";
import { toast } from "sonner";

import { createPin, getQrisProofPolicy, getReceipt, imageSrc } from "@/api";
import { useAppShell } from "@/hooks/useAppShell";
import { useAuth } from "@/hooks/useAuth";
import { useAvailableDiscounts } from "@/hooks/useAvailableDiscounts";
import { useCart } from "@/hooks/useCart";
import { useCartPreview } from "@/hooks/useCartPreview";
import { useCheckout } from "@/hooks/useCheckout";
import { usePaymentProof } from "@/hooks/usePaymentProof";
import { useProducts } from "@/hooks/useProducts";
import { useReceiptPrinter } from "@/hooks/useReceiptPrinter";
import { useShift } from "@/hooks/useShift";
import { useStockFeature } from "@/hooks/useStockFeature";
import { employeeInitials } from "@/lib/auth";
import { cartTotal } from "@/lib/cart";
import { formatRupiah } from "@/lib/format";
import type { Notice } from "@/lib/pos";
import type { PrintOutputMode } from "@/lib/printer/types";
import { findLostSelectedPromo } from "@/lib/promo";
import { formatWibDateTime } from "@/lib/reportFilter";
import {
  ALL_CATEGORIES,
  countProductsByCategory,
  filterProductsByCategory,
  loadSavedCategory,
  saveActiveCategory,
} from "@/lib/productFilter";
import type { ReceiptData } from "@/lib/receiptEscPos";
import type { TransactionSuccessData } from "@/lib/transactionSuccess";
import { PosView } from "@/views/PosView";

export function PosPage() {
  const { employee, showOnboarding, dismissOnboarding, markPinCreated } =
    useAuth();
  const navigate = useNavigate();
  const { isOffline, storeSettings, enqueueSale, setReceiptSettingsOpen } =
    useAppShell();

  const [notice, setNotice] = useState<Notice | null>(null);
  const [paymentDialogOpen, setPaymentDialogOpen] = useState(false);
  const [isWaitingPayment, setIsWaitingPayment] = useState(false);
  const [paymentSessionKey, setPaymentSessionKey] = useState(0);
  const [openShiftDialogOpen, setOpenShiftDialogOpen] = useState(false);
  const [cashMovementDialogOpen, setCashMovementDialogOpen] = useState(false);
  const [closeShiftDialogOpen, setCloseShiftDialogOpen] = useState(false);
  const [createPinDialogOpen, setCreatePinDialogOpen] = useState(false);
  const autoPromptedShiftRef = useRef(false);
  const [lastSaleId, setLastSaleId] = useState<string | null>(null);
  const [lastLocalReceipt, setLastLocalReceipt] = useState<ReceiptData | null>(
    null,
  );
  const [successTransaction, setSuccessTransaction] =
    useState<TransactionSuccessData | null>(null);
  const [successDialogOpen, setSuccessDialogOpen] = useState(false);

  const shift = useShift(
    employee?.storeId ?? null,
    employee?.id ?? null,
    isOffline,
  );
  const printer = useReceiptPrinter();
  const paymentProof = usePaymentProof();
  const [qrisProofEnabled, setQrisProofEnabled] = useState(false);
  const { stockFeatureEnabled } = useStockFeature();

  useEffect(() => {
    if (isOffline) return;
    let active = true;
    void getQrisProofPolicy()
      .then((res) => {
        if (active) setQrisProofEnabled(res.qrisProofEnabled);
      })
      .catch(() => {
        // Gunakan default false bila gagal memuat kebijakan bukti.
      });
    return () => {
      active = false;
    };
  }, [isOffline]);
  const {
    products,
    categories,
    isLoading,
    error,
    lastSyncAt,
    isStale,
    reload,
    retryLoad,
  } = useProducts();

  const [activeCategory, setActiveCategory] = useState<string>(() =>
    loadSavedCategory(),
  );
  const { cart, addToCart, changeQty, clearCart } = useCart(
    stockFeatureEnabled,
    employee?.storeId ?? null,
    employee?.id ?? null,
  );
  const [couponCode, setCouponCode] = useState("");
  const [selectedDiscountId, setSelectedDiscountId] = useState("");
  const promos = useAvailableDiscounts(isOffline ? [] : cart);
  const preview = useCartPreview(
    isOffline ? [] : cart,
    isOffline ? "" : couponCode,
    isOffline ? "" : selectedDiscountId,
  );
  const rawCartTotal = cartTotal(cart);
  const subtotal = isOffline ? rawCartTotal : preview.subtotal;
  const total = isOffline ? rawCartTotal : preview.total;

  useEffect(() => {
    if (promos.isLoading || !selectedDiscountId) return;
    const { shouldClear, lostName } = findLostSelectedPromo(
      selectedDiscountId,
      promos.availableDiscounts,
    );
    if (shouldClear) {
      setSelectedDiscountId("");
      toast.info(
        `Promo ${lostName || "terpilih"} dilepas karena syarat tidak terpenuhi`,
      );
    }
  }, [promos.isLoading, promos.availableDiscounts, selectedDiscountId]);

  useEffect(() => {
    if (
      !shift.isLoading &&
      !shift.hasOpenShift &&
      !isOffline &&
      !autoPromptedShiftRef.current
    ) {
      autoPromptedShiftRef.current = true;
      setOpenShiftDialogOpen(true);
    }
    if (shift.hasOpenShift) {
      autoPromptedShiftRef.current = false;
    }
  }, [shift.isLoading, shift.hasOpenShift, isOffline]);

  const executePrint = useCallback(
    async (saleId: string, forcedMode?: PrintOutputMode) => {
      try {
        const receipt = await getReceipt(saleId);
        await printer.printReceipt(receipt, forcedMode);
      } catch {
        toast.error("Struk gagal dicetak", {
          action: {
            label: "Cetak PDF",
            onClick: () => {
              void executePrint(saleId, "pdf");
            },
          },
          cancel: {
            label: "Coba lagi",
            onClick: () => {
              void executePrint(saleId);
            },
          },
        });
      }
    },
    [printer],
  );

  const checkout = useCheckout({
    cart,
    total,
    couponCode,
    selectedDiscountId,
    shiftId: shift.shift?.id,
    isOffline,
    onEnqueueOffline: enqueueSale,
    onOfflineSaved: (clientReceiptNo, change, cashReceived, itemsSnap, totalAmt) => {
      setPaymentDialogOpen(false);
      setLastSaleId(null);
      const createdAt = new Date().toISOString();
      const cashierName = employee?.name || employee?.email || "Kasir";
      const mappedItems = itemsSnap.map((it) => ({
        name: it.product.name,
        price: Number(it.product.price),
        qty: it.qty,
        subtotal: Number(it.product.price) * it.qty,
      }));
      const localRec: ReceiptData = {
        transactionId: clientReceiptNo,
        receiptNo: clientReceiptNo,
        createdAt,
        cashierName,
        paymentMethod: "cash",
        items: mappedItems,
        total: totalAmt,
        cashReceived,
        change,
        status: "offline_pending",
        store: storeSettings,
      };
      setLastLocalReceipt(localRec);
      setNotice(null);
      setSuccessTransaction({
        receiptNo: clientReceiptNo,
        createdAt,
        cashierName,
        cashierRole: employee?.role ?? "cashier",
        cashierInitials: employeeInitials(
          employee?.name ?? "",
          employee?.email ?? "",
        ),
        paymentMethod: "cash",
        transactionType: "Penjualan Offline",
        items: mappedItems,
        subtotal: totalAmt,
        discountAmount: 0,
        total: totalAmt,
        cashReceived,
        change,
      });
      setSuccessDialogOpen(true);
      if (printer.printEnabled) {
        void printer.printReceipt(localRec).catch(() => {
          toast.error("Struk gagal dicetak");
        });
      }
    },
    clearCart: () => {
      clearCart();
      setCouponCode("");
      setSelectedDiscountId("");
    },
    onPaid: (saleId, receiptNo, change, method, discountAmount, snapshot) => {
      setPaymentDialogOpen(false);
      setLastSaleId(saleId);
      setLastLocalReceipt(null);
      setNotice(null);
      const createdAt = new Date().toISOString();
      const cashierName = employee?.name || employee?.email || "Kasir";
      const snapItems = (snapshot?.items ?? []).map((it) => ({
        name: it.product.name,
        price: Number(it.product.price),
        qty: it.qty,
        subtotal: Number(it.product.price) * it.qty,
      }));
      const snapSubtotal = snapItems.reduce((sum, it) => sum + it.subtotal, 0);
      const snapTotal =
        snapshot?.total ?? Math.max(0, snapSubtotal - discountAmount);
      setSuccessTransaction({
        receiptNo,
        createdAt,
        cashierName,
        cashierRole: employee?.role ?? "cashier",
        cashierInitials: employeeInitials(
          employee?.name ?? "",
          employee?.email ?? "",
        ),
        paymentMethod: method,
        transactionType: "Penjualan Kasir",
        items: snapItems,
        subtotal: snapSubtotal || snapTotal + discountAmount,
        discountAmount,
        discountName: preview.appliedDiscount?.name,
        total: snapTotal,
        ...(method === "cash"
          ? {
              cashReceived: snapshot?.cashReceived ?? snapTotal + change,
              change,
            }
          : {}),
      });
      setSuccessDialogOpen(true);
      if (printer.printEnabled) {
        void executePrint(saleId);
      }
      void reload().catch(() => {});
      void shift.reload().catch(() => {});
    },
    onError: (text) => {
      setPaymentDialogOpen(false);
      setNotice({ type: "error", text });
      preview.recalculate();
      void reload().catch(() => {});
    },
  });

  const loadErrorMessage = error
    ? "Produk gagal dimuat. Periksa koneksi lalu coba lagi."
    : null;

  const items = products.map((product) => ({
    product,
    imageSrc: product.imageUrl ? imageSrc(product.imageUrl) : null,
  }));

  const validCategory =
    activeCategory === ALL_CATEGORIES ||
    categories.some((c) => c.id === activeCategory)
      ? activeCategory
      : ALL_CATEGORIES;
  const filteredItems = filterProductsByCategory(items, validCategory);
  const countsByCategory = countProductsByCategory(products);

  const handleSelectCategory = (categoryId: string) => {
    setActiveCategory(categoryId);
    saveActiveCategory(categoryId);
  };

  // RootPage hanya merender halaman ini saat sesi siap.
  if (!employee) return null;

  const buildPreviewReceipt = (method: "cash" | "qris"): ReceiptData => {
    const cashVal = Number(checkout.cash || 0);
    return {
      transactionId: "preview",
      receiptNo: "KSR1-PREVIEW",
      createdAt: new Date().toISOString(),
      cashierName: employee.name || employee.email,
      paymentMethod: method,
      items: cart.map((it) => ({
        name: it.product.name,
        price: Number(it.product.price),
        qty: it.qty,
        subtotal: Number(it.product.price) * it.qty,
      })),
      total,
      cashReceived: method === "qris" ? total : cashVal,
      change: method === "qris" ? 0 : Math.max(0, cashVal - total),
      store: storeSettings,
    };
  };

  return (
    <PosView
      isOffline={isOffline}
      staleProductsWarning={
        isOffline && isStale && lastSyncAt
          ? `Data produk terakhir diperbarui ${formatWibDateTime(new Date(lastSyncAt).toISOString())} WIB`
          : null
      }
      onOpenProducts={
        employee.role === "owner" ? () => navigate("/produk") : undefined
      }
      showOnboarding={showOnboarding && employee.role === "owner"}
      onDismissOnboarding={dismissOnboarding}
      onOpenStoreSettings={() => setReceiptSettingsOpen(true)}
      onOpenEmployees={() => navigate("/karyawan")}
      stockFeatureEnabled={stockFeatureEnabled}
      canManageProducts={employee.role === "owner" && !isOffline}
      shift={shift.shift}
      shiftSummary={shift.summary}
      hasOpenShift={shift.hasOpenShift}
      isShiftLoading={shift.isLoading}
      isShiftMutating={shift.isMutating}
      openShiftDialogOpen={openShiftDialogOpen}
      cashMovementDialogOpen={cashMovementDialogOpen}
      closeShiftDialogOpen={closeShiftDialogOpen}
      onOpenShiftDialogChange={setOpenShiftDialogOpen}
      onCashMovementDialogChange={setCashMovementDialogOpen}
      onCloseShiftDialogChange={setCloseShiftDialogOpen}
      onOpenShiftSubmit={async (openingCash, note) => {
        await shift.openShift(openingCash, note);
        toast.success(`Kasir dibuka dengan modal ${formatRupiah(openingCash)}.`);
      }}
      onCashMovementSubmit={async (type, amount, reason) => {
        await shift.addCashMovement(type, amount, reason);
        toast.success(
          type === "in"
            ? `Kas masuk ${formatRupiah(amount)} dicatat.`
            : `Kas keluar ${formatRupiah(amount)} dicatat.`,
        );
      }}
      onCloseShiftConfirm={async (closingCash, note) => {
        const closed = await shift.closeShift(closingCash, note);
        if (closed && closed.difference !== null) {
          const diff = closed.difference;
          const label =
            diff === 0
              ? "Pas (Rp0)"
              : diff > 0
                ? `Lebih +${formatRupiah(diff)}`
                : `Kurang -${formatRupiah(Math.abs(diff))}`;
          toast.success(`Kasir ditutup. Selisih: ${label}.`);
        } else {
          toast.success("Kasir berhasil ditutup.");
        }
      }}
      products={filteredItems}
      categories={categories}
      activeCategory={validCategory}
      totalProductsCount={products.length}
      countsByCategory={countsByCategory}
      onSelectCategory={handleSelectCategory}
      isLoading={isLoading}
      loadError={loadErrorMessage}
      onRetryLoad={retryLoad}
      onSelectProduct={addToCart}
      cart={cart}
      subtotal={subtotal}
      appliedDiscount={isOffline ? null : preview.appliedDiscount}
      total={total}
      isCalculatingDiscount={isOffline ? false : preview.isCalculating}
      isRefreshingDiscount={
        isOffline ? false : preview.isRefreshing && preview.hasLoaded
      }
      discountError={isOffline ? null : preview.previewError}
      onRetryDiscount={preview.recalculate}
      isWaitingPayment={isWaitingPayment}
      availableDiscounts={isOffline ? [] : promos.availableDiscounts}
      autoDiscount={isOffline ? null : promos.autoDiscount}
      isLoadingPromos={isOffline ? false : promos.isLoading}
      isRefreshingPromos={
        isOffline ? false : promos.isRefreshing && promos.hasLoaded
      }
      promosError={isOffline ? null : promos.error}
      onRetryPromos={promos.retry}
      selectedDiscountId={isOffline ? "" : selectedDiscountId}
      onTogglePromo={(discountId, checked) => {
        if (checked) {
          setSelectedDiscountId(discountId);
          setCouponCode("");
        } else if (selectedDiscountId === discountId) {
          setSelectedDiscountId("");
        }
      }}
      couponCode={couponCode}
      couponError={preview.couponError}
      couponNotice={preview.couponNotice}
      onApplyCoupon={(code) => {
        setCouponCode(code);
        setSelectedDiscountId("");
      }}
      onRemoveCoupon={() => setCouponCode("")}
      cash={checkout.cash}
      change={checkout.change}
      canPayCash={checkout.canPay}
      isPaying={checkout.isSubmitting || printer.isPrinting}
      paymentDialogOpen={paymentDialogOpen}
      paymentSessionKey={paymentSessionKey}
      onPaymentDialogOpenChange={setPaymentDialogOpen}
      printProps={{
        printEnabled: printer.printEnabled,
        outputMode: printer.outputMode,
        status: printer.status,
        printer: printer.printer,
        isBrowserSupported: printer.isBrowserSupported,
        onTogglePrint: printer.setPrintEnabled,
        onChangeOutput: printer.setOutputMode,
        onConnectPrinter: () => {
          void printer.connectPrinter();
        },
        onCheckPrinter: printer.checkPrinter,
      }}
      qrisProofEnabled={qrisProofEnabled}
      onUploadProof={paymentProof.uploadProof}
      onDeleteProof={paymentProof.deleteProof}
      buildPreviewReceipt={buildPreviewReceipt}
      canReprint={lastSaleId !== null || lastLocalReceipt !== null}
      onReprint={() => {
        if (lastSaleId) {
          void executePrint(lastSaleId);
        } else if (lastLocalReceipt) {
          void printer.printReceipt(lastLocalReceipt).catch(() => {
            toast.error("Struk gagal dicetak");
          });
        }
      }}
      notice={notice}
      successTransaction={successTransaction}
      successDialogOpen={successDialogOpen}
      onCloseSuccessDialog={() => setSuccessDialogOpen(false)}
      onChangeQty={changeQty}
      onCashChange={checkout.changeCash}
      onSetCash={checkout.fillCash}
      onResetCash={checkout.resetCash}
      onOpenPayment={() => {
        if (isWaitingPayment) return;
        const openModal = () => {
          setNotice(null);
          checkout.resetCash();
          setPaymentSessionKey((k) => k + 1);
          setPaymentDialogOpen(true);
        };
        if (!isOffline && (preview.isRefreshing || preview.isCalculating)) {
          setIsWaitingPayment(true);
          void preview.waitForSettled().finally(() => {
            setIsWaitingPayment(false);
            openModal();
          });
          return;
        }
        openModal();
      }}
      onConfirmCash={() => {
        void checkout.payCash();
      }}
      onCreateQris={checkout.createQris}
      onConfirmQris={(transactionId, proofId) => {
        void checkout.confirmQris(transactionId, proofId);
      }}
      onClearCart={() => {
        clearCart();
        setCouponCode("");
        setSelectedDiscountId("");
      }}
      showCreatePinAlert={Boolean(employee && !employee.hasPin)}
      createPinDialogOpen={createPinDialogOpen}
      onCreatePinDialogChange={setCreatePinDialogOpen}
      onCreatePin={async (pin) => {
        await createPin(pin);
        markPinCreated();
        toast.success("PIN keamanan berhasil dibuat.");
      }}
    />
  );
}
