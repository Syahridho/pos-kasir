package mailer

import (
	"fmt"
	"html"
	"net/url"
	"strings"
)

func buildFragmentLink(appBaseURL, path, token string) string {
	base := strings.TrimRight(strings.TrimSpace(appBaseURL), "/")
	if base == "" {
		base = "http://localhost:5173"
	}
	return fmt.Sprintf("%s%s#token=%s", base, path, url.QueryEscape(token))
}

func buildPlainLink(appBaseURL, path string) string {
	base := strings.TrimRight(strings.TrimSpace(appBaseURL), "/")
	if base == "" {
		base = "http://localhost:5173"
	}
	return base + path
}

func wrapMinimalHTML(title, bodyHTML string) string {
	return fmt.Sprintf(`<!doctype html>
<html lang="id">
<body style="font-family:system-ui,-apple-system,sans-serif;color:#111827;line-height:1.5;max-width:520px;margin:0 auto;padding:24px;">
  <h2 style="font-size:18px;margin:0 0 12px;">%s</h2>
  %s
  <p style="font-size:12px;color:#6b7280;margin-top:24px;">Jika Anda tidak meminta email ini, abaikan saja.</p>
</body>
</html>`, html.EscapeString(title), bodyHTML)
}

// BuildVerificationEmail membuat email verifikasi pendaftaran toko (token di fragmen #token=..., K3).
func BuildVerificationEmail(appBaseURL, to, token string) Message {
	link := buildFragmentLink(appBaseURL, "/verifikasi-email", token)
	subject := "Verifikasi email untuk membuat toko di POS Kasir"
	text := fmt.Sprintf(
		"Halo,\n\nKlik tautan berikut untuk melanjutkan pendaftaran toko Anda di POS Kasir:\n%s\n\nTautan berlaku selama 24 jam dan hanya dapat dipakai sekali.\nJika Anda tidak meminta pendaftaran ini, abaikan email ini.\n",
		link,
	)
	escapedLink := html.EscapeString(link)
	bodyHTML := fmt.Sprintf(
		`<p>Klik tombol di bawah untuk melanjutkan pendaftaran toko Anda di POS Kasir:</p>
  <p style="margin:20px 0;"><a href="%s" style="display:inline-block;background:#16a34a;color:#ffffff;text-decoration:none;padding:10px 16px;border-radius:8px;font-weight:600;">Verifikasi Email</a></p>
  <p style="font-size:13px;color:#4b5563;">Tautan berlaku 24 jam dan hanya dapat dipakai sekali. Jika tombol tidak berfungsi, salin tautan ini:<br>%s</p>`,
		escapedLink, escapedLink,
	)
	return Message{
		Kind:     "email_verification",
		To:       to,
		Subject:  subject,
		TextBody: text,
		HTMLBody: wrapMinimalHTML("Verifikasi Email", bodyHTML),
	}
}

// BuildGoogleInviteEmail membuat email undangan karyawan metode Google tanpa tautan password.
func BuildGoogleInviteEmail(appBaseURL, to string) Message {
	loginLink := buildPlainLink(appBaseURL, "/masuk")
	subject := "Undangan bergabung ke POS Kasir"
	text := fmt.Sprintf(
		"Halo,\n\nAnda telah diundang untuk menggunakan POS Kasir.\nSilakan masuk menggunakan akun Google Anda di:\n%s\n\nAkun Anda akan otomatis aktif setelah login Google pertama kali.\n",
		loginLink,
	)
	escapedLogin := html.EscapeString(loginLink)
	bodyHTML := fmt.Sprintf(
		`<p>Anda telah diundang untuk menggunakan POS Kasir.</p>
  <p>Silakan masuk langsung memakai akun Google Anda:</p>
  <p style="margin:20px 0;"><a href="%s" style="display:inline-block;background:#16a34a;color:#ffffff;text-decoration:none;padding:10px 16px;border-radius:8px;font-weight:600;">Masuk dengan Google</a></p>
  <p style="font-size:13px;color:#4b5563;">Akun Anda akan aktif secara otomatis saat login Google pertama kali.</p>`,
		escapedLogin,
	)
	return Message{
		Kind:     "invite_google",
		To:       to,
		Subject:  subject,
		TextBody: text,
		HTMLBody: wrapMinimalHTML("Undangan POS Kasir", bodyHTML),
	}
}

