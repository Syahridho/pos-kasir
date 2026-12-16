package platformadmin

import (
	"context"
	"strings"

	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
)

type SettingsReader interface {
	GetPlatformSettings(ctx context.Context) (db.PlatformSetting, error)
}

// DBRegistrationPolicyProvider membaca kebijakan pendaftaran dari platform_settings di DB.
// Selama belum pernah disimpan dari panel /admin (updated_by NULL), ia memakai nilai fallback dari env.
type DBRegistrationPolicyProvider struct {
	reader            SettingsReader
	fallbackEnabled   bool
	fallbackAllowlist map[string]struct{}
}

func NewDBRegistrationPolicyProvider(
	reader SettingsReader,
	fallbackEnabled bool,
	fallbackAllowlist map[string]struct{},
) *DBRegistrationPolicyProvider {
	return &DBRegistrationPolicyProvider{
		reader:            reader,
		fallbackEnabled:   fallbackEnabled,
		fallbackAllowlist: fallbackAllowlist,
	}
}

func (p *DBRegistrationPolicyProvider) GetRegistrationPolicy(ctx context.Context) (bool, map[string]struct{}, error) {
	if p == nil || p.reader == nil {
		return p.fallbackEnabled, p.fallbackAllowlist, nil
	}
	row, err := p.reader.GetPlatformSettings(ctx)
	if err != nil {
		return p.fallbackEnabled, p.fallbackAllowlist, err
	}
	if !row.UpdatedBy.Valid {
		return p.fallbackEnabled, p.fallbackAllowlist, nil
	}
	return row.RegistrationEnabled, ParseAllowlistCSV(row.RegistrationAllowlist), nil
}

// ParseAllowlistCSV memecah string email dipisah koma/baris baru menjadi set lowercase.
func ParseAllowlistCSV(raw string) map[string]struct{} {
	normalized := strings.ReplaceAll(raw, "\r\n", ",")
	normalized = strings.ReplaceAll(normalized, "\n", ",")
	parts := strings.Split(normalized, ",")
	return auth.ParseEmailAllowlist(parts)
}

// FormatAllowlistCSV menormalkan daftar email menjadi string dipisah koma yang rapi.
func FormatAllowlistCSV(raw string) string {
	set := ParseAllowlistCSV(raw)
	if len(set) == 0 {
		return ""
	}
	out := make([]string, 0, len(set))
	seen := make(map[string]bool, len(set))
	normalized := strings.ReplaceAll(raw, "\r\n", ",")
	normalized = strings.ReplaceAll(normalized, "\n", ",")
	for _, part := range strings.Split(normalized, ",") {
		e := strings.ToLower(strings.TrimSpace(part))
		if e != "" && !seen[e] {
			seen[e] = true
			out = append(out, e)
		}
	}
	return strings.Join(out, ", ")
}
