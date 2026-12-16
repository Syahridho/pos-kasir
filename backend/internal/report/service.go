package report

import (
	"context"
	"encoding/base64"
	"errors"
	"fmt"
	"strings"
	"time"

	"connectrpc.com/connect"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
)

const (
	maxRangeDays    = 366
	defaultPageSize = 25
	maxPageSize     = 100
	maxExportRows   = 50000
	topProductLimit = 20
)

var wibZone = time.FixedZone("WIB", 7*3600)

type Store interface {
	ListSalesCursor(ctx context.Context, arg db.ListSalesCursorParams) ([]db.ListSalesCursorRow, error)
	GetReceiptSale(ctx context.Context, arg db.GetReceiptSaleParams) (db.GetReceiptSaleRow, error)
	ListSaleItemsBySaleIDs(ctx context.Context, arg db.ListSaleItemsBySaleIDsParams) ([]db.ListSaleItemsBySaleIDsRow, error)
	GetStoreReceiptSettings(ctx context.Context, storeID int32) (db.GetStoreReceiptSettingsRow, error)
	GetReportSummary(ctx context.Context, arg db.GetReportSummaryParams) (db.GetReportSummaryRow, error)
	GetReportTrendByDay(ctx context.Context, arg db.GetReportTrendByDayParams) ([]db.GetReportTrendByDayRow, error)
	GetReportTrendByHour(ctx context.Context, arg db.GetReportTrendByHourParams) ([]db.GetReportTrendByHourRow, error)
	GetReportByPaymentMethod(ctx context.Context, arg db.GetReportByPaymentMethodParams) ([]db.GetReportByPaymentMethodRow, error)
	GetReportByCashier(ctx context.Context, arg db.GetReportByCashierParams) ([]db.GetReportByCashierRow, error)
	GetReportTopProducts(ctx context.Context, arg db.GetReportTopProductsParams) ([]db.GetReportTopProductsRow, error)
	GetReportByCategory(ctx context.Context, arg db.GetReportByCategoryParams) ([]db.GetReportByCategoryRow, error)
	ExportSalesRows(ctx context.Context, arg db.ExportSalesRowsParams) ([]db.ExportSalesRowsRow, error)
	ExportSaleItemRows(ctx context.Context, arg db.ExportSaleItemRowsParams) ([]db.ExportSaleItemRowsRow, error)
}

type Service struct {
	q   Store
	now func() time.Time
}

func NewService(q Store) *Service {
	return &Service{q: q, now: time.Now}
}

// parseWIBDateRange mengonversi tanggal YYYY-MM-DD (zona Asia/Jakarta) menjadi rentang [from, to) UTC.
func parseWIBDateRange(fromRaw, toRaw string, now time.Time) (time.Time, time.Time, string, string, error) {
	nowWIB := now.In(wibZone)
	todayStr := nowWIB.Format("2006-01-02")

	fStr := strings.TrimSpace(fromRaw)
	tStr := strings.TrimSpace(toRaw)
	if fStr == "" {
		fStr = todayStr
	}
	if tStr == "" {
		tStr = fStr
	}

	fromDay, err := parseDayWIB(fStr)
	if err != nil {
		return time.Time{}, time.Time{}, "", "", connect.NewError(connect.CodeInvalidArgument, errors.New("format tanggal mulai tidak valid (gunakan YYYY-MM-DD)"))
	}
	toDay, err := parseDayWIB(tStr)
	if err != nil {
		return time.Time{}, time.Time{}, "", "", connect.NewError(connect.CodeInvalidArgument, errors.New("format tanggal selesai tidak valid (gunakan YYYY-MM-DD)"))
	}
	if toDay.Before(fromDay) {
		return time.Time{}, time.Time{}, "", "", connect.NewError(connect.CodeInvalidArgument, errors.New("tanggal selesai tidak boleh sebelum tanggal mulai"))
	}

	fromUTC := fromDay.UTC()
	toUTC := toDay.Add(24 * time.Hour).UTC()
	if toUTC.Sub(fromUTC) > maxRangeDays*24*time.Hour {
		return time.Time{}, time.Time{}, "", "", connect.NewError(connect.CodeInvalidArgument, errors.New("rentang tanggal maksimal 366 hari"))
	}
	return fromUTC, toUTC, fromDay.Format("2006-01-02"), toDay.Format("2006-01-02"), nil
}

func parseDayWIB(raw string) (time.Time, error) {
	if len(raw) == 10 {
		return time.ParseInLocation("2006-01-02", raw, wibZone)
	}
	t, err := time.Parse(time.RFC3339, raw)
	if err != nil {
		return time.Time{}, err
	}
	w := t.In(wibZone)
	return time.Date(w.Year(), w.Month(), w.Day(), 0, 0, 0, 0, wibZone), nil
}

