import 'package:material_ui/material_ui.dart';

/// Design token warna MoneyTrack.
///
/// Sumber: MoneyTrack Development Blueprint §7.2
/// Semua warna di aplikasi HARUS mengambil dari class ini,
/// tidak boleh hardcode di widget.
class AppColors {
  AppColors._(); // Private constructor: class ini tidak untuk diinstansiasi

  // --- Brand ---
  static const Color primary = Color(0xFF2563EB); // Biru — aksi utama
  static const Color secondary = Color(0xFF6366F1); // Indigo — aksen

  // --- Semantic ---
  static const Color success = Color(0xFF16A34A); // Hijau — pemasukan, aman
  static const Color danger = Color(0xFFDC2626); // Merah — pengeluaran, error
  static const Color warning = Color(0xFFF59E0B); // Amber — peringatan

  // --- Surface ---
  static const Color background = Color(0xFFF8FAFC); // Background screen
  static const Color surface = Color(0xFFFFFFFF); // Card, dialog

  // --- Text ---
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textDisabled = Color(0xFF94A3B8);

  // --- Border ---
  static const Color border = Color(0xFFE2E8F0);
}
