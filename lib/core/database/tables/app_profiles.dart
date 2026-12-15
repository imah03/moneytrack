import 'package:drift/drift.dart';

/// Profil lokal pada perangkat.
/// Blueprint §9: id, display_name, pin_hash, created_at.
///
/// Catatan:
/// - id: UUID v4 (TEXT)
/// - pin_hash & pin_salt nullable → profile tanpa PIN diizinkan
///   (user bisa set PIN belakangan)
class AppProfiles extends Table {
  TextColumn get id => text()();
  TextColumn get displayName => text().withLength(min: 1, max: 64)();
  TextColumn get pinHash => text().nullable()();
  TextColumn get pinSalt => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
