package workschedule

import (
	"context"
	"errors"
	"sort"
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

func (s *Service) ListLeaveRequests(
	ctx context.Context,
	req *connect.Request[posv1.ListLeaveRequestsRequest],
) (*connect.Response[posv1.ListLeaveRequestsResponse], error) {
	caller, err := requireCaller(ctx)
	if err != nil {
		return nil, err
	}
	if err := requireFeature(ctx, s.q, caller.StoreID, FeatureLeave); err != nil {
		return nil, err
	}

	var empFilter pgtype.UUID
	if caller.Role != "owner" {
		empFilter = pgtype.UUID{Bytes: caller.ID, Valid: true}
	}
	var stFilter pgtype.Text
	if st := strings.TrimSpace(req.Msg.Status); st != "" {
		stFilter = pgtype.Text{String: st, Valid: true}
	}

	rows, err := s.q.ListLeaveRequests(ctx, db.ListLeaveRequestsParams{
		StoreID:      caller.StoreID,
		EmployeeID:   empFilter,
		StatusFilter: stFilter,
	})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	out := make([]*posv1.LeaveRequestItem, 0, len(rows))
	for _, r := range rows {
		out = append(out, leaveListRowToProto(r))
	}
	return connect.NewResponse(&posv1.ListLeaveRequestsResponse{Items: out}), nil
}

func (s *Service) CreateLeaveRequest(
	ctx context.Context,
	req *connect.Request[posv1.CreateLeaveRequestRequest],
) (*connect.Response[posv1.CreateLeaveRequestResponse], error) {
	caller, err := requireCaller(ctx)
	if err != nil {
		return nil, err
	}
	if err := requireFeature(ctx, s.q, caller.StoreID, FeatureLeave); err != nil {
		return nil, err
	}

	m := req.Msg
	leaveType := strings.TrimSpace(m.Type)
	if leaveType != "cuti" && leaveType != "izin" && leaveType != "sakit" {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("jenis pengajuan harus cuti, izin, atau sakit"))
	}

	startT, err := parseDateWIB(m.StartDate)
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("start_date tidak valid (YYYY-MM-DD)"))
	}
	endT, err := parseDateWIB(m.EndDate)
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("end_date tidak valid (YYYY-MM-DD)"))
	}
	if endT.Before(startT) {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("tanggal selesai harus >= tanggal mulai"))
	}

	targetEmpID := caller.ID
	if rawEmp := strings.TrimSpace(m.EmployeeId); rawEmp != "" {
		parsed, pErr := uuid.Parse(rawEmp)
		if pErr != nil {
			return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("employee_id tidak valid"))
		}
		if parsed != caller.ID && caller.Role != "owner" {
			return nil, connect.NewError(connect.CodePermissionDenied, errors.New("hanya pemilik yang dapat mencatat cuti untuk karyawan lain"))
		}
		targetEmpID = parsed
	}

	today := s.todayWIB()
	if caller.Role != "owner" && leaveType != "sakit" && startT.Before(today.AddDate(0, 0, -1)) {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("tidak dapat mengajukan cuti/izin untuk tanggal yang sudah lewat"))
	}

	reason := strings.TrimSpace(m.Reason)
	if reason == "" {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("alasan wajib diisi"))
	}

	var created db.LeaveRequest
	isOwnerRecord := caller.Role == "owner" && (strings.TrimSpace(m.EmployeeId) != "" || targetEmpID == caller.ID)
	status := "menunggu"
	var reviewedBy pgtype.UUID
	var reviewedAt pgtype.Timestamptz
	var reviewNote string
	if caller.Role == "owner" && isOwnerRecord {
		status = "disetujui"
		reviewedBy = pgtype.UUID{Bytes: caller.ID, Valid: true}
		reviewedAt = pgtype.Timestamptz{Time: s.now().UTC(), Valid: true}
		reviewNote = "Dicatat oleh Owner"
	}

	err = s.runTx(ctx, func(qtx Store) error {
		if eErr := ensureAssignableCashier(ctx, qtx, caller.StoreID, targetEmpID); eErr != nil {
			return eErr
		}
		overlaps, oErr := qtx.ListOverlappingLeaveRequests(ctx, db.ListOverlappingLeaveRequestsParams{
			StoreID:    caller.StoreID,
			EmployeeID: targetEmpID,
			StartDate:  pgDate(startT),
			EndDate:    pgDate(endT),
		})
		if oErr != nil {
			return connect.NewError(connect.CodeInternal, oErr)
		}
		if len(overlaps) > 0 {
			return connect.NewError(connect.CodeFailedPrecondition, errors.New("tanggal pengajuan tumpang tindih dengan pengajuan aktif lain"))
		}

		ins, iErr := qtx.InsertLeaveRequest(ctx, db.InsertLeaveRequestParams{
			StoreID:       caller.StoreID,
			EmployeeID:    targetEmpID,
			Type:          leaveType,
			StartDate:     pgDate(startT),
			EndDate:       pgDate(endT),
			Reason:        reason,
			AttachmentUrl: strings.TrimSpace(m.AttachmentUrl),
			Status:        status,
			CreatedBy:     caller.ID,
			ReviewedBy:    reviewedBy,
			ReviewNote:    reviewNote,
			ReviewedAt:    reviewedAt,
		})
		if iErr != nil {
			return connect.NewError(connect.CodeInternal, iErr)
		}
		created = ins

		if status == "disetujui" {
			if err := applyLeaveToSchedules(ctx, qtx, caller.StoreID, created.ID, targetEmpID, startT, endT, caller.ID); err != nil {
				return err
			}
		}
		writeAudit(ctx, qtx, caller.StoreID, caller.ID, "create_leave_request", "leave_requests", created.ID, nil, created)
		return nil
	})
	if err != nil {
		return nil, err
	}

	return connect.NewResponse(&posv1.CreateLeaveRequestResponse{
		Item: leaveRowToProto(created, displayName(caller.Name, caller.Email), ""),
	}), nil
}

