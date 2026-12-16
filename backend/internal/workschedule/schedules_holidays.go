package workschedule

import (
	"context"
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

func (s *Service) ListWorkSchedules(
	ctx context.Context,
	req *connect.Request[posv1.ListWorkSchedulesRequest],
) (*connect.Response[posv1.ListWorkSchedulesResponse], error) {
	caller, err := requireCaller(ctx)
	if err != nil {
		return nil, err
	}
	if err := requireFeature(ctx, s.q, caller.StoreID, FeatureSchedule); err != nil {
		return nil, err
	}

	fromT, err := parseDateWIB(req.Msg.FromDate)
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("from_date tidak valid (YYYY-MM-DD)"))
	}
	toT, err := parseDateWIB(req.Msg.ToDate)
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("to_date tidak valid (YYYY-MM-DD)"))
	}
	if toT.Before(fromT) {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("to_date harus >= from_date"))
	}

	empRows, err := s.q.ListWorkEmployees(ctx, caller.StoreID)
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	employees := make([]*posv1.WorkEmployeeItem, 0, len(empRows))
	for _, e := range empRows {
		employees = append(employees, &posv1.WorkEmployeeItem{
			Id:     e.ID.String(),
			Name:   displayName(e.Name, e.Email),
			Status: e.Status,
		})
	}

	schedRows, err := s.q.ListWorkSchedules(ctx, db.ListWorkSchedulesParams{
		StoreID:  caller.StoreID,
		FromDate: pgDate(fromT),
		ToDate:   pgDate(toT),
	})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	schedules := make([]*posv1.WorkScheduleEntry, 0, len(schedRows))
	for _, r := range schedRows {
		// Karyawan melihat jadwal rekan tanpa detail jenis/alasan cuti/sakit.
		leaveType := r.LeaveType
		if caller.Role != "owner" && r.EmployeeID != caller.ID {
			leaveType = ""
		}
		var tplID, leaveReqID string
		if r.TemplateID.Valid {
			tplID = uuid.UUID(r.TemplateID.Bytes).String()
		}
		if r.LeaveRequestID.Valid {
			leaveReqID = uuid.UUID(r.LeaveRequestID.Bytes).String()
		}
		schedules = append(schedules, &posv1.WorkScheduleEntry{
			Id:                r.ID.String(),
			EmployeeId:        r.EmployeeID.String(),
			EmployeeName:      r.EmployeeName,
			EmployeeStatus:    r.EmployeeStatus,
			Date:              formatPgDate(r.Date),
			TemplateId:        tplID,
			Kind:              r.Kind,
			LeaveRequestId:    leaveReqID,
			LeaveType:         leaveType,
			TemplateName:      r.TemplateName,
			TemplateColor:     r.TemplateColor,
			TemplateStartTime: r.TemplateStartTime,
			TemplateEndTime:   r.TemplateEndTime,
		})
	}

	var holidays []*posv1.WorkHoliday
	if st, sErr := s.q.GetWorkScheduleSettings(ctx, caller.StoreID); sErr == nil && st.HolidayEnabled {
		if hRows, hErr := s.q.ListWorkHolidays(ctx, caller.StoreID); hErr == nil {
			holidays = expandHolidaysInRange(hRows, fromT, toT)
		}
	}

	return connect.NewResponse(&posv1.ListWorkSchedulesResponse{
		Employees: employees,
		Schedules: schedules,
		Holidays:  holidays,
	}), nil
}

