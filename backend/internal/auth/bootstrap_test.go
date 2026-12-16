package auth

import (
	"context"
	"testing"

	"github.com/syahridho/pos/internal/db"
)

type fakeBootstrapStore struct {
	empCount     int64
	storeCount   int64
	createdStore string
	createdOwner *db.CreateOwnerParams
}

func (f *fakeBootstrapStore) CountEmployees(_ context.Context) (int64, error) {
	return f.empCount, nil
}
func (f *fakeBootstrapStore) CountStores(_ context.Context) (int64, error) {
	return f.storeCount, nil
}
func (f *fakeBootstrapStore) CreateInitialStore(_ context.Context, name string) (int32, error) {
	f.createdStore = name
	f.storeCount++
	return 100, nil
}
func (f *fakeBootstrapStore) CreateOwner(_ context.Context, arg db.CreateOwnerParams) error {
	cp := arg
	f.createdOwner = &cp
	f.empCount++
	return nil
}

func TestBootstrapOwner(t *testing.T) {
	t.Run("employees dan stores kosong dengan OWNER_EMAIL membuat toko dan owner", func(t *testing.T) {
		st := &fakeBootstrapStore{empCount: 0, storeCount: 0}
		if err := BootstrapOwner(context.Background(), st, "Owner@Toko.ID"); err != nil {
			t.Fatalf("err = %v", err)
		}
		if st.createdStore == "" || st.createdOwner == nil {
			t.Fatalf("toko & owner seharusnya dibuat: store=%q owner=%+v", st.createdStore, st.createdOwner)
		}
		if st.createdOwner.StoreID != 100 || st.createdOwner.Email != "owner@toko.id" {
			t.Fatalf("owner salah: %+v", st.createdOwner)
		}
	})

	t.Run("employees kosong tetapi stores sudah ada: DILARANG menempelkan owner ke toko orang lain", func(t *testing.T) {
		st := &fakeBootstrapStore{empCount: 0, storeCount: 2}
		if err := BootstrapOwner(context.Background(), st, "intruder@example.com"); err != nil {
			t.Fatalf("err = %v", err)
		}
		if st.createdStore != "" || st.createdOwner != nil {
			t.Fatalf("tidak boleh membuat toko/owner saat stores tidak kosong: store=%q owner=%+v", st.createdStore, st.createdOwner)
		}
	})

	t.Run("employees sudah ada: no-op", func(t *testing.T) {
		st := &fakeBootstrapStore{empCount: 1, storeCount: 1}
		if err := BootstrapOwner(context.Background(), st, "other@example.com"); err != nil {
			t.Fatalf("err = %v", err)
		}
		if st.createdStore != "" || st.createdOwner != nil {
			t.Fatalf("tidak boleh membuat apa pun saat employees sudah ada")
		}
	})

	t.Run("employees dan stores kosong tanpa OWNER_EMAIL: no-op aman", func(t *testing.T) {
		st := &fakeBootstrapStore{empCount: 0, storeCount: 0}
		if err := BootstrapOwner(context.Background(), st, "   "); err != nil {
			t.Fatalf("err = %v", err)
		}
		if st.createdStore != "" || st.createdOwner != nil {
			t.Fatalf("tidak boleh membuat apa pun tanpa OWNER_EMAIL")
		}
	})
}
