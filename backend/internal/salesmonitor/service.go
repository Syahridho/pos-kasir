package salesmonitor

import (
	"context"
	"errors"
	"time"

	"connectrpc.com/connect"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgtype"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
)

const (
	heartbeatInterval   = 20 * time.Second
	maxStreamsPerOwner   = 3
	defaultRecentLimit  = 50
	maxRecentLimit      = 100
)

var wibZone = time.FixedZone("WIB", 7*3600)

// Store adalah query yang dibutuhkan SalesMonitorService; *db.Queries memenuhinya.
type Store interface {
	GetTodaySalesTotals(ctx context.Context, arg db.GetTodaySalesTotalsParams) (db.GetTodaySalesTotalsRow, error)
	GetTodayTopProducts(ctx context.Context, arg db.GetTodayTopProductsParams) ([]db.GetTodayTopProductsRow, error)
	GetTodaySalesByCashier(ctx context.Context, arg db.GetTodaySalesByCashierParams) ([]db.GetTodaySalesByCashierRow, error)
	GetTodayHourlySales(ctx context.Context, arg db.GetTodayHourlySalesParams) ([]db.GetTodayHourlySalesRow, error)
	ListRecentSales(ctx context.Context, arg db.ListRecentSalesParams) ([]db.ListRecentSalesRow, error)
	ListSaleItemsBySaleIDs(ctx context.Context, arg db.ListSaleItemsBySaleIDsParams) ([]db.ListSaleItemsBySaleIDsRow, error)
	GetStoreOpenShiftsTotals(ctx context.Context, storeID int32) (db.GetStoreOpenShiftsTotalsRow, error)
}

type Service struct {
	q       Store
	broker  Broker
	tracker *StreamTracker
	now     func() time.Time
}

func NewService(q Store, broker Broker) *Service {
	return &Service{
		q:       q,
		broker:  broker,
		tracker: NewStreamTracker(maxStreamsPerOwner),
		now:     time.Now,
	}
}

func (s *Service) GetTodaySummary(
	ctx context.Context,
	_ *connect.Request[posv1.GetTodaySummaryRequest],
) (*connect.Response[posv1.GetTodaySummaryResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}

	nowWIB := s.now().In(wibZone)
	dateKey := nowWIB.Format("2006-01-02")
	if s.broker != nil {
		if cached, ok := s.broker.GetSummaryCache(ctx, storeID, dateKey); ok {
			s.attachOpenShiftTotals(ctx, storeID, cached)
			return connect.NewResponse(cached), nil
		}
	}

	dayStart := time.Date(nowWIB.Year(), nowWIB.Month(), nowWIB.Day(), 0, 0, 0, 0, wibZone)
	dayEnd := dayStart.Add(24 * time.Hour)
	pgStart := pgtype.Timestamptz{Time: dayStart, Valid: true}
	pgEnd := pgtype.Timestamptz{Time: dayEnd, Valid: true}

	totals, err := s.q.GetTodaySalesTotals(ctx, db.GetTodaySalesTotalsParams{
		StoreID:  storeID,
		DayStart: pgStart,
		DayEnd:   pgEnd,
	})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	topRows, err := s.q.GetTodayTopProducts(ctx, db.GetTodayTopProductsParams{
		StoreID:  storeID,
		DayStart: pgStart,
		DayEnd:   pgEnd,
	})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	cashierRows, err := s.q.GetTodaySalesByCashier(ctx, db.GetTodaySalesByCashierParams{
		StoreID:  storeID,
		DayStart: pgStart,
		DayEnd:   pgEnd,
	})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	hourlyRows, err := s.q.GetTodayHourlySales(ctx, db.GetTodayHourlySalesParams{
		StoreID:  storeID,
		DayStart: pgStart,
		DayEnd:   pgEnd,
	})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	var avg int64
	if totals.TransactionCount > 0 {
		avg = totals.TotalRevenue / totals.TransactionCount
	}

	topProducts := make([]*posv1.TopProductSummary, 0, len(topRows))
	for _, r := range topRows {
		topProducts = append(topProducts, &posv1.TopProductSummary{
			ProductId:    r.ProductID.String(),
			ProductName:  r.ProductName,
			TotalQty:     r.TotalQty,
			TotalRevenue: r.TotalRevenue,
		})
	}

	byCashier := make([]*posv1.CashierSalesSummary, 0, len(cashierRows))
	for _, r := range cashierRows {
		byCashier = append(byCashier, &posv1.CashierSalesSummary{
			CashierId:        r.CashierID.String(),
			CashierName:      r.CashierName,
			TransactionCount: r.TransactionCount,
			TotalRevenue:     r.TotalRevenue,
		})
	}

	hourly := make([]*posv1.HourlySalesPoint, 24)
	for h := 0; h < 24; h++ {
		hourly[h] = &posv1.HourlySalesPoint{Hour: int32(h)}
	}
	for _, r := range hourlyRows {
		if r.Hour >= 0 && r.Hour < 24 {
			hourly[r.Hour].TransactionCount = r.TransactionCount
			hourly[r.Hour].TotalRevenue = r.TotalRevenue
		}
	}

	res := &posv1.GetTodaySummaryResponse{
		TotalRevenue:      totals.TotalRevenue,
		TransactionCount:  totals.TransactionCount,
		AverageOrderValue: avg,
		TopProducts:       topProducts,
		ByCashier:         byCashier,
		Hourly:            hourly,
		TotalDiscount:     totals.TotalDiscount,
	}
	if s.broker != nil {
		s.broker.SetSummaryCache(ctx, storeID, dateKey, res)
	}
	s.attachOpenShiftTotals(ctx, storeID, res)
	return connect.NewResponse(res), nil
}

