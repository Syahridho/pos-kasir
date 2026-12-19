package auth

import (
	"context"
	"errors"
	"strings"

	"google.golang.org/api/idtoken"
)

// GoogleProfile berisi identitas terverifikasi dari ID token Google.
type GoogleProfile struct {
	Subject   string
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
	prof, err := profileFromClaims(payload.Claims)
	if err != nil {
		return GoogleProfile{}, err
	}
	if prof.Subject == "" {
		prof.Subject = strings.TrimSpace(payload.Subject)
	}
	if prof.Subject == "" {
		return GoogleProfile{}, errors.New("identitas Google (sub) kosong")
	}
	return prof, nil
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
	sub, _ := claims["sub"].(string)
	name, _ := claims["name"].(string)
	picture, _ := claims["picture"].(string)
	return GoogleProfile{
		Subject:   strings.TrimSpace(sub),
		Email:     email,
		Name:      strings.TrimSpace(name),
		AvatarURL: strings.TrimSpace(picture),
	}, nil
}