// BuildInviteEmail membuat email undangan karyawan dengan tautan atur password (token 72 jam di #token=...).
func BuildInviteEmail(appBaseURL, to, token string) Message {
	link := buildFragmentLink(appBaseURL, "/atur-password", token)
	loginLink := buildPlainLink(appBaseURL, "/masuk")
	subject := "Undangan bergabung ke POS Kasir"
	text := fmt.Sprintf(
		"Halo,\n\nAnda telah diundang untuk menggunakan POS Kasir.\nAnda bisa masuk menggunakan akun Google dengan email ini di %s, atau membuat password melalui tautan berikut:\n%s\n\nTautan berlaku selama 72 jam dan hanya dapat dipakai sekali.\n",
		loginLink, link,
	)
	escapedLink := html.EscapeString(link)
	escapedLogin := html.EscapeString(loginLink)
	bodyHTML := fmt.Sprintf(
		`<p>Anda telah diundang untuk menggunakan POS Kasir.</p>
  <p>Anda bisa langsung masuk memakai Google di <a href="%s">%s</a>, atau buat password terlebih dahulu:</p>
  <p style="margin:20px 0;"><a href="%s" style="display:inline-block;background:#16a34a;color:#ffffff;text-decoration:none;padding:10px 16px;border-radius:8px;font-weight:600;">Buat Password</a></p>
  <p style="font-size:13px;color:#4b5563;">Tautan berlaku 72 jam dan hanya dapat dipakai sekali.</p>`,
		escapedLogin, escapedLogin, escapedLink,
	)
	return Message{
		Kind:     "invite",
		To:       to,
		Subject:  subject,
		TextBody: text,
		HTMLBody: wrapMinimalHTML("Undangan POS Kasir", bodyHTML),
	}
}

// BuildResetPasswordEmail membuat email reset password (token 30 menit di #token=...).
func BuildResetPasswordEmail(appBaseURL, to, token string) Message {
	link := buildFragmentLink(appBaseURL, "/atur-password", token)
	subject := "Atur ulang password POS Kasir"
	text := fmt.Sprintf(
		"Halo,\n\nKami menerima permintaan untuk mengatur ulang password akun POS Kasir Anda.\nBuka tautan berikut untuk membuat password baru:\n%s\n\nTautan berlaku selama 30 menit dan hanya dapat dipakai sekali.\nJika Anda tidak meminta ini, abaikan email ini.\n",
		link,
	)
	escapedLink := html.EscapeString(link)
	bodyHTML := fmt.Sprintf(
		`<p>Kami menerima permintaan untuk mengatur ulang password akun POS Kasir Anda.</p>
  <p style="margin:20px 0;"><a href="%s" style="display:inline-block;background:#16a34a;color:#ffffff;text-decoration:none;padding:10px 16px;border-radius:8px;font-weight:600;">Atur Ulang Password</a></p>
  <p style="font-size:13px;color:#4b5563;">Tautan berlaku 30 menit dan hanya dapat dipakai sekali.</p>`,
		escapedLink,
	)
	return Message{
		Kind:     "password_reset",
		To:       to,
		Subject:  subject,
		TextBody: text,
		HTMLBody: wrapMinimalHTML("Atur Ulang Password", bodyHTML),
	}
}

// BuildAlreadyRegisteredEmail mengirim pemberitahuan netral saat email terdaftar mencoba mendaftar ulang.
// Tidak membocorkan nama toko ataupun peran akun.
func BuildAlreadyRegisteredEmail(appBaseURL, to string) Message {
	loginLink := buildPlainLink(appBaseURL, "/masuk")
	subject := "Akun POS Kasir Anda sudah terdaftar"
	text := fmt.Sprintf(
		"Halo,\n\nAlamat email ini sudah terdaftar di POS Kasir. Anda tidak perlu membuat akun baru.\nSilakan masuk melalui tautan berikut:\n%s\n\nJika Anda lupa password, gunakan menu Lupa password di halaman Masuk.\n",
		loginLink,
	)
	escapedLogin := html.EscapeString(loginLink)
	bodyHTML := fmt.Sprintf(
		`<p>Alamat email ini sudah terdaftar di POS Kasir. Anda tidak perlu membuat akun baru.</p>
  <p style="margin:20px 0;"><a href="%s" style="display:inline-block;background:#16a34a;color:#ffffff;text-decoration:none;padding:10px 16px;border-radius:8px;font-weight:600;">Masuk ke POS Kasir</a></p>
  <p style="font-size:13px;color:#4b5563;">Jika Anda lupa password, gunakan menu Lupa password di halaman Masuk.</p>`,
		escapedLogin,
	)
	return Message{
		Kind:     "already_registered",
		To:       to,
		Subject:  subject,
		TextBody: text,
		HTMLBody: wrapMinimalHTML("Akun Sudah Terdaftar", bodyHTML),
	}
}
