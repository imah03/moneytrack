import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/database/seed.dart';

class CategoryException implements Exception {
  final String message;
  CategoryException(this.message);

  @override
  String toString() => message;
}

class CategoryRepository {
  final AppDatabase _db;
  CategoryRepository(this._db);

  /// Stream kategori per workspace (opsional filter type).
  /// Lazy seed dijalankan dulu supaya workspace dari P2 juga punya kategori.
  Stream<List<Category>> watchByWorkspace(
    String workspaceId, {
    String? type,
  }) async* {
    await ensureCategoriesSeeded(_db, workspaceId);
    final q = _db.select(_db.categories)
      ..where((t) => t.workspaceId.equals(workspaceId));
    if (type != null) {
      q.where((t) => t.type.equals(type));
    }
    q.orderBy([(t) => OrderingTerm.asc(t.name)]);
    yield* q.watch();
  }

  Future<List<Category>> forWorkspace(
    String workspaceId, {
    String? type,
  }) async {
    await ensureCategoriesSeeded(_db, workspaceId);
    final q = _db.select(_db.categories)
      ..where((t) => t.workspaceId.equals(workspaceId));
    if (type != null) {
      q.where((t) => t.type.equals(type));
    }
    q.orderBy([(t) => OrderingTerm.asc(t.name)]);
    return q.get();
  }

  Future<Category?> findById(String id) =>
      (_db.select(_db.categories)..where((t) => t.id.equals(id)))
          .getSingleOrNull();

  Future<String> create({
    required String workspaceId,
    required String name,
    required String type,
    String? icon,
    int? color,
  }) async {
    if (name.trim().isEmpty) {
      throw CategoryException('Nama kategori tidak boleh kosong');
    }
    if (type != 'income' && type != 'expense') {
      throw CategoryException('Tipe kategori tidak valid');
    }

    final id = const Uuid().v4();
    await _db.into(_db.categories).insert(
          CategoriesCompanion.insert(
            id: id,
            workspaceId: workspaceId,
            name: name.trim(),
            type: type,
            icon: Value(icon),
            color: Value(color),
            isSystem: const Value(false),
            createdAt: DateTime.now(),
          ),
        );
    return id;
  }

  Future<void> update({
    required String id,
    required String name,
    String? icon,
    int? color,
  }) async {
    if (name.trim().isEmpty) {
      throw CategoryException('Nama kategori tidak boleh kosong');
    }
    final existing = await findById(id);
    if (existing == null) throw CategoryException('Kategori tidak ditemukan');
    if (existing.isSystem) {
      throw CategoryException('Kategori sistem tidak bisa diubah');
    }

    await (_db.update(_db.categories)..where((t) => t.id.equals(id)))
        .write(CategoriesCompanion(
      name: Value(name.trim()),
      icon: Value(icon),
      color: Value(color),
    ));
  }

  Future<void> delete(String id) async {
    final existing = await findById(id);
    if (existing == null) return;
    if (existing.isSystem) {
      throw CategoryException('Kategori sistem tidak bisa dihapus');
    }
    await (_db.delete(_db.categories)..where((t) => t.id.equals(id))).go();
  }
}

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository(ref.read(appDatabaseProvider));
});
