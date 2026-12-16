import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';

class TagException implements Exception {
  final String message;
  TagException(this.message);

  @override
  String toString() => message;
}

class TagRepository {
  final AppDatabase _db;
  TagRepository(this._db);

  Stream<List<Tag>> watchByWorkspace(String workspaceId) {
    return (_db.select(_db.tags)
          ..where((t) => t.workspaceId.equals(workspaceId))
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .watch();
  }

  Future<String> create({
    required String workspaceId,
    required String name,
    int? color,
  }) async {
    if (name.trim().isEmpty) {
      throw TagException('Nama tag tidak boleh kosong');
    }
    final id = const Uuid().v4();
    await _db.into(_db.tags).insert(
          TagsCompanion.insert(
            id: id,
            workspaceId: workspaceId,
            name: name.trim(),
            color: Value(color),
            createdAt: DateTime.now(),
          ),
        );
    return id;
  }

  Future<void> update({
    required String id,
    required String name,
    int? color,
  }) async {
    if (name.trim().isEmpty) {
      throw TagException('Nama tag tidak boleh kosong');
    }
    await (_db.update(_db.tags)..where((t) => t.id.equals(id)))
        .write(TagsCompanion(
      name: Value(name.trim()),
      color: Value(color),
    ));
  }

  Future<void> delete(String id) async {
    await (_db.delete(_db.tags)..where((t) => t.id.equals(id))).go();
  }
}

final tagRepositoryProvider = Provider<TagRepository>((ref) {
  return TagRepository(ref.read(appDatabaseProvider));
});
