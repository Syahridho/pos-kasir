package auth

import (
	"context"
	"errors"

	"connectrpc.com/connect"
)

// pinPendingAllowedProcedures adalah satu-satunya RPC yang boleh dipanggil saat sesi belum verifikasi PIN.
var pinPendingAllowedProcedures = map[string]bool{
	"/pos.v1.EmployeeService/VerifyPin":   true,
	"/pos.v1.EmployeeService/ResetOwnPin": true,
}

var ownerOnlyProcedures = map[string]bool{
	"/pos.v1.EmployeeService/ListEmployees":          true,
	"/pos.v1.EmployeeService/CreateEmployee":         true,
	"/pos.v1.EmployeeService/UpdateEmployee":         true,
	"/pos.v1.EmployeeService/RemoveEmployee":         true,
	"/pos.v1.EmployeeService/ResetEmployeePin":       true,
	"/pos.v1.EmployeeService/ResetEmployeePassword":  true,
	"/pos.v1.EmployeeService/ResetOwnPin":            true,
	"/pos.v1.ProductService/CreateProduct":                  true,
	"/pos.v1.ProductService/UpdateProduct":                  true,
	"/pos.v1.ProductService/ArchiveProduct":                 true,
	"/pos.v1.ProductService/RestoreProduct":                 true,
	"/pos.v1.ProductService/CreateProductCategory":          true,
	"/pos.v1.ProductService/UpdateProductCategory":          true,
	"/pos.v1.ProductService/PreviewDeleteProductCategory":   true,
	"/pos.v1.ProductService/DeleteProductCategory":          true,
	"/pos.v1.ProductService/ReorderProductCategories":       true,
	"/pos.v1.ProductService/AddStock":                       true,
	"/pos.v1.ProductService/AdjustStock":             true,
	"/pos.v1.ProductService/UpdateStockSettings":     true,
	"/pos.v1.ProductService/ListStockMovements":      true,
	"/pos.v1.SalesMonitorService/GetTodaySummary":    true,
	"/pos.v1.SalesMonitorService/ListRecentSales":    true,
	"/pos.v1.SalesMonitorService/StreamSales":        true,
	"/pos.v1.SaleService/UpdateStoreReceiptSettings": true,
	"/pos.v1.SaleService/GetQrisSettings":            true,
	"/pos.v1.SaleService/UpdateQrisSettings":         true,
	"/pos.v1.SaleService/UpdateStockFeatureSetting":  true,
	"/pos.v1.SaleService/SetVoidPin":                 true,
	"/pos.v1.SaleService/UpdateVoidSettings":         true,
	"/pos.v1.SaleService/MarkSaleReviewed":           true,
	"/pos.v1.SaleService/UpdateQrisProofPolicy":      true,
	"/pos.v1.DiscountService/ListDiscounts":          true,
	"/pos.v1.DiscountService/CreateDiscount":         true,
	"/pos.v1.DiscountService/UpdateDiscount":         true,
	"/pos.v1.DiscountService/SetDiscountActive":      true,
	"/pos.v1.DiscountService/DeleteDiscount":         true,
	"/pos.v1.DiscountService/GetDiscountUsageAudit":  true,
	"/pos.v1.ReportService/GetSalesReport":                        true,
	"/pos.v1.ReportService/ExportSalesReport":                     true,
	"/pos.v1.WorkScheduleService/UpdateWorkScheduleSettings":      true,
	"/pos.v1.WorkScheduleService/CreateWorkShiftTemplate":         true,
	"/pos.v1.WorkScheduleService/UpdateWorkShiftTemplate":         true,
	"/pos.v1.WorkScheduleService/UpsertWorkSchedules":             true,
	"/pos.v1.WorkScheduleService/CopyLastWeekSchedules":           true,
	"/pos.v1.WorkScheduleService/CreateWorkHoliday":               true,
	"/pos.v1.WorkScheduleService/UpdateWorkHoliday":               true,
	"/pos.v1.WorkScheduleService/DeleteWorkHoliday":               true,
	"/pos.v1.WorkScheduleService/ApproveLeaveRequest":             true,
	"/pos.v1.WorkScheduleService/RejectLeaveRequest":              true,
	"/pos.v1.WorkScheduleService/GetLeaveSummary":                 true,
	"/pos.v1.WorkScheduleService/ApproveShiftSwapRequest":         true,
	"/pos.v1.WorkScheduleService/RejectShiftSwapRequest":          true,
	"/pos.v1.WorkScheduleService/DirectSwapShifts":                true,
}

type rbacInterceptor struct{}

// NewRBACInterceptor memblokir RPC unary dan stream khusus owner sebelum masuk ke handler service.
func NewRBACInterceptor() connect.Interceptor {
	return &rbacInterceptor{}
}

func (i *rbacInterceptor) WrapUnary(next connect.UnaryFunc) connect.UnaryFunc {
	return func(ctx context.Context, req connect.AnyRequest) (connect.AnyResponse, error) {
		proc := req.Spec().Procedure
		if IsPinPending(ctx) && !pinPendingAllowedProcedures[proc] {
			return nil, connect.NewError(connect.CodePermissionDenied, errors.New("verifikasi PIN diperlukan sebelum melanjutkan"))
		}
		if ownerOnlyProcedures[proc] {
			if err := RequireOwner(ctx); err != nil {
				return nil, err
			}
		}
		return next(ctx, req)
	}
}

func (i *rbacInterceptor) WrapStreamingClient(next connect.StreamingClientFunc) connect.StreamingClientFunc {
	return next
}

func (i *rbacInterceptor) WrapStreamingHandler(next connect.StreamingHandlerFunc) connect.StreamingHandlerFunc {
	return func(ctx context.Context, conn connect.StreamingHandlerConn) error {
		proc := conn.Spec().Procedure
		if IsPinPending(ctx) && !pinPendingAllowedProcedures[proc] {
			return connect.NewError(connect.CodePermissionDenied, errors.New("verifikasi PIN diperlukan sebelum melanjutkan"))
		}
		if ownerOnlyProcedures[proc] {
			if err := RequireOwner(ctx); err != nil {
				return err
			}
		}
		return next(ctx, conn)
	}
}
