/// Utilitas format mata uang Rupiah (integer) dan tanggal/jam WIB.
class AppFormat {
  const AppFormat._();

  static const Duration _wibOffset = Duration(hours: 7);

  /// Format angka ribuan gaya Indonesia tanpa simbol mata uang (mis. `20.000`).
  static String thousandsId(int value) {
    final negative = value < 0;
    final digits = value.abs().toString();
    final buf = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final remaining = digits.length - i;
      if (i > 0 && remaining % 3 == 0) {
        buf.write('.');
      }
      buf.write(digits[i]);
    }
    return negative ? '-${buf.toString()}' : buf.toString();
  }

  /// Format uang integer Rupiah penuh (mis. `Rp36.048`, `-Rp5.000`).
  static String rupiah(int value) {
    if (value < 0) {
      return '-Rp${thousandsId(value.abs())}';
    }
    return 'Rp${thousandsId(value)}';
  }

  /// Mengubah string input berformat/mentah menjadi integer Rupiah >= 0.
  static int parseRupiahDigits(String raw, {int maxDigits = 12}) {
    final digitsOnly = raw.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.isEmpty) return 0;
    final trimmed = digitsOnly.length > maxDigits
        ? digitsOnly.substring(0, maxDigits)
        : digitsOnly;
    return int.tryParse(trimmed) ?? 0;
  }

  /// Mengonversi DateTime ke waktu WIB (UTC+7).
  static DateTime toWib(DateTime dt) {
    final utc = dt.isUtc ? dt : dt.toUtc();
    return utc.add(_wibOffset);
  }

  /// Format tanggal YYYY-MM-DD dalam WIB.
  static String wibDateKey(DateTime dt) {
    final wib = toWib(dt);
    final y = wib.year.toString().padLeft(4, '0');
    final m = wib.month.toString().padLeft(2, '0');
    final d = wib.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Format tanggal Indonesia ringkas (mis. `10 Des 2026`).
  static String wibDateLabel(DateTime dt) {
    final wib = toWib(dt);
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${wib.day} ${months[wib.month - 1]} ${wib.year}';
  }

  /// Format tanggal + jam WIB (mis. `10 Des 2026, 22:15 WIB`).
  static String wibDateTime(DateTime dt) {
    final wib = toWib(dt);
    final hh = wib.hour.toString().padLeft(2, '0');
    final mm = wib.minute.toString().padLeft(2, '0');
    return '${wibDateLabel(dt)}, $hh:$mm WIB';
  }

  /// Format jam saja (mis. `22:15`).
  static String wibTime(DateTime dt) {
    final wib = toWib(dt);
    final hh = wib.hour.toString().padLeft(2, '0');
    final mm = wib.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }
}
