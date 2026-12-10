import 'package:flutter_test/flutter_test.dart';
import 'package:pos_kasir/core/utils/formatters.dart';

void main() {
  group('AppFormat', () {
    test('formats Rupiah integers without decimals', () {
      expect(AppFormat.rupiah(0), 'Rp0');
      expect(AppFormat.rupiah(500), 'Rp500');
      expect(AppFormat.rupiah(36048), 'Rp36.048');
      expect(AppFormat.rupiah(1250000), 'Rp1.250.000');
      expect(AppFormat.rupiah(-4800), '-Rp4.800');
    });

    test('parses formatted Rupiah digits safely', () {
      expect(AppFormat.parseRupiahDigits('Rp 20.000'), 20000);
      expect(AppFormat.parseRupiahDigits(''), 0);
      expect(AppFormat.parseRupiahDigits('abc'), 0);
    });

    test('converts UTC timestamps to WIB (UTC+7)', () {
      final utc = DateTime.utc(2026, 12, 10, 17, 30);
      expect(AppFormat.wibDateKey(utc), '2026-12-11');
      expect(AppFormat.wibTime(utc), '00:30');
    });
  });
}
