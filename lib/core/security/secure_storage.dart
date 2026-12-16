import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Wrapper tipis di atas FlutterSecureStorage.
///
/// Kenapa dibungkus?
/// - Mudah di-mock saat testing
/// - Centralize keys — hindari typo string
class SecureStorage {
  final FlutterSecureStorage _storage;
  SecureStorage(this._storage);

  static const _kActiveProfileId = 'active_profile_id';
  static const _kBiometricEnabled = 'biometric_enabled_';

  Future<String?> readActiveProfileId() =>
      _storage.read(key: _kActiveProfileId);

  Future<void> saveActiveProfileId(String id) =>
      _storage.write(key: _kActiveProfileId, value: id);

  Future<void> clearActiveProfileId() =>
      _storage.delete(key: _kActiveProfileId);

  Future<bool> isBiometricEnabled(String profileId) async {
    final v = await _storage.read(key: '$_kBiometricEnabled$profileId');
    return v == 'true';
  }

  Future<void> setBiometricEnabled(String profileId, bool enabled) =>
      _storage.write(
        key: '$_kBiometricEnabled$profileId',
        value: enabled.toString(),
      );
}

/// Provider singleton.
///
/// Catatan: sejak flutter_secure_storage v10+, opsi
/// `encryptedSharedPreferences` sudah dihapus (Android otomatis memakai
/// enkripsi yang lebih baru), jadi AndroidOptions tidak perlu diisi.
final secureStorageProvider = Provider<SecureStorage>((ref) {
  const storage = FlutterSecureStorage(
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );
  return SecureStorage(storage);
});
