package shift

import (
	"context"
	"errors"
	"strings"
	"time"

	"connectrpc.com/connect"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgconn"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/jackc/pgx/v5/pgxpool"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
)

var wibZone = time.FixedZone("WIB", 7*3600)

// Store mendefinisikan query yang dibutuhkan ShiftService; *db.Queries memenuhinya.
type Store interface {
	GetOpenShiftByCashier(ctx context.Context, arg db.GetOpenShiftByCashierParams) (db.GetOpenShiftByCashierRow, error)
	GetShiftByID(ctx context.Context, arg db.GetShiftByIDParams) (db.GetShiftByIDRow, error)
	GetShiftByIDForUpdate(ctx context.Context, arg db.GetShiftByIDForUpdateParams) (db.GetShiftByIDForUpdateRow, error)
	InsertShift(ctx context.Context, arg db.InsertShiftParams) (db.Shift, error)
	CloseShift(ctx context.Context, arg db.CloseShiftParams) (db.Shift, error)
	InsertCashMovement(ctx context.Context, arg db.InsertCashMovementParams) (db.CashMovement, error)
	ListCashMovementsByShift(ctx context.Context, arg db.ListCashMovementsByShiftParams) ([]db.ListCashMovementsByShiftRow, error)
	GetShiftFinancialTotals(ctx context.Context, arg db.GetShiftFinancialTotalsParams) (db.GetShiftFinancialTotalsRow, error)
	ListShifts(ctx context.Context, arg db.ListShiftsParams) ([]db.ListShiftsRow, error)
	ListShiftSales(ctx context.Context, arg db.ListShiftSalesParams) ([]db.ListShiftSalesRow, error)
}

type Service struct {
	pool *pgxpool.Pool
	q    Store
}

func NewService(pool *pgxpool.Pool, q Store) *Service {
	return &Service{pool: pool, q: q}
}

func (s *Service) runTx(ctx context.Context, fn func(Store) error) error {
	if s.pool == nil {
		return fn(s.q)
	}
	tx, err := s.pool.Begin(ctx)
	if err != nil {
		return connect.NewError(connect.CodeInternal, err)
	}
	defer tx.Rollback(ctx)

	if err := fn(db.New(tx)); err != nil {
		return err
	}
	if err := tx.Commit(ctx); err != nil {
		return connect.NewError(connect.CodeInternal, err)
	}
	return nil
}

// ComputeExpectedCash menghitung uang yang seharusnya ada di laci kasir.
// Rumus: modal_awal + penjualan_tunai_bersih + kas_masuk - kas_keluar - refund_tunai.
func ComputeExpectedCash(openingCash, cashSalesTotal, cashInTotal, cashOutTotal, cashRefundTotal int64) int64 {
	return openingCash + cashSalesTotal + cashInTotal - cashOutTotal - cashRefundTotal
}

// ComputeDifference menghitung selisih fisik terhadap ekspektasi (positif = lebih, negatif = kurang).
func ComputeDifference(closingCash, expectedCash int64) int64 {
	return closingCash - expectedCash
}

