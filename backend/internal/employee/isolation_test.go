package employee

import (
	"context"
	"strings"
	"testing"

	"connectrpc.com/connect"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
)

type multiStoreEmployeeFake struct {
	employees map[uuid.UUID]db.Employee
	revoked   []uuid.UUID
}

func (f *multiStoreEmployeeFake) GetEmployeeByIDInStore(_ context.Context, arg db.GetEmployeeByIDInStoreParams) (db.Employee, error) {
	e, ok := f.employees[arg.ID]
	if !ok || e.StoreID != arg.StoreID || e.DeletedAt.Valid {
		return db.Employee{}, pgx.ErrNoRows
	}
	return e, nil
}
func (f *multiStoreEmployeeFake) GetEmployeeByEmail(_ context.Context, email string) (db.Employee, error) {
	for _, e := range f.employees {
		if !e.DeletedAt.Valid && strings.EqualFold(e.Email, email) {
			return e, nil
		}
	}
	return db.Employee{}, pgx.ErrNoRows
}
func (f *multiStoreEmployeeFake) ListEmployees(_ context.Context, storeID int32) ([]db.Employee, error) {
	var out []db.Employee
	for _, e := range f.employees {
		if e.StoreID == storeID && !e.DeletedAt.Valid {
			out = append(out, e)
		}
	}
	return out, nil
}
func (f *multiStoreEmployeeFake) CreateEmployee(_ context.Context, arg db.CreateEmployeeParams) (db.Employee, error) {
	e := db.Employee{
		ID:        uuid.New(),
		StoreID:   arg.StoreID,
		Name:      arg.Name,
		Email:     arg.Email,
		Phone:     arg.Phone,
		Role:      arg.Role,
		Status:    arg.Status,
		IsActive:  arg.IsActive,
		InvitedBy: arg.InvitedBy,
	}
	f.employees[e.ID] = e
	return e, nil
}
func (f *multiStoreEmployeeFake) UpdateEmployee(_ context.Context, arg db.UpdateEmployeeParams) (db.Employee, error) {
	e, ok := f.employees[arg.ID]
	if !ok || e.StoreID != arg.StoreID || e.DeletedAt.Valid {
		return db.Employee{}, pgx.ErrNoRows
	}
	e.Name = arg.Name
	e.Phone = arg.Phone
	e.Role = arg.Role
	e.IsActive = arg.IsActive
	if arg.IsActive {
		e.Status = "active"
	} else {
		e.Status = "inactive"
	}
	f.employees[e.ID] = e
	return e, nil
}
func (f *multiStoreEmployeeFake) RemoveEmployee(_ context.Context, arg db.RemoveEmployeeParams) (db.Employee, error) {
	e, ok := f.employees[arg.ID]
	if !ok || e.StoreID != arg.StoreID || e.DeletedAt.Valid || e.ID == arg.ID_2 {
		return db.Employee{}, pgx.ErrNoRows
	}
	e.IsActive = false
	e.Status = "inactive"
	delete(f.employees, arg.ID)
	return e, nil
}
func (f *multiStoreEmployeeFake) DeleteSessionsByEmployee(_ context.Context, id uuid.UUID) error {
	f.revoked = append(f.revoked, id)
	return nil
}

func TestEmployeeIsolationAndCrossStoreEmailConflict(t *testing.T) {
	const storeA int32 = 10
	const storeB int32 = 20

	ownerA := db.Employee{ID: uuid.New(), StoreID: storeA, Name: "Owner A", Email: "ownera@toko.id", Role: "owner", Status: "active", IsActive: true}
	kasirA := db.Employee{ID: uuid.New(), StoreID: storeA, Name: "Kasir A", Email: "kasira@toko.id", Role: "cashier", Status: "active", IsActive: true}
	ownerB := db.Employee{ID: uuid.New(), StoreID: storeB, Name: "Owner B", Email: "ownerb@toko.id", Role: "owner", Status: "active", IsActive: true}
	kasirB := db.Employee{ID: uuid.New(), StoreID: storeB, Name: "Kasir B", Email: "kasirb@toko.id", Role: "cashier", Status: "active", IsActive: true}

	st := &multiStoreEmployeeFake{
		employees: map[uuid.UUID]db.Employee{
			ownerA.ID: ownerA,
			kasirA.ID: kasirA,
			ownerB.ID: ownerB,
			kasirB.ID: kasirB,
		},
	}
	svc := NewService(st, st, nil)
	ctxA := auth.WithEmployee(context.Background(), ownerA)

	// 1. ListEmployees Toko A hanya mengembalikan karyawan Toko A.
	listA, err := svc.ListEmployees(ctxA, connect.NewRequest(&posv1.ListEmployeesRequest{}))
	if err != nil {
		t.Fatalf("ListEmployees A err = %v", err)
	}
	if len(listA.Msg.Employees) != 2 {
		t.Fatalf("Toko A harus punya 2 karyawan, dapat %d", len(listA.Msg.Employees))
	}
	for _, e := range listA.Msg.Employees {
		if e.Id == ownerB.ID.String() || e.Id == kasirB.ID.String() {
			t.Fatalf("BOCOR: karyawan Toko B muncul di daftar Toko A: %+v", e)
		}
	}

	// 2. Undang email yang sudah terdaftar di Toko B -> AlreadyExists dengan pesan generik tanpa nama toko.
	_, err = svc.CreateEmployee(ctxA, connect.NewRequest(&posv1.CreateEmployeeRequest{
		Name:  "Duplikat",
		Email: "kasirb@toko.id",
		Role:  "cashier",
	}))
	if connect.CodeOf(err) != connect.CodeAlreadyExists {
		t.Fatalf("email lintas toko harus AlreadyExists, dapat %v", err)
	}
	if !strings.Contains(err.Error(), "Email ini sudah terdaftar di toko lain") {
		t.Fatalf("pesan konflik email lintas toko harus generik, dapat %q", err.Error())
	}

	// 3. Menebak ID karyawan Toko B saat UpdateEmployee & RemoveEmployee -> NotFound generik.
	_, err = svc.UpdateEmployee(ctxA, connect.NewRequest(&posv1.UpdateEmployeeRequest{
		Id:       kasirB.ID.String(),
		Name:     "Hacked",
		Role:     "cashier",
		IsActive: false,
	}))
	if connect.CodeOf(err) != connect.CodeNotFound {
		t.Fatalf("UpdateEmployee lintas toko harus NotFound, dapat %v", err)
	}

	_, err = svc.RemoveEmployee(ctxA, connect.NewRequest(&posv1.RemoveEmployeeRequest{
		Id: kasirB.ID.String(),
	}))
	if connect.CodeOf(err) != connect.CodeNotFound {
		t.Fatalf("RemoveEmployee lintas toko harus NotFound, dapat %v", err)
	}

	// 4. Menonaktifkan karyawan Toko A sendiri mencabut sesinya.
	_, err = svc.UpdateEmployee(ctxA, connect.NewRequest(&posv1.UpdateEmployeeRequest{
		Id:       kasirA.ID.String(),
		Name:     "Kasir A",
		Role:     "cashier",
		IsActive: false,
	}))
	if err != nil {
		t.Fatalf("nonaktifkan kasir A gagal: %v", err)
	}
	if len(st.revoked) != 1 || st.revoked[0] != kasirA.ID {
		t.Fatalf("sesi kasir A harus dicabut saat dinonaktifkan, dapat %+v", st.revoked)
	}
}