func (s *Service) CancelLeaveRequest(
	ctx context.Context,
	req *connect.Request[posv1.CancelLeaveRequestRequest],
) (*connect.Response[posv1.CancelLeaveRequestResponse], error) {
	caller, err := requireCaller(ctx)
	if err != nil {
		return nil, err
	}
	if err := requireFeature(ctx, s.q, caller.StoreID, FeatureLeave); err != nil {
		return nil, err
	}

	id, err := uuid.Parse(strings.TrimSpace(req.Msg.Id))
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("id pengajuan tidak valid"))
	}

	var updated db.LeaveRequest
	var empName string
	err = s.runTx(ctx, func(qtx Store) error {
		row, gErr := qtx.GetLeaveRequestByIDForUpdate(ctx, db.GetLeaveRequestByIDForUpdateParams{
			ID:      id,
			StoreID: caller.StoreID,
		})
		if errors.Is(gErr, pgx.ErrNoRows) {
			return connect.NewError(connect.CodeNotFound, errors.New("pengajuan tidak ditemukan"))
		}
		if gErr != nil {
			return connect.NewError(connect.CodeInternal, gErr)
		}
		if row.EmployeeID != caller.ID && caller.Role != "owner" {
			return connect.NewError(connect.CodePermissionDenied, errors.New("tidak dapat membatalkan pengajuan orang lain"))
		}
		if row.Status != "menunggu" {
			return connect.NewError(connect.CodeFailedPrecondition, errors.New("hanya pengajuan berstatus menunggu yang dapat dibatalkan"))
		}
		up, uErr := qtx.UpdateLeaveRequestStatus(ctx, db.UpdateLeaveRequestStatusParams{
			ID:         id,
			Status:     "dibatalkan",
			ReviewedBy: pgtype.UUID{Bytes: caller.ID, Valid: true},
			ReviewNote: "Dibatalkan",
			StoreID:    caller.StoreID,
		})
		if uErr != nil {
			return connect.NewError(connect.CodeInternal, uErr)
		}
		updated = up
		empName = row.EmployeeName
		writeAudit(ctx, qtx, caller.StoreID, caller.ID, "cancel_leave", "leave_requests", id, row, updated)
		return nil
	})
	if err != nil {
		return nil, err
	}

	return connect.NewResponse(&posv1.CancelLeaveRequestResponse{
		Item: leaveRowToProto(updated, empName, ""),
	}), nil
}

func (s *Service) ApproveLeaveRequest(
	ctx context.Context,
	req *connect.Request[posv1.ReviewLeaveRequestRequest],
) (*connect.Response[posv1.ReviewLeaveRequestResponse], error) {
	return s.reviewLeaveRequest(ctx, req, true)
}

func (s *Service) RejectLeaveRequest(
	ctx context.Context,
	req *connect.Request[posv1.ReviewLeaveRequestRequest],
) (*connect.Response[posv1.ReviewLeaveRequestResponse], error) {
	return s.reviewLeaveRequest(ctx, req, false)
}

