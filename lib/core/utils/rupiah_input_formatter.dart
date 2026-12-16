import 'package:flutter/services.dart';

import 'currency_formatter.dart';

/// TextInputFormatter yang memformat Rupiah saat user mengetik.
/// `12000` -> `Rp 12.000`. Kursor selalu di akhir (cukup untuk MVP).
class RupiahInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return const TextEditingValue();
    }

    final amount = CurrencyFormatter.parse(newValue.text);
    if (amount == null) {
      // Tidak ada digit (mis. user menghapus sampai tersisa "Rp ")
      return const TextEditingValue();
    }

    final formatted = CurrencyFormatter.format(amount);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
