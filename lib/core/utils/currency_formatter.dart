import 'package:intl/intl.dart';

/// Utility format Rupiah. Nominal disimpan sebagai INTEGER rupiah utuh.
class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _full = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  /// Format penuh: `Rp 1.000.000`.
  static String format(int amount) => _full.format(amount);

  /// Format ringkas: `Rp 1,5 jt`, `Rp 2 M`, `Rp 500 rb`.
  static String compact(int amount) {
    final abs = amount.abs();
    final sign = amount < 0 ? '-' : '';
    if (abs >= 1000000000) {
      return '${sign}Rp ${_trim(abs / 1000000000, 1)} M';
    }
    if (abs >= 1000000) {
      return '${sign}Rp ${_trim(abs / 1000000, 1)} jt';
    }
    if (abs >= 1000) {
      return '${sign}Rp ${_trim(abs / 1000, 0)} rb';
    }
    return '$sign${format(abs)}';
  }

  static String _trim(double v, int digits) {
    var s = v.toStringAsFixed(digits);
    if (s.contains('.')) {
      s = s.replaceFirst(RegExp(r'\.?0+$'), '');
    }
    return s.replaceAll('.', ',');
  }

  /// Parse input user jadi integer. Strip semua non-digit.
  /// Return null jika tidak ada digit. `"Rp 1.000.000"` -> `1000000`.
  static int? parse(String text) {
    final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return null;
    return int.tryParse(digits);
  }
}