func encodeCursor(t time.Time, id uuid.UUID) string {
	raw := fmt.Sprintf("%s|%s", t.UTC().Format(time.RFC3339Nano), id.String())
	return base64.RawURLEncoding.EncodeToString([]byte(raw))
}

func decodeCursor(cur string) (pgtype.Timestamptz, pgtype.UUID, error) {
	if strings.TrimSpace(cur) == "" {
		return pgtype.Timestamptz{}, pgtype.UUID{}, nil
	}
	raw, err := base64.RawURLEncoding.DecodeString(strings.TrimSpace(cur))
	if err != nil {
		return pgtype.Timestamptz{}, pgtype.UUID{}, errors.New("cursor tidak valid")
	}
	parts := strings.SplitN(string(raw), "|", 2)
	if len(parts) != 2 {
		return pgtype.Timestamptz{}, pgtype.UUID{}, errors.New("cursor tidak valid")
	}
	t, err := time.Parse(time.RFC3339Nano, parts[0])
	if err != nil {
		return pgtype.Timestamptz{}, pgtype.UUID{}, errors.New("cursor tidak valid")
	}
	id, err := uuid.Parse(parts[1])
	if err != nil {
		return pgtype.Timestamptz{}, pgtype.UUID{}, errors.New("cursor tidak valid")
	}
	return pgtype.Timestamptz{Time: t.UTC(), Valid: true}, pgtype.UUID{Bytes: id, Valid: true}, nil
}

func (s *Service) ListSales(
	ctx context.Context,
	req *connect.Request[posv1.ListSalesRequest],
) (*connect.Response[posv1.ListSalesResponse], error) {
	caller, ok := auth.FromContext(ctx)
	if !ok {
		return nil, connect.NewError(connect.CodeUnauthenticated, errors.New("sesi tidak valid, silakan login kembali"))
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}

	m := req.Msg
	now := s.now()
	fromUTC, toUTC, _, _, err := parseWIBDateRange(m.From, m.To, now)
	if err != nil {
		return nil, err
	}

	var cashierParam pgtype.UUID
	if caller.Role != "owner" {
		// Karyawan otomatis dipaksa ke transaksinya sendiri dan maksimal 7 hari terakhir.
		cashierParam = pgtype.UUID{Bytes: caller.ID, Valid: true}
		nowWIB := now.In(wibZone)
		minDay := time.Date(nowWIB.Year(), nowWIB.Month(), nowWIB.Day(), 0, 0, 0, 0, wibZone).AddDate(0, 0, -6).UTC()
		if fromUTC.Before(minDay) {
			fromUTC = minDay
		}
		maxDay := time.Date(nowWIB.Year(), nowWIB.Month(), nowWIB.Day(), 0, 0, 0, 0, wibZone).Add(24 * time.Hour).UTC()
		if toUTC.After(maxDay) {
			toUTC = maxDay
		}
		if toUTC.Before(fromUTC) {
			toUTC = maxDay
		}
	} else if cid := strings.TrimSpace(m.CashierId); cid != "" {
		parsed, pErr := uuid.Parse(cid)
		if pErr != nil {
			return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("cashier_id bukan UUID valid"))
		}
		cashierParam = pgtype.UUID{Bytes: parsed, Valid: true}
	}

	var pmParam pgtype.Text
	if pm := strings.ToLower(strings.TrimSpace(m.PaymentMethod)); pm != "" {
		if pm != "cash" && pm != "qris" {
			return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("payment_method tidak valid"))
		}
		pmParam = pgtype.Text{String: pm, Valid: true}
	}

	var statusParam pgtype.Text
	if st := strings.ToLower(strings.TrimSpace(m.Status)); st != "" {
		if st != "paid" && st != "voided" {
			return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("status tidak valid"))
		}
		statusParam = pgtype.Text{String: st, Valid: true}
	}

	var searchParam pgtype.Text
	if sr := strings.TrimSpace(m.Search); sr != "" {
		searchParam = pgtype.Text{String: sr, Valid: true}
	}

	var needsReviewParam pgtype.Bool
	if m.OnlyNeedsReview {
		needsReviewParam = pgtype.Bool{Bool: true, Valid: true}
	}

	curTime, curID, err := decodeCursor(m.Cursor)
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, err)
	}

	limit := int(m.PageSize)
	if limit <= 0 {
		limit = defaultPageSize
	}
	if limit > maxPageSize {
		limit = maxPageSize
	}

	rows, err := s.q.ListSalesCursor(ctx, db.ListSalesCursorParams{
		StoreID:       storeID,
		FromTs:        pgtype.Timestamptz{Time: fromUTC, Valid: true},
		ToTs:          pgtype.Timestamptz{Time: toUTC, Valid: true},
		CashierID:     cashierParam,
		PaymentMethod: pmParam,
		Status:        statusParam,
		NeedsReview:   needsReviewParam,
		Search:        searchParam,
		CursorTime:    curTime,
		CursorID:      curID,
		MaxRows:       int32(limit + 1),
	})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	hasMore := len(rows) > limit
	if hasMore {
		rows = rows[:limit]
	}

	out := make([]*posv1.SaleSummaryRow, 0, len(rows))
	var nextCursor string
	for _, r := range rows {
		created := ""
		if r.CreatedAt.Valid {
			created = r.CreatedAt.Time.UTC().Format(time.RFC3339)
		}
		out = append(out, &posv1.SaleSummaryRow{
			Id:             r.ID.String(),
			ReceiptNo:      r.ReceiptNo,
			CreatedAt:      created,
			CashierId:      r.CashierID.String(),
			CashierName:    r.CashierName,
			PaymentMethod:  toProtoPaymentMethod(r.PaymentMethod),
			Subtotal:       r.SubtotalAmount,
			DiscountAmount: r.DiscountAmount,
			DiscountName:   r.DiscountName,
			Total:           r.Total,
			Status:          r.Status,
			VoidReasonCode:  r.VoidReasonCode,
			Source:          r.Source,
			NeedsReview:     r.NeedsReview,
			ReviewReason:    r.ReviewReason,
			ClientReceiptNo: r.ClientReceiptNo,
			HasProof:        r.HasProof,
			ProofId:         r.ProofID,
		})
	}
	if hasMore && len(rows) > 0 {
		last := rows[len(rows)-1]
		nextCursor = encodeCursor(last.CreatedAt.Time, last.ID)
	}

	return connect.NewResponse(&posv1.ListSalesResponse{
		Sales:      out,
		NextCursor: nextCursor,
		HasMore:    hasMore,
	}), nil
}

