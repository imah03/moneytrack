import 'package:drift/drift.dart';

/// Kategori transaksi.
/// type: 'income' | 'expense'. icon: nama ikon. color: ARGB int.
/// is_system: true -> tidak bisa diubah/dihapus.
class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get workspaceId => text()();
  TextColumn get name => text().withLength(min: 1, max: 64)();
  TextColumn get type => text()();
  TextColumn get icon => text().nullable()();
  IntColumn get color => integer().nullable()();
  BoolColumn get isSystem => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
