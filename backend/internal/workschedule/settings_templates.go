package workschedule

import (
	"context"
	"errors"
	"strings"

	"connectrpc.com/connect"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
)

func (s *Service) GetWorkScheduleSettings(
	ctx context.Context,
	_ *connect.Request[posv1.GetWorkScheduleSettingsRequest],
) (*connect.Response[posv1.GetWorkScheduleSettingsResponse], error) {
	caller, err := requireCaller(ctx)
	if err != nil {
		return nil, err
	}

	st, err := s.q.GetWorkScheduleSettings(ctx, caller.StoreID)
	if errors.Is(err, pgx.ErrNoRows) {
		st = db.WorkScheduleSetting{StoreID: caller.StoreID}
	} else if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	var pendingLeave, pendingSwap int32
	if st.ScheduleEnabled && st.LeaveEnabled {
		var empFilter pgtype.UUID
		if caller.Role != "owner" {
			empFilter = pgtype.UUID{Bytes: caller.ID, Valid: true}
		}
		if rows, lErr := s.q.ListLeaveRequests(ctx, db.ListLeaveRequestsParams{
			StoreID:      caller.StoreID,
			EmployeeID:   empFilter,
			StatusFilter: pgtype.Text{String: "menunggu", Valid: true},
		}); lErr == nil {
			pendingLeave = int32(len(rows))
		}
	}
	if st.ScheduleEnabled && st.SwapEnabled {
		var invFilter pgtype.UUID
		if caller.Role != "owner" {
			invFilter = pgtype.UUID{Bytes: caller.ID, Valid: true}
		}
		if rows, swErr := s.q.ListShiftSwapRequests(ctx, db.ListShiftSwapRequestsParams{
			StoreID:            caller.StoreID,
			InvolvesEmployeeID: invFilter,
		}); swErr == nil {
			for _, r := range rows {
				if caller.Role == "owner" && r.Status == "menunggu_owner" {
					pendingSwap++
				} else if caller.Role != "owner" && r.TargetID == caller.ID && r.Status == "menunggu_karyawan" {
					pendingSwap++
				}
			}
		}
	}

	return connect.NewResponse(&posv1.GetWorkScheduleSettingsResponse{
		Settings: &posv1.WorkScheduleSettings{
			ScheduleEnabled: st.ScheduleEnabled,
			HolidayEnabled:  st.ScheduleEnabled && st.HolidayEnabled,
			SwapEnabled:     st.ScheduleEnabled && st.SwapEnabled,
			LeaveEnabled:    st.ScheduleEnabled && st.LeaveEnabled,
		},
		PendingLeaveCount: pendingLeave,
		PendingSwapCount:  pendingSwap,
	}), nil
}

func (s *Service) UpdateWorkScheduleSettings(
	ctx context.Context,
	req *connect.Request[posv1.UpdateWorkScheduleSettingsRequest],
) (*connect.Response[posv1.UpdateWorkScheduleSettingsResponse], error) {
	caller, err := requireCaller(ctx)
	if err != nil {
		return nil, err
	}
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	in := req.Msg.Settings
	if in == nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("pengaturan wajib diisi"))
	}

	// Sub-fitur hanya aktif jika master switch aktif.
	sched := in.ScheduleEnabled
	hol := sched && in.HolidayEnabled
	swap := sched && in.SwapEnabled
	leave := sched && in.LeaveEnabled

	updated, err := s.q.UpsertWorkScheduleSettings(ctx, db.UpsertWorkScheduleSettingsParams{
		StoreID:         caller.StoreID,
		ScheduleEnabled: sched,
		HolidayEnabled:  hol,
		SwapEnabled:     swap,
		LeaveEnabled:    leave,
	})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	writeAudit(ctx, s.q, caller.StoreID, caller.ID, "update_settings", "work_schedule_settings", caller.ID, nil, updated)

	return connect.NewResponse(&posv1.UpdateWorkScheduleSettingsResponse{
		Settings: &posv1.WorkScheduleSettings{
			ScheduleEnabled: updated.ScheduleEnabled,
			HolidayEnabled:  updated.HolidayEnabled,
			SwapEnabled:     updated.SwapEnabled,
			LeaveEnabled:    updated.LeaveEnabled,
		},
	}), nil
}

