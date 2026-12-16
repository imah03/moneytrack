import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';

class AccountException implements Exception {
  final String message;
  AccountException(this.message);

  @override
  String toString() => message;
}

class AccountRepository {
  final AppDatabase _db;
  AccountRepository(this._db);

  /// Stream reaktif akun aktif — UI update otomatis saat data berubah.
  Stream<List<Account>> watchActive(String workspaceId) {
    return (_db.select(_db.accounts)
          ..where((t) =>
              t.workspaceId.equals(workspaceId) & t.isActive.equals(true))
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .watch();
  }

  Future<Account?> findById(String id) =>
      (_db.select(_db.accounts)..where((t) => t.id.equals(id)))
          .getSingleOrNull();

  Future<String> create({
    required String workspaceId,
    required String name,
    required String type,
    required int openingBalance,
  }) async {
    if (name.trim().isEmpty) {
      throw AccountException('Nama akun tidak boleh kosong');
    }
    if (openingBalance < 0) {
      throw AccountException('Saldo awal tidak boleh negatif');
    }

    final id = const Uuid().v4();
    await _db.into(_db.accounts).insert(
          AccountsCompanion.insert(
            id: id,
            workspaceId: workspaceId,
            name: name.trim(),
            type: type,
            openingBalance: Value(openingBalance),
            createdAt: DateTime.now(),
          ),
        );
    return id;
  }

  Future<void> update({
    required String id,
    required String name,
    required String type,
    required int openingBalance,
  }) async {
    if (name.trim().isEmpty) {
      throw AccountException('Nama akun tidak boleh kosong');
    }
    if (openingBalance < 0) {
      throw AccountException('Saldo awal tidak boleh negatif');
    }

    await (_db.update(_db.accounts)..where((t) => t.id.equals(id)))
        .write(AccountsCompanion(
      name: Value(name.trim()),
      type: Value(type),
      openingBalance: Value(openingBalance),
    ));
  }

  /// Soft delete — nonaktifkan akun tanpa menghapus histori.
  Future<void> archive(String id) async {
    await (_db.update(_db.accounts)..where((t) => t.id.equals(id)))
        .write(const AccountsCompanion(isActive: Value(false)));
  }
}

final accountRepositoryProvider = Provider<AccountRepository>((ref) {
  return AccountRepository(ref.read(appDatabaseProvider));
});