func (s *Service) reviewLeaveRequest(
	ctx context.Context,
	req *connect.Request[posv1.ReviewLeaveRequestRequest],
	approve bool,
) (*connect.Response[posv1.ReviewLeaveRequestResponse], error) {
	caller, err := requireCaller(ctx)
	if err != nil {
		return nil, err
	}
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	if err := requireFeature(ctx, s.q, caller.StoreID, FeatureLeave); err != nil {
		return nil, err
	}

	id, err := uuid.Parse(strings.TrimSpace(req.Msg.Id))
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("id pengajuan tidak valid"))
	}

	var updated db.LeaveRequest
	var empName string
	err = s.runTx(ctx, func(qtx Store) error {
		row, gErr := qtx.GetLeaveRequestByIDForUpdate(ctx, db.GetLeaveRequestByIDForUpdateParams{
			ID:      id,
			StoreID: caller.StoreID,
		})
		if errors.Is(gErr, pgx.ErrNoRows) {
			return connect.NewError(connect.CodeNotFound, errors.New("pengajuan tidak ditemukan"))
		}
		if gErr != nil {
			return connect.NewError(connect.CodeInternal, gErr)
		}
		if row.Status != "menunggu" {
			return connect.NewError(connect.CodeFailedPrecondition, errors.New("pengajuan sudah diproses sebelumnya"))
		}

		nextStatus := "ditolak"
		if approve {
			nextStatus = "disetujui"
		}
		up, uErr := qtx.UpdateLeaveRequestStatus(ctx, db.UpdateLeaveRequestStatusParams{
			ID:         id,
			Status:     nextStatus,
			ReviewedBy: pgtype.UUID{Bytes: caller.ID, Valid: true},
			ReviewNote: strings.TrimSpace(req.Msg.Note),
			StoreID:    caller.StoreID,
		})
		if uErr != nil {
			return connect.NewError(connect.CodeInternal, uErr)
		}
		updated = up
		empName = row.EmployeeName

		if approve {
			if err := applyLeaveToSchedules(ctx, qtx, caller.StoreID, id, row.EmployeeID, row.StartDate.Time, row.EndDate.Time, caller.ID); err != nil {
				return err
			}
		}
		writeAudit(ctx, qtx, caller.StoreID, caller.ID, nextStatus+"_leave", "leave_requests", id, row, updated)
		return nil
	})
	if err != nil {
		return nil, err
	}

	return connect.NewResponse(&posv1.ReviewLeaveRequestResponse{
		Item: leaveRowToProto(updated, empName, displayName(caller.Name, caller.Email)),
	}), nil
}

func applyLeaveToSchedules(ctx context.Context, qtx Store, storeID int32, leaveID, empID uuid.UUID, startT, endT time.Time, actorID uuid.UUID) error {
	cur := time.Date(startT.Year(), startT.Month(), startT.Day(), 0, 0, 0, 0, wibZone)
	end := time.Date(endT.Year(), endT.Month(), endT.Day(), 0, 0, 0, 0, wibZone)
	for !cur.After(end) {
		if _, err := qtx.UpsertWorkSchedule(ctx, db.UpsertWorkScheduleParams{
			StoreID:        storeID,
			EmployeeID:     empID,
			Date:           pgDate(cur),
			TemplateID:     pgtype.UUID{},
			Kind:           "leave",
			LeaveRequestID: pgtype.UUID{Bytes: leaveID, Valid: true},
			CreatedBy:      actorID,
		}); err != nil {
			return connect.NewError(connect.CodeInternal, err)
		}
		cur = cur.AddDate(0, 0, 1)
	}
	return nil
}

func (s *Service) GetLeaveSummary(
	ctx context.Context,
	req *connect.Request[posv1.GetLeaveSummaryRequest],
) (*connect.Response[posv1.GetLeaveSummaryResponse], error) {
	caller, err := requireCaller(ctx)
	if err != nil {
		return nil, err
	}
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	if err := requireFeature(ctx, s.q, caller.StoreID, FeatureLeave); err != nil {
		return nil, err
	}

	year := int(req.Msg.Year)
	if year <= 0 {
		year = s.todayWIB().Year()
	}
	month := int(req.Msg.Month)
	var rangeStart, rangeEnd time.Time
	if month >= 1 && month <= 12 {
		rangeStart = time.Date(year, time.Month(month), 1, 0, 0, 0, 0, time.UTC)
		rangeEnd = rangeStart.AddDate(0, 1, -1)
	} else {
		rangeStart = time.Date(year, 1, 1, 0, 0, 0, 0, time.UTC)
		rangeEnd = time.Date(year, 12, 31, 0, 0, 0, 0, time.UTC)
	}

	rows, err := s.q.ListApprovedLeavesInYear(ctx, db.ListApprovedLeavesInYearParams{
		StoreID:   caller.StoreID,
		YearStart: pgDate(rangeStart),
		YearEnd:   pgDate(rangeEnd),
	})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	agg := map[uuid.UUID]*posv1.LeaveSummaryRow{}
	for _, r := range rows {
		st := r.StartDate.Time
		en := r.EndDate.Time
		if st.Before(rangeStart) {
			st = rangeStart
		}
		if en.After(rangeEnd) {
			en = rangeEnd
		}
		if en.Before(st) {
			continue
		}
		days := int32(en.Sub(st).Hours()/24) + 1
		item, ok := agg[r.EmployeeID]
		if !ok {
			item = &posv1.LeaveSummaryRow{
				EmployeeId:   r.EmployeeID.String(),
				EmployeeName: r.EmployeeName,
			}
			agg[r.EmployeeID] = item
		}
		switch r.Type {
		case "cuti":
			item.CutiDays += days
		case "izin":
			item.IzinDays += days
		case "sakit":
			item.SakitDays += days
		}
		item.TotalDays += days
	}

	out := make([]*posv1.LeaveSummaryRow, 0, len(agg))
	for _, v := range agg {
		out = append(out, v)
	}
	sort.Slice(out, func(i, j int) bool { return out[i].EmployeeName < out[j].EmployeeName })
	return connect.NewResponse(&posv1.GetLeaveSummaryResponse{Rows: out}), nil
}

