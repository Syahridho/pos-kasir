package report

import (
	"bytes"
	"fmt"
	"strings"
	"time"

	"github.com/xuri/excelize/v2"

	"github.com/syahridho/pos/internal/db"
)

const rupiahFormat = `"Rp"#,##0`

func sanitizeExcelText(s string) string {
	if s == "" {
		return ""
	}
	switch s[0] {
	case '=', '+', '-', '@', '\t', '\r':
		return "'" + s
	default:
		return s
	}
}

type exportData struct {
	fromLabel string
	toLabel   string
	summary   db.GetReportSummaryRow
	sales     []db.ExportSalesRowsRow
	items     []db.ExportSaleItemRowsRow
	products  []db.GetReportTopProductsRow
	cats      []db.GetReportByCategoryRow
	cashiers  []db.GetReportByCashierRow
}

func buildExcelReport(d exportData) ([]byte, error) {
	f := excelize.NewFile()
	defer f.Close()

	boldStyle, err := f.NewStyle(&excelize.Style{
		Font: &excelize.Font{Bold: true},
	})
	if err != nil {
		return nil, err
	}
	moneyStyle, err := f.NewStyle(&excelize.Style{
		CustomNumFmt: strPtr(rupiahFormat),
	})
	if err != nil {
		return nil, err
	}

	// 1. Sheet Ringkasan
	f.SetSheetName("Sheet1", "Ringkasan")
	sumRows := [][]any{
		{"Laporan Penjualan", fmt.Sprintf("%s s/d %s (WIB)", d.fromLabel, d.toLabel)},
		{"Omzet Bruto (Subtotal)", d.summary.GrossSubtotal},
		{"Total Diskon", d.summary.TotalDiscount},
		{"Omzet Bersih", d.summary.NetRevenue},
		{"Jumlah Transaksi Berhasil", d.summary.PaidCount},
		{"Rata-rata Transaksi", avgOrder(d.summary.NetRevenue, d.summary.PaidCount)},
		{"Transaksi Dibatalkan (Void)", d.summary.VoidedCount},
		{"Nominal Dibatalkan", d.summary.VoidedAmount},
	}
	for i, r := range sumRows {
		rowNum := i + 1
		_ = f.SetCellValue("Ringkasan", fmt.Sprintf("A%d", rowNum), r[0])
		_ = f.SetCellValue("Ringkasan", fmt.Sprintf("B%d", rowNum), r[1])
		_ = f.SetCellStyle("Ringkasan", fmt.Sprintf("A%d", rowNum), fmt.Sprintf("A%d", rowNum), boldStyle)
		if rowNum == 2 || rowNum == 3 || rowNum == 4 || rowNum == 6 || rowNum == 8 {
			_ = f.SetCellStyle("Ringkasan", fmt.Sprintf("B%d", rowNum), fmt.Sprintf("B%d", rowNum), moneyStyle)
		}
	}
	_ = f.SetColWidth("Ringkasan", "A", "A", 30)
	_ = f.SetColWidth("Ringkasan", "B", "B", 26)

	// 2. Sheet Transaksi
	_, _ = f.NewSheet("Transaksi")
	txHeaders := []string{"Nomor Struk", "Waktu (WIB)", "Kasir", "Metode", "Subtotal", "Diskon", "Nama Diskon", "Total", "Status", "Alasan Void"}
	writeHeader(f, "Transaksi", txHeaders, boldStyle)
	for i, s := range d.sales {
		r := i + 2
		tStr := ""
		if s.CreatedAt.Valid {
			tStr = s.CreatedAt.Time.In(wibZone).Format("2006-01-02 15:04:05")
		}
		_ = f.SetCellValue("Transaksi", fmt.Sprintf("A%d", r), sanitizeExcelText(s.ReceiptNo))
		_ = f.SetCellValue("Transaksi", fmt.Sprintf("B%d", r), tStr)
		_ = f.SetCellValue("Transaksi", fmt.Sprintf("C%d", r), sanitizeExcelText(s.CashierName))
		_ = f.SetCellValue("Transaksi", fmt.Sprintf("D%d", r), strings.ToUpper(s.PaymentMethod))
		_ = f.SetCellValue("Transaksi", fmt.Sprintf("E%d", r), s.SubtotalAmount)
		_ = f.SetCellValue("Transaksi", fmt.Sprintf("F%d", r), s.DiscountAmount)
		_ = f.SetCellValue("Transaksi", fmt.Sprintf("G%d", r), sanitizeExcelText(s.DiscountName))
		_ = f.SetCellValue("Transaksi", fmt.Sprintf("H%d", r), s.Total)
		_ = f.SetCellValue("Transaksi", fmt.Sprintf("I%d", r), s.Status)
		_ = f.SetCellValue("Transaksi", fmt.Sprintf("J%d", r), sanitizeExcelText(s.VoidReasonCode))
		_ = f.SetCellStyle("Transaksi", fmt.Sprintf("E%d", r), fmt.Sprintf("F%d", r), moneyStyle)
		_ = f.SetCellStyle("Transaksi", fmt.Sprintf("H%d", r), fmt.Sprintf("H%d", r), moneyStyle)
	}
	setAutoWidths(f, "Transaksi", []float64{22, 20, 22, 10, 16, 14, 22, 16, 12, 18})

	// 3. Sheet Item
	_, _ = f.NewSheet("Item")
	itemHeaders := []string{"Nomor Struk", "Waktu (WIB)", "Status", "Produk", "Kategori", "Harga", "Qty", "Subtotal"}
	writeHeader(f, "Item", itemHeaders, boldStyle)
	for i, it := range d.items {
		r := i + 2
		tStr := ""
		if it.CreatedAt.Valid {
			tStr = it.CreatedAt.Time.In(wibZone).Format("2006-01-02 15:04:05")
		}
		_ = f.SetCellValue("Item", fmt.Sprintf("A%d", r), sanitizeExcelText(it.ReceiptNo))
		_ = f.SetCellValue("Item", fmt.Sprintf("B%d", r), tStr)
		_ = f.SetCellValue("Item", fmt.Sprintf("C%d", r), it.Status)
		_ = f.SetCellValue("Item", fmt.Sprintf("D%d", r), sanitizeExcelText(it.ProductName))
		_ = f.SetCellValue("Item", fmt.Sprintf("E%d", r), sanitizeExcelText(it.CategoryName))
		_ = f.SetCellValue("Item", fmt.Sprintf("F%d", r), it.PriceSnapshot)
		_ = f.SetCellValue("Item", fmt.Sprintf("G%d", r), it.Qty)
		_ = f.SetCellValue("Item", fmt.Sprintf("H%d", r), it.Subtotal)
		_ = f.SetCellStyle("Item", fmt.Sprintf("F%d", r), fmt.Sprintf("F%d", r), moneyStyle)
		_ = f.SetCellStyle("Item", fmt.Sprintf("H%d", r), fmt.Sprintf("H%d", r), moneyStyle)
	}
	setAutoWidths(f, "Item", []float64{22, 20, 12, 26, 18, 15, 10, 16})

	// 4. Sheet Per Produk
	_, _ = f.NewSheet("Per Produk")
	writeHeader(f, "Per Produk", []string{"Produk", "Qty Terjual", "Omzet"}, boldStyle)
	for i, p := range d.products {
		r := i + 2
		_ = f.SetCellValue("Per Produk", fmt.Sprintf("A%d", r), sanitizeExcelText(p.ProductName))
		_ = f.SetCellValue("Per Produk", fmt.Sprintf("B%d", r), p.TotalQty)
		_ = f.SetCellValue("Per Produk", fmt.Sprintf("C%d", r), p.TotalRevenue)
		_ = f.SetCellStyle("Per Produk", fmt.Sprintf("C%d", r), fmt.Sprintf("C%d", r), moneyStyle)
	}
	setAutoWidths(f, "Per Produk", []float64{28, 14, 18})

	// 5. Sheet Per Kategori
	_, _ = f.NewSheet("Per Kategori")
	writeHeader(f, "Per Kategori", []string{"Kategori", "Qty Terjual", "Omzet"}, boldStyle)
	for i, c := range d.cats {
		r := i + 2
		_ = f.SetCellValue("Per Kategori", fmt.Sprintf("A%d", r), sanitizeExcelText(c.CategoryName))
		_ = f.SetCellValue("Per Kategori", fmt.Sprintf("B%d", r), c.TotalQty)
		_ = f.SetCellValue("Per Kategori", fmt.Sprintf("C%d", r), c.TotalRevenue)
		_ = f.SetCellStyle("Per Kategori", fmt.Sprintf("C%d", r), fmt.Sprintf("C%d", r), moneyStyle)
	}
	setAutoWidths(f, "Per Kategori", []float64{24, 14, 18})

	// 6. Sheet Per Kasir
	_, _ = f.NewSheet("Per Kasir")
	writeHeader(f, "Per Kasir", []string{"Kasir", "Jumlah Transaksi", "Total Diskon", "Omzet Bersih"}, boldStyle)
	for i, c := range d.cashiers {
		r := i + 2
		_ = f.SetCellValue("Per Kasir", fmt.Sprintf("A%d", r), sanitizeExcelText(c.CashierName))
		_ = f.SetCellValue("Per Kasir", fmt.Sprintf("B%d", r), c.TransactionCount)
		_ = f.SetCellValue("Per Kasir", fmt.Sprintf("C%d", r), c.TotalDiscount)
		_ = f.SetCellValue("Per Kasir", fmt.Sprintf("D%d", r), c.NetRevenue)
		_ = f.SetCellStyle("Per Kasir", fmt.Sprintf("C%d", r), fmt.Sprintf("D%d", r), moneyStyle)
	}
	setAutoWidths(f, "Per Kasir", []float64{26, 18, 16, 18})

	var buf bytes.Buffer
	if err := f.Write(&buf); err != nil {
		return nil, err
	}
	return buf.Bytes(), nil
}

func writeHeader(f *excelize.File, sheet string, headers []string, style int) {
	for i, h := range headers {
		col, _ := excelize.ColumnNumberToName(i + 1)
		cell := fmt.Sprintf("%s1", col)
		_ = f.SetCellValue(sheet, cell, h)
		_ = f.SetCellStyle(sheet, cell, cell, style)
	}
	_ = f.SetPanes(sheet, &excelize.Panes{
		Freeze:      true,
		YSplit:      1,
		TopLeftCell: "A2",
		ActivePane:  "bottomLeft",
	})
}

func setAutoWidths(f *excelize.File, sheet string, widths []float64) {
	for i, w := range widths {
		col, _ := excelize.ColumnNumberToName(i + 1)
		_ = f.SetColWidth(sheet, col, col, w)
	}
}

func strPtr(s string) *string { return &s }

func avgOrder(net, count int64) int64 {
	if count <= 0 {
		return 0
	}
	return net / count
}

var _ = time.UTC
