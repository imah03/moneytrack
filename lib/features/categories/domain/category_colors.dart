import 'package:flutter/material.dart';

/// Palet warna kategori & tag. Disimpan sebagai ARGB int di DB.
class CategoryColors {
  CategoryColors._();

  static const List<Color> palette = [
    Color(0xFFEF4444), // red
    Color(0xFFF97316), // orange
    Color(0xFFF59E0B), // amber
    Color(0xFFEAB308), // yellow
    Color(0xFF84CC16), // lime
    Color(0xFF22C55E), // green
    Color(0xFF10B981), // emerald
    Color(0xFF14B8A6), // teal
    Color(0xFF06B6D4), // cyan
    Color(0xFF0EA5E9), // sky
    Color(0xFF3B82F6), // blue
    Color(0xFF6366F1), // indigo
    Color(0xFF8B5CF6), // violet
    Color(0xFFA855F7), // purple
    Color(0xFFD946EF), // fuchsia
    Color(0xFFEC4899), // pink
    Color(0xFF64748B), // slate
    Color(0xFF78716C), // stone
  ];

  static const Color fallback = Color(0xFF64748B);

  static Color fromValue(int? value) =>
      value == null ? fallback : Color(value);

  /// ARGB int dari sebuah warna (untuk disimpan ke DB).
  static int toValue(Color c) => c.toARGB32();

  static int get defaultValue => toValue(palette.first);
}