func (s *Service) ListShiftSwapRequests(
	ctx context.Context,
	_ *connect.Request[posv1.ListShiftSwapRequestsRequest],
) (*connect.Response[posv1.ListShiftSwapRequestsResponse], error) {
	caller, err := requireCaller(ctx)
	if err != nil {
		return nil, err
	}
	if err := requireFeature(ctx, s.q, caller.StoreID, FeatureSwap); err != nil {
		return nil, err
	}

	var invFilter pgtype.UUID
	if caller.Role != "owner" {
		invFilter = pgtype.UUID{Bytes: caller.ID, Valid: true}
	}
	rows, err := s.q.ListShiftSwapRequests(ctx, db.ListShiftSwapRequestsParams{
		StoreID:            caller.StoreID,
		InvolvesEmployeeID: invFilter,
	})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	out := make([]*posv1.ShiftSwapRequestItem, 0, len(rows))
	for _, r := range rows {
		out = append(out, swapListRowToProto(r))
	}
	return connect.NewResponse(&posv1.ListShiftSwapRequestsResponse{Items: out}), nil
}

func (s *Service) CreateShiftSwapRequest(
	ctx context.Context,
	req *connect.Request[posv1.CreateShiftSwapRequestRequest],
) (*connect.Response[posv1.CreateShiftSwapRequestResponse], error) {
	caller, err := requireCaller(ctx)
	if err != nil {
		return nil, err
	}
	if err := requireFeature(ctx, s.q, caller.StoreID, FeatureSwap); err != nil {
		return nil, err
	}

	targetID, err := uuid.Parse(strings.TrimSpace(req.Msg.TargetId))
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("target_id tidak valid"))
	}
	if targetID == caller.ID {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("tidak dapat tukar shift dengan diri sendiri"))
	}
	if eErr := ensureAssignableCashier(ctx, s.q, caller.StoreID, caller.ID); eErr != nil {
		return nil, eErr
	}
	if eErr := ensureAssignableCashier(ctx, s.q, caller.StoreID, targetID); eErr != nil {
		return nil, eErr
	}
	dt, err := parseDateWIB(req.Msg.Date)
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("date tidak valid (YYYY-MM-DD)"))
	}
	if dt.Before(s.todayWIB()) {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("tidak dapat tukar shift untuk tanggal yang sudah lewat"))
	}
	reason := strings.TrimSpace(req.Msg.Reason)
	if reason == "" {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("alasan tukar shift wajib diisi"))
	}

	reqSched, err := s.q.GetWorkScheduleByEmployeeDate(ctx, db.GetWorkScheduleByEmployeeDateParams{
		EmployeeID: caller.ID,
		Date:       pgDate(dt),
		StoreID:    caller.StoreID,
	})
	if errors.Is(err, pgx.ErrNoRows) || reqSched.Kind != "shift" || !reqSched.TemplateID.Valid {
		return nil, connect.NewError(connect.CodeFailedPrecondition, errors.New("anda tidak memiliki shift kerja pada tanggal tersebut"))
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	tgtSched, err := s.q.GetWorkScheduleByEmployeeDate(ctx, db.GetWorkScheduleByEmployeeDateParams{
		EmployeeID: targetID,
		Date:       pgDate(dt),
		StoreID:    caller.StoreID,
	})
	if errors.Is(err, pgx.ErrNoRows) || tgtSched.Kind != "shift" || !tgtSched.TemplateID.Valid {
		return nil, connect.NewError(connect.CodeFailedPrecondition, errors.New("rekan yang dipilih tidak memiliki shift kerja pada tanggal tersebut"))
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	created, err := s.q.InsertShiftSwapRequest(ctx, db.InsertShiftSwapRequestParams{
		StoreID:             caller.StoreID,
		RequesterID:         caller.ID,
		TargetID:            targetID,
		Date:                pgDate(dt),
		RequesterScheduleID: reqSched.ID,
		TargetScheduleID:    tgtSched.ID,
		RequesterTemplateID: reqSched.TemplateID,
		TargetTemplateID:    tgtSched.TemplateID,
		Reason:              reason,
		Status:              "menunggu_karyawan",
	})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	writeAudit(ctx, s.q, caller.StoreID, caller.ID, "create_swap_request", "shift_swap_requests", created.ID, nil, created)
	return connect.NewResponse(&posv1.CreateShiftSwapRequestResponse{
		Item: &posv1.ShiftSwapRequestItem{
			Id:        created.ID.String(),
			Date:      formatPgDate(created.Date),
			Reason:    created.Reason,
			Status:    created.Status,
			CreatedAt: created.CreatedAt.Time.UTC().Format(time.RFC3339),
		},
	}), nil
}

func (s *Service) AcceptShiftSwapRequest(ctx context.Context, req *connect.Request[posv1.ShiftSwapActionRequest]) (*connect.Response[posv1.ShiftSwapActionResponse], error) {
	return s.targetSwapAction(ctx, req, true)
}

func (s *Service) DeclineShiftSwapRequest(ctx context.Context, req *connect.Request[posv1.ShiftSwapActionRequest]) (*connect.Response[posv1.ShiftSwapActionResponse], error) {
	return s.targetSwapAction(ctx, req, false)
}

func (s *Service) targetSwapAction(ctx context.Context, req *connect.Request[posv1.ShiftSwapActionRequest], accept bool) (*connect.Response[posv1.ShiftSwapActionResponse], error) {
	caller, err := requireCaller(ctx)
	if err != nil {
		return nil, err
	}
	if err := requireFeature(ctx, s.q, caller.StoreID, FeatureSwap); err != nil {
		return nil, err
	}
	id, err := uuid.Parse(strings.TrimSpace(req.Msg.Id))
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("id tidak valid"))
	}

	var updated db.ShiftSwapRequest
	err = s.runTx(ctx, func(qtx Store) error {
		sr, gErr := qtx.GetShiftSwapRequestByIDForUpdate(ctx, db.GetShiftSwapRequestByIDForUpdateParams{
			ID:      id,
			StoreID: caller.StoreID,
		})
		if errors.Is(gErr, pgx.ErrNoRows) {
			return connect.NewError(connect.CodeNotFound, errors.New("pengajuan tukar shift tidak ditemukan"))
		}
		if gErr != nil {
			return connect.NewError(connect.CodeInternal, gErr)
		}
		if sr.TargetID != caller.ID {
			return connect.NewError(connect.CodePermissionDenied, errors.New("hanya karyawan tujuan yang dapat merespons permintaan ini"))
		}
		if sr.Status != "menunggu_karyawan" {
			return connect.NewError(connect.CodeFailedPrecondition, errors.New("pengajuan tukar shift sudah diproses"))
		}
		next := "ditolak"
		if accept {
			next = "menunggu_owner"
		}
		up, uErr := qtx.UpdateShiftSwapRequestStatus(ctx, db.UpdateShiftSwapRequestStatusParams{
			ID:         id,
			Status:     next,
			ReviewedBy: pgtype.UUID{Bytes: caller.ID, Valid: true},
			ReviewNote: strings.TrimSpace(req.Msg.Note),
			StoreID:    caller.StoreID,
		})
		if uErr != nil {
			return connect.NewError(connect.CodeInternal, uErr)
		}
		updated = up
		writeAudit(ctx, qtx, caller.StoreID, caller.ID, next+"_swap_target", "shift_swap_requests", id, sr, updated)
		return nil
	})
	if err != nil {
		return nil, err
	}
	return connect.NewResponse(&posv1.ShiftSwapActionResponse{
		Item: &posv1.ShiftSwapRequestItem{Id: updated.ID.String(), Status: updated.Status},
	}), nil
}