func (s *Service) attachOpenShiftTotals(ctx context.Context, storeID int32, res *posv1.GetTodaySummaryResponse) {
	sh, err := s.q.GetStoreOpenShiftsTotals(ctx, storeID)
	if err != nil {
		return
	}
	res.OpenShiftOpeningCash = sh.OpeningCashTotal
	res.OpenShiftCount = sh.OpenShiftCount
	res.EstimatedDrawerCash = sh.OpeningCashTotal + sh.CashSalesTotal + sh.CashInTotal - sh.CashOutTotal - sh.CashRefundTotal
}

func (s *Service) ListRecentSales(
	ctx context.Context,
	req *connect.Request[posv1.ListRecentSalesRequest],
) (*connect.Response[posv1.ListRecentSalesResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}

	nowWIB := s.now().In(wibZone)
	since := time.Date(nowWIB.Year(), nowWIB.Month(), nowWIB.Day(), 0, 0, 0, 0, wibZone).Add(-time.Nanosecond)
	if raw := req.Msg.SinceTime; raw != "" {
		parsed, err := time.Parse(time.RFC3339Nano, raw)
		if err != nil {
			parsed, err = time.Parse(time.RFC3339, raw)
		}
		if err != nil {
			return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("format since_time harus RFC3339"))
		}
		since = parsed
	}

	limit := req.Msg.Limit
	if limit <= 0 {
		limit = defaultRecentLimit
	}
	if limit > maxRecentLimit {
		limit = maxRecentLimit
	}

	rows, err := s.q.ListRecentSales(ctx, db.ListRecentSalesParams{
		StoreID:   storeID,
		SinceTime: pgtype.Timestamptz{Time: since, Valid: true},
		MaxRows:   limit,
	})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	if len(rows) == 0 {
		return connect.NewResponse(&posv1.ListRecentSalesResponse{}), nil
	}

	ids := make([]uuid.UUID, 0, len(rows))
	for _, r := range rows {
		ids = append(ids, r.ID)
	}
	itemRows, err := s.q.ListSaleItemsBySaleIDs(ctx, db.ListSaleItemsBySaleIDsParams{
		StoreID: storeID,
		SaleIds: ids,
	})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	itemsBySale := make(map[uuid.UUID][]*posv1.SaleEventItem, len(rows))
	for _, it := range itemRows {
		itemsBySale[it.SaleID] = append(itemsBySale[it.SaleID], &posv1.SaleEventItem{
			ProductId:   it.ProductID.String(),
			ProductName: it.NameSnapshot,
			Price:       it.PriceSnapshot,
			Qty:         it.Qty,
			Subtotal:    it.Subtotal,
		})
	}

	out := make([]*posv1.SaleEvent, 0, len(rows))
	for _, r := range rows {
		created := ""
		if r.CreatedAt.Valid {
			created = r.CreatedAt.Time.UTC().Format(time.RFC3339Nano)
		}
		pm := posv1.PaymentMethod_CASH
		if r.PaymentMethod == "qris" {
			pm = posv1.PaymentMethod_QRIS
		}
		out = append(out, &posv1.SaleEvent{
			Id:            r.ID.String(),
			ReceiptNo:     r.ReceiptNo,
			CreatedAt:     created,
			CashierId:     r.CashierID.String(),
			CashierName:   r.CashierName,
			Items:         itemsBySale[r.ID],
			Total:          r.Total,
			CashReceived:   r.CashReceived,
			Change:         r.ChangeAmount,
			PaymentMethod:  pm,
			Subtotal:       r.SubtotalAmount,
			DiscountAmount: r.DiscountAmount,
			DiscountName:   r.DiscountName,
			CouponCode:     r.CouponCode,
			HasProof:       r.HasProof,
			ProofId:        r.ProofID,
		})
	}

	return connect.NewResponse(&posv1.ListRecentSalesResponse{Sales: out}), nil
}

