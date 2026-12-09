package sale

import (
	"errors"
	"fmt"
	"strconv"
	"strings"
)

// TLV merepresentasikan satu field Tag-Length-Value pada EMV QRIS.
type TLV struct {
	Tag   string
	Value string
}

// CRC16CCITT menghitung checksum CRC-16/CCITT-FALSE (poly 0x1021, init 0xFFFF).
func CRC16CCITT(data []byte) string {
	crc := uint16(0xFFFF)
	for _, b := range data {
		crc ^= uint16(b) << 8
		for i := 0; i < 8; i++ {
			if crc&0x8000 != 0 {
				crc = (crc << 1) ^ 0x1021
			} else {
				crc <<= 1
			}
		}
	}
	return fmt.Sprintf("%04X", crc)
}

// ParseEMVTLV memecah string payload EMV QR menjadi daftar TLV.
func ParseEMVTLV(payload string) ([]TLV, error) {
	if len(payload) < 8 {
		return nil, errors.New("payload QRIS terlalu pendek")
	}
	var out []TLV
	i := 0
	for i < len(payload) {
		if i+4 > len(payload) {
			return nil, errors.New("header TLV tidak lengkap")
		}
		tag := payload[i : i+2]
		lengthStr := payload[i+2 : i+4]
		length, err := strconv.Atoi(lengthStr)
		if err != nil || length < 0 {
			return nil, fmt.Errorf("panjang TLV tidak valid pada tag %s", tag)
		}
		i += 4
		if i+length > len(payload) {
			return nil, fmt.Errorf("nilai TLV terpotong pada tag %s", tag)
		}
		out = append(out, TLV{Tag: tag, Value: payload[i : i+length]})
		i += length
	}
	return out, nil
}

// EncodeEMVTLV menyusun kembali daftar TLV menjadi string EMV QR.
func EncodeEMVTLV(items []TLV) string {
	var b strings.Builder
	for _, it := range items {
		b.WriteString(it.Tag)
		b.WriteString(fmt.Sprintf("%02d", len(it.Value)))
		b.WriteString(it.Value)
	}
	return b.String()
}

// ValidateStaticQris memverifikasi struktur TLV + CRC tag 63 dan mengekstrak nama merchant & NMID.
func ValidateStaticQris(payload string) (merchantName string, nmid string, err error) {
	clean := strings.TrimSpace(payload)
	if clean == "" {
		return "", "", errors.New("payload QRIS kosong")
	}
	items, err := ParseEMVTLV(clean)
	if err != nil {
		return "", "", err
	}
	if len(items) == 0 || items[len(items)-1].Tag != "63" || len(items[len(items)-1].Value) != 4 {
		return "", "", errors.New("tag CRC (63) tidak valid")
	}

	withoutCRC := clean[:len(clean)-4]
	expectedCRC := CRC16CCITT([]byte(withoutCRC))
	actualCRC := strings.ToUpper(items[len(items)-1].Value)
	if actualCRC != expectedCRC {
		return "", "", errors.New("checksum CRC QRIS tidak valid")
	}

	for _, it := range items {
		switch {
		case it.Tag == "59":
			merchantName = it.Value
		case it.Tag >= "26" && it.Tag <= "51":
			if nmid == "" {
				nmid = extractSubTag(it.Value, "02")
			}
		}
	}
	return merchantName, nmid, nil
}

func extractSubTag(val, targetTag string) string {
	subs, err := ParseEMVTLV(val)
	if err != nil {
		return ""
	}
	for _, s := range subs {
		if s.Tag == targetTag {
			return s.Value
		}
	}
	return ""
}

// BuildDynamicQris mengonversi QRIS statis menjadi QRIS dinamis dengan nominal tertentu.
func BuildDynamicQris(staticPayload string, amount int64) (string, error) {
	if amount <= 0 {
		return "", errors.New("nominal QRIS harus lebih dari 0")
	}
	clean := strings.TrimSpace(staticPayload)
	if _, _, err := ValidateStaticQris(clean); err != nil {
		return "", err
	}
	items, err := ParseEMVTLV(clean)
	if err != nil {
		return "", err
	}

	amountStr := strconv.FormatInt(amount, 10)
	amountTLV := TLV{Tag: "54", Value: amountStr}

	var out []TLV
	insertedAmount := false
	hasTag01 := false

	for _, it := range items {
		if it.Tag == "63" || it.Tag == "54" {
			continue
		}
		if it.Tag == "01" {
			it.Value = "12"
			hasTag01 = true
		}
		if !insertedAmount && it.Tag > "54" {
			out = append(out, amountTLV)
			insertedAmount = true
		}
		out = append(out, it)
	}
	if !hasTag01 {
		out = append([]TLV{{Tag: "01", Value: "12"}}, out...)
	}
	if !insertedAmount {
		out = append(out, amountTLV)
	}

	bodyWithCRCHeader := EncodeEMVTLV(out) + "6304"
	crc := CRC16CCITT([]byte(bodyWithCRCHeader))
	return bodyWithCRCHeader + crc, nil
}
