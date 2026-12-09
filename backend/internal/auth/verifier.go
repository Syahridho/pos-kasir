package auth

import (
	"context"
	"errors"
	"strings"

	"google.golang.org/api/idtoken"
)

// GoogleProfile berisi identitas terverifikasi dari ID token Google.
type GoogleProfile struct {
	Email     string
	Name      string
	AvatarURL string
}

// TokenVerifier memverifikasi ID token dan mengembalikan profil Google pemiliknya.
// Interface ini dipakai agar test tidak perlu menghubungi Google.
type TokenVerifier interface {
	Verify(ctx context.Context, credential string) (GoogleProfile, error)
}

type GoogleVerifier struct {
	clientID string
}

func NewGoogleVerifier(clientID string) *GoogleVerifier {
	return &GoogleVerifier{clientID: clientID}
}

func (g *GoogleVerifier) Verify(ctx context.Context, credential string) (GoogleProfile, error) {
	if credential == "" {
		return GoogleProfile{}, errors.New("credential kosong")
	}
	// Validate memeriksa signature, issuer, expiry, dan audience (client ID).
	payload, err := idtoken.Validate(ctx, credential, g.clientID)
	if err != nil {
		return GoogleProfile{}, err
	}
	return profileFromClaims(payload.Claims)
}

func profileFromClaims(claims map[string]any) (GoogleProfile, error) {
	verified, _ := claims["email_verified"].(bool)
	if !verified {
		return GoogleProfile{}, errors.New("email belum diverifikasi Google")
	}
	email, _ := claims["email"].(string)
	email = strings.ToLower(strings.TrimSpace(email))
	if email == "" {
		return GoogleProfile{}, errors.New("email kosong")
	}
	name, _ := claims["name"].(string)
	picture, _ := claims["picture"].(string)
	return GoogleProfile{
		Email:     email,
		Name:      strings.TrimSpace(name),
		AvatarURL: strings.TrimSpace(picture),
	}, nil
}