func (s *Service) GetSalesDetail(
	ctx context.Context,
	req *connect.Request[posv1.GetSalesDetailRequest],
) (*connect.Response[posv1.GetSalesDetailResponse], error) {
	caller, ok := auth.FromContext(ctx)
	if !ok {
		return nil, connect.NewError(connect.CodeUnauthenticated, errors.New("sesi tidak valid, silakan login kembali"))
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	saleID, err := uuid.Parse(strings.TrimSpace(req.Msg.SaleId))
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("sale_id bukan UUID valid"))
	}

	row, err := s.q.GetReceiptSale(ctx, db.GetReceiptSaleParams{
		ID:      saleID,
		StoreID: storeID,
	})
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, connect.NewError(connect.CodeNotFound, errors.New("transaksi tidak ditemukan"))
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	if caller.Role != "owner" && (!row.CashierID.Valid || uuid.UUID(row.CashierID.Bytes) != caller.ID) {
		return nil, connect.NewError(connect.CodePermissionDenied, errors.New("Anda tidak memiliki akses ke transaksi ini"))
	}

	itemRows, err := s.q.ListSaleItemsBySaleIDs(ctx, db.ListSaleItemsBySaleIDsParams{
		StoreID: storeID,
		SaleIds: []uuid.UUID{saleID},
	})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	settings, err := s.q.GetStoreReceiptSettings(ctx, storeID)
	if errors.Is(err, pgx.ErrNoRows) {
		settings = db.GetStoreReceiptSettingsRow{
			StoreName:  "Toko POS",
			FooterText: "Terima kasih atas kunjungan Anda",
		}
	} else if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	items := make([]*posv1.ReceiptItem, 0, len(itemRows))
	for _, it := range itemRows {
		items = append(items, &posv1.ReceiptItem{
			Name:     it.NameSnapshot,
			Price:    it.PriceSnapshot,
			Qty:      it.Qty,
			Subtotal: it.Subtotal,
		})
	}
	created := ""
	if row.CreatedAt.Valid {
		created = row.CreatedAt.Time.UTC().Format(time.RFC3339)
	}
	voidedAt := ""
	if row.VoidedAt.Valid {
		voidedAt = row.VoidedAt.Time.UTC().Format(time.RFC3339)
	}

	return connect.NewResponse(&posv1.GetSalesDetailResponse{
		Receipt: &posv1.Receipt{
			TransactionId:  row.ID.String(),
			ReceiptNo:      row.ReceiptNo,
			CreatedAt:      created,
			CashierName:    row.CashierName,
			PaymentMethod:  toProtoPaymentMethod(row.PaymentMethod),
			Items:          items,
			Total:          row.Total,
			CashReceived:   row.CashReceived,
			Change:         row.ChangeAmount,
			Subtotal:       row.SubtotalAmount,
			HasProof:       row.HasProof,
			ProofId:        row.ProofID,
			DiscountAmount: row.DiscountAmount,
			DiscountName:   row.DiscountName,
			CouponCode:     row.CouponCode,
			Status:         row.Status,
			VoidedAt:       voidedAt,
			VoidedByName:   row.VoidedByName,
			VoidReasonCode: row.VoidReasonCode,
			VoidNote:       row.VoidNote,
			RefundAmount:    row.RefundAmount,
			RefundMethod:    row.RefundMethod,
			Source:          row.Source,
			NeedsReview:     row.NeedsReview,
			ReviewReason:    row.ReviewReason,
			ClientReceiptNo: row.ClientReceiptNo,
			Store: &posv1.StoreReceiptSettings{
				StoreName:  settings.StoreName,
				Address:    settings.Address,
				Phone:      settings.Phone,
				FooterText: settings.FooterText,
			},
		},
	}), nil
}

