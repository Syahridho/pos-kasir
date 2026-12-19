package password

import (
	"context"
	"crypto/rand"
	"crypto/subtle"
	"encoding/base64"
	"errors"
	"fmt"
	"strconv"
	"strings"
	"unicode/utf8"

	"golang.org/x/crypto/argon2"
)

const (
	MinLength        = 10
	InitialMinLength = 8
	MaxLength        = 128

	DefaultMemory      uint32 = 64 * 1024 // 64 MiB
	DefaultIterations  uint32 = 2
	DefaultParallelism uint8  = 1
	DefaultSaltLen            = 16
	DefaultKeyLen      uint32 = 32
	DefaultConcurrency        = 4
)

var (
	// ErrBusy dikembalikan ketika semaphore hashing Argon2id sedang penuh (HTTP 503).
	ErrBusy = errors.New("layanan sedang sibuk, coba lagi sebentar")
	// ErrInvalidHash menandakan format hash Argon2id tidak valid.
	ErrInvalidHash = errors.New("format hash password tidak valid")
)

// commonPasswords adalah daftar kecil password umum yang ditolak (huruf kecil).
var commonPasswords = map[string]struct{}{
	"1234567890":     {},
	"12345678901":    {},
	"123456789012":   {},
	"0123456789":     {},
	"0000000000":     {},
	"1111111111":     {},
	"aaaaaaaaaa":     {},
	"abcdefghij":     {},
	"password12":     {},
	"password123":    {},
	"password1234":   {},
	"qwerty1234":     {},
	"qwerty12345":    {},
	"qwertyuiop":     {},
	"admin12345":     {},
	"admin123456":    {},
	"kasir12345":     {},
	"poskasir12":     {},
	"poskasir123":    {},
	"rahasia123":     {},
	"rahasia1234":    {},
	"indonesia1":     {},
	"indonesia123":   {},
	"bismillah1":     {},
	"bismillah123":   {},
	"welcome123":     {},
	"letmein123":     {},
	"iloveyou12":     {},
	"iloveyou123":    {},
	"tokokasir1":     {},
	"tokokasir123":   {},
	"passwordku":     {},
	"katasandi1":     {},
	"katasandi123":   {},
	"sandi12345":     {},
	"1234512345":     {},
	"1231231231":     {},
	"1q2w3e4r5t":     {},
	"zaq12wsxcde":    {},
	"passw0rd12":     {},
	"passw0rd123":    {},
}

// Validate memeriksa panjang minimal/maksimal password serta daftar password umum.
// Sengaja tidak mewajibkan simbol agar tetap ramah pengguna (sesuai panduan NIST SP 800-63B).
func Validate(pw string) error {
	return validateWithMin(pw, MinLength)
}

// ValidateInitial memeriksa password awal yang dibuatkan owner untuk karyawan (minimal 8 karakter).
func ValidateInitial(pw string) error {
	return validateWithMin(pw, InitialMinLength)
}

func validateWithMin(pw string, minLen int) error {
	n := utf8.RuneCountInString(pw)
	if n < minLen {
		return fmt.Errorf("Password minimal %d karakter.", minLen)
	}
	if n > MaxLength {
		return fmt.Errorf("Password maksimal %d karakter.", MaxLength)
	}
	normalized := strings.ToLower(strings.TrimSpace(pw))
	if _, common := commonPasswords[normalized]; common {
		return errors.New("Password terlalu umum. Gunakan kombinasi lain yang lebih unik.")
	}
	return nil
}

// Params menentukan parameter Argon2id.
type Params struct {
	Memory      uint32
	Iterations  uint32
	Parallelism uint8
	SaltLen     int
	KeyLen      uint32
}

func DefaultParams() Params {
	return Params{
		Memory:      DefaultMemory,
		Iterations:  DefaultIterations,
		Parallelism: DefaultParallelism,
		SaltLen:     DefaultSaltLen,
		KeyLen:      DefaultKeyLen,
	}
}

// Hasher melakukan hashing dan verifikasi Argon2id dengan pembatasan konkurensi (semaphore).
type Hasher struct {
	params    Params
	sem       chan struct{}
	dummyHash string
}

