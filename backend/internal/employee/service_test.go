package employee

import (
	"context"
	"errors"
	"testing"
	"time"

	"connectrpc.com/connect"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgconn"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
)

type fakeStore struct {
	updateResult db.Employee
	updateErr    error
	createResult db.Employee
	createErr    error
	removeResult db.Employee
	removeErr    error
	getResult    db.Employee
	getErr       error

	created int
	deleted []uuid.UUID
}

func (f *fakeStore) GetEmployeeByIDInStore(_ context.Context, _ db.GetEmployeeByIDInStoreParams) (db.Employee, error) {
	return f.getResult, f.getErr
}

func (f *fakeStore) GetEmployeeByEmail(_ context.Context, _ string) (db.Employee, error) {
	return db.Employee{}, pgx.ErrNoRows
}

func (f *fakeStore) ListEmployees(_ context.Context, _ int32) ([]db.Employee, error) {
	return nil, nil
}

func (f *fakeStore) CreateEmployee(_ context.Context, arg db.CreateEmployeeParams) (db.Employee, error) {
	if f.createErr != nil {
		return db.Employee{}, f.createErr
	}
	f.created++
	if f.createResult.ID != uuid.Nil {
		return f.createResult, nil
	}
	return db.Employee{
		ID:       uuid.New(),
		Name:     arg.Name,
		Email:    arg.Email,
		Role:     arg.Role,
		Status:   arg.Status,
		IsActive: arg.IsActive,
	}, nil
}

func (f *fakeStore) UpdateEmployee(_ context.Context, _ db.UpdateEmployeeParams) (db.Employee, error) {
	return f.updateResult, f.updateErr
}

func (f *fakeStore) RemoveEmployee(_ context.Context, _ db.RemoveEmployeeParams) (db.Employee, error) {
	if f.removeErr != nil {
		return db.Employee{}, f.removeErr
	}
	return f.removeResult, nil
}

func (f *fakeStore) DeleteSessionsByEmployee(_ context.Context, id uuid.UUID) error {
	f.deleted = append(f.deleted, id)
	return nil
}

type fakeLimiter struct {
	allow bool
}

func (l *fakeLimiter) Allow(_ context.Context, _ string, _ int, _ time.Duration) (bool, error) {
	return l.allow, nil
}

func ownerContext() context.Context {
	return ownerContextWithID(uuid.New())
}

func ownerContextWithID(id uuid.UUID) context.Context {
	return auth.WithEmployee(context.Background(), db.Employee{ID: id, StoreID: 1, Role: "owner", IsActive: true, Status: "active"})
}

func cashierContext() context.Context {
	return auth.WithEmployee(context.Background(), db.Employee{ID: uuid.New(), StoreID: 1, Role: "cashier", IsActive: true, Status: "active"})
}

func codeOf(t *testing.T, err error) connect.Code {
	t.Helper()
	var connectErr *connect.Error
	if !errors.As(err, &connectErr) {
		t.Fatalf("bukan connect error: %v", err)
	}
	return connectErr.Code()
}

func TestUpdateEmployeeLastOwner(t *testing.T) {
	ownerID := uuid.New()
	tests := []struct {
		name      string
		updateErr error
		getErr    error
		wantCode  connect.Code
	}{
		{
			name:      "owner terakhir ditolak",
			updateErr: pgx.ErrNoRows,
			getErr:    nil,
			wantCode:  connect.CodeFailedPrecondition,
		},
		{
			name:      "karyawan tidak ada",
			updateErr: pgx.ErrNoRows,
			getErr:    pgx.ErrNoRows,
			wantCode:  connect.CodeNotFound,
		},
		{
			name:     "update sukses",
			wantCode: connect.Code(0),
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			store := &fakeStore{
				updateErr:    tt.updateErr,
				getErr:       tt.getErr,
				updateResult: db.Employee{ID: ownerID, Name: "Sari", Role: "owner", IsActive: true, Status: "active"},
			}
			svc := NewService(store, store, nil)

			_, err := svc.UpdateEmployee(ownerContext(), connect.NewRequest(&posv1.UpdateEmployeeRequest{
				Id:       ownerID.String(),
				Name:     "Sari",
				Role:     "owner",
				IsActive: true,
			}))

			if tt.wantCode == 0 {
				if err != nil {
					t.Fatalf("err = %v, mau nil", err)
				}
				return
			}
			if got := codeOf(t, err); got != tt.wantCode {
				t.Fatalf("code = %v, mau %v", got, tt.wantCode)
			}
		})
	}
}

func TestUpdateEmployeeDeactivationDeletesSessions(t *testing.T) {
	id := uuid.New()
	store := &fakeStore{
		updateResult: db.Employee{ID: id, Name: "Sari", Role: "cashier", IsActive: false, Status: "inactive"},
	}
	svc := NewService(store, store, nil)

	_, err := svc.UpdateEmployee(ownerContext(), connect.NewRequest(&posv1.UpdateEmployeeRequest{
		Id:       id.String(),
		Name:     "Sari",
		Role:     "cashier",
		IsActive: false,
	}))
	if err != nil {
		t.Fatalf("err = %v", err)
	}
	if len(store.deleted) != 1 || store.deleted[0] != id {
		t.Fatalf("sesi karyawan tidak dihapus: %v", store.deleted)
	}
}