func (s *Service) GetSalesReport(
	ctx context.Context,
	req *connect.Request[posv1.GetSalesReportRequest],
) (*connect.Response[posv1.GetSalesReportResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	fromUTC, toUTC, _, _, err := parseWIBDateRange(req.Msg.From, req.Msg.To, s.now())
	if err != nil {
		return nil, err
	}
	pgFrom := pgtype.Timestamptz{Time: fromUTC, Valid: true}
	pgTo := pgtype.Timestamptz{Time: toUTC, Valid: true}

	sumRow, err := s.q.GetReportSummary(ctx, db.GetReportSummaryParams{StoreID: storeID, FromTs: pgFrom, ToTs: pgTo})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	var trend []*posv1.ReportTrendPoint
	if req.Msg.GroupBy == posv1.ReportGroupBy_HOUR {
		hRows, hErr := s.q.GetReportTrendByHour(ctx, db.GetReportTrendByHourParams{StoreID: storeID, FromTs: pgFrom, ToTs: pgTo})
		if hErr != nil {
			return nil, connect.NewError(connect.CodeInternal, hErr)
		}
		for _, r := range hRows {
			trend = append(trend, &posv1.ReportTrendPoint{
				Label:            fmt.Sprintf("%02d:00", r.Hour),
				TransactionCount: r.TransactionCount,
				NetRevenue:       r.NetRevenue,
				TotalDiscount:    r.TotalDiscount,
			})
		}
	} else {
		dRows, dErr := s.q.GetReportTrendByDay(ctx, db.GetReportTrendByDayParams{StoreID: storeID, FromTs: pgFrom, ToTs: pgTo})
		if dErr != nil {
			return nil, connect.NewError(connect.CodeInternal, dErr)
		}
		for _, r := range dRows {
			trend = append(trend, &posv1.ReportTrendPoint{
				Label:            r.Bucket,
				TransactionCount: r.TransactionCount,
				NetRevenue:       r.NetRevenue,
				TotalDiscount:    r.TotalDiscount,
			})
		}
	}

	pmRows, err := s.q.GetReportByPaymentMethod(ctx, db.GetReportByPaymentMethodParams{StoreID: storeID, FromTs: pgFrom, ToTs: pgTo})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	byPM := make([]*posv1.PaymentMethodSummary, 0, len(pmRows))
	for _, r := range pmRows {
		byPM = append(byPM, &posv1.PaymentMethodSummary{
			PaymentMethod:    toProtoPaymentMethod(r.PaymentMethod),
			TransactionCount: r.TransactionCount,
			NetRevenue:       r.NetRevenue,
		})
	}

	cashierRows, err := s.q.GetReportByCashier(ctx, db.GetReportByCashierParams{StoreID: storeID, FromTs: pgFrom, ToTs: pgTo})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	byCashier := make([]*posv1.ReportCashierSummary, 0, len(cashierRows))
	for _, r := range cashierRows {
		byCashier = append(byCashier, &posv1.ReportCashierSummary{
			CashierId:        r.CashierID.String(),
			CashierName:      r.CashierName,
			TransactionCount: r.TransactionCount,
			NetRevenue:       r.NetRevenue,
			TotalDiscount:    r.TotalDiscount,
		})
	}

	prodRows, err := s.q.GetReportTopProducts(ctx, db.GetReportTopProductsParams{StoreID: storeID, FromTs: pgFrom, ToTs: pgTo, MaxRows: topProductLimit})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	topProds := make([]*posv1.ReportProductSummary, 0, len(prodRows))
	for _, r := range prodRows {
		topProds = append(topProds, &posv1.ReportProductSummary{
			ProductId:    r.ProductID.String(),
			ProductName:  r.ProductName,
			TotalQty:     r.TotalQty,
			TotalRevenue: r.TotalRevenue,
		})
	}

	catRows, err := s.q.GetReportByCategory(ctx, db.GetReportByCategoryParams{StoreID: storeID, FromTs: pgFrom, ToTs: pgTo})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	byCat := make([]*posv1.ReportCategorySummary, 0, len(catRows))
	for _, r := range catRows {
		byCat = append(byCat, &posv1.ReportCategorySummary{
			CategoryName: r.CategoryName,
			TotalQty:     r.TotalQty,
			TotalRevenue: r.TotalRevenue,
		})
	}

	return connect.NewResponse(&posv1.GetSalesReportResponse{
		Summary: &posv1.ReportSummary{
			GrossSubtotal:     sumRow.GrossSubtotal,
			TotalDiscount:     sumRow.TotalDiscount,
			NetRevenue:        sumRow.NetRevenue,
			PaidCount:         sumRow.PaidCount,
			AverageOrderValue: avgOrder(sumRow.NetRevenue, sumRow.PaidCount),
			VoidedCount:       sumRow.VoidedCount,
			VoidedAmount:      sumRow.VoidedAmount,
		},
		Trend:           trend,
		ByPaymentMethod: byPM,
		ByCashier:       byCashier,
		TopProducts:     topProds,
		ByCategory:      byCat,
	}), nil
}

func (s *Service) ExportSalesReport(
	ctx context.Context,
	req *connect.Request[posv1.ExportSalesReportRequest],
) (*connect.Response[posv1.ExportSalesReportResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	format := strings.ToLower(strings.TrimSpace(req.Msg.Format))
	if format != "" && format != "xlsx" {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("format ekspor hanya mendukung xlsx"))
	}

	fromUTC, toUTC, fromLabel, toLabel, err := parseWIBDateRange(req.Msg.From, req.Msg.To, s.now())
	if err != nil {
		return nil, err
	}
	pgFrom := pgtype.Timestamptz{Time: fromUTC, Valid: true}
	pgTo := pgtype.Timestamptz{Time: toUTC, Valid: true}

	sales, err := s.q.ExportSalesRows(ctx, db.ExportSalesRowsParams{StoreID: storeID, FromTs: pgFrom, ToTs: pgTo, MaxRows: maxExportRows + 1})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	if len(sales) > maxExportRows {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("Persempit rentang tanggal"))
	}

	items, err := s.q.ExportSaleItemRows(ctx, db.ExportSaleItemRowsParams{StoreID: storeID, FromTs: pgFrom, ToTs: pgTo, MaxRows: maxExportRows + 1})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	if len(items) > maxExportRows {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("Persempit rentang tanggal"))
	}

	summary, err := s.q.GetReportSummary(ctx, db.GetReportSummaryParams{StoreID: storeID, FromTs: pgFrom, ToTs: pgTo})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	prods, err := s.q.GetReportTopProducts(ctx, db.GetReportTopProductsParams{StoreID: storeID, FromTs: pgFrom, ToTs: pgTo, MaxRows: 100})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	cats, err := s.q.GetReportByCategory(ctx, db.GetReportByCategoryParams{StoreID: storeID, FromTs: pgFrom, ToTs: pgTo})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	cashiers, err := s.q.GetReportByCashier(ctx, db.GetReportByCashierParams{StoreID: storeID, FromTs: pgFrom, ToTs: pgTo})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	raw, err := buildExcelReport(exportData{
		fromLabel: fromLabel,
		toLabel:   toLabel,
		summary:   summary,
		sales:     sales,
		items:     items,
		products:  prods,
		cats:      cats,
		cashiers:  cashiers,
	})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	return connect.NewResponse(&posv1.ExportSalesReportResponse{
		Data:        raw,
		Filename:    fmt.Sprintf("laporan-penjualan_%s_sd_%s.xlsx", fromLabel, toLabel),
		ContentType: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
	}), nil
}

func toProtoPaymentMethod(method string) posv1.PaymentMethod {
	if method == "qris" {
		return posv1.PaymentMethod_QRIS
	}
	return posv1.PaymentMethod_CASH
}
