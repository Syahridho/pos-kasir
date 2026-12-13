package paymentproof

import (
	"bytes"
	"encoding/binary"
	"errors"
	"image"
	_ "image/jpeg"
	_ "image/png"
	"net/http"
)

const MaxImageDimension = 4096

var allowedMimeToExt = map[string]string{
	"image/jpeg": ".jpg",
	"image/png":  ".png",
	"image/webp": ".webp",
}

// ValidateAndInspectImage memvalidasi ukuran, magic bytes, dan dimensi gambar di server.
func ValidateAndInspectImage(data []byte, maxBytes int64) (mimeType string, ext string, err error) {
	if len(data) == 0 {
		return "", "", errors.New("file bukti kosong")
	}
	if maxBytes > 0 && int64(len(data)) > maxBytes {
		return "", "", errors.New("ukuran file melebihi batas maksimal")
	}

	detected := http.DetectContentType(data)
	ext, ok := allowedMimeToExt[detected]
	if !ok {
		return "", "", errors.New("format gambar harus JPEG, PNG, atau WebP")
	}

	var w, h int
	switch detected {
	case "image/webp":
		w, h, err = parseWebPDimensions(data)
	default:
		var cfg image.Config
		cfg, _, err = image.DecodeConfig(bytes.NewReader(data))
		w, h = cfg.Width, cfg.Height
	}
	if err != nil || w <= 0 || h <= 0 {
		return "", "", errors.New("file bukan gambar yang valid")
	}
	if w > MaxImageDimension || h > MaxImageDimension {
		return "", "", errors.New("dimensi gambar terlalu besar (maksimal 4096px)")
	}

	return detected, ext, nil
}

func parseWebPDimensions(data []byte) (int, int, error) {
	if len(data) < 30 || string(data[0:4]) != "RIFF" || string(data[8:12]) != "WEBP" {
		return 0, 0, errors.New("header WebP tidak valid")
	}
	chunk := string(data[12:16])
	switch chunk {
	case "VP8X":
		if len(data) < 30 {
			return 0, 0, errors.New("VP8X terlalu pendek")
		}
		w := 1 + int(data[24]) + (int(data[25]) << 8) + (int(data[26]) << 16)
		h := 1 + int(data[27]) + (int(data[28]) << 8) + (int(data[29]) << 16)
		return w, h, nil
	case "VP8 ":
		if len(data) < 30 || data[23] != 0x9d || data[24] != 0x01 || data[25] != 0x2a {
			return 0, 0, errors.New("VP8 frame tidak valid")
		}
		w := int(binary.LittleEndian.Uint16(data[26:28])) & 0x3fff
		h := int(binary.LittleEndian.Uint16(data[28:30])) & 0x3fff
		return w, h, nil
	case "VP8L":
		if len(data) < 25 || data[20] != 0x2f {
			return 0, 0, errors.New("VP8L frame tidak valid")
		}
		bits := binary.LittleEndian.Uint32(data[21:25])
		w := int(bits&0x3fff) + 1
		h := int((bits>>14)&0x3fff) + 1
		return w, h, nil
	default:
		return 0, 0, errors.New("chunk WebP tidak dikenali")
	}
}
