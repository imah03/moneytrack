import 'package:drift/drift.dart';

/// Workspace: personal atau family.
/// Blueprint §9: id, name, type, owner_profile_id, currency_code.
///
/// - type: 'personal' | 'family'
/// - currency_code: ISO 4217, default IDR
class Workspaces extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 64)();
  TextColumn get type => text()();
  TextColumn get ownerProfileId => text()();
  TextColumn get currencyCode =>
      text().withLength(min: 3, max: 3).withDefault(const Constant('IDR'))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