func (s *Service) ApproveShiftSwapRequest(ctx context.Context, req *connect.Request[posv1.ShiftSwapActionRequest]) (*connect.Response[posv1.ShiftSwapActionResponse], error) {
	caller, err := requireCaller(ctx)
	if err != nil {
		return nil, err
	}
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	if err := requireFeature(ctx, s.q, caller.StoreID, FeatureSwap); err != nil {
		return nil, err
	}
	id, err := uuid.Parse(strings.TrimSpace(req.Msg.Id))
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("id tidak valid"))
	}

	var updated db.ShiftSwapRequest
	err = s.runTx(ctx, func(qtx Store) error {
		sr, gErr := qtx.GetShiftSwapRequestByIDForUpdate(ctx, db.GetShiftSwapRequestByIDForUpdateParams{
			ID:      id,
			StoreID: caller.StoreID,
		})
		if errors.Is(gErr, pgx.ErrNoRows) {
			return connect.NewError(connect.CodeNotFound, errors.New("pengajuan tukar shift tidak ditemukan"))
		}
		if gErr != nil {
			return connect.NewError(connect.CodeInternal, gErr)
		}
		if sr.Status != "menunggu_owner" {
			return connect.NewError(connect.CodeFailedPrecondition, errors.New("pengajuan belum disetujui karyawan tujuan atau sudah selesai"))
		}

		reqSched, err1 := qtx.GetWorkScheduleByIDForUpdate(ctx, db.GetWorkScheduleByIDForUpdateParams{
			ID:      sr.RequesterScheduleID,
			StoreID: caller.StoreID,
		})
		tgtSched, err2 := qtx.GetWorkScheduleByIDForUpdate(ctx, db.GetWorkScheduleByIDForUpdateParams{
			ID:      sr.TargetScheduleID,
			StoreID: caller.StoreID,
		})
		if errors.Is(err1, pgx.ErrNoRows) || errors.Is(err2, pgx.ErrNoRows) {
			return connect.NewError(connect.CodeFailedPrecondition, errors.New("jadwal telah berubah sejak pengajuan dibuat (konflik jadwal)"))
		}
		if err1 != nil {
			return connect.NewError(connect.CodeInternal, err1)
		}
		if err2 != nil {
			return connect.NewError(connect.CodeInternal, err2)
		}
		if reqSched.Kind != "shift" || tgtSched.Kind != "shift" ||
			reqSched.TemplateID != sr.RequesterTemplateID || tgtSched.TemplateID != sr.TargetTemplateID {
			return connect.NewError(connect.CodeFailedPrecondition, errors.New("jadwal telah berubah sejak pengajuan dibuat (konflik jadwal)"))
		}

		if _, err := qtx.UpdateWorkScheduleTemplate(ctx, db.UpdateWorkScheduleTemplateParams{
			ID:         reqSched.ID,
			TemplateID: sr.TargetTemplateID,
			StoreID:    caller.StoreID,
		}); err != nil {
			return connect.NewError(connect.CodeInternal, err)
		}
		if _, err := qtx.UpdateWorkScheduleTemplate(ctx, db.UpdateWorkScheduleTemplateParams{
			ID:         tgtSched.ID,
			TemplateID: sr.RequesterTemplateID,
			StoreID:    caller.StoreID,
		}); err != nil {
			return connect.NewError(connect.CodeInternal, err)
		}

		up, uErr := qtx.UpdateShiftSwapRequestStatus(ctx, db.UpdateShiftSwapRequestStatusParams{
			ID:         id,
			Status:     "disetujui",
			ReviewedBy: pgtype.UUID{Bytes: caller.ID, Valid: true},
			ReviewNote: strings.TrimSpace(req.Msg.Note),
			StoreID:    caller.StoreID,
		})
		if uErr != nil {
			return connect.NewError(connect.CodeInternal, uErr)
		}
		updated = up
		writeAudit(ctx, qtx, caller.StoreID, caller.ID, "approve_swap", "shift_swap_requests", id, sr, updated)
		return nil
	})
	if err != nil {
		return nil, err
	}
	return connect.NewResponse(&posv1.ShiftSwapActionResponse{
		Item: &posv1.ShiftSwapRequestItem{Id: updated.ID.String(), Status: updated.Status},
	}), nil
}