func (s *Service) UpsertWorkSchedules(
	ctx context.Context,
	req *connect.Request[posv1.UpsertWorkSchedulesRequest],
) (*connect.Response[posv1.UpsertWorkSchedulesResponse], error) {
	caller, err := requireCaller(ctx)
	if err != nil {
		return nil, err
	}
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	if err := requireFeature(ctx, s.q, caller.StoreID, FeatureSchedule); err != nil {
		return nil, err
	}
	if len(req.Msg.Items) == 0 {
		return connect.NewResponse(&posv1.UpsertWorkSchedulesResponse{}), nil
	}

	today := s.todayWIB()
	var holidayDates map[string]string
	if st, sErr := s.q.GetWorkScheduleSettings(ctx, caller.StoreID); sErr == nil && st.HolidayEnabled {
		if hRows, hErr := s.q.ListWorkHolidays(ctx, caller.StoreID); hErr == nil {
			holidayDates = make(map[string]string)
			for _, h := range hRows {
				holidayDates[formatPgDate(h.Date)] = h.Name
				if h.RepeatYearly && h.Date.Valid {
					// Tandai tahun berjalan & tahun depan bila berulang.
					for y := today.Year() - 1; y <= today.Year()+1; y++ {
						k := fmt.Sprintf("%04d-%02d-%02d", y, h.Date.Time.Month(), h.Date.Time.Day())
						holidayDates[k] = h.Name
					}
				}
			}
		}
	}

	var warnings []string
	err = s.runTx(ctx, func(qtx Store) error {
		for _, item := range req.Msg.Items {
			empID, pErr := uuid.Parse(strings.TrimSpace(item.EmployeeId))
			if pErr != nil {
				return connect.NewError(connect.CodeInvalidArgument, errors.New("employee_id tidak valid"))
			}
			if eErr := ensureAssignableCashier(ctx, qtx, caller.StoreID, empID); eErr != nil {
				return eErr
			}
			dt, dErr := parseDateWIB(item.Date)
			if dErr != nil {
				return connect.NewError(connect.CodeInvalidArgument, errors.New("date tidak valid (YYYY-MM-DD)"))
			}

			if hName, isHol := holidayDates[formatPgDate(pgDate(dt))]; isHol && item.Kind == "shift" {
				warnings = append(warnings, fmt.Sprintf("Shift dijadwalkan pada hari libur (%s).", hName))
			}

			existing, gErr := qtx.GetWorkScheduleByEmployeeDate(ctx, db.GetWorkScheduleByEmployeeDateParams{
				EmployeeID: empID,
				Date:       pgDate(dt),
				StoreID:    caller.StoreID,
			})
			hasExisting := gErr == nil
			if gErr != nil && !errors.Is(gErr, pgx.ErrNoRows) {
				return connect.NewError(connect.CodeInternal, gErr)
			}
			if hasExisting && existing.Kind == "leave" && strings.TrimSpace(item.Kind) != "clear" {
				warnings = append(warnings, "Perhatian: menimpa jadwal cuti/izin/sakit yang disetujui.")
			}

			kind := strings.TrimSpace(item.Kind)
			if kind == "clear" {
				if err := qtx.DeleteWorkScheduleByEmployeeDate(ctx, db.DeleteWorkScheduleByEmployeeDateParams{
					EmployeeID: empID,
					Date:       pgDate(dt),
					StoreID:    caller.StoreID,
				}); err != nil {
					return connect.NewError(connect.CodeInternal, err)
				}
				if hasExisting {
					writeAudit(ctx, qtx, caller.StoreID, caller.ID, "clear_schedule", "work_schedules", existing.ID, existing, nil)
				}
				continue
			}

			var tplID pgtype.UUID
			if kind == "shift" {
				tid, tErr := uuid.Parse(strings.TrimSpace(item.TemplateId))
				if tErr != nil {
					return connect.NewError(connect.CodeInvalidArgument, errors.New("template_id wajib diisi untuk shift"))
				}
				if _, tGetErr := qtx.GetWorkShiftTemplate(ctx, db.GetWorkShiftTemplateParams{
					ID:      tid,
					StoreID: caller.StoreID,
				}); errors.Is(tGetErr, pgx.ErrNoRows) {
					return connect.NewError(connect.CodeNotFound, errors.New("template shift tidak ditemukan"))
				} else if tGetErr != nil {
					return connect.NewError(connect.CodeInternal, tGetErr)
				}
				tplID = pgtype.UUID{Bytes: tid, Valid: true}
			} else if kind != "off" {
				return connect.NewError(connect.CodeInvalidArgument, errors.New("kind harus 'shift', 'off', atau 'clear'"))
			}

			saved, uErr := qtx.UpsertWorkSchedule(ctx, db.UpsertWorkScheduleParams{
				StoreID:        caller.StoreID,
				EmployeeID:     empID,
				Date:           pgDate(dt),
				TemplateID:     tplID,
				Kind:           kind,
				LeaveRequestID: pgtype.UUID{},
				CreatedBy:      caller.ID,
			})
			if uErr != nil {
				return connect.NewError(connect.CodeInternal, uErr)
			}

			var beforeVal any
			if hasExisting {
				beforeVal = existing
			}
			writeAudit(ctx, qtx, caller.StoreID, caller.ID, "upsert_schedule", "work_schedules", saved.ID, beforeVal, saved)
		}
		return nil
	})
	if err != nil {
		return nil, err
	}

	return connect.NewResponse(&posv1.UpsertWorkSchedulesResponse{
		Warnings: warnings,
	}), nil
}

