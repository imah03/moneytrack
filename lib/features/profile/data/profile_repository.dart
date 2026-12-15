import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/security/pin_hasher.dart';

/// Error domain — dipisah dari Drift exception.
class ProfileException implements Exception {
  final String message;
  ProfileException(this.message);
  @override
  String toString() => message;
}

class ProfileRepository {
  final AppDatabase _db;
  ProfileRepository(this._db);

  /// Buat profil baru dengan PIN.
  ///
  /// Langkah:
  /// 1. Generate salt unik
  /// 2. Hash PIN = SHA-256(salt:pin)
  /// 3. Insert profil
  Future<AppProfile> createProfile({
    required String displayName,
    required String pin,
  }) async {
    if (displayName.trim().isEmpty) {
      throw ProfileException('Nama tidak boleh kosong');
    }
    if (pin.length < 6 || !RegExp(r'^\d+$').hasMatch(pin)) {
      throw ProfileException('PIN harus 6 digit angka');
    }

    final salt = PinHasher.generateSalt();
    final hash = PinHasher.hash(pin, salt);
    final id = const Uuid().v4();

    await _db.into(_db.appProfiles).insert(
          AppProfilesCompanion.insert(
            id: id,
            displayName: displayName.trim(),
            pinHash: Value(hash),
            pinSalt: Value(salt),
            createdAt: DateTime.now(),
          ),
        );

    return (_db.select(_db.appProfiles)..where((t) => t.id.equals(id)))
        .getSingle();
  }

  /// Cari profil berdasarkan ID.
  Future<AppProfile?> findById(String id) =>
      (_db.select(_db.appProfiles)..where((t) => t.id.equals(id)))
          .getSingleOrNull();

  /// Verifikasi PIN.
  ///
  /// Return true jika PIN cocok, false jika tidak.
  /// Throw jika profil tidak punya PIN (kasus data corrupt).
  Future<bool> verifyPin(String profileId, String pin) async {
    final profile = await findById(profileId);
    if (profile == null) throw ProfileException('Profil tidak ditemukan');
    if (profile.pinHash == null || profile.pinSalt == null) {
      throw ProfileException('Profil belum mengatur PIN');
    }
    return PinHasher.verify(pin, profile.pinSalt!, profile.pinHash!);
  }

  /// Ubah PIN lama → baru. Wajib verifikasi PIN lama dulu.
  Future<void> changePin({
    required String profileId,
    required String oldPin,
    required String newPin,
  }) async {
    final valid = await verifyPin(profileId, oldPin);
    if (!valid) throw ProfileException('PIN lama salah');

    if (newPin.length < 6) throw ProfileException('PIN baru minimal 6 digit');

    final salt = PinHasher.generateSalt();
    final hash = PinHasher.hash(newPin, salt);

    await (_db.update(_db.appProfiles)..where((t) => t.id.equals(profileId)))
        .write(AppProfilesCompanion(
      pinHash: Value(hash),
      pinSalt: Value(salt),
    ));
  }

  /// Semua profil yang ada di device (untuk profile switcher).
  Future<List<AppProfile>> getAll() =>
      (_db.select(_db.appProfiles)
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .get();
}

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(ref.read(appDatabaseProvider));
});