func TestCashierCannotCreateEmployee(t *testing.T) {
	store := &fakeStore{}
	svc := NewService(store, store, nil)

	_, err := svc.CreateEmployee(cashierContext(), connect.NewRequest(&posv1.CreateEmployeeRequest{
		Name:  "Budi",
		Email: "budi@example.com",
		Role:  "cashier",
	}))

	if got := codeOf(t, err); got != connect.CodePermissionDenied {
		t.Fatalf("code = %v, mau permission denied", got)
	}
	if store.created != 0 {
		t.Fatal("karyawan tidak boleh dibuat oleh cashier")
	}
}

func TestOwnerCanCreateEmployee(t *testing.T) {
	store := &fakeStore{}
	svc := NewService(store, store, &fakeLimiter{allow: true})

	res, err := svc.CreateEmployee(ownerContext(), connect.NewRequest(&posv1.CreateEmployeeRequest{
		Email: "BUDI@example.com",
	}))
	if err != nil {
		t.Fatalf("err = %v", err)
	}
	if store.created != 1 {
		t.Fatalf("created = %d, mau 1", store.created)
	}
	if res.Msg.Employee.GetEmail() != "budi@example.com" {
		t.Fatalf("email = %q", res.Msg.Employee.GetEmail())
	}
	if res.Msg.Employee.GetStatus() != "pending" {
		t.Fatalf("status = %q, mau pending", res.Msg.Employee.GetStatus())
	}
	if res.Msg.Employee.GetRole() != "cashier" {
		t.Fatalf("role = %q, mau cashier", res.Msg.Employee.GetRole())
	}
}

func TestCreateEmployeeValidationAndRateLimit(t *testing.T) {
	t.Run("email tidak valid", func(t *testing.T) {
		store := &fakeStore{}
		svc := NewService(store, store, nil)
		_, err := svc.CreateEmployee(ownerContext(), connect.NewRequest(&posv1.CreateEmployeeRequest{
			Email: "bukan-email",
		}))
		if got := codeOf(t, err); got != connect.CodeInvalidArgument {
			t.Fatalf("code = %v, mau InvalidArgument", got)
		}
	})

	t.Run("email duplikat", func(t *testing.T) {
		store := &fakeStore{createErr: &pgconn.PgError{Code: "23505"}}
		svc := NewService(store, store, nil)
		_, err := svc.CreateEmployee(ownerContext(), connect.NewRequest(&posv1.CreateEmployeeRequest{
			Email: "budi@example.com",
		}))
		if got := codeOf(t, err); got != connect.CodeAlreadyExists {
			t.Fatalf("code = %v, mau AlreadyExists", got)
		}
	})

	t.Run("rate limit tercapai", func(t *testing.T) {
		store := &fakeStore{}
		svc := NewService(store, store, &fakeLimiter{allow: false})
		_, err := svc.CreateEmployee(ownerContext(), connect.NewRequest(&posv1.CreateEmployeeRequest{
			Email: "budi@example.com",
		}))
		if got := codeOf(t, err); got != connect.CodeResourceExhausted {
			t.Fatalf("code = %v, mau ResourceExhausted", got)
		}
	})
}

func TestRemoveEmployee(t *testing.T) {
	t.Run("hapus sukses dan cabut sesi", func(t *testing.T) {
		targetID := uuid.New()
		store := &fakeStore{
			removeResult: db.Employee{ID: targetID, Email: "budi@example.com", Role: "cashier", Status: "inactive"},
		}
		svc := NewService(store, store, nil)

		res, err := svc.RemoveEmployee(ownerContext(), connect.NewRequest(&posv1.RemoveEmployeeRequest{
			Id: targetID.String(),
		}))
		if err != nil {
			t.Fatalf("err = %v", err)
		}
		if res.Msg.Employee.GetStatus() != "inactive" {
			t.Fatalf("status = %q, mau inactive", res.Msg.Employee.GetStatus())
		}
		if len(store.deleted) != 1 || store.deleted[0] != targetID {
			t.Fatalf("sesi karyawan tidak dicabut: %v", store.deleted)
		}
	})

	t.Run("owner tidak bisa hapus diri sendiri", func(t *testing.T) {
		ownerID := uuid.New()
		store := &fakeStore{}
		svc := NewService(store, store, nil)

		_, err := svc.RemoveEmployee(ownerContextWithID(ownerID), connect.NewRequest(&posv1.RemoveEmployeeRequest{
			Id: ownerID.String(),
		}))
		if got := codeOf(t, err); got != connect.CodeFailedPrecondition {
			t.Fatalf("code = %v, mau FailedPrecondition", got)
		}
	})

	t.Run("karyawan tidak ditemukan", func(t *testing.T) {
		store := &fakeStore{removeErr: pgx.ErrNoRows, getErr: pgx.ErrNoRows}
		svc := NewService(store, store, nil)

		_, err := svc.RemoveEmployee(ownerContext(), connect.NewRequest(&posv1.RemoveEmployeeRequest{
			Id: uuid.New().String(),
		}))
		if got := codeOf(t, err); got != connect.CodeNotFound {
			t.Fatalf("code = %v, mau NotFound", got)
		}
	})
}