func (s *Service) CopyLastWeekSchedules(
	ctx context.Context,
	req *connect.Request[posv1.CopyLastWeekSchedulesRequest],
) (*connect.Response[posv1.CopyLastWeekSchedulesResponse], error) {
	caller, err := requireCaller(ctx)
	if err != nil {
		return nil, err
	}
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	if err := requireFeature(ctx, s.q, caller.StoreID, FeatureSchedule); err != nil {
		return nil, err
	}

	targetFrom, err := parseDateWIB(req.Msg.TargetFromDate)
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("target_from_date tidak valid (YYYY-MM-DD)"))
	}

	srcFrom := targetFrom.AddDate(0, 0, -7)
	srcTo := targetFrom.AddDate(0, 0, -1)
	srcRows, err := s.q.ListWorkSchedules(ctx, db.ListWorkSchedulesParams{
		StoreID:  caller.StoreID,
		FromDate: pgDate(srcFrom),
		ToDate:   pgDate(srcTo),
	})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	var copied, skipped int32
	err = s.runTx(ctx, func(qtx Store) error {
		for _, r := range srcRows {
			if r.Kind == "leave" || r.EmployeeStatus != "active" {
				skipped++
				continue
			}
			destDate := r.Date.Time.AddDate(0, 0, 7)
			existing, gErr := qtx.GetWorkScheduleByEmployeeDate(ctx, db.GetWorkScheduleByEmployeeDateParams{
				EmployeeID: r.EmployeeID,
				Date:       pgDate(destDate),
				StoreID:    caller.StoreID,
			})
			if gErr == nil && existing.Kind == "leave" {
				skipped++
				continue
			}
			if _, uErr := qtx.UpsertWorkSchedule(ctx, db.UpsertWorkScheduleParams{
				StoreID:        caller.StoreID,
				EmployeeID:     r.EmployeeID,
				Date:           pgDate(destDate),
				TemplateID:     r.TemplateID,
				Kind:           r.Kind,
				LeaveRequestID: pgtype.UUID{},
				CreatedBy:      caller.ID,
			}); uErr != nil {
				return connect.NewError(connect.CodeInternal, uErr)
			}
			copied++
		}
		writeAudit(ctx, qtx, caller.StoreID, caller.ID, "copy_last_week", "work_schedules", caller.ID, nil, map[string]any{
			"target_from": req.Msg.TargetFromDate,
			"copied":      copied,
			"skipped":     skipped,
		})
		return nil
	})
	if err != nil {
		return nil, err
	}

	return connect.NewResponse(&posv1.CopyLastWeekSchedulesResponse{
		CopiedCount:  copied,
		SkippedCount: skipped,
	}), nil
}

func (s *Service) ListWorkHolidays(
	ctx context.Context,
	req *connect.Request[posv1.ListWorkHolidaysRequest],
) (*connect.Response[posv1.ListWorkHolidaysResponse], error) {
	caller, err := requireCaller(ctx)
	if err != nil {
		return nil, err
	}
	if err := requireFeature(ctx, s.q, caller.StoreID, FeatureHoliday); err != nil {
		return nil, err
	}

	rows, err := s.q.ListWorkHolidays(ctx, caller.StoreID)
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	out := make([]*posv1.WorkHoliday, 0, len(rows))
	for _, r := range rows {
		if req.Msg.Year > 0 && !r.RepeatYearly && r.Date.Valid && r.Date.Time.Year() != int(req.Msg.Year) {
			continue
		}
		out = append(out, holidayToProto(r))
	}
	return connect.NewResponse(&posv1.ListWorkHolidaysResponse{Holidays: out}), nil
}

func (s *Service) CreateWorkHoliday(
	ctx context.Context,
	req *connect.Request[posv1.CreateWorkHolidayRequest],
) (*connect.Response[posv1.CreateWorkHolidayResponse], error) {
	caller, err := requireCaller(ctx)
	if err != nil {
		return nil, err
	}
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	if err := requireFeature(ctx, s.q, caller.StoreID, FeatureHoliday); err != nil {
		return nil, err
	}

	dt, err := parseDateWIB(req.Msg.Date)
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("date tidak valid (YYYY-MM-DD)"))
	}
	name := strings.TrimSpace(req.Msg.Name)
	if name == "" {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("nama hari libur wajib diisi"))
	}

	created, err := s.q.InsertWorkHoliday(ctx, db.InsertWorkHolidayParams{
		StoreID:      caller.StoreID,
		Date:         pgDate(dt),
		Name:         name,
		Note:         strings.TrimSpace(req.Msg.Note),
		RepeatYearly: req.Msg.RepeatYearly,
	})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	writeAudit(ctx, s.q, caller.StoreID, caller.ID, "create_holiday", "work_holidays", created.ID, nil, created)
	return connect.NewResponse(&posv1.CreateWorkHolidayResponse{Holiday: holidayToProto(created)}), nil
}