func (s *Service) OpenShift(
	ctx context.Context,
	req *connect.Request[posv1.OpenShiftRequest],
) (*connect.Response[posv1.OpenShiftResponse], error) {
	caller, ok := auth.FromContext(ctx)
	if !ok {
		return nil, connect.NewError(connect.CodeUnauthenticated, errors.New("sesi tidak valid, silakan login kembali"))
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	if req.Msg.OpeningCash < 0 {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("modal awal tidak boleh negatif"))
	}

	if _, err := s.q.GetOpenShiftByCashier(ctx, db.GetOpenShiftByCashierParams{
		StoreID:   storeID,
		CashierID: caller.ID,
	}); err == nil {
		return nil, connect.NewError(connect.CodeAlreadyExists, errors.New("anda masih memiliki shift kasir yang sedang buka"))
	} else if !errors.Is(err, pgx.ErrNoRows) {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	created, err := s.q.InsertShift(ctx, db.InsertShiftParams{
		StoreID:     storeID,
		CashierID:   caller.ID,
		OpeningCash: req.Msg.OpeningCash,
		NoteOpen:    strings.TrimSpace(req.Msg.Note),
	})
	if err != nil {
		var pgErr *pgconn.PgError
		if errors.As(err, &pgErr) && pgErr.Code == "23505" {
			return nil, connect.NewError(connect.CodeAlreadyExists, errors.New("anda masih memiliki shift kasir yang sedang buka"))
		}
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	cashierName := displayName(caller.Name, caller.Email)
	summary := &posv1.ShiftSummary{
		OpeningCash:  created.OpeningCash,
		ExpectedCash: created.OpeningCash,
	}

	return connect.NewResponse(&posv1.OpenShiftResponse{
		Shift:   shiftRowToProto(created, cashierName),
		Summary: summary,
	}), nil
}

func (s *Service) GetCurrentShift(
	ctx context.Context,
	_ *connect.Request[posv1.GetCurrentShiftRequest],
) (*connect.Response[posv1.GetCurrentShiftResponse], error) {
	caller, ok := auth.FromContext(ctx)
	if !ok {
		return nil, connect.NewError(connect.CodeUnauthenticated, errors.New("sesi tidak valid, silakan login kembali"))
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}

	row, err := s.q.GetOpenShiftByCashier(ctx, db.GetOpenShiftByCashierParams{
		StoreID:   storeID,
		CashierID: caller.ID,
	})
	if errors.Is(err, pgx.ErrNoRows) {
		return connect.NewResponse(&posv1.GetCurrentShiftResponse{HasOpenShift: false}), nil
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	totals, err := s.q.GetShiftFinancialTotals(ctx, db.GetShiftFinancialTotalsParams{
		ShiftID: pgtype.UUID{Bytes: row.ID, Valid: true},
		StoreID: storeID,
	})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	summary := buildShiftSummary(row.OpeningCash, totals)
	return connect.NewResponse(&posv1.GetCurrentShiftResponse{
		HasOpenShift: true,
		Shift:        openRowToProto(row),
		Summary:      summary,
	}), nil
}

func (s *Service) CloseShift(
	ctx context.Context,
	req *connect.Request[posv1.CloseShiftRequest],
) (*connect.Response[posv1.CloseShiftResponse], error) {
	caller, ok := auth.FromContext(ctx)
	if !ok {
		return nil, connect.NewError(connect.CodeUnauthenticated, errors.New("sesi tidak valid, silakan login kembali"))
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	if req.Msg.ClosingCash < 0 {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("uang fisik tidak boleh negatif"))
	}

	var closed db.Shift
	var cashierName string
	var summary *posv1.ShiftSummary

	err = s.runTx(ctx, func(qtx Store) error {
		var shiftID uuid.UUID
		if raw := strings.TrimSpace(req.Msg.ShiftId); raw != "" {
			parsed, pErr := uuid.Parse(raw)
			if pErr != nil {
				return connect.NewError(connect.CodeInvalidArgument, errors.New("shift_id tidak valid"))
			}
			shiftID = parsed
		} else {
			openRow, oErr := qtx.GetOpenShiftByCashier(ctx, db.GetOpenShiftByCashierParams{
				StoreID:   storeID,
				CashierID: caller.ID,
			})
			if errors.Is(oErr, pgx.ErrNoRows) {
				return connect.NewError(connect.CodeFailedPrecondition, errors.New("tidak ada shift kasir yang sedang buka"))
			}
			if oErr != nil {
				return connect.NewError(connect.CodeInternal, oErr)
			}
			shiftID = openRow.ID
		}

		locked, lErr := qtx.GetShiftByIDForUpdate(ctx, db.GetShiftByIDForUpdateParams{
			ID:      shiftID,
			StoreID: storeID,
		})
		if errors.Is(lErr, pgx.ErrNoRows) {
			return connect.NewError(connect.CodeNotFound, errors.New("shift tidak ditemukan"))
		}
		if lErr != nil {
			return connect.NewError(connect.CodeInternal, lErr)
		}
		if locked.CashierID != caller.ID && caller.Role != "owner" {
			return connect.NewError(connect.CodePermissionDenied, errors.New("anda tidak berhak menutup shift kasir lain"))
		}
		if locked.Status != "open" {
			return connect.NewError(connect.CodeFailedPrecondition, errors.New("shift sudah ditutup"))
		}

		totals, tErr := qtx.GetShiftFinancialTotals(ctx, db.GetShiftFinancialTotalsParams{
			ShiftID: pgtype.UUID{Bytes: locked.ID, Valid: true},
			StoreID: storeID,
		})
		if tErr != nil {
			return connect.NewError(connect.CodeInternal, tErr)
		}

		summary = buildShiftSummary(locked.OpeningCash, totals)
		diff := ComputeDifference(req.Msg.ClosingCash, summary.ExpectedCash)

		res, cErr := qtx.CloseShift(ctx, db.CloseShiftParams{
			ID:           locked.ID,
			ClosingCash:  pgtype.Int8{Int64: req.Msg.ClosingCash, Valid: true},
			ExpectedCash: pgtype.Int8{Int64: summary.ExpectedCash, Valid: true},
			Difference:   pgtype.Int8{Int64: diff, Valid: true},
			NoteClose:    strings.TrimSpace(req.Msg.Note),
			StoreID:      storeID,
		})
		if errors.Is(cErr, pgx.ErrNoRows) {
			return connect.NewError(connect.CodeFailedPrecondition, errors.New("shift sudah ditutup"))
		}
		if cErr != nil {
			return connect.NewError(connect.CodeInternal, cErr)
		}
		closed = res
		cashierName = locked.CashierName
		return nil
	})
	if err != nil {
		return nil, err
	}

	return connect.NewResponse(&posv1.CloseShiftResponse{
		Shift:   shiftRowToProto(closed, cashierName),
		Summary: summary,
	}), nil
}

func (s *Service) CreateCashMovement(
	ctx context.Context,
	req *connect.Request[posv1.CreateCashMovementRequest],
) (*connect.Response[posv1.CreateCashMovementResponse], error) {
	caller, ok := auth.FromContext(ctx)
	if !ok {
		return nil, connect.NewError(connect.CodeUnauthenticated, errors.New("sesi tidak valid, silakan login kembali"))
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}

	m := req.Msg
	movType := strings.TrimSpace(m.Type)
	if movType != "in" && movType != "out" {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("tipe kas harus 'in' atau 'out'"))
	}
	if m.Amount <= 0 {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("nominal harus lebih dari 0"))
	}
	reason := strings.TrimSpace(m.Reason)
	if reason == "" {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("alasan wajib diisi"))
	}

	var movement db.CashMovement
	var summary *posv1.ShiftSummary

	err = s.runTx(ctx, func(qtx Store) error {
		var shiftID uuid.UUID
		if raw := strings.TrimSpace(m.ShiftId); raw != "" {
			parsed, pErr := uuid.Parse(raw)
			if pErr != nil {
				return connect.NewError(connect.CodeInvalidArgument, errors.New("shift_id tidak valid"))
			}
			shiftID = parsed
		} else {
			openRow, oErr := qtx.GetOpenShiftByCashier(ctx, db.GetOpenShiftByCashierParams{
				StoreID:   storeID,
				CashierID: caller.ID,
			})
			if errors.Is(oErr, pgx.ErrNoRows) {
				return connect.NewError(connect.CodeFailedPrecondition, errors.New("tidak ada shift kasir yang sedang buka"))
			}
			if oErr != nil {
				return connect.NewError(connect.CodeInternal, oErr)
			}
			shiftID = openRow.ID
		}

		locked, lErr := qtx.GetShiftByIDForUpdate(ctx, db.GetShiftByIDForUpdateParams{
			ID:      shiftID,
			StoreID: storeID,
		})
		if errors.Is(lErr, pgx.ErrNoRows) {
			return connect.NewError(connect.CodeNotFound, errors.New("shift tidak ditemukan"))
		}
		if lErr != nil {
			return connect.NewError(connect.CodeInternal, lErr)
		}
		if locked.CashierID != caller.ID && caller.Role != "owner" {
			return connect.NewError(connect.CodePermissionDenied, errors.New("anda tidak berhak mengubah kas shift ini"))
		}
		if locked.Status != "open" {
			return connect.NewError(connect.CodeFailedPrecondition, errors.New("shift sudah ditutup dan tidak boleh diubah"))
		}

		inserted, iErr := qtx.InsertCashMovement(ctx, db.InsertCashMovementParams{
			StoreID:   storeID,
			ShiftID:   locked.ID,
			Type:      movType,
			Amount:    m.Amount,
			Reason:    reason,
			CreatedBy: caller.ID,
		})
		if iErr != nil {
			return connect.NewError(connect.CodeInternal, iErr)
		}
		movement = inserted

		totals, tErr := qtx.GetShiftFinancialTotals(ctx, db.GetShiftFinancialTotalsParams{
			ShiftID: pgtype.UUID{Bytes: locked.ID, Valid: true},
			StoreID: storeID,
		})
		if tErr != nil {
			return connect.NewError(connect.CodeInternal, tErr)
		}
		summary = buildShiftSummary(locked.OpeningCash, totals)
		return nil
	})
	if err != nil {
		return nil, err
	}

	return connect.NewResponse(&posv1.CreateCashMovementResponse{
		Movement: &posv1.CashMovement{
			Id:            movement.ID.String(),
			ShiftId:       movement.ShiftID.String(),
			Type:          movement.Type,
			Amount:        movement.Amount,
			Reason:        movement.Reason,
			CreatedBy:     movement.CreatedBy.String(),
			CreatedByName: displayName(caller.Name, caller.Email),
			CreatedAt:     movement.CreatedAt.Time.UTC().Format(time.RFC3339),
		},
		Summary: summary,
	}), nil
}