func (s *Service) ListWorkShiftTemplates(
	ctx context.Context,
	req *connect.Request[posv1.ListWorkShiftTemplatesRequest],
) (*connect.Response[posv1.ListWorkShiftTemplatesResponse], error) {
	caller, err := requireCaller(ctx)
	if err != nil {
		return nil, err
	}
	if err := requireFeature(ctx, s.q, caller.StoreID, FeatureSchedule); err != nil {
		return nil, err
	}

	rows, err := s.q.ListWorkShiftTemplates(ctx, db.ListWorkShiftTemplatesParams{
		StoreID:    caller.StoreID,
		OnlyActive: req.Msg.OnlyActive,
	})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	out := make([]*posv1.WorkShiftTemplate, 0, len(rows))
	for _, r := range rows {
		out = append(out, templateToProto(r))
	}
	return connect.NewResponse(&posv1.ListWorkShiftTemplatesResponse{Templates: out}), nil
}

func (s *Service) CreateWorkShiftTemplate(
	ctx context.Context,
	req *connect.Request[posv1.CreateWorkShiftTemplateRequest],
) (*connect.Response[posv1.CreateWorkShiftTemplateResponse], error) {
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

	name := strings.TrimSpace(req.Msg.Name)
	if name == "" {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("nama shift wajib diisi"))
	}
	startT, err := parseTimeHM(req.Msg.StartTime)
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, err)
	}
	endT, err := parseTimeHM(req.Msg.EndTime)
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, err)
	}
	color := strings.TrimSpace(req.Msg.Color)
	if color == "" {
		color = "#3b82f6"
	}

	created, err := s.q.InsertWorkShiftTemplate(ctx, db.InsertWorkShiftTemplateParams{
		StoreID:   caller.StoreID,
		Name:      name,
		StartTime: startT,
		EndTime:   endT,
		Color:     color,
	})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	writeAudit(ctx, s.q, caller.StoreID, caller.ID, "create_template", "work_shift_templates", created.ID, nil, created)
	return connect.NewResponse(&posv1.CreateWorkShiftTemplateResponse{Template: templateToProto(created)}), nil
}

func (s *Service) UpdateWorkShiftTemplate(
	ctx context.Context,
	req *connect.Request[posv1.UpdateWorkShiftTemplateRequest],
) (*connect.Response[posv1.UpdateWorkShiftTemplateResponse], error) {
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

	id, err := uuid.Parse(strings.TrimSpace(req.Msg.Id))
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("id template tidak valid"))
	}
	old, err := s.q.GetWorkShiftTemplate(ctx, db.GetWorkShiftTemplateParams{
		ID:      id,
		StoreID: caller.StoreID,
	})
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, connect.NewError(connect.CodeNotFound, errors.New("template shift tidak ditemukan"))
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	name := strings.TrimSpace(req.Msg.Name)
	if name == "" {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("nama shift wajib diisi"))
	}
	startT, err := parseTimeHM(req.Msg.StartTime)
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, err)
	}
	endT, err := parseTimeHM(req.Msg.EndTime)
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, err)
	}
	color := strings.TrimSpace(req.Msg.Color)
	if color == "" {
		color = "#3b82f6"
	}

	updated, err := s.q.UpdateWorkShiftTemplate(ctx, db.UpdateWorkShiftTemplateParams{
		ID:        id,
		Name:      name,
		StartTime: startT,
		EndTime:   endT,
		Color:     color,
		IsActive:  req.Msg.IsActive,
		StoreID:   caller.StoreID,
	})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	writeAudit(ctx, s.q, caller.StoreID, caller.ID, "update_template", "work_shift_templates", updated.ID, old, updated)
	return connect.NewResponse(&posv1.UpdateWorkShiftTemplateResponse{Template: templateToProto(updated)}), nil
}

func templateToProto(t db.WorkShiftTemplate) *posv1.WorkShiftTemplate {
	return &posv1.WorkShiftTemplate{
		Id:        t.ID.String(),
		Name:      t.Name,
		StartTime: formatPgTime(t.StartTime),
		EndTime:   formatPgTime(t.EndTime),
		Color:     t.Color,
		IsActive:  t.IsActive,
	}
}
