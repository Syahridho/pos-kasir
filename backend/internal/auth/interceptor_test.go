package auth

import (
	"context"
	"errors"
	"testing"

	"connectrpc.com/connect"
	"github.com/google/uuid"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/db"
)

func TestRBACInterceptor(t *testing.T) {
	interceptor := NewRBACInterceptor()

	tests := []struct {
		name      string
		procedure string
		ctx       context.Context
		wantCode  connect.Code
	}{
		{
			name:      "unauthenticated blocked on owner-only RPC",
			procedure: "/pos.v1.EmployeeService/ListEmployees",
			ctx:       context.Background(),
			wantCode:  connect.CodeUnauthenticated,
		},
		{
			name:      "cashier blocked on ListEmployees",
			procedure: "/pos.v1.EmployeeService/ListEmployees",
			ctx:       WithEmployee(context.Background(), db.Employee{ID: uuid.New(), Role: "cashier"}),
			wantCode:  connect.CodePermissionDenied,
		},
		{
			name:      "cashier blocked on CreateEmployee",
			procedure: "/pos.v1.EmployeeService/CreateEmployee",
			ctx:       WithEmployee(context.Background(), db.Employee{ID: uuid.New(), Role: "cashier"}),
			wantCode:  connect.CodePermissionDenied,
		},
		{
			name:      "cashier blocked on RemoveEmployee",
			procedure: "/pos.v1.EmployeeService/RemoveEmployee",
			ctx:       WithEmployee(context.Background(), db.Employee{ID: uuid.New(), Role: "cashier"}),
			wantCode:  connect.CodePermissionDenied,
		},
		{
			name:      "cashier blocked on CreateProduct",
			procedure: "/pos.v1.ProductService/CreateProduct",
			ctx:       WithEmployee(context.Background(), db.Employee{ID: uuid.New(), Role: "cashier"}),
			wantCode:  connect.CodePermissionDenied,
		},
		{
			name:      "owner allowed on RemoveEmployee",
			procedure: "/pos.v1.EmployeeService/RemoveEmployee",
			ctx:       WithEmployee(context.Background(), db.Employee{ID: uuid.New(), Role: "owner"}),
			wantCode:  0,
		},
		{
			name:      "cashier allowed on GetMe",
			procedure: "/pos.v1.EmployeeService/GetMe",
			ctx:       WithEmployee(context.Background(), db.Employee{ID: uuid.New(), Role: "cashier"}),
			wantCode:  0,
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			called := false
			next := func(_ context.Context, _ connect.AnyRequest) (connect.AnyResponse, error) {
				called = true
				return connect.NewResponse(&posv1.GetMeResponse{}), nil
			}

			// Buat request via connect.NewRequestForClient atau mock AnyRequest?
			// Gunakan connect.NewRequest dengan spec? Kita pakai fakeAnyRequest ringan.
			req := &fakeAnyRequest{
				AnyRequest: connect.NewRequest(&posv1.GetMeRequest{}),
				procedure:  tt.procedure,
			}

			_, err := interceptor.WrapUnary(next)(tt.ctx, req)
			if tt.wantCode == 0 {
				if err != nil {
					t.Fatalf("err = %v, mau nil", err)
				}
				if !called {
					t.Fatal("handler seharusnya dipanggil")
				}
				return
			}
			var cerr *connect.Error
			if !errors.As(err, &cerr) || cerr.Code() != tt.wantCode {
				t.Fatalf("err = %v, mau code %v", err, tt.wantCode)
			}
			if called {
				t.Fatal("handler tidak boleh dipanggil saat otorisasi ditolak")
			}
		})
	}
}

type fakeAnyRequest struct {
	connect.AnyRequest
	procedure string
}

func (r *fakeAnyRequest) Spec() connect.Spec {
	return connect.Spec{Procedure: r.procedure}
}

type fakeStreamConn struct {
	connect.StreamingHandlerConn
	procedure string
}

func (c *fakeStreamConn) Spec() connect.Spec {
	return connect.Spec{Procedure: c.procedure}
}

func TestRBACInterceptorStream(t *testing.T) {
	interceptor := NewRBACInterceptor()
	conn := &fakeStreamConn{procedure: "/pos.v1.SalesMonitorService/StreamSales"}
	called := false
	next := func(_ context.Context, _ connect.StreamingHandlerConn) error {
		called = true
		return nil
	}

	err := interceptor.WrapStreamingHandler(next)(
		WithEmployee(context.Background(), db.Employee{ID: uuid.New(), Role: "cashier"}),
		conn,
	)
	var cerr *connect.Error
	if !errors.As(err, &cerr) || cerr.Code() != connect.CodePermissionDenied {
		t.Fatalf("err = %v, mau PermissionDenied", err)
	}
	if called {
		t.Fatal("stream handler tidak boleh dipanggil untuk cashier")
	}

	err = interceptor.WrapStreamingHandler(next)(
		WithEmployee(context.Background(), db.Employee{ID: uuid.New(), Role: "owner"}),
		conn,
	)
	if err != nil || !called {
		t.Fatalf("owner stream gagal: err=%v called=%v", err, called)
	}
}