func (s *Service) RejectShiftSwapRequest(ctx context.Context, req *connect.Request[posv1.ShiftSwapActionRequest]) (*connect.Response[posv1.ShiftSwapActionResponse], error) {
	caller, err := requireCaller(ctx)
	if err != nil {
		return nil, err
	}
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	if err := requireFeature(ctx, s.q, caller.StoreID, FeatureSwap); err != nil {
		return nil, err
	}
	id, err := uuid.Parse(strings.TrimSpace(req.Msg.Id))
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("id tidak valid"))
	}
	var updated db.ShiftSwapRequest
	err = s.runTx(ctx, func(qtx Store) error {
		sr, gErr := qtx.GetShiftSwapRequestByIDForUpdate(ctx, db.GetShiftSwapRequestByIDForUpdateParams{
			ID:      id,
			StoreID: caller.StoreID,
		})
		if errors.Is(gErr, pgx.ErrNoRows) {
			return connect.NewError(connect.CodeNotFound, errors.New("pengajuan tidak ditemukan"))
		}
		if gErr != nil {
			return connect.NewError(connect.CodeInternal, gErr)
		}
		if sr.Status != "menunggu_karyawan" && sr.Status != "menunggu_owner" {
			return connect.NewError(connect.CodeFailedPrecondition, errors.New("pengajuan sudah selesai"))
		}
		up, uErr := qtx.UpdateShiftSwapRequestStatus(ctx, db.UpdateShiftSwapRequestStatusParams{
			ID:         id,
			Status:     "ditolak",
			ReviewedBy: pgtype.UUID{Bytes: caller.ID, Valid: true},
			ReviewNote: strings.TrimSpace(req.Msg.Note),
			StoreID:    caller.StoreID,
		})
		if uErr != nil {
			return connect.NewError(connect.CodeInternal, uErr)
		}
		updated = up
		writeAudit(ctx, qtx, caller.StoreID, caller.ID, "reject_swap", "shift_swap_requests", id, sr, updated)
		return nil
	})
	if err != nil {
		return nil, err
	}
	return connect.NewResponse(&posv1.ShiftSwapActionResponse{
		Item: &posv1.ShiftSwapRequestItem{Id: updated.ID.String(), Status: updated.Status},
	}), nil
}

