import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Utilitas hashing PIN.
///
/// Alur keamanan:
/// 1. Saat user set PIN: generate salt acak → hash = SHA-256(salt:pin) → simpan keduanya
/// 2. Saat user unlock: ambil salt dari DB → recompute hash → compare
///
/// Mengapa salt?
/// - Salt acak memastikan 2 user dengan PIN sama tetap punya hash berbeda
/// - Mencegah rainbow table attack
///
/// Mengapa SHA-256 (bukan MD5/SHA-1)?
/// - MD5/SHA-1 sudah known broken
/// - SHA-256 saat ini aman untuk password 6-digit (walau bcrypt/argon2 lebih baik,
///   tapi untuk MVP offline dengan rate limiting alami via UI, SHA-256 cukup)
class PinHasher {
  PinHasher._();

  /// Panjang salt dalam byte (base64 → ~24 char).
  static const int _saltLength = 16;

  /// Generate salt kriptografis acak.
  static String generateSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(_saltLength, (_) => random.nextInt(256));
    return base64Encode(bytes);
  }

  /// Hash PIN dengan salt.
  ///
  /// Format string yang di-hash: `$salt:$pin`
  /// Menggunakan separator `:` supaya salt dan pin tidak ambigu.
  static String hash(String pin, String salt) {
    final bytes = utf8.encode('$salt:$pin');
    return sha256.convert(bytes).toString();
  }

  /// Verifikasi PIN tanpa membocorkan timing info.
  ///
  /// Mengapa tidak `==` langsung?
  /// - `==` untuk String di Dart sudah short-circuit, secara teori
  ///   vulnerable ke timing attack
  /// - Untuk praktikum, `==` sudah cukup, tapi kita pakai constant-time
  ///   comparison supaya jadi contoh yang baik
  static bool verify(String pin, String salt, String expectedHash) {
    final actualHash = hash(pin, salt);
    if (actualHash.length != expectedHash.length) return false;

    // Constant-time comparison
    var result = 0;
    for (var i = 0; i < actualHash.length; i++) {
      result |= actualHash.codeUnitAt(i) ^ expectedHash.codeUnitAt(i);
    }
    return result == 0;
  }
}
