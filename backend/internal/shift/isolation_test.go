package shift

import (
	"context"
	"testing"

	"connectrpc.com/connect"
	"github.com/google/uuid"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
)

func TestShiftIsolationBetweenStores(t *testing.T) {
	const storeA int32 = 10
	const storeB int32 = 20

	store := newFakeShiftStore()
	ownerA := db.Employee{ID: uuid.New(), StoreID: storeA, Name: "Owner A", Email: "ownera@toko.id", Role: "owner"}
	ownerB := db.Employee{ID: uuid.New(), StoreID: storeB, Name: "Owner B", Email: "ownerb@toko.id", Role: "owner"}
	store.cashierNames[ownerA.ID] = ownerA.Name
	store.cashierNames[ownerB.ID] = ownerB.Name

	svc := NewService(nil, store)
	ctxA := auth.WithEmployee(context.Background(), ownerA)
	ctxB := auth.WithEmployee(context.Background(), ownerB)

	shA, err := svc.OpenShift(ctxA, connect.NewRequest(&posv1.OpenShiftRequest{OpeningCash: 100_000}))
	if err != nil {
		t.Fatal(err)
	}
	shB, err := svc.OpenShift(ctxB, connect.NewRequest(&posv1.OpenShiftRequest{OpeningCash: 200_000}))
	if err != nil {
		t.Fatal(err)
	}

	// ListShifts A hanya menampilkan shift A.
	listA, err := svc.ListShifts(ctxA, connect.NewRequest(&posv1.ListShiftsRequest{}))
	if err != nil || len(listA.Msg.Shifts) != 1 || listA.Msg.Shifts[0].Id != shA.Msg.Shift.Id {
		t.Fatalf("ListShifts A bocor: res=%+v err=%v", listA, err)
	}

	// Owner A tidak boleh melihat detail, mengubah kas, atau menutup shift Toko B -> NotFound.
	_, err = svc.GetShiftDetail(ctxA, connect.NewRequest(&posv1.GetShiftDetailRequest{ShiftId: shB.Msg.Shift.Id}))
	if connect.CodeOf(err) != connect.CodeNotFound {
		t.Fatalf("GetShiftDetail lintas toko harus NotFound, dapat %v", err)
	}
	_, err = svc.CreateCashMovement(ctxA, connect.NewRequest(&posv1.CreateCashMovementRequest{
		ShiftId: shB.Msg.Shift.Id, Type: "in", Amount: 5000, Reason: "Tes",
	}))
	if connect.CodeOf(err) != connect.CodeNotFound {
		t.Fatalf("CreateCashMovement lintas toko harus NotFound, dapat %v", err)
	}
	_, err = svc.CloseShift(ctxA, connect.NewRequest(&posv1.CloseShiftRequest{
		ShiftId: shB.Msg.Shift.Id, ClosingCash: 200_000,
	}))
	if connect.CodeOf(err) != connect.CodeNotFound {
		t.Fatalf("CloseShift lintas toko harus NotFound, dapat %v", err)
	}
}
