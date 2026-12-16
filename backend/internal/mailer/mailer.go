package mailer

import (
	"bytes"
	"context"
	"crypto/rand"
	"crypto/tls"
	"encoding/hex"
	"errors"
	"fmt"
	"log"
	"net"
	"net/smtp"
	"strings"
	"sync"
	"time"
)

var (
	ErrHeaderInjection = errors.New("header email mengandung karakter terlarang")
	ErrTLSRequired     = errors.New("koneksi SMTP wajib memakai TLS")
	ErrQueueFull       = errors.New("antrean pengiriman email penuh")
)

// Message adalah pesan email teks biasa + HTML minimal.
type Message struct {
	Kind     string // untuk log tanpa membocorkan isi/token, mis. "verification", "invite", "reset"
	To       string
	Subject  string
	TextBody string
	HTMLBody string
}

// Mailer mengirim satu pesan email secara sinkron.
type Mailer interface {
	Send(ctx context.Context, msg Message) error
}

// ValidateHeaderValue menolak CR, LF, dan NUL untuk mencegah SMTP header injection (K2).
func ValidateHeaderValue(v string) error {
	if strings.ContainsAny(v, "\r\n\x00") {
		return ErrHeaderInjection
	}
	return nil
}

// SMTPConfig menyimpan konfigurasi SMTP dari environment variable.
type SMTPConfig struct {
	Host           string
	Port           int
	Username       string
	Password       string
	From           string
	AppBaseURL     string
	AppEnv         string
	ConnectTimeout time.Duration
	TotalTimeout   time.Duration
}

// ValidateProductionSMTP memastikan startup gagal jika APP_ENV=production dan fitur email aktif
// tetapi konfigurasi SMTP/APP_BASE_URL belum lengkap atau tidak memakai HTTPS (K8).
func ValidateProductionSMTP(appEnv string, emailAuthEnabled bool, cfg SMTPConfig) error {
	env := strings.ToLower(strings.TrimSpace(appEnv))
	if env != "production" && env != "prod" {
		return nil
	}
	if !emailAuthEnabled {
		return nil
	}
	if strings.TrimSpace(cfg.Host) == "" {
		return errors.New("konfigurasi tidak aman: SMTP_HOST wajib diisi di mode produksi")
	}
	if strings.TrimSpace(cfg.From) == "" {
		return errors.New("konfigurasi tidak aman: SMTP_FROM wajib diisi di mode produksi")
	}
	baseURL := strings.TrimSpace(cfg.AppBaseURL)
	if baseURL == "" {
		return errors.New("konfigurasi tidak aman: APP_BASE_URL wajib diisi di mode produksi")
	}
	if !strings.HasPrefix(strings.ToLower(baseURL), "https://") {
		return fmt.Errorf("konfigurasi tidak aman: APP_BASE_URL %q wajib memakai https:// di mode produksi", baseURL)
	}
	if err := ValidateHeaderValue(cfg.From); err != nil {
		return fmt.Errorf("konfigurasi tidak aman: SMTP_FROM tidak valid: %w", err)
	}
	return nil
}

func isLocalDevHost(host, appEnv string) bool {
	env := strings.ToLower(strings.TrimSpace(appEnv))
	if env == "production" || env == "prod" {
		return false
	}
	h := strings.ToLower(strings.TrimSpace(host))
	return h == "localhost" || h == "127.0.0.1" || h == "::1" || h == "mailpit"
}

// SMTPMailer mengimplementasikan Mailer memakai stdlib net/smtp dengan timeout dan penegakan TLS (K2).
type SMTPMailer struct {
	cfg SMTPConfig
}

func NewSMTPMailer(cfg SMTPConfig) *SMTPMailer {
	if cfg.Port <= 0 {
		cfg.Port = 587
	}
	if cfg.ConnectTimeout <= 0 {
		cfg.ConnectTimeout = 10 * time.Second
	}
	if cfg.TotalTimeout <= 0 {
		cfg.TotalTimeout = 10 * time.Second
	}
	return &SMTPMailer{cfg: cfg}
}