func (s *Service) ListShifts(
	ctx context.Context,
	req *connect.Request[posv1.ListShiftsRequest],
) (*connect.Response[posv1.ListShiftsResponse], error) {
	caller, ok := auth.FromContext(ctx)
	if !ok {
		return nil, connect.NewError(connect.CodeUnauthenticated, errors.New("sesi tidak valid, silakan login kembali"))
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}

	m := req.Msg
	var fromTime, toTime pgtype.Timestamptz
	if raw := strings.TrimSpace(m.From); raw != "" {
		t, err := parseWibDay(raw)
		if err != nil {
			return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("format tanggal 'from' tidak valid (YYYY-MM-DD)"))
		}
		fromTime = pgtype.Timestamptz{Time: t, Valid: true}
	}
	if raw := strings.TrimSpace(m.To); raw != "" {
		t, err := parseWibDay(raw)
		if err != nil {
			return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("format tanggal 'to' tidak valid (YYYY-MM-DD)"))
		}
		toTime = pgtype.Timestamptz{Time: t.Add(24 * time.Hour), Valid: true}
	}

	var cashierID pgtype.UUID
	if caller.Role != "owner" {
		// Kasir hanya boleh melihat riwayat shift miliknya sendiri.
		cashierID = pgtype.UUID{Bytes: caller.ID, Valid: true}
	} else if raw := strings.TrimSpace(m.CashierId); raw != "" {
		parsed, err := uuid.Parse(raw)
		if err != nil {
			return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("cashier_id tidak valid"))
		}
		cashierID = pgtype.UUID{Bytes: parsed, Valid: true}
	}

	var statusFilter pgtype.Text
	if st := strings.TrimSpace(m.Status); st != "" {
		if st != "open" && st != "closed" {
			return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("status harus 'open' atau 'closed'"))
		}
		statusFilter = pgtype.Text{String: st, Valid: true}
	}

	limit := m.Limit
	if limit <= 0 {
		limit = 50
	} else if limit > 200 {
		limit = 200
	}

	rows, err := s.q.ListShifts(ctx, db.ListShiftsParams{
		StoreID:      storeID,
		FromTime:     fromTime,
		ToTime:       toTime,
		CashierID:    cashierID,
		StatusFilter: statusFilter,
		LimitRows:    limit,
	})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	out := make([]*posv1.Shift, 0, len(rows))
	for _, r := range rows {
		out = append(out, listRowToProto(r))
	}
	return connect.NewResponse(&posv1.ListShiftsResponse{Shifts: out}), nil
}