func (s *Service) CancelShiftSwapRequest(ctx context.Context, req *connect.Request[posv1.ShiftSwapActionRequest]) (*connect.Response[posv1.ShiftSwapActionResponse], error) {
	caller, err := requireCaller(ctx)
	if err != nil {
		return nil, err
	}
	if err := requireFeature(ctx, s.q, caller.StoreID, FeatureSwap); err != nil {
		return nil, err
	}
	id, err := uuid.Parse(strings.TrimSpace(req.Msg.Id))
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("id tidak valid"))
	}
	var updated db.ShiftSwapRequest
	err = s.runTx(ctx, func(qtx Store) error {
		sr, gErr := qtx.GetShiftSwapRequestByIDForUpdate(ctx, db.GetShiftSwapRequestByIDForUpdateParams{
			ID:      id,
			StoreID: caller.StoreID,
		})
		if errors.Is(gErr, pgx.ErrNoRows) {
			return connect.NewError(connect.CodeNotFound, errors.New("pengajuan tidak ditemukan"))
		}
		if gErr != nil {
			return connect.NewError(connect.CodeInternal, gErr)
		}
		if sr.RequesterID != caller.ID && caller.Role != "owner" {
			return connect.NewError(connect.CodePermissionDenied, errors.New("tidak dapat membatalkan pengajuan orang lain"))
		}
		if sr.Status != "menunggu_karyawan" && sr.Status != "menunggu_owner" {
			return connect.NewError(connect.CodeFailedPrecondition, errors.New("pengajuan sudah selesai"))
		}
		up, uErr := qtx.UpdateShiftSwapRequestStatus(ctx, db.UpdateShiftSwapRequestStatusParams{
			ID:         id,
			Status:     "dibatalkan",
			ReviewedBy: pgtype.UUID{Bytes: caller.ID, Valid: true},
			ReviewNote: "Dibatalkan",
			StoreID:    caller.StoreID,
		})
		if uErr != nil {
			return connect.NewError(connect.CodeInternal, uErr)
		}
		updated = up
		writeAudit(ctx, qtx, caller.StoreID, caller.ID, "cancel_swap", "shift_swap_requests", id, sr, updated)
		return nil
	})
	if err != nil {
		return nil, err
	}
	return connect.NewResponse(&posv1.ShiftSwapActionResponse{
		Item: &posv1.ShiftSwapRequestItem{Id: updated.ID.String(), Status: updated.Status},
	}), nil
}