func (m *SMTPMailer) Send(ctx context.Context, msg Message) error {
	from := strings.TrimSpace(m.cfg.From)
	to := strings.TrimSpace(msg.To)
	subject := strings.TrimSpace(msg.Subject)
	if from == "" || to == "" || subject == "" {
		return errors.New("field from, to, dan subject email wajib diisi")
	}
	if err := ValidateHeaderValue(from); err != nil {
		return err
	}
	if err := ValidateHeaderValue(to); err != nil {
		return err
	}
	if err := ValidateHeaderValue(subject); err != nil {
		return err
	}

	raw, err := BuildMIMEMessage(from, to, subject, msg.TextBody, msg.HTMLBody)
	if err != nil {
		return err
	}

	totalCtx, cancel := context.WithTimeout(ctx, m.cfg.TotalTimeout)
	defer cancel()

	addr := net.JoinHostPort(m.cfg.Host, fmt.Sprintf("%d", m.cfg.Port))
	dialer := &net.Dialer{Timeout: m.cfg.ConnectTimeout}
	tlsCfg := &tls.Config{
		ServerName: m.cfg.Host,
		MinVersion: tls.VersionTLS12,
	}

	var conn net.Conn
	if m.cfg.Port == 465 {
		tlsDialer := &tls.Dialer{NetDialer: dialer, Config: tlsCfg}
		conn, err = tlsDialer.DialContext(totalCtx, "tcp", addr)
	} else {
		conn, err = dialer.DialContext(totalCtx, "tcp", addr)
	}
	if err != nil {
		return fmt.Errorf("gagal terhubung ke SMTP: %w", err)
	}
	if dl, ok := totalCtx.Deadline(); ok {
		_ = conn.SetDeadline(dl)
	}

	client, err := smtp.NewClient(conn, m.cfg.Host)
	if err != nil {
		_ = conn.Close()
		return fmt.Errorf("gagal inisialisasi klien SMTP: %w", err)
	}
	defer func() { _ = client.Close() }()

	if m.cfg.Port != 465 {
		allowPlain := isLocalDevHost(m.cfg.Host, m.cfg.AppEnv)
		if ok, _ := client.Extension("STARTTLS"); ok {
			if err := client.StartTLS(tlsCfg); err != nil {
				return fmt.Errorf("STARTTLS gagal: %w", err)
			}
		} else if !allowPlain {
			return ErrTLSRequired
		}
	}

	if m.cfg.Username != "" {
		auth := smtp.PlainAuth("", m.cfg.Username, m.cfg.Password, m.cfg.Host)
		if err := client.Auth(auth); err != nil {
			return fmt.Errorf("autentikasi SMTP gagal: %w", err)
		}
	}

	if err := client.Mail(extractBareEmail(from)); err != nil {
		return err
	}
	if err := client.Rcpt(extractBareEmail(to)); err != nil {
		return err
	}
	wc, err := client.Data()
	if err != nil {
		return err
	}
	if _, err := wc.Write(raw); err != nil {
		_ = wc.Close()
		return err
	}
	if err := wc.Close(); err != nil {
		return err
	}
	return client.Quit()
}

func extractBareEmail(addr string) string {
	s := strings.TrimSpace(addr)
	if start := strings.LastIndex(s, "<"); start >= 0 {
		if end := strings.Index(s[start:], ">"); end > 1 {
			return strings.TrimSpace(s[start+1 : start+end])
		}
	}
	return s
}