func (s *Service) GetShiftDetail(
	ctx context.Context,
	req *connect.Request[posv1.GetShiftDetailRequest],
) (*connect.Response[posv1.GetShiftDetailResponse], error) {
	caller, ok := auth.FromContext(ctx)
	if !ok {
		return nil, connect.NewError(connect.CodeUnauthenticated, errors.New("sesi tidak valid, silakan login kembali"))
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}

	shiftID, err := uuid.Parse(strings.TrimSpace(req.Msg.ShiftId))
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("shift_id tidak valid"))
	}

	row, err := s.q.GetShiftByID(ctx, db.GetShiftByIDParams{
		ID:      shiftID,
		StoreID: storeID,
	})
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, connect.NewError(connect.CodeNotFound, errors.New("shift tidak ditemukan"))
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	if caller.Role != "owner" && row.CashierID != caller.ID {
		return nil, connect.NewError(connect.CodePermissionDenied, errors.New("anda tidak berhak melihat detail shift kasir lain"))
	}

	totals, err := s.q.GetShiftFinancialTotals(ctx, db.GetShiftFinancialTotalsParams{
		ShiftID: pgtype.UUID{Bytes: shiftID, Valid: true},
		StoreID: storeID,
	})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	movements, err := s.q.ListCashMovementsByShift(ctx, db.ListCashMovementsByShiftParams{
		ShiftID: shiftID,
		StoreID: storeID,
	})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	sales, err := s.q.ListShiftSales(ctx, db.ListShiftSalesParams{
		ShiftID: pgtype.UUID{Bytes: shiftID, Valid: true},
		StoreID: storeID,
	})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	summary := buildShiftSummary(row.OpeningCash, totals)
	protoMovements := make([]*posv1.CashMovement, 0, len(movements))
	for _, mv := range movements {
		protoMovements = append(protoMovements, &posv1.CashMovement{
			Id:            mv.ID.String(),
			ShiftId:       mv.ShiftID.String(),
			Type:          mv.Type,
			Amount:        mv.Amount,
			Reason:        mv.Reason,
			CreatedBy:     mv.CreatedBy.String(),
			CreatedByName: mv.CreatedByName,
			CreatedAt:     mv.CreatedAt.Time.UTC().Format(time.RFC3339),
		})
	}

	protoSales := make([]*posv1.ShiftSaleItem, 0, len(sales))
	for _, sl := range sales {
		pm := posv1.PaymentMethod_CASH
		if sl.PaymentMethod == "qris" {
			pm = posv1.PaymentMethod_QRIS
		}
		protoSales = append(protoSales, &posv1.ShiftSaleItem{
			Id:            sl.ID.String(),
			ReceiptNo:     sl.ReceiptNo,
			OccurredAt:    sl.OccurredAt.Time.UTC().Format(time.RFC3339),
			PaymentMethod: pm,
			Total:         sl.Total,
			Status:        sl.Status,
			RefundAmount:  sl.RefundAmount,
			RefundMethod:  sl.RefundMethod,
		})
	}

	return connect.NewResponse(&posv1.GetShiftDetailResponse{
		Shift:     detailRowToProto(row),
		Summary:   summary,
		Movements: protoMovements,
		Sales:     protoSales,
	}), nil
}

