package mailer

import (
	"context"
	"errors"
	"strings"
	"sync"
	"testing"
	"time"
)

func TestHeaderInjectionRejected(t *testing.T) {
	m := NewSMTPMailer(SMTPConfig{
		Host:   "localhost",
		Port:   1025,
		From:   "no-reply@example.com",
		AppEnv: "development",
	})

	cases := []struct {
		name string
		msg  Message
	}{
		{"CR di To", Message{To: "a@b.com\rBcc: evil@x.com", Subject: "Halo", TextBody: "isi"}},
		{"LF di Subject", Message{To: "a@b.com", Subject: "Halo\nBcc: evil@x.com", TextBody: "isi"}},
		{"CRLF di Subject", Message{To: "a@b.com", Subject: "Halo\r\nX-Inject: 1", TextBody: "isi"}},
		{"NUL di To", Message{To: "a@b.com\x00", Subject: "Halo", TextBody: "isi"}},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			err := m.Send(context.Background(), tc.msg)
			if !errors.Is(err, ErrHeaderInjection) {
				t.Fatalf("harapan ErrHeaderInjection, dapat: %v", err)
			}
			_, err = BuildMIMEMessage("no-reply@example.com", tc.msg.To, tc.msg.Subject, tc.msg.TextBody, "")
			if !errors.Is(err, ErrHeaderInjection) {
				t.Fatalf("BuildMIMEMessage harapan ErrHeaderInjection, dapat: %v", err)
			}
		})
	}

	if _, err := BuildMIMEMessage("bad\r\n@example.com", "a@b.com", "Sub", "isi", ""); !errors.Is(err, ErrHeaderInjection) {
		t.Fatalf("From dengan CRLF harus ditolak, dapat: %v", err)
	}
}

func TestValidateProductionSMTP(t *testing.T) {
	if err := ValidateProductionSMTP("development", true, SMTPConfig{}); err != nil {
		t.Fatalf("development seharusnya boleh kosong: %v", err)
	}
	if err := ValidateProductionSMTP("production", true, SMTPConfig{}); err == nil {
		t.Fatal("production dengan SMTP_HOST kosong harus gagal")
	}
	if err := ValidateProductionSMTP("production", true, SMTPConfig{
		Host:       "smtp.provider.com",
		From:       "no-reply@toko.id",
		AppBaseURL: "http://toko.id",
	}); err == nil {
		t.Fatal("production dengan APP_BASE_URL non-https harus gagal")
	}
	if err := ValidateProductionSMTP("production", true, SMTPConfig{
		Host:       "smtp.provider.com",
		From:       "no-reply@toko.id",
		AppBaseURL: "https://toko.id",
	}); err != nil {
		t.Fatalf("konfigurasi production valid seharusnya lulus: %v", err)
	}
}

func TestEmailTemplatesUseFragmentTokens(t *testing.T) {
	ver := BuildVerificationEmail("https://kasir.example.com/", "u@example.com", "tok123")
	if !strings.Contains(ver.TextBody, "https://kasir.example.com/verifikasi-email#token=tok123") {
		t.Fatalf("tautan verifikasi harus memakai fragmen #token=, dapat:\n%s", ver.TextBody)
	}
	if strings.Contains(ver.TextBody, "?token=") {
		t.Fatalf("tautan verifikasi tidak boleh memakai query ?token=")
	}

	inv := BuildInviteEmail("https://kasir.example.com", "k@example.com", "inv456")
	if !strings.Contains(inv.TextBody, "https://kasir.example.com/atur-password#token=inv456") {
		t.Fatalf("tautan undangan harus memakai fragmen #token=, dapat:\n%s", inv.TextBody)
	}

	rst := BuildResetPasswordEmail("https://kasir.example.com", "k@example.com", "rst789")
	if !strings.Contains(rst.TextBody, "https://kasir.example.com/atur-password#token=rst789") {
		t.Fatalf("tautan reset harus memakai fragmen #token=, dapat:\n%s", rst.TextBody)
	}

	alr := BuildAlreadyRegisteredEmail("https://kasir.example.com", "k@example.com")
	if !strings.Contains(alr.TextBody, "https://kasir.example.com/masuk") {
		t.Fatalf("email sudah terdaftar harus memuat tautan /masuk, dapat:\n%s", alr.TextBody)
	}

	gInv := BuildGoogleInviteEmail("https://kasir.example.com", "g@example.com")
	if !strings.Contains(gInv.TextBody, "https://kasir.example.com/masuk") {
		t.Fatalf("email undangan google harus memuat tautan /masuk, dapat:\n%s", gInv.TextBody)
	}
	if strings.Contains(gInv.TextBody, "/atur-password") || strings.Contains(gInv.HTMLBody, "/atur-password") || strings.Contains(gInv.TextBody, "#token=") {
		t.Fatalf("email undangan google tidak boleh berisi link atur-password")
	}
}

type slowMockMailer struct {
	delay time.Duration
	mu    sync.Mutex
	sent  []Message
}

func (s *slowMockMailer) Send(_ context.Context, msg Message) error {
	time.Sleep(s.delay)
	s.mu.Lock()
	s.sent = append(s.sent, msg)
	s.mu.Unlock()
	return nil
}

func TestAsyncMailerNonBlocking(t *testing.T) {
	mock := &slowMockMailer{delay: 120 * time.Millisecond}
	am := NewAsyncMailer(mock, 1, 8, 2*time.Second)

	start := time.Now()
	if err := am.Enqueue(Message{Kind: "test", To: "a@example.com", Subject: "Halo", TextBody: "isi"}); err != nil {
		t.Fatalf("Enqueue gagal: %v", err)
	}
	elapsed := time.Since(start)
	if elapsed > 30*time.Millisecond {
		t.Fatalf("Enqueue memblokir terlalu lama: %v", elapsed)
	}
	am.Close()
	mock.mu.Lock()
	defer mock.mu.Unlock()
	if len(mock.sent) != 1 {
		t.Fatalf("harapan 1 email terkirim setelah Close, dapat %d", len(mock.sent))
	}
}
