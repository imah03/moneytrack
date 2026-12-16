import 'package:drift/drift.dart';

/// Akun keuangan (tempat uang disimpan).
/// type: 'cash' | 'bank' | 'ewallet' | 'card' | 'other'
/// opening_balance: rupiah utuh (int). is_active: soft-delete flag.
class Accounts extends Table {
  TextColumn get id => text()();
  TextColumn get workspaceId => text()();
  TextColumn get name => text().withLength(min: 1, max: 64)();
  TextColumn get type => text()();
  IntColumn get openingBalance =>
      integer().withDefault(const Constant(0))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
