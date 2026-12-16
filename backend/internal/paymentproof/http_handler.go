package paymentproof

import (
	"context"
	"errors"
	"fmt"
	"io"
	"net/http"
	"strings"

	"github.com/jackc/pgx/v5"

	"github.com/syahridho/pos/internal/db"
)

type proofGetter interface {
	GetPaymentProofByID(ctx context.Context, arg db.GetPaymentProofByIDParams) (db.PaymentProof, error)
}

// NewHTTPHandler melayani GET /proofs/{token} secara aman tanpa membocorkan detail.
func NewHTTPHandler(q proofGetter, storage ProofStorage, tokens TokenStore) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.Method != http.MethodGet && r.Method != http.MethodHead {
			http.NotFound(w, r)
			return
		}

		token := strings.TrimPrefix(r.URL.Path, "/proofs/")
		token = strings.TrimSpace(token)
		if token == "" || strings.Contains(token, "/") {
			http.NotFound(w, r)
			return
		}

		storeID, proofID, err := tokens.ResolveToken(r.Context(), token)
		if err != nil {
			http.NotFound(w, r)
			return
		}

		proof, err := q.GetPaymentProofByID(r.Context(), db.GetPaymentProofByIDParams{
			ID:      proofID,
			StoreID: storeID,
		})
		if err != nil || errors.Is(err, pgx.ErrNoRows) || proof.DeletedAt.Valid || proof.StoragePath == "" {
			http.NotFound(w, r)
			return
		}

		rc, err := storage.Open(r.Context(), proof.StoragePath)
		if err != nil {
			http.NotFound(w, r)
			return
		}
		defer rc.Close()

		ext := allowedMimeToExt[proof.MimeType]
		if ext == "" {
			ext = ".bin"
		}
		disposition := "inline"
		if r.URL.Query().Get("download") == "1" {
			disposition = fmt.Sprintf(`attachment; filename="bukti-%s%s"`, proof.ID.String(), ext)
		}

		w.Header().Set("Content-Type", proof.MimeType)
		w.Header().Set("Cache-Control", "private, max-age=300")
		w.Header().Set("X-Content-Type-Options", "nosniff")
		w.Header().Set("Content-Disposition", disposition)
		w.WriteHeader(http.StatusOK)

		if r.Method == http.MethodGet {
			_, _ = io.Copy(w, rc)
		}
	})
}