func (s *Service) DirectSwapShifts(ctx context.Context, req *connect.Request[posv1.DirectSwapShiftsRequest]) (*connect.Response[posv1.DirectSwapShiftsResponse], error) {
	caller, err := requireCaller(ctx)
	if err != nil {
		return nil, err
	}
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	if err := requireFeature(ctx, s.q, caller.StoreID, FeatureSwap); err != nil {
		return nil, err
	}

	reqID, err := uuid.Parse(strings.TrimSpace(req.Msg.RequesterId))
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("requester_id tidak valid"))
	}
	tgtID, err := uuid.Parse(strings.TrimSpace(req.Msg.TargetId))
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("target_id tidak valid"))
	}
	if reqID == tgtID {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("karyawan harus berbeda"))
	}
	dt, err := parseDateWIB(req.Msg.Date)
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("date tidak valid"))
	}

	err = s.runTx(ctx, func(qtx Store) error {
		if eErr := ensureAssignableCashier(ctx, qtx, caller.StoreID, reqID); eErr != nil {
			return eErr
		}
		if eErr := ensureAssignableCashier(ctx, qtx, caller.StoreID, tgtID); eErr != nil {
			return eErr
		}
		s1, e1 := qtx.GetWorkScheduleByEmployeeDate(ctx, db.GetWorkScheduleByEmployeeDateParams{EmployeeID: reqID, Date: pgDate(dt), StoreID: caller.StoreID})
		s2, e2 := qtx.GetWorkScheduleByEmployeeDate(ctx, db.GetWorkScheduleByEmployeeDateParams{EmployeeID: tgtID, Date: pgDate(dt), StoreID: caller.StoreID})
		if e1 != nil || e2 != nil || s1.Kind != "shift" || s2.Kind != "shift" {
			return connect.NewError(connect.CodeFailedPrecondition, errors.New("kedua karyawan harus memiliki shift kerja pada tanggal tersebut"))
		}
		if _, err := qtx.UpdateWorkScheduleTemplate(ctx, db.UpdateWorkScheduleTemplateParams{ID: s1.ID, TemplateID: s2.TemplateID, StoreID: caller.StoreID}); err != nil {
			return connect.NewError(connect.CodeInternal, err)
		}
		if _, err := qtx.UpdateWorkScheduleTemplate(ctx, db.UpdateWorkScheduleTemplateParams{ID: s2.ID, TemplateID: s1.TemplateID, StoreID: caller.StoreID}); err != nil {
			return connect.NewError(connect.CodeInternal, err)
		}
		writeAudit(ctx, qtx, caller.StoreID, caller.ID, "direct_swap", "work_schedules", s1.ID, map[string]any{"s1": s1, "s2": s2}, map[string]any{"reason": req.Msg.Reason})
		return nil
	})
	if err != nil {
		return nil, err
	}
	return connect.NewResponse(&posv1.DirectSwapShiftsResponse{}), nil
}

func leaveListRowToProto(r db.ListLeaveRequestsRow) *posv1.LeaveRequestItem {
	return leaveRowToProto(db.LeaveRequest{
		ID: r.ID, EmployeeID: r.EmployeeID, Type: r.Type,
		StartDate: r.StartDate, EndDate: r.EndDate,
		Reason: r.Reason, AttachmentUrl: r.AttachmentUrl, Status: r.Status,
		CreatedBy: r.CreatedBy, ReviewedBy: r.ReviewedBy, ReviewNote: r.ReviewNote,
		ReviewedAt: r.ReviewedAt, CreatedAt: r.CreatedAt,
	}, r.EmployeeName, r.ReviewedByName)
}

func leaveRowToProto(r db.LeaveRequest, empName, revName string) *posv1.LeaveRequestItem {
	var revAt string
	if r.ReviewedAt.Valid {
		revAt = r.ReviewedAt.Time.UTC().Format(time.RFC3339)
	}
	return &posv1.LeaveRequestItem{
		Id:             r.ID.String(),
		EmployeeId:     r.EmployeeID.String(),
		EmployeeName:   empName,
		Type:           r.Type,
		StartDate:      formatPgDate(r.StartDate),
		EndDate:        formatPgDate(r.EndDate),
		Reason:         r.Reason,
		AttachmentUrl:  r.AttachmentUrl,
		Status:         r.Status,
		CreatedBy:      r.CreatedBy.String(),
		ReviewedByName: revName,
		ReviewNote:     r.ReviewNote,
		ReviewedAt:     revAt,
		CreatedAt:      r.CreatedAt.Time.UTC().Format(time.RFC3339),
	}
}

func swapListRowToProto(r db.ListShiftSwapRequestsRow) *posv1.ShiftSwapRequestItem {
	return &posv1.ShiftSwapRequestItem{
		Id:                  r.ID.String(),
		RequesterId:         r.RequesterID.String(),
		RequesterName:       r.RequesterName,
		TargetId:            r.TargetID.String(),
		TargetName:          r.TargetName,
		Date:                formatPgDate(r.Date),
		RequesterScheduleId: r.RequesterScheduleID.String(),
		TargetScheduleId:    r.TargetScheduleID.String(),
		RequesterShiftName:  r.RequesterShiftName,
		RequesterShiftColor: r.RequesterShiftColor,
		TargetShiftName:     r.TargetShiftName,
		TargetShiftColor:    r.TargetShiftColor,
		Reason:              r.Reason,
		Status:              r.Status,
		ReviewNote:          r.ReviewNote,
		CreatedAt:           r.CreatedAt.Time.UTC().Format(time.RFC3339),
	}
}