func buildShiftSummary(openingCash int64, t db.GetShiftFinancialTotalsRow) *posv1.ShiftSummary {
	expected := ComputeExpectedCash(openingCash, t.CashSalesTotal, t.CashInTotal, t.CashOutTotal, t.CashRefundTotal)
	return &posv1.ShiftSummary{
		OpeningCash:       openingCash,
		CashSalesTotal:    t.CashSalesTotal,
		NonCashSalesTotal: t.NonCashSalesTotal,
		CashInTotal:       t.CashInTotal,
		CashOutTotal:      t.CashOutTotal,
		CashRefundTotal:   t.CashRefundTotal,
		ExpectedCash:      expected,
		PaidSalesCount:    t.PaidSalesCount,
	}
}

func parseWibDay(raw string) (time.Time, error) {
	t, err := time.ParseInLocation("2006-01-02", raw, wibZone)
	if err != nil {
		return time.Time{}, err
	}
	return t, nil
}

func displayName(name, email string) string {
	if n := strings.TrimSpace(name); n != "" {
		return n
	}
	return email
}

func shiftRowToProto(s db.Shift, cashierName string) *posv1.Shift {
	var closedAt string
	if s.ClosedAt.Valid {
		closedAt = s.ClosedAt.Time.UTC().Format(time.RFC3339)
	}
	return &posv1.Shift{
		Id:             s.ID.String(),
		CashierId:      s.CashierID.String(),
		CashierName:    cashierName,
		OpenedAt:       s.OpenedAt.Time.UTC().Format(time.RFC3339),
		ClosedAt:       closedAt,
		OpeningCash:    s.OpeningCash,
		ClosingCash:    s.ClosingCash.Int64,
		ExpectedCash:   s.ExpectedCash.Int64,
		Difference:     s.Difference.Int64,
		Status:         s.Status,
		NoteOpen:       s.NoteOpen,
		NoteClose:      s.NoteClose,
		HasClosingCash: s.ClosingCash.Valid,
	}
}