// NewHasher membuat Hasher dengan kapasitas konkurensi tertentu (default 4).
func NewHasher(concurrency int, params Params) *Hasher {
	if concurrency <= 0 {
		concurrency = DefaultConcurrency
	}
	if params.Memory == 0 {
		params = DefaultParams()
	}
	if params.SaltLen <= 0 {
		params.SaltLen = DefaultSaltLen
	}
	if params.KeyLen == 0 {
		params.KeyLen = DefaultKeyLen
	}
	h := &Hasher{
		params: params,
		sem:    make(chan struct{}, concurrency),
	}
	// Buat dummy hash sekali saat inisialisasi agar waktu verifikasi email tak dikenal setara.
	dummy, err := hashWithParams("dummy-password-for-timing-parity", params)
	if err != nil {
		panic("gagal membuat dummy hash argon2id: " + err.Error())
	}
	h.dummyHash = dummy
	return h
}

func (h *Hasher) acquire(ctx context.Context) error {
	if err := ctx.Err(); err != nil {
		return err
	}
	select {
	case h.sem <- struct{}{}:
		return nil
	default:
		return ErrBusy
	}
}

func (h *Hasher) release() {
	<-h.sem
}

// Hash menghasilkan hash Argon2id untuk password yang diberikan.
func (h *Hasher) Hash(ctx context.Context, pw string) (string, error) {
	if err := h.acquire(ctx); err != nil {
		return "", err
	}
	defer h.release()
	return hashWithParams(pw, h.params)
}

// Verify memverifikasi password terhadap hash Argon2id yang tersimpan.
func (h *Hasher) Verify(ctx context.Context, pw, encodedHash string) (bool, error) {
	if err := h.acquire(ctx); err != nil {
		return false, err
	}
	defer h.release()
	return verifyHash(pw, encodedHash)
}

// VerifyDummy menjalankan verifikasi Argon2id terhadap dummy hash melalui semaphore yang sama
// untuk mencegah timing attack enumerasi email.
func (h *Hasher) VerifyDummy(ctx context.Context, pw string) error {
	if err := h.acquire(ctx); err != nil {
		return err
	}
	defer h.release()
	_, _ = verifyHash(pw, h.dummyHash)
	return nil
}

func hashWithParams(pw string, p Params) (string, error) {
	salt := make([]byte, p.SaltLen)
	if _, err := rand.Read(salt); err != nil {
		return "", err
	}
	sum := argon2.IDKey([]byte(pw), salt, p.Iterations, p.Memory, p.Parallelism, p.KeyLen)
	b64Salt := base64.RawStdEncoding.EncodeToString(salt)
	b64Sum := base64.RawStdEncoding.EncodeToString(sum)
	return fmt.Sprintf("$argon2id$v=%d$m=%d,t=%d,p=%d$%s$%s",
		argon2.Version, p.Memory, p.Iterations, p.Parallelism, b64Salt, b64Sum), nil
}

func verifyHash(pw, encoded string) (bool, error) {
	parts := strings.Split(encoded, "$")
	if len(parts) != 6 || parts[1] != "argon2id" {
		return false, ErrInvalidHash
	}
	var version int
	if _, err := fmt.Sscanf(parts[2], "v=%d", &version); err != nil || version != argon2.Version {
		return false, ErrInvalidHash
	}
	var mem, iter uint64
	var par uint64
	for _, kv := range strings.Split(parts[3], ",") {
		pair := strings.SplitN(kv, "=", 2)
		if len(pair) != 2 {
			return false, ErrInvalidHash
		}
		v, err := strconv.ParseUint(pair[1], 10, 32)
		if err != nil {
			return false, ErrInvalidHash
		}
		switch pair[0] {
		case "m":
			mem = v
		case "t":
			iter = v
		case "p":
			par = v
		default:
			return false, ErrInvalidHash
		}
	}
	if mem == 0 || iter == 0 || par == 0 || par > 255 {
		return false, ErrInvalidHash
	}
	salt, err := base64.RawStdEncoding.DecodeString(parts[4])
	if err != nil || len(salt) == 0 {
		return false, ErrInvalidHash
	}
	expected, err := base64.RawStdEncoding.DecodeString(parts[5])
	if err != nil || len(expected) == 0 {
		return false, ErrInvalidHash
	}
	actual := argon2.IDKey([]byte(pw), salt, uint32(iter), uint32(mem), uint8(par), uint32(len(expected)))
	return subtle.ConstantTimeCompare(actual, expected) == 1, nil
}