func (s *Service) UpdateWorkHoliday(
	ctx context.Context,
	req *connect.Request[posv1.UpdateWorkHolidayRequest],
) (*connect.Response[posv1.UpdateWorkHolidayResponse], error) {
	caller, err := requireCaller(ctx)
	if err != nil {
		return nil, err
	}
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	if err := requireFeature(ctx, s.q, caller.StoreID, FeatureHoliday); err != nil {
		return nil, err
	}

	id, err := uuid.Parse(strings.TrimSpace(req.Msg.Id))
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("id hari libur tidak valid"))
	}
	dt, err := parseDateWIB(req.Msg.Date)
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("date tidak valid (YYYY-MM-DD)"))
	}
	name := strings.TrimSpace(req.Msg.Name)
	if name == "" {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("nama hari libur wajib diisi"))
	}

	updated, err := s.q.UpdateWorkHoliday(ctx, db.UpdateWorkHolidayParams{
		ID:           id,
		Date:         pgDate(dt),
		Name:         name,
		Note:         strings.TrimSpace(req.Msg.Note),
		RepeatYearly: req.Msg.RepeatYearly,
		StoreID:      caller.StoreID,
	})
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, connect.NewError(connect.CodeNotFound, errors.New("hari libur tidak ditemukan"))
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	writeAudit(ctx, s.q, caller.StoreID, caller.ID, "update_holiday", "work_holidays", updated.ID, nil, updated)
	return connect.NewResponse(&posv1.UpdateWorkHolidayResponse{Holiday: holidayToProto(updated)}), nil
}

func (s *Service) DeleteWorkHoliday(
	ctx context.Context,
	req *connect.Request[posv1.DeleteWorkHolidayRequest],
) (*connect.Response[posv1.DeleteWorkHolidayResponse], error) {
	caller, err := requireCaller(ctx)
	if err != nil {
		return nil, err
	}
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	if err := requireFeature(ctx, s.q, caller.StoreID, FeatureHoliday); err != nil {
		return nil, err
	}

	id, err := uuid.Parse(strings.TrimSpace(req.Msg.Id))
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("id hari libur tidak valid"))
	}
	affected, err := s.q.DeleteWorkHoliday(ctx, db.DeleteWorkHolidayParams{
		ID:      id,
		StoreID: caller.StoreID,
	})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	if affected == 0 {
		return nil, connect.NewError(connect.CodeNotFound, errors.New("hari libur tidak ditemukan"))
	}
	writeAudit(ctx, s.q, caller.StoreID, caller.ID, "delete_holiday", "work_holidays", id, nil, nil)
	return connect.NewResponse(&posv1.DeleteWorkHolidayResponse{}), nil
}

func holidayToProto(h db.WorkHoliday) *posv1.WorkHoliday {
	return &posv1.WorkHoliday{
		Id:           h.ID.String(),
		Date:         formatPgDate(h.Date),
		Name:         h.Name,
		Note:         h.Note,
		RepeatYearly: h.RepeatYearly,
	}
}

func expandHolidaysInRange(rows []db.WorkHoliday, fromT, toT time.Time) []*posv1.WorkHoliday {
	var out []*posv1.WorkHoliday
	fromStr := fromT.Format("2006-01-02")
	toStr := toT.Format("2006-01-02")

	for _, h := range rows {
		if !h.Date.Valid {
			continue
		}
		dStr := formatPgDate(h.Date)
		if !h.RepeatYearly {
			if dStr >= fromStr && dStr <= toStr {
				out = append(out, holidayToProto(h))
			}
			continue
		}
		for y := fromT.Year(); y <= toT.Year(); y++ {
			occ := time.Date(y, h.Date.Time.Month(), h.Date.Time.Day(), 0, 0, 0, 0, wibZone)
			occStr := occ.Format("2006-01-02")
			if occStr >= fromStr && occStr <= toStr {
				p := holidayToProto(h)
				p.Date = occStr
				out = append(out, p)
			}
		}
	}
	return out
}