func openRowToProto(r db.GetOpenShiftByCashierRow) *posv1.Shift {
	return shiftRowToProto(db.Shift{
		ID: r.ID, StoreID: r.StoreID, CashierID: r.CashierID,
		OpenedAt: r.OpenedAt, ClosedAt: r.ClosedAt,
		OpeningCash: r.OpeningCash, ClosingCash: r.ClosingCash,
		ExpectedCash: r.ExpectedCash, Difference: r.Difference,
		Status: r.Status, NoteOpen: r.NoteOpen, NoteClose: r.NoteClose,
	}, r.CashierName)
}

func listRowToProto(r db.ListShiftsRow) *posv1.Shift {
	return shiftRowToProto(db.Shift{
		ID: r.ID, StoreID: r.StoreID, CashierID: r.CashierID,
		OpenedAt: r.OpenedAt, ClosedAt: r.ClosedAt,
		OpeningCash: r.OpeningCash, ClosingCash: r.ClosingCash,
		ExpectedCash: r.ExpectedCash, Difference: r.Difference,
		Status: r.Status, NoteOpen: r.NoteOpen, NoteClose: r.NoteClose,
	}, r.CashierName)
}

func detailRowToProto(r db.GetShiftByIDRow) *posv1.Shift {
	return shiftRowToProto(db.Shift{
		ID: r.ID, StoreID: r.StoreID, CashierID: r.CashierID,
		OpenedAt: r.OpenedAt, ClosedAt: r.ClosedAt,
		OpeningCash: r.OpeningCash, ClosingCash: r.ClosingCash,
		ExpectedCash: r.ExpectedCash, Difference: r.Difference,
		Status: r.Status, NoteOpen: r.NoteOpen, NoteClose: r.NoteClose,
	}, r.CashierName)
}
