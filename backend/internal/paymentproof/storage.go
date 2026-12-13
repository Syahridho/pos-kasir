package paymentproof

import (
	"context"
	"errors"
	"io"
	"os"
	"path/filepath"
	"strings"
)

// ProofStorage mengabstraksikan penyimpanan biner foto bukti pembayaran.
type ProofStorage interface {
	Put(ctx context.Context, relPath string, data []byte) error
	Open(ctx context.Context, relPath string) (io.ReadCloser, error)
	Delete(ctx context.Context, relPath string) error
}

// LocalProofStorage menyimpan file di direktori lokal dengan proteksi path traversal.
type LocalProofStorage struct {
	baseAbs string
}

func NewLocalProofStorage(baseDir string) (*LocalProofStorage, error) {
	if strings.TrimSpace(baseDir) == "" {
		return nil, errors.New("PROOF_STORAGE_DIR tidak boleh kosong")
	}
	abs, err := filepath.Abs(baseDir)
	if err != nil {
		return nil, err
	}
	if err := os.MkdirAll(abs, 0o750); err != nil {
		return nil, err
	}
	return &LocalProofStorage{baseAbs: abs}, nil
}

func (s *LocalProofStorage) safePath(relPath string) (string, error) {
	trimmed := strings.TrimSpace(relPath)
	if trimmed == "" || strings.HasPrefix(trimmed, "/") || strings.HasPrefix(trimmed, `\`) {
		return "", errors.New("path tidak valid")
	}
	clean := filepath.Clean(filepath.FromSlash(trimmed))
	if clean == "." || clean == "" || filepath.IsAbs(clean) || strings.HasPrefix(clean, "..") {
		return "", errors.New("path tidak valid")
	}
	target := filepath.Join(s.baseAbs, clean)
	rel, err := filepath.Rel(s.baseAbs, target)
	if err != nil || rel == "." || strings.HasPrefix(rel, "..") {
		return "", errors.New("path keluar dari direktori penyimpanan")
	}
	return target, nil
}

func (s *LocalProofStorage) Put(_ context.Context, relPath string, data []byte) error {
	target, err := s.safePath(relPath)
	if err != nil {
		return err
	}
	dir := filepath.Dir(target)
	if err := os.MkdirAll(dir, 0o750); err != nil {
		return err
	}
	tmp, err := os.CreateTemp(dir, ".proof-*.tmp")
	if err != nil {
		return err
	}
	tmpName := tmp.Name()
	cleanup := true
	defer func() {
		if cleanup {
			_ = os.Remove(tmpName)
		}
	}()

	if _, err := tmp.Write(data); err != nil {
		_ = tmp.Close()
		return err
	}
	if err := tmp.Close(); err != nil {
		return err
	}
	if err := os.Chmod(tmpName, 0o640); err != nil {
		return err
	}
	if err := os.Rename(tmpName, target); err != nil {
		return err
	}
	cleanup = false
	return nil
}

func (s *LocalProofStorage) Open(_ context.Context, relPath string) (io.ReadCloser, error) {
	target, err := s.safePath(relPath)
	if err != nil {
		return nil, err
	}
	return os.Open(target)
}

func (s *LocalProofStorage) Delete(_ context.Context, relPath string) error {
	if strings.TrimSpace(relPath) == "" {
		return nil
	}
	target, err := s.safePath(relPath)
	if err != nil {
		return err
	}
	if err := os.Remove(target); err != nil && !errors.Is(err, os.ErrNotExist) {
		return err
	}
	return nil
}