func (s *Service) StreamSales(
	ctx context.Context,
	_ *connect.Request[posv1.StreamSalesRequest],
	stream *connect.ServerStream[posv1.StreamSalesResponse],
) error {
	if err := auth.RequireOwner(ctx); err != nil {
		return err
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return err
	}
	caller, _ := auth.FromContext(ctx)

	release, ok := s.tracker.Acquire(caller.ID)
	if !ok {
		return connect.NewError(connect.CodeResourceExhausted, errors.New("batas maksimum stream aktif tercapai"))
	}
	defer release()

	if s.broker == nil {
		return connect.NewError(connect.CodeInternal, errors.New("broker stream belum tersedia"))
	}

	events, cleanup, err := s.broker.SubscribeSales(ctx, storeID)
	if err != nil {
		return connect.NewError(connect.CodeInternal, err)
	}
	defer cleanup()

	// Kirim heartbeat awal agar header HTTP & status koneksi langsung flush ke client.
	if err := stream.Send(&posv1.StreamSalesResponse{
		Event: &posv1.StreamSalesResponse_Heartbeat{
			Heartbeat: &posv1.Heartbeat{
				Timestamp: s.now().UTC().Format(time.RFC3339),
			},
		},
	}); err != nil {
		return nil
	}

	ticker := time.NewTicker(heartbeatInterval)
	defer ticker.Stop()

	for {
		select {
		case <-ctx.Done():
			return nil
		case <-ticker.C:
			if err := stream.Send(&posv1.StreamSalesResponse{
				Event: &posv1.StreamSalesResponse_Heartbeat{
					Heartbeat: &posv1.Heartbeat{
						Timestamp: s.now().UTC().Format(time.RFC3339),
					},
				},
			}); err != nil {
				return nil
			}
		case ev, ok := <-events:
			if !ok {
				return nil
			}
			if err := stream.Send(&posv1.StreamSalesResponse{
				Event: &posv1.StreamSalesResponse_Sale{Sale: ev},
			}); err != nil {
				return nil
			}
		}
	}
}