// BuildMIMEMessage membentuk pesan multipart/alternative (text/plain + text/html) yang aman.
func BuildMIMEMessage(from, to, subject, textBody, htmlBody string) ([]byte, error) {
	if err := ValidateHeaderValue(from); err != nil {
		return nil, err
	}
	if err := ValidateHeaderValue(to); err != nil {
		return nil, err
	}
	if err := ValidateHeaderValue(subject); err != nil {
		return nil, err
	}
	bBytes := make([]byte, 12)
	_, _ = rand.Read(bBytes)
	boundary := "poskasir-" + hex.EncodeToString(bBytes)

	var buf bytes.Buffer
	fmt.Fprintf(&buf, "From: %s\r\n", from)
	fmt.Fprintf(&buf, "To: %s\r\n", to)
	fmt.Fprintf(&buf, "Subject: %s\r\n", subject)
	fmt.Fprintf(&buf, "MIME-Version: 1.0\r\n")
	fmt.Fprintf(&buf, "Content-Type: multipart/alternative; boundary=%q\r\n", boundary)
	fmt.Fprintf(&buf, "\r\n")
	fmt.Fprintf(&buf, "--%s\r\n", boundary)
	fmt.Fprintf(&buf, "Content-Type: text/plain; charset=UTF-8\r\n\r\n")
	buf.WriteString(strings.ReplaceAll(textBody, "\r\n", "\n"))
	buf.WriteString("\r\n")
	if htmlBody != "" {
		fmt.Fprintf(&buf, "--%s\r\n", boundary)
		fmt.Fprintf(&buf, "Content-Type: text/html; charset=UTF-8\r\n\r\n")
		buf.WriteString(strings.ReplaceAll(htmlBody, "\r\n", "\n"))
		buf.WriteString("\r\n")
	}
	fmt.Fprintf(&buf, "--%s--\r\n", boundary)
	return buf.Bytes(), nil
}

// Dispatcher mengirim email secara asinkron agar waktu respons HTTP tidak bergantung pada SMTP (K1).
type Dispatcher interface {
	Enqueue(msg Message) error
}

// AsyncMailer membungkus Mailer dengan antrean terbatas dan worker pool kecil (K1).
type AsyncMailer struct {
	mailer  Mailer
	queue   chan Message
	timeout time.Duration
	wg      sync.WaitGroup
	once    sync.Once
}

func NewAsyncMailer(m Mailer, workers, queueSize int, sendTimeout time.Duration) *AsyncMailer {
	if workers <= 0 {
		workers = 2
	}
	if queueSize <= 0 {
		queueSize = 64
	}
	if sendTimeout <= 0 {
		sendTimeout = 15 * time.Second
	}
	am := &AsyncMailer{
		mailer:  m,
		queue:   make(chan Message, queueSize),
		timeout: sendTimeout,
	}
	for i := 0; i < workers; i++ {
		am.wg.Add(1)
		go am.worker()
	}
	return am
}

func (a *AsyncMailer) worker() {
	defer a.wg.Done()
	for msg := range a.queue {
		ctx, cancel := context.WithTimeout(context.Background(), a.timeout)
		if err := a.mailer.Send(ctx, msg); err != nil {
			// Log kegagalan TANPA token, TANPA isi email, dan TANPA alamat lengkap bila tidak perlu (K1).
			log.Printf("security event=mail_send_failed kind=%s err=%q", msg.Kind, err.Error())
		}
		cancel()
	}
}

// Enqueue memasukkan email ke antrean non-blocking. Handler langsung membalas klien tanpa menunggu SMTP.
func (a *AsyncMailer) Enqueue(msg Message) error {
	if err := ValidateHeaderValue(msg.To); err != nil {
		return err
	}
	if err := ValidateHeaderValue(msg.Subject); err != nil {
		return err
	}
	select {
	case a.queue <- msg:
		return nil
	default:
		log.Printf("security event=mail_queue_full kind=%s", msg.Kind)
		return ErrQueueFull
	}
}

// Close menutup antrean dan menunggu worker menyelesaikan tugas yang sedang berjalan.
func (a *AsyncMailer) Close() {
	a.once.Do(func() {
		close(a.queue)
	})
	a.wg.Wait()
}

// NoopMailer tidak mengirim email (untuk dev tanpa SMTP atau unit test).
type NoopMailer struct{}

func (NoopMailer) Send(context.Context, Message) error { return nil }
